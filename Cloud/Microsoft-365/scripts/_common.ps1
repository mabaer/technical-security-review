# SPDX-License-Identifier: MIT
# Caller-managed Exchange Online REST session; no connections are created here.
function Assert-TsrM365Context {
    $loaded = @(Get-Module ExchangeOnlineManagement)
    if ($loaded.Count -ne 1 -or $loaded[0].Version.Major -ne 3) {
        throw 'Load exactly one ExchangeOnlineManagement v3 module and establish an authorized session first.'
    }
    if (@(Get-PSSession -ErrorAction Stop).Count -ne 0) { throw 'Use a dedicated process without remote PowerShell sessions.' }
    $sessions = @(ExchangeOnlineManagement\Get-ConnectionInformation -ErrorAction Stop)
    if ($sessions.Count -ne 1) { throw 'Exactly one Exchange REST session is required.' }
    $s = $sessions[0]
    $uri = $null
    if (-not [Uri]::TryCreate([string]$s.ConnectionUri,[UriKind]::Absolute,[ref]$uri) -or
        $uri.Scheme -ne 'https' -or $uri.Host -ne 'outlook.office365.com' -or $uri.Port -ne 443 -or
        $uri.UserInfo -or $uri.Query -or $uri.Fragment -or
        [string]$s.TenantID -ine $ExpectedTenantId.ToString() -or
        $s.State -ne 'Connected' -or $s.TokenStatus -ne 'Active' -or
        $s.IsEopSession -ne $false -or -not ($s.IsEopSession -is [bool]) -or
        -not [string]::IsNullOrWhiteSpace([string]$s.ModulePrefix) -or
        -not [string]::IsNullOrWhiteSpace([string]$s.DelegatedOrganization) -or
        [string]::IsNullOrWhiteSpace([string]$s.ConnectionId) -or
        [string]::IsNullOrWhiteSpace([string]$s.ModuleName)) {
        throw 'Expected single unprefixed commercial Exchange Online session unavailable or tenant mismatch.'
    }
    if ($initialContext -and ([string]$s.ConnectionId -ine [string]$initialContext.ConnectionId -or
        [string]$s.ModuleName -ine [string]$initialContext.ModuleName)) {
        throw 'Exchange session changed; stop collection.'
    }
    $s
}
function Get-TsrM365Fields {
    param([Parameter(Mandatory=$true)]$Object,[Parameter(Mandatory=$true)][string[]]$Fields)
    $selected = [ordered]@{}
    foreach ($field in $Fields) {
        $property = $Object.PSObject.Properties[$field]
        if ($null -eq $property) { throw 'Expected evidence property unavailable.' }
        $value = $property.Value
        # All currently selected fields are scalar configuration metadata.
        if ($null -ne $value -and $value -isnot [string] -and $value -isnot [ValueType]) {
            $value = [string]$value
        }
        $selected[$field] = $value
    }
    [pscustomobject]$selected
}
function Get-TsrM365Configuration {
    param([Parameter(Mandatory=$true)][string]$Name,[Parameter(Mandatory=$true)][string[]]$Fields)
    $session = Assert-TsrM365Context
    if ($Name -notin @('Get-AcceptedDomain','Get-OrganizationConfig','Get-TransportConfig','Get-RemoteDomain',
        'Get-HostedOutboundSpamFilterPolicy','Get-HostedContentFilterPolicy','Get-MalwareFilterPolicy',
        'Get-AntiPhishPolicy','Get-SafeLinksPolicy','Get-SafeAttachmentPolicy','Get-DkimSigningConfig',
        'Get-ManagementRole','Get-RoleAssignmentPolicy','Get-AdminAuditLogConfig')) {
        throw 'Unsupported Exchange configuration command.'
    }
    $commands = @(Get-Command -Name $Name -ListImported -All -ErrorAction Stop)
    if ($commands.Count -ne 1 -or $commands[0].CommandType -notin @('Function','Cmdlet') -or -not $commands[0].Module) {
        throw 'Missing or ambiguous Exchange configuration command.'
    }
    # Bind the imported command to the reported session module. Fail closed if its layout is unknown.
    $module = $commands[0].Module
    $reported = [string]$session.ModuleName
    $matches = $false
    if ([IO.Path]::IsPathRooted($reported) -and $module.Path) {
        $root = [IO.Path]::GetFullPath($reported).TrimEnd([char[]]@('/','\'))
        $path = [IO.Path]::GetFullPath($module.Path)
        $matches = $path.Equals($root,[StringComparison]::OrdinalIgnoreCase) -or
            $path.StartsWith($root + [IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)
    } elseif (-not [IO.Path]::IsPathRooted($reported)) {
        $matches = $module.Name -ceq $reported
    }
    if (-not $matches) { throw 'Command module cannot be bound to the approved Exchange session.' }
    # EXO owns paging and retries. No recipient enumeration or raw output. No extra retries.
    $readParameters = @{ ErrorAction = 'Stop'; Verbose = $false; Debug = $false; WarningAction = 'SilentlyContinue'; WarningVariable = 'readWarnings' }
    $readWarnings = @()
    if ($commands[0].Parameters.ContainsKey('ResultSize')) { $readParameters.ResultSize = 1000 }
    $rows = @(& $commands[0] @readParameters | ForEach-Object {
        Get-TsrM365Fields -Object $_ -Fields $Fields
    })
    if (@($readWarnings).Count -gt 0 -or $rows.Count -ge 1000) {
        throw 'Service warning or inventory limit reached; completeness unconfirmed.'
    }
    $null = Assert-TsrM365Context
    if ($Name -in @('Get-OrganizationConfig','Get-TransportConfig','Get-AdminAuditLogConfig') -and $rows.Count -ne 1) {
        throw 'Expected a singleton configuration object.'
    }
    foreach ($row in $rows) { $row }
}
function Invoke-TsrM365Module {
    [CmdletBinding()]
    param([Parameter(Mandatory=$true)][System.Collections.IDictionary]$Checks,
          [Parameter(Mandatory=$true)][guid]$ExpectedTenantId,[string[]]$CheckId)
    $ErrorActionPreference = 'Stop'
    $PSDefaultParameterValues = @{}
    $VerbosePreference = 'SilentlyContinue'; $DebugPreference = 'SilentlyContinue'
    if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'Use a supported PowerShell 7 version.' }
    if ($ExpectedTenantId -eq [guid]::Empty) { throw 'Expected tenant GUID must not be empty.' }
    $selected = if ($CheckId) { @($CheckId | Select-Object -Unique) } else {
        @($Checks.Keys | Where-Object { $Checks[$_].Mode -eq 'Default' })
    }
    if (-not $selected) { throw 'No automated checks selected. Specify an approved check ID.' }
    foreach ($id in $selected) {
        if (-not $Checks.Contains($id)) { throw 'Unknown or manual-only check ID. No collection started.' }
    }
    $initialContext = $null
    $initialContext = Assert-TsrM365Context
    foreach ($id in $selected) {
        $null = Assert-TsrM365Context
        $check = $Checks[$id]
        $data = @(); $status = 'collected'; $diagnostic = $null
        try {
            $data = @(& $check.Run)
            if ($data.Count -eq 0) { $status = 'partial'; $diagnostic = 'No visible rows; absence and authorization cannot be established.' }
            elseif (@($data | Where-Object { @($_.PSObject.Properties | Where-Object { $null -eq $_.Value }).Count -gt 0 }).Count -gt 0) {
                $status = 'partial'; $diagnostic = 'One or more values are null; interpret documented null semantics and visibility.'
            }
        } catch {
            $data = @(); $status = 'error'; $diagnostic = 'Read or evidence validation failed; check authorized local diagnostics, permissions, licensing and session binding.'
        }
        $null = Assert-TsrM365Context
        [pscustomobject]@{
            CheckId = $id; Title = $check.Title; Mode = $check.Mode; Scope = $check.Scope; Workload = 'ExchangeOnline'
            CollectionStatus = $status; CollectedAtUtc = [DateTime]::UtcNow.ToString('o')
            ExpectedTenantId = $ExpectedTenantId.ToString(); EvidenceCount = $data.Count; Evidence = $data; Diagnostic = $diagnostic
        }
        if ($status -eq 'error') { throw "Collection stopped after $id; remaining checks not run." }
    }
}
