# SPDX-License-Identifier: MIT
# Read-only Azure control-plane queries. Caller owns the existing Az context.
function Assert-TsrAzureContext {
    $contexts = @(Az.Accounts\Get-AzContext -ErrorAction Stop)
    if ($contexts.Count -ne 1) { throw 'Exactly one active Azure context is required.' }
    $c = $contexts[0]
    if ([string]$c.Environment.Name -cne 'AzureCloud' -or
        [string]$c.Environment.ResourceManagerUrl -notin @('https://management.azure.com/','https://management.azure.com') -or
        [string]$c.Tenant.Id -ine $ExpectedTenantId.ToString() -or
        [string]$c.Subscription.Id -ine $ExpectedSubscriptionId.ToString() -or
        [string]::IsNullOrWhiteSpace([string]$c.Account.Id)) {
        throw 'Azure commercial cloud, tenant or subscription context mismatch.'
    }
    if ($null -ne $initialContext -and ([string]$c.Account.Id -cne $initialAccountId -or
        [string]$c.Account.Type -cne $initialAccountType -or [string]$c.Name -cne $initialContextName)) {
        throw 'Azure context changed; stop collection.'
    }
    $c
}
function Get-TsrAzureSubscription {
    $null = Assert-TsrAzureContext
    $response = Az.Accounts\Invoke-AzRestMethod -Path ($subscriptionScope + '?api-version=2022-12-01') -Method GET -DefaultProfile $initialContext -ErrorAction Stop -Verbose:$false -Debug:$false
    $null = Assert-TsrAzureContext
    if ([int]$response.StatusCode -ne 200) { throw 'Subscription identity request failed.' }
    $s = $response.Content | ConvertFrom-Json -AsHashtable -ErrorAction Stop
    if ([string]$s['id'] -ine $subscriptionScope -or [string]$s['subscriptionId'] -ine $ExpectedSubscriptionId.ToString() -or
        [string]$s['tenantId'] -ine $ExpectedTenantId.ToString()) { throw 'ARM subscription identity mismatch or unavailable.' }
    $s
}
function Get-TsrAzureGraph {
    param([Parameter(Mandatory=$true)][string]$Query,[Parameter(Mandatory=$true)][string[]]$Fields)
    # Only called with repository-owned queries, never user-supplied query text.
    # The Resource Graph POST endpoint is a read operation, not a resource mutation.
    $seenIds = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $seenTokens = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $rows = [System.Collections.Generic.List[object]]::new()
    $total = $null; $token = $null
    for ($page = 1; $page -le $MaxPages; $page++) {
        $null = Assert-TsrAzureContext
        $options = @{ '$top' = 500; resultFormat = 'objectArray'; allowPartialScopes = $false }
        if ($token) { $options['$skipToken'] = $token }
        $body = @{ subscriptions = @($ExpectedSubscriptionId.ToString()); query = $Query; options = $options } | ConvertTo-Json -Depth 6 -Compress
        $response = Az.Accounts\Invoke-AzRestMethod -Path '/providers/Microsoft.ResourceGraph/resources?api-version=2024-04-01' -Method POST -Payload $body -DefaultProfile $initialContext -ErrorAction Stop -Verbose:$false -Debug:$false
        $null = Assert-TsrAzureContext
        if ([int]$response.StatusCode -ne 200) { throw 'Resource Graph read failed; no additional TSR retries.' }
        $result = $response.Content | ConvertFrom-Json -AsHashtable -ErrorAction Stop
        foreach ($required in @('count','totalRecords','resultTruncated','data')) {
            if (-not $result.Contains($required) -or $null -eq $result[$required]) { throw 'Resource Graph response metadata missing.' }
        }
        if ($result['data'] -isnot [System.Collections.IList] -or
            [string]$result['resultTruncated'] -notin @('true','false') -or
            [long]$result['count'] -ne $result['data'].Count -or $result['data'].Count -gt 500 -or
            [long]$result['totalRecords'] -lt [long]$result['count']) { throw 'Unexpected Resource Graph response shape.' }
        if ($null -eq $total) { $total = [long]$result['totalRecords'] }
        elseif ($total -ne [long]$result['totalRecords']) { throw 'Resource Graph total changed during pagination.' }
        foreach ($row in $result['data']) {
            $id = [string]$row['id']
            if ($id -ine $subscriptionScope -and -not $id.StartsWith($subscriptionScope + '/', [StringComparison]::OrdinalIgnoreCase)) { throw 'Out-of-scope Resource Graph row.' }
            if (-not $seenIds.Add($id)) { throw 'Duplicate resource ID during pagination.' }
            $selected = [ordered]@{}
            foreach ($field in $Fields) {
                if (-not $row.Contains($field)) { throw 'Expected projected field unavailable.' }
                $selected[$field] = $row[$field]
            }
            $rows.Add([pscustomobject]$selected)
        }
        $token = [string]$result['$skipToken']
        if ($rows.Count -gt $total) { throw 'Resource Graph returned inconsistent counts.' }
        if (-not $token) {
            if ($rows.Count -ne $total -or [string]$result['resultTruncated'] -ieq 'true') { throw 'Resource Graph result incomplete.' }
            foreach ($row in $rows) { $row }
            return
        }
        if ($result['data'].Count -eq 0 -or -not $seenTokens.Add($token)) { throw 'Resource Graph pagination did not advance.' }
    }
    throw 'Resource Graph page budget exhausted; no complete evidence emitted.'
}
function Get-TsrAzureProviders {
    $null = Assert-TsrAzureContext
    # Fixed endpoint, no automatic continuation outside the approved subscription.
    $r = Az.Accounts\Invoke-AzRestMethod -Path ($subscriptionScope + '/providers?api-version=2021-04-01') -Method GET -DefaultProfile $initialContext -ErrorAction Stop -Verbose:$false -Debug:$false
    $null = Assert-TsrAzureContext
    if ([int]$r.StatusCode -ne 200) { throw 'Provider registration read failed.' }
    $p = $r.Content | ConvertFrom-Json -AsHashtable -ErrorAction Stop
    if ($p['value'] -isnot [System.Collections.IList] -or $p['nextLink'] -or $p['value'].Count -gt 1000) { throw 'Provider inventory incomplete or exceeds budget; request approved owner evidence.' }
    foreach ($row in $p['value']) {
        if (-not $row['namespace'] -or -not $row['registrationState']) { throw 'Provider metadata unavailable.' }
        [pscustomobject]@{ Namespace = $row['namespace']; RegistrationState = $row['registrationState'] }
    }
}
function Invoke-TsrAzureModule {
    [CmdletBinding()]
    param([Parameter(Mandatory=$true)][System.Collections.IDictionary]$Checks,
          [Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
          [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
          [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
    $ErrorActionPreference = 'Stop'; $PSDefaultParameterValues = @{}
    $VerbosePreference = 'SilentlyContinue'; $DebugPreference = 'SilentlyContinue'
    if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'Use supported PowerShell 7.' }
    if ($ExpectedTenantId -eq [guid]::Empty -or $ExpectedSubscriptionId -eq [guid]::Empty) { throw 'Explicit non-empty GUIDs are required.' }
    if (@(Get-Module Az.Accounts).Count -ne 1) { throw 'Load one supported Az.Accounts module and establish authorized context first.' }
    $selected = if ($CheckId) { @($CheckId | Select-Object -Unique) } else { @($Checks.Keys | Where-Object { $Checks[$_].Mode -eq 'Default' }) }
    if (-not $selected) { throw 'No default checks; explicitly select an approved automated check ID.' }
    foreach ($id in $selected) { if (-not $Checks.Contains($id)) { throw 'Unknown or manual-only check ID. No collection started.' } }
    $subscriptionScope = '/subscriptions/' + $ExpectedSubscriptionId.ToString()
    $initialContext = $null; $initialContext = Assert-TsrAzureContext
    $initialAccountId = [string]$initialContext.Account.Id; $initialAccountType = [string]$initialContext.Account.Type; $initialContextName = [string]$initialContext.Name
    $subscription = $null
    if (@($selected | Where-Object { $Checks[$_].Scope -ne 'Connection' }).Count -gt 0) { $subscription = Get-TsrAzureSubscription }
    foreach ($id in $selected) {
        $null = Assert-TsrAzureContext
        $check = $Checks[$id]; $data = @(); $status = 'collected'; $diagnostic = $null
        try {
            $data = @(& $check.Run)
            if ($data.Count -eq 0) { $status = 'partial'; $diagnostic = 'No visible rows; absence and authorization cannot be established.' }
            elseif (@($data | Where-Object { @($_.PSObject.Properties | Where-Object { $null -eq $_.Value }).Count -gt 0 }).Count -gt 0) { $status = 'partial'; $diagnostic = 'One or more values are null; review applicability and visibility.' }
        } catch { $data = @(); $status = 'error'; $diagnostic = 'Read or evidence validation failed; review approved local diagnostics, permissions, service limits and scope.' }
        $null = Assert-TsrAzureContext
        [pscustomobject]@{ CheckId = $id; Title = $check.Title; Mode = $check.Mode; Scope = $check.Scope; CollectionStatus = $status; CollectedAtUtc = [DateTime]::UtcNow.ToString('o'); ExpectedTenantId = $ExpectedTenantId.ToString(); ExpectedSubscriptionId = $ExpectedSubscriptionId.ToString(); EvidenceCount = $data.Count; Evidence = $data; Diagnostic = $diagnostic }
        if ($status -eq 'error') { throw "Collection stopped after $id; remaining checks not run." }
    }
}
