# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read the corresponding checks document before execution.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateSet('WIN-PWD-001', 'WIN-PWD-002', 'WIN-PWD-003', 'WIN-PWD-004')]
    [string[]]$CheckId,
    [Parameter(ParameterSetName = 'Collect')]
    [string]$Domain
)

$checks = [ordered]@{
    'WIN-PWD-001' = @{
        Title = 'Local Password & Account Lockout Policy'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
            if ($computer.DomainRole -in 4, 5) {
                throw 'TSR:not_applicable: This check targets a local SAM on a non-domain-controller host.'
            }
            $secedit = (Get-Command secedit.exe -CommandType Application -ErrorAction Stop).Source
            $temp = Join-Path ([System.IO.Path]::GetTempPath()) ('tsr-' + [guid]::NewGuid().ToString('N'))
            $null = New-Item -ItemType Directory -Path $temp -ErrorAction Stop
            try {
                $cfg = Join-Path $temp 'policy.inf'
                $log = Join-Path $temp 'export.log'
                & $secedit /export /areas securitypolicy /cfg $cfg /log $log | Out-Null
                $exitCode = $LASTEXITCODE
                if ($exitCode -ne 0) { throw "secedit export failed (exit code $exitCode)." }
                if (-not (Test-Path -LiteralPath $cfg -PathType Leaf)) { throw 'secedit did not create an INF file.' }
                $lines = Get-Content -LiteralPath $cfg -ErrorAction Stop
                $values = @{}
                $section = ''
                foreach ($line in $lines) {
                    if ($line -match '^\s*\[([^\]]+)\]\s*$') { $section = $Matches[1]; continue }
                    if ($section -eq 'System Access' -and $line -match '^\s*([^=]+?)\s*=\s*(.*?)\s*$') {
                        $values[$Matches[1].Trim()] = $Matches[2]
                    }
                }
                $keys = @('MinimumPasswordLength', 'PasswordComplexity', 'PasswordHistorySize',
                    'MinimumPasswordAge', 'MaximumPasswordAge', 'ClearTextPassword',
                    'LockoutBadCount', 'ResetLockoutCount', 'LockoutDuration')
                foreach ($key in $keys) {
                    [pscustomobject]@{
                        Setting = $key
                        Present = $values.ContainsKey($key)
                        Value = $values[$key]
                    }
                }
            } finally {
                try { Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction Stop }
                catch { Write-Warning "Temporary evidence cleanup failed at $temp : $($_.Exception.Message)" }
            }
        }
    }
    'WIN-PWD-002' = @{
        Title = 'Merged Password & Account Lockout Policy'
        Mode = 'Opt-in'
        Run = {
            $ErrorActionPreference = 'Stop'
            $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
            if ($computer.DomainRole -in 4, 5) {
                throw 'TSR:not_applicable: This check targets a local SAM on a non-domain-controller host.'
            }
            $secedit = (Get-Command secedit.exe -CommandType Application -ErrorAction Stop).Source
            $temp = Join-Path ([System.IO.Path]::GetTempPath()) ('tsr-' + [guid]::NewGuid().ToString('N'))
            $null = New-Item -ItemType Directory -Path $temp -ErrorAction Stop
            try {
                $cfg = Join-Path $temp 'policy.inf'
                $log = Join-Path $temp 'export.log'
                & $secedit /export /mergedpolicy /areas securitypolicy /cfg $cfg /log $log | Out-Null
                $exitCode = $LASTEXITCODE
                if ($exitCode -ne 0) { throw "secedit export failed (exit code $exitCode)." }
                if (-not (Test-Path -LiteralPath $cfg -PathType Leaf)) { throw 'secedit did not create an INF file.' }
                $lines = Get-Content -LiteralPath $cfg -ErrorAction Stop
                $values = @{}
                $section = ''
                foreach ($line in $lines) {
                    if ($line -match '^\s*\[([^\]]+)\]\s*$') { $section = $Matches[1]; continue }
                    if ($section -eq 'System Access' -and $line -match '^\s*([^=]+?)\s*=\s*(.*?)\s*$') {
                        $values[$Matches[1].Trim()] = $Matches[2]
                    }
                }
                $keys = @('MinimumPasswordLength', 'PasswordComplexity', 'PasswordHistorySize',
                    'MinimumPasswordAge', 'MaximumPasswordAge', 'ClearTextPassword',
                    'LockoutBadCount', 'ResetLockoutCount', 'LockoutDuration')
                foreach ($key in $keys) {
                    [pscustomobject]@{
                        Setting = $key
                        Present = $values.ContainsKey($key)
                        Value = $values[$key]
                    }
                }
            } finally {
                try { Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction Stop }
                catch { Write-Warning "Temporary evidence cleanup failed at $temp : $($_.Exception.Message)" }
            }
        }
    }
    'WIN-PWD-003' = @{
        Title = 'Default AD Domain Password Policy'
        Mode = 'Opt-in'
        Run = {
            $ErrorActionPreference = 'Stop'
            if ([string]::IsNullOrWhiteSpace($Domain)) { throw 'Specify an explicitly authorized AD DNS domain using -Domain (or set $Domain in the standalone command).' }
            if (-not (Get-Command Get-ADDefaultDomainPasswordPolicy -ErrorAction SilentlyContinue)) {
                throw 'TSR:not_supported: Get-ADDefaultDomainPasswordPolicy is unavailable in this PowerShell session.'
            }
            Get-ADDefaultDomainPasswordPolicy -Identity $Domain -Server $Domain -ErrorAction Stop |
                Select-Object DistinguishedName, ComplexityEnabled, MinPasswordLength, PasswordHistoryCount, MinPasswordAge, MaxPasswordAge, ReversibleEncryptionEnabled, LockoutThreshold, LockoutDuration, LockoutObservationWindow
        }
    }
    'WIN-PWD-004' = @{
        Title = 'Fine-Grained AD Password Policies'
        Mode = 'Opt-in'
        Run = {
            $ErrorActionPreference = 'Stop'
            if ([string]::IsNullOrWhiteSpace($Domain)) { throw 'Specify an explicitly authorized AD DNS domain using -Domain (or set $Domain in the standalone command).' }
            if (-not (Get-Command Get-ADFineGrainedPasswordPolicy -ErrorAction SilentlyContinue)) {
                throw 'TSR:not_supported: Get-ADFineGrainedPasswordPolicy is unavailable in this PowerShell session.'
            }
            Get-ADFineGrainedPasswordPolicy -Filter * -Server $Domain -ErrorAction Stop |
                Select-Object Name, DistinguishedName, Precedence, AppliesTo, ComplexityEnabled, MinPasswordLength, PasswordHistoryCount, MinPasswordAge, MaxPasswordAge, ReversibleEncryptionEnabled, LockoutThreshold, LockoutDuration, LockoutObservationWindow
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
        DirectoryDomain = if ($id -in 'WIN-PWD-003', 'WIN-PWD-004') { $Domain } else { $null }
        PowerShellVersion = $PSVersionTable.PSVersion.ToString()
        EvidenceCount = $data.Count
        Evidence = $data
        Diagnostic = $detail
    }
}
