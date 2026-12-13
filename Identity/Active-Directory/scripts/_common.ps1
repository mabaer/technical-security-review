# SPDX-License-Identifier: MIT
# Draft: native Windows PowerShell / AD DS validation pending.
function Invoke-TsrAdModule {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)][System.Collections.IDictionary]$Checks,
        [Parameter(Mandatory=$true)][string]$Server,
        [Parameter(Mandatory=$true)][string]$ExpectedDomain,
        [string[]]$CheckId,
        [switch]$AllowForest
    )
    $ErrorActionPreference = 'Stop'
    # Prevent session-wide default parameters from substituting credentials or targets.
    $PSDefaultParameterValues = @{}
    $selected = if ($CheckId) { @($CheckId | Select-Object -Unique) } else {
        @($Checks.Keys | Where-Object { $Checks[$_].Mode -eq 'Default' })
    }
    foreach ($id in $selected) {
        if (-not $Checks.Contains($id)) { throw "Unknown or manual-only check ID: $id" }
        if ($Checks[$id].Scope -eq 'Forest' -and -not $AllowForest) {
            throw "Forest approval (-AllowForest) is required for $id. No collection started."
        }
    }
    if (-not $selected) { throw 'No automated checks selected. Specify an approved check ID.' }
    # Require DNS names only. RootDSE must confirm the individual host name.
    $fqdn = '^(?=.{1,253}$)(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?$'
    if ($Server -notmatch $fqdn -or $ExpectedDomain -notmatch $fqdn -or
        $Server -match '^\d+\.\d+\.\d+\.\d+$' -or $Server -ieq $ExpectedDomain) {
        throw 'Supply the approved individual DC FQDN and expected DNS domain; no domain locator or port.'
    }
    if ($env:OS -ne 'Windows_NT' -or $PSVersionTable.PSEdition -ne 'Desktop' -or
        $PSVersionTable.PSVersion.Major -ne 5 -or $PSVersionTable.PSVersion.Minor -lt 1) {
        throw 'Use native Windows PowerShell 5.1; other runtimes have not been validated.'
    }
    if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) {
        throw 'Use native 64-bit Windows PowerShell.'
    }
    if ((Get-Location).Provider.Name -ne 'FileSystem') {
        throw 'Run from a FileSystem location, not an AD provider drive.'
    }
    # Prevent implicit AD: drive initialization against the caller's default domain.
    # Process-local setting only; restore even if module import fails.
    $previousDriveSetting = [Environment]::GetEnvironmentVariable('ADPS_LoadDefaultDrive', 'Process')
    try {
        [Environment]::SetEnvironmentVariable('ADPS_LoadDefaultDrive', '0', 'Process')
        Import-Module ActiveDirectory -ErrorAction Stop
    } finally {
        [Environment]::SetEnvironmentVariable('ADPS_LoadDefaultDrive', $previousDriveSetting, 'Process')
    }
    $ad = @{ Server = $Server; AuthType = 'Negotiate'; ErrorAction = 'Stop' }
    $expectedDn = (($ExpectedDomain -split '\.') | ForEach-Object { "DC=$_" }) -join ','
    # First management request is an identity check only; no fallback or discovery.
    $root = ActiveDirectory\Get-ADRootDSE @ad
    if ([string]$root.dnsHostName -ine $Server -or
        [string]$root.defaultNamingContext -ine $expectedDn -or
        -not $root.dsServiceName -or -not $root.configurationNamingContext -or
        -not $root.schemaNamingContext -or
        -not (@($root.supportedCapabilities) -match '^1\.2\.840\.113556\.1\.4\.800(?:$|\s)')) {
        throw 'Directory identity verification failed. No domain checks executed.'
    }
    foreach ($id in $selected) {
        $check = $Checks[$id]
        $data = @()
        $status = 'collected'
        $diagnostic = $null
        try {
            & $check.Run | ForEach-Object { $data += $_ }
            if ($data.Count -eq 0) {
                $status = 'partial'
                $diagnostic = 'No visible rows; absence and authorization cannot be established.'
            } elseif (@($data | Where-Object {
                @($_.PSObject.Properties | Where-Object { $null -eq $_.Value }).Count -gt 0
            }).Count -gt 0) {
                $status = 'partial'
                $diagnostic = 'One or more requested values are absent or unavailable; interpret with platform defaults and visibility.'
            }
        } catch {
            $status = if ($_.CategoryInfo.Category -eq 'PermissionDenied' -or
                $_.Exception -is [System.UnauthorizedAccessException]) { 'access_denied' }
                elseif ($_.Exception -is [System.Management.Automation.CommandNotFoundException]) { 'not_supported' }
                else { 'error' }
            $diagnostic = "Directory read failed ($status; $($_.CategoryInfo.Category)). Review authorized local diagnostics."
            if ($data.Count -gt 0) { $status = 'partial' }
        }
        [pscustomobject]@{
            CheckId = $id
            Title = $check.Title
            Mode = $check.Mode
            Scope = $check.Scope
            CollectionStatus = $status
            CollectedAtUtc = [DateTime]::UtcNow.ToString('o')
            Server = $Server
            ExpectedDomain = $ExpectedDomain
            PowerShellVersion = $PSVersionTable.PSVersion.ToString()
            EvidenceCount = $data.Count
            Evidence = $data
            Diagnostic = $diagnostic
        }
    }
}
