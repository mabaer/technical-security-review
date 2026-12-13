# SPDX-License-Identifier: MIT
# Offline synthetic dispatch tests only. Use a fresh PowerShell 7 process without Exchange Online loaded.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$PSDefaultParameterValues = @{}
if (Get-Module ExchangeOnlineManagement) { throw 'Use a fresh offline process without Exchange Online loaded.' }
function Assert-True([bool]$Condition,[string]$Message) { if (-not $Condition) { throw "Assertion failed: $Message" } }
function Assert-Rejected([scriptblock]$Action,[string]$Message) {
    $rejected = $false
    try { & $Action | Out-Null } catch { $rejected = $true }
    Assert-True $rejected $Message
}
$collector = Join-Path $PSScriptRoot 'collect-all.ps1'
$inventory = @(& $collector -List)
Assert-True ($inventory.Count -eq 17) '17 automated IDs'
Assert-True (@($inventory | Where-Object Mode -eq 'Default').Count -eq 6) '6 defaults'
Assert-True (@($inventory | Where-Object Mode -eq 'Opt-in').Count -eq 11) '11 opt-ins'
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('tsr-m365-test-' + [guid]::NewGuid().ToString('N'))
$mockLoaded = $false
try {
    $null = [IO.Directory]::CreateDirectory((Join-Path $fixture 'scripts'))
    $fakeCollector = Join-Path $fixture 'collect-all.ps1'
    [IO.File]::Copy($collector,$fakeCollector)
    # Fake local module with version metadata only; no SDK or network commands.
    $mockPath = Join-Path $fixture 'ExchangeOnlineManagement.psd1'
    [IO.File]::WriteAllText($mockPath,"@{ ModuleVersion = '3.0.0'; GUID = 'a8ab3eca-bc7e-4491-93b0-cfcbcb29c39a'; RootModule = 'mock.psm1' }")
    [IO.File]::WriteAllText((Join-Path $fixture 'mock.psm1'),'# intentionally empty')
    Import-Module $mockPath -ErrorAction Stop
    $mockLoaded = $true
    $mockGuard = @'
function Assert-TsrM365Context {
    if ([IO.File]::Exists((Join-Path '__FIXTURE__' 'wrong-context'))) { throw 'Synthetic context failure' }
    [pscustomobject]@{ TenantId = $ExpectedTenantId.ToString(); Workload = 'ExchangeOnline' }
}
'@
    [IO.File]::WriteAllText((Join-Path $fixture 'scripts/_common.ps1'),$mockGuard.Replace('__FIXTURE__',$fixture.Replace("'","''")))
    $header = @'
[CmdletBinding()]
param([guid]$ExpectedTenantId,[string[]]$CheckId)
$checks = [ordered]@{
'@
    $entry = @'
    '__ID__' = @{ Title = '__TITLE__'; Mode = '__MODE__'; Scope = '__SCOPE__'; Run = {
        }
    }
'@
    $footer = @'
}
foreach ($id in $CheckId) {
    $e = $checks[$id]
    $root = Split-Path $PSScriptRoot -Parent
    [IO.File]::AppendAllText((Join-Path $root 'calls.txt'),("$id`n"))
    if ([IO.File]::Exists((Join-Path $root ('fail-' + $id)))) { throw 'Synthetic request failure' }
    $reported = if ([IO.File]::Exists((Join-Path $root ('wrong-result-' + $id)))) { [guid]::Empty.ToString() } else { $ExpectedTenantId.ToString() }
    [pscustomobject]@{ CheckId = $id; Title = $e.Title; Mode = $e.Mode; Scope = $e.Scope
        ExpectedTenantId = $reported; Workload = 'ExchangeOnline'; CollectionStatus = 'collected'; EvidenceCount = 1; Evidence = @(1); Diagnostic = 'Synthetic only' }
}
'@
    foreach ($group in ($inventory | Group-Object Module)) {
        $parts = @($header)
        foreach ($item in $group.Group) { $parts += $entry.Replace('__ID__',$item.CheckId).Replace('__TITLE__',$item.Title).Replace('__MODE__',$item.Mode).Replace('__SCOPE__',$item.Scope) }
        $parts += $footer
        [IO.File]::WriteAllText((Join-Path $fixture ('scripts/' + $group.Name + '.ps1')),($parts -join "`n"))
    }
    $target = [guid]'00000000-0000-0000-0000-000000000001'
    $calls = Join-Path $fixture 'calls.txt'
    Assert-Rejected { & $fakeCollector -ExpectedTenantId $target -CheckId M365-SYS-001,M365-SYS-003 } 'Manual ID rejected'
    Assert-Rejected { & $fakeCollector -ExpectedTenantId $target -CheckId M365-SYS-001,M365-SYS-999 } 'Unknown ID rejected'
    Assert-Rejected { & $fakeCollector -ExpectedTenantId ([guid]::Empty) } 'Empty tenant rejected'
    Assert-True (-not [IO.File]::Exists($calls)) 'Invalid plans dispatch nothing'
    $defaults = @(& $fakeCollector -ExpectedTenantId $target)
    Assert-True ($defaults.Count -eq 6 -and @($defaults | Where-Object Mode -ne 'Default').Count -eq 0) 'Default selection'
    $explicit = @(& $fakeCollector -ExpectedTenantId $target -CheckId M365-SYS-002,M365-PRV-001,M365-SYS-002)
    Assert-True ($explicit.Count -eq 2 -and $explicit[0].CheckId -eq 'M365-SYS-002' -and $explicit[1].CheckId -eq 'M365-PRV-001') 'Exact selection, deduplication and inventory order'
    [IO.File]::Delete($calls)
    [IO.File]::WriteAllText((Join-Path $fixture 'wrong-context'),'')
    Assert-Rejected { & $fakeCollector -ExpectedTenantId $target } 'Context mismatch before dispatch'
    Assert-True (-not [IO.File]::Exists($calls)) 'Context failure dispatches nothing'
    [IO.File]::Delete((Join-Path $fixture 'wrong-context'))
    foreach ($marker in @('fail-M365-SYS-002','wrong-result-M365-SYS-002')) {
        [IO.File]::Delete($calls)
        [IO.File]::WriteAllText((Join-Path $fixture $marker),'')
        $captured = [System.Collections.Generic.List[object]]::new()
        $stopped = $false
        try { & $fakeCollector -ExpectedTenantId $target -CheckId M365-SYS-001,M365-SYS-002,M365-CFG-001 | ForEach-Object { $captured.Add($_) } } catch { $stopped = $true }
        Assert-True ($stopped -and $captured.Count -eq 3) 'Failure surfaced, all selected IDs accounted for'
        Assert-True ($captured[0].CollectionStatus -eq 'collected' -and $captured[1].CollectionStatus -eq 'error' -and $captured[2].CollectionStatus -eq 'not_run') 'Previous evidence preserved; subsequent check not run'
        Assert-True (([IO.File]::ReadAllLines($calls) -join ',') -eq 'M365-SYS-001,M365-SYS-002') 'No later dispatch'
        [IO.File]::Delete((Join-Path $fixture $marker))
    }
    [IO.File]::Delete((Join-Path $fixture 'scripts/logging-and-auditing.ps1'))
    Assert-Rejected { & $fakeCollector -List } 'Missing module rejected'
    'Offline collector tests passed (synthetic only; no Exchange Online requests).'
} finally {
    if ($mockLoaded) { Remove-Module ExchangeOnlineManagement -ErrorAction SilentlyContinue }
    if ([IO.Directory]::Exists($fixture)) { [IO.Directory]::Delete($fixture,$true) }
}
