# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read the corresponding checks document before execution.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateSet('WIN-ACC-001', 'WIN-ACC-002', 'WIN-ACC-003')]
    [string[]]$CheckId
)

$checks = [ordered]@{
    'WIN-ACC-001' = @{
        Title = 'Local User Accounts'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
            if ($computer.DomainRole -in 4, 5) {
                throw 'TSR:not_applicable: This check targets a local SAM on a non-domain-controller host.'
            }
            if (-not (Get-Command Get-LocalUser -ErrorAction SilentlyContinue)) {
                throw 'TSR:not_supported: Get-LocalUser is unavailable in this PowerShell session.'
            }
            Get-LocalUser -ErrorAction Stop | Select-Object Name, SID, Enabled, PrincipalSource, PasswordRequired, PasswordLastSet, PasswordExpires, UserMayChangePassword, LastLogon, AccountExpires
        }
    }
    'WIN-ACC-002' = @{
        Title = 'Built-in Administrator Account'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
            if ($computer.DomainRole -in 4, 5) {
                throw 'TSR:not_applicable: This check targets a local SAM on a non-domain-controller host.'
            }
            if (-not (Get-Command Get-LocalUser -ErrorAction SilentlyContinue)) {
                throw 'TSR:not_supported: Get-LocalUser is unavailable in this PowerShell session.'
            }
            $account = @(Get-LocalUser -ErrorAction Stop | Where-Object { $_.SID.Value -match '^S-1-5-21-(\d+-){2}\d+-500$' })
            if ($account.Count -ne 1) { throw 'Expected exactly one local built-in account with RID 500; cannot establish identity.' }
            $account | Select-Object Name, SID, Enabled, PrincipalSource, PasswordRequired, PasswordLastSet, PasswordExpires, UserMayChangePassword, LastLogon, AccountExpires
        }
    }
    'WIN-ACC-003' = @{
        Title = 'Built-in Guest Account'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
            if ($computer.DomainRole -in 4, 5) {
                throw 'TSR:not_applicable: This check targets a local SAM on a non-domain-controller host.'
            }
            if (-not (Get-Command Get-LocalUser -ErrorAction SilentlyContinue)) {
                throw 'TSR:not_supported: Get-LocalUser is unavailable in this PowerShell session.'
            }
            $account = @(Get-LocalUser -ErrorAction Stop | Where-Object { $_.SID.Value -match '^S-1-5-21-(\d+-){2}\d+-501$' })
            if ($account.Count -ne 1) { throw 'Expected exactly one local built-in account with RID 501; cannot establish identity.' }
            $account | Select-Object Name, SID, Enabled, PrincipalSource, PasswordRequired, PasswordLastSet, PasswordExpires, UserMayChangePassword, LastLogon, AccountExpires
        }
    }
}

# Without -CheckId, execute only default checks. An explicit ID is an opt-in.
# Offline metadata only; do not invoke any Run block or scope lookup.
if ($PSCmdlet.ParameterSetName -eq 'List') {
    if (-not $ListChecks) { throw 'Use -ListChecks without a false value.' }
    foreach ($id in $checks.Keys) {
        [pscustomobject]@{ CheckId = $id; Title = $checks[$id].Title; Mode = $checks[$id].Mode }
    }
    return
}

$selected = if ($CheckId) { @($CheckId | Select-Object -Unique) } else { @($checks.Keys | Where-Object { $checks[$_].Mode -eq 'Default' }) }
foreach ($id in $selected) {
    $check = $checks[$id]
    $data = @()
    $status = 'collected'
    $detail = $null
    try {
        if ($env:OS -ne 'Windows_NT') { throw 'TSR:not_supported: Windows is required.' }
        $data = @(& $check.Run)
        $missing = @($data | Where-Object { $_.PSObject.Properties['Present'] -and $_.Present -eq $false }).Count
        if ($missing -gt 0) {
            $status = if ($missing -eq $data.Count) { 'error' } else { 'partial' }
            $detail = "$missing expected policy fields were not present in the export."
        }
    } catch {
        $status = 'error'
        $detail = $_.Exception.Message
        if ($detail -match '^TSR:(not_applicable|not_supported):\s*(.*)$') {
            $status = $Matches[1]; $detail = $Matches[2]
        } elseif ($_.CategoryInfo.Category -eq 'PermissionDenied' -or $_.Exception -is [System.UnauthorizedAccessException]) {
            $status = 'access_denied'
        }
    }
    [pscustomobject]@{
        CheckId = $id
        Title = $check.Title
        CollectionStatus = $status
        CollectedAtUtc = [DateTime]::UtcNow.ToString('o')
        Host = $env:COMPUTERNAME
        PowerShellVersion = $PSVersionTable.PSVersion.ToString()
        EvidenceCount = $data.Count
        Evidence = $data
        Diagnostic = $detail
    }
}
