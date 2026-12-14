# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read the corresponding checks document before execution.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateSet('WIN-PRV-001', 'WIN-PRV-002')]
    [string[]]$CheckId
)

$checks = [ordered]@{
    'WIN-PRV-001' = @{
        Title = 'Local Administrators Group Membership'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
            if ($computer.DomainRole -in 4, 5) {
                throw 'TSR:not_applicable: This check targets a local SAM on a non-domain-controller host.'
            }
            if (-not (Get-Command Get-LocalGroupMember -ErrorAction SilentlyContinue)) {
                throw 'TSR:not_supported: Get-LocalGroupMember is unavailable in this PowerShell session.'
            }
            Get-LocalGroupMember -SID ([System.Security.Principal.SecurityIdentifier]'S-1-5-32-544') -ErrorAction Stop |
                Select-Object Name, SID, ObjectClass, PrincipalSource
        }
    }
    'WIN-PRV-002' = @{
        Title = 'User Rights Assignments'
        Mode = 'Opt-in'
        Run = {
            $ErrorActionPreference = 'Stop'
            $secedit = (Get-Command secedit.exe -CommandType Application -ErrorAction Stop).Source
            $temp = Join-Path ([System.IO.Path]::GetTempPath()) ('tsr-' + [guid]::NewGuid().ToString('N'))
            $null = New-Item -ItemType Directory -Path $temp -ErrorAction Stop
            try {
                $cfg = Join-Path $temp 'policy.inf'
                $log = Join-Path $temp 'export.log'
                & $secedit /export /mergedpolicy /areas user_rights /cfg $cfg /log $log | Out-Null
                $exitCode = $LASTEXITCODE
                if ($exitCode -ne 0) { throw "secedit export failed (exit code $exitCode)." }
                if (-not (Test-Path -LiteralPath $cfg -PathType Leaf)) { throw 'secedit did not create an INF file.' }
                $lines = Get-Content -LiteralPath $cfg -ErrorAction Stop
                $section = ''
                $seenSection = $false
                $rows = @(
                    foreach ($line in $lines) {
                        if ($line -match '^\s*\[([^\]]+)\]\s*$') {
                            $section = $Matches[1]
                            if ($section -eq 'Privilege Rights') { $seenSection = $true }
                            continue
                        }
                        if ($section -eq 'Privilege Rights' -and $line -match '^\s*(Se\w+)\s*=\s*(.*?)\s*$') {
                            $right = $Matches[1]; $raw = $Matches[2]
                            if ([string]::IsNullOrWhiteSpace($raw)) {
                                [pscustomobject]@{ Right = $right; Principal = $null; ExplicitlyEmpty = $true }
                            } else {
                                foreach ($principal in ($raw -split ',')) {
                                    [pscustomobject]@{ Right = $right; Principal = $principal.Trim(); ExplicitlyEmpty = $false }
                                }
                            }
                        }
                    }
                )
                if (-not $seenSection -or $rows.Count -eq 0) { throw 'No parsable Privilege Rights entries in export.' }
                $rows
            } finally {
                try { Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction Stop }
                catch { Write-Warning "Temporary evidence cleanup failed at $temp : $($_.Exception.Message)" }
            }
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
