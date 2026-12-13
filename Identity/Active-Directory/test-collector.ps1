# SPDX-License-Identifier: MIT
# Offline only. No RSAT, credentials, or directory connections required.
# Run from a trusted local FileSystem with native Windows PowerShell 5.1.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$PSDefaultParameterValues = @{}
function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw "Assertion failed: $Message" }
}
function Assert-Rejected([scriptblock]$Action, [string]$Message) {
    $rejected = $false
    try { & $Action | Out-Null } catch { $rejected = $true }
    Assert-True $rejected $Message
}
$collector = Join-Path $PSScriptRoot 'collect-all.ps1'
# Real collector inventory mode parses only local trusted source; no AD import.
$inventory = @(& $collector -List)
Assert-True ($inventory.Count -eq 43) '43 automated IDs'
Assert-True (@($inventory | Where-Object Mode -eq 'Default').Count -eq 13) '13 defaults'
Assert-True (@($inventory | Where-Object Mode -eq 'Opt-in').Count -eq 30) '30 opt-ins'
Assert-True (@($inventory | Where-Object { $_.Scope -eq 'Forest' -and $_.Mode -eq 'Default' }).Count -eq 0) 'No default forest reads'
# Create synthetic local modules, not copies of the live query bodies.
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('tsr-ad-test-' + [guid]::NewGuid().ToString('N'))
try {
    $null = [IO.Directory]::CreateDirectory((Join-Path $fixture 'scripts'))
    $fakeCollector = Join-Path $fixture 'collect-all.ps1'
    [IO.File]::Copy($collector, $fakeCollector)
    [IO.File]::WriteAllText((Join-Path $fixture 'scripts/_common.ps1'), '# synthetic guard; no directory operations')
    $stubHeader = @'
[CmdletBinding()]
param([string]$Server, [string]$ExpectedDomain,
    [ValidateSet(__IDS__)]
    [string[]]$CheckId, [switch]$AllowForest)
$checks = [ordered]@{
'@
    $stubEntry = @'
    '__ID__' = @{
        Title = '__TITLE__'
        Mode = '__MODE__'
        Scope = '__SCOPE__'
        Run = { }
    }
'@
    $stubFooter = @'
}
[IO.File]::AppendAllText((Join-Path (Split-Path $PSScriptRoot -Parent) 'calls.txt'), ("__MODULE__`n"))
if ([IO.File]::Exists((Join-Path (Split-Path $PSScriptRoot -Parent) 'fail-__MODULE__'))) { throw 'Synthetic module failure' }
foreach ($id in $CheckId) {
    $entry = $checks[$id]
    [pscustomobject]@{
        CheckId = $id; Title = $entry.Title; Mode = $entry.Mode; Scope = $entry.Scope
        Server = $Server; ExpectedDomain = $ExpectedDomain; CollectionStatus = 'collected'
        EvidenceCount = 0; Evidence = @(); Diagnostic = 'Synthetic only'
    }
}
'@
    foreach ($group in ($inventory | Group-Object Module)) {
        $ids = ($group.Group | ForEach-Object { "'$($_.CheckId)'" }) -join ', '
        $parts = @($stubHeader.Replace('__IDS__', $ids))
        foreach ($item in $group.Group) {
            $parts += $stubEntry.Replace('__ID__', $item.CheckId).Replace('__TITLE__', $item.Title).Replace('__MODE__', $item.Mode).Replace('__SCOPE__', $item.Scope)
        }
        $parts += $stubFooter.Replace('__MODULE__', $group.Name)
        [IO.File]::WriteAllText((Join-Path $fixture ('scripts/' + $group.Name + '.ps1')), ($parts -join "`n"))
    }
    # Reserved non-real names; synthetic scripts never use them for networking.
    $target = @{ Server = 'dc01.example.invalid'; ExpectedDomain = 'example.invalid' }
    $calls = Join-Path $fixture 'calls.txt'
    Assert-Rejected { & $fakeCollector @target -CheckId AD-SYS-001,AD-SYS-008 } 'Manual check rejected'
    Assert-Rejected { & $fakeCollector @target -CheckId AD-SYS-001,AD-SYS-999 } 'Unknown ID rejected'
    Assert-Rejected { & $fakeCollector @target -CheckId AD-SYS-001,AD-SYS-005 } 'Forest approval required'
    Assert-True (-not [IO.File]::Exists($calls)) 'Rejected plans must invoke no module'
    $defaultRows = @(& $fakeCollector @target -AllowForest)
    Assert-True ($defaultRows.Count -eq 13) 'AllowForest alone does not opt in'
    Assert-True (@($defaultRows | Where-Object Mode -ne 'Default').Count -eq 0) 'Default mode only'
    $explicit = @(& $fakeCollector @target -CheckId AD-SYS-005,AD-ACC-003,AD-SYS-005 -AllowForest)
    Assert-True ($explicit.Count -eq 2) 'Exact explicit selection and deduplication'
    [IO.File]::Delete($calls)
    [IO.File]::WriteAllText((Join-Path $fixture 'fail-system-information'), '')
    $captured = New-Object 'System.Collections.Generic.List[object]'
    $stopped = $false
    try { & $fakeCollector @target -CheckId AD-SYS-001,AD-ACC-001 | ForEach-Object { $captured.Add($_) } }
    catch { $stopped = $true }
    Assert-True $stopped 'Terminating module failure surfaced'
    Assert-True ($captured.Count -eq 2) 'Every selected check receives an abort status'
    Assert-True ($captured[0].CollectionStatus -eq 'error' -and $captured[1].CollectionStatus -eq 'not_run') 'Abort status distinction'
    Assert-True (([IO.File]::ReadAllText($calls)).Trim() -eq 'system-information') 'Later module not invoked'
    [IO.File]::Delete((Join-Path $fixture 'scripts/account-management.ps1'))
    Assert-Rejected { & $fakeCollector -List } 'Missing module rejected'
    'Offline collector tests passed (synthetic dispatch only; no AD operations).'
} finally {
    if ([IO.Directory]::Exists($fixture)) { [IO.Directory]::Delete($fixture, $true) }
}
