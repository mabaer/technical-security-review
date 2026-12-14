# SPDX-License-Identifier: MIT
function Assert-TsrEntraContext {
    $current = Microsoft.Graph.Authentication\Get-MgContext -ErrorAction Stop
    if (-not $current -or [string]$current.TenantId -ine $ExpectedTenantId.ToString() -or
        [string]$current.Environment -ne 'Global' -or [string]$current.ContextScope -ne 'Process' -or
        [string]$current.AuthType -notin @('Delegated','AppOnly')) {
        throw 'Expected commercial-cloud, process-scoped Graph context unavailable or tenant mismatch.'
    }
    if ($initialContext -and ([string]$current.ClientId -ine [string]$initialContext.ClientId -or
        [string]$current.AuthType -ne [string]$initialContext.AuthType -or
        [string]$current.Account -ine [string]$initialContext.Account)) {
        throw 'Graph session identity changed. Stop collection.'
    }
    $current
}
function Get-TsrEntraResponse {
    param([Parameter(Mandatory=$true)][string]$Uri,[Parameter(Mandatory=$true)][string]$ExpectedPath)
    $null = Assert-TsrEntraContext
    $parsed = [Uri]$Uri
    if (-not $parsed.IsAbsoluteUri -or $parsed.Scheme -ne 'https' -or
        $parsed.Host -ne 'graph.microsoft.com' -or $parsed.Port -ne 443 -or
        $parsed.UserInfo -or $parsed.Fragment -or $parsed.AbsolutePath -cne $ExpectedPath -or
        -not $parsed.AbsolutePath.StartsWith('/v1.0/',[StringComparison]::Ordinal)) {
        throw 'Rejected Graph URI or continuation outside the approved resource.'
    }
    # SDK owns authentication and bounded retry behavior; no extra retries or raw response output.
    $result = Microsoft.Graph.Authentication\Invoke-MgGraphRequest -Method GET -Uri $Uri `
        -OutputType Hashtable -ErrorAction Stop -Verbose:$false -Debug:$false
    $null = Assert-TsrEntraContext
    if ($result -isnot [System.Collections.IDictionary]) { throw 'Unexpected Graph response shape.' }
    $result
}
function Get-TsrEntraObject {
    param([Parameter(Mandatory=$true)][string]$Path)
    if (-not $Path.StartsWith('/') -or $Path.StartsWith('//')) { throw 'Invalid relative Graph path.' }
    $uri = 'https://graph.microsoft.com/v1.0' + $Path
    $result = Get-TsrEntraResponse $uri ([Uri]$uri).AbsolutePath
    if ($result.Contains('value') -or $result.Contains('@odata.nextLink')) { throw 'Expected a singleton Graph response.' }
    $result
}
function Get-TsrEntraPages {
    param([Parameter(Mandatory=$true)][string]$Path,
          [Parameter(Mandatory=$true)][ValidateSet('id','tenantId')][string]$IdentityKey)
    if (-not $Path.StartsWith('/') -or $Path.StartsWith('//')) { throw 'Invalid relative Graph path.' }
    $uri = 'https://graph.microsoft.com/v1.0' + $Path
    $expectedPath = ([Uri]$uri).AbsolutePath
    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    # Reject case variants conservatively; do not normalize or export additional identity fields.
    $identities = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $rows = [System.Collections.Generic.List[object]]::new()
    for ($page = 1; $page -le $MaxPages; $page++) {
        if (-not $seen.Add($uri)) { throw 'Repeated Graph continuation.' }
        $response = Get-TsrEntraResponse $uri $expectedPath
        if (-not $response.Contains('value') -or $null -eq $response['value'] -or
            $response['value'] -isnot [System.Collections.IList]) { throw 'Expected a Graph collection response.' }
        foreach ($row in $response['value']) {
            if ($row -isnot [System.Collections.IDictionary] -or -not $row.Contains($IdentityKey)) {
                throw 'Expected Graph resource identity missing.'
            }
            $identity = $row[$IdentityKey]
            if ($identity -isnot [string] -or [string]::IsNullOrWhiteSpace($identity) -or
                $identity -cne $identity.Trim()) { throw 'Invalid Graph resource identity.' }
            if (-not $identities.Add($identity)) { throw 'Duplicate Graph resource identity; collection discarded.' }
            $rows.Add($row)
        }
        $next = $response['@odata.nextLink']
        if (-not $next) { foreach ($row in $rows) { $row }; return }
        $uri = [string]$next
    }
    throw 'Graph page limit reached; collection discarded rather than presenting incomplete inventory.'
}
function Get-TsrEntraFields {
    param([System.Collections.IDictionary]$Object,[string[]]$Fields)
    if ($null -eq $Object) { throw 'Expected evidence object unavailable.' }
    $selected = [ordered]@{}
    foreach ($field in $Fields) {
        if (-not $Object.Contains($field)) { throw 'Requested evidence property missing.' }
        $selected[$field] = $Object[$field]
    }
    [pscustomobject]$selected
}
function Invoke-TsrEntraModule {
    [CmdletBinding()]
    param([Parameter(Mandatory=$true)][System.Collections.IDictionary]$Checks,
          [Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
          [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 25)
    $ErrorActionPreference = 'Stop'
    $PSDefaultParameterValues = @{}
    $VerbosePreference = 'SilentlyContinue'; $DebugPreference = 'SilentlyContinue'
    $selected = if ($CheckId) { @($CheckId | Select-Object -Unique) } else {
        @($Checks.Keys | Where-Object { $Checks[$_].Mode -eq 'Default' })
    }
    if (-not $selected) { throw 'No automated checks selected. Specify an approved check ID.' }
    foreach ($id in $selected) {
        if (-not $Checks.Contains($id)) { throw 'Unknown or manual-only check ID. No collection started.' }
    }
    if ($ExpectedTenantId -eq [guid]::Empty) { throw 'Expected tenant GUID must not be empty.' }
    if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'Use PowerShell 7 or later with Graph SDK v2.' }
    $modules = @(Get-Module Microsoft.Graph.Authentication)
    if ($modules.Count -ne 1 -or $modules[0].Version.Major -ne 2) {
        throw 'Load exactly one Microsoft.Graph.Authentication v2 module and establish the authorized Graph session first.'
    }
    $initialContext = $null
    $initialContext = Assert-TsrEntraContext
    $requestContext = Microsoft.Graph.Authentication\Get-MgRequestContext -ErrorAction Stop
    if ($null -eq $requestContext.MaxRetry -or $requestContext.MaxRetry -lt 0 -or $requestContext.MaxRetry -gt 3) {
        throw 'Use an SDK request context with MaxRetry between 0 and 3.'
    }
    foreach ($id in $selected) {
        $null = Assert-TsrEntraContext
        $check = $Checks[$id]
        $data = @(); $status = 'collected'; $diagnostic = $null
        try {
            $data = @(& $check.Run)
            if ($data.Count -eq 0) {
                $status = 'partial'; $diagnostic = 'No visible rows; absence and authorization cannot be established.'
            } elseif (@($data | Where-Object { @($_.PSObject.Properties | Where-Object { $null -eq $_.Value }).Count -gt 0 }).Count -gt 0) {
                $status = 'partial'; $diagnostic = 'One or more values are null; interpret documented null semantics and visibility.'
            }
        } catch {
            # Never emit response bodies, request URLs, headers, or raw exception messages.
            $data = @(); $status = 'error'
            $diagnostic = 'Read or evidence validation failed; check authorized local diagnostics, permissions, licensing, throttling and page limits.'
        }
        $null = Assert-TsrEntraContext
        [pscustomobject]@{
            CheckId = $id; Title = $check.Title; Mode = $check.Mode; Scope = $check.Scope
            CollectionStatus = $status; CollectedAtUtc = [DateTime]::UtcNow.ToString('o')
            ExpectedTenantId = $ExpectedTenantId.ToString(); Environment = 'Global'
            EvidenceCount = $data.Count; Evidence = $data; Diagnostic = $diagnostic
        }
        # Do not keep issuing requests after an error (including exhausted SDK throttling retries).
        if ($status -eq 'error') { throw "Collection stopped after $id; remaining checks not run." }
    }
}
