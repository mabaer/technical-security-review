# SPDX-License-Identifier: MIT
# Offline synthetic dispatch tests only. Use a fresh PowerShell 7 process without Graph loaded.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$PSDefaultParameterValues = @{}
if (Get-Module Microsoft.Graph.Authentication) { throw 'Use a fresh offline process without Graph loaded.' }
function Assert-True([bool]$Condition,[string]$Message) { if (-not $Condition) { throw "Assertion failed: $Message" } }
function Assert-Rejected([scriptblock]$Action,[string]$Message) {
    $rejected = $false
    try { & $Action | Out-Null } catch { $rejected = $true }
    Assert-True $rejected $Message
}
$collector = Join-Path $PSScriptRoot 'collect-all.ps1'
$inventory = @(& $collector -List)
Assert-True ($inventory.Count -eq 30) '30 automated IDs'
Assert-True (@($inventory | Where-Object Mode -eq 'Default').Count -eq 13) '13 defaults'
Assert-True (@($inventory | Where-Object Mode -eq 'Opt-in').Count -eq 17) '17 opt-ins'
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('tsr-entra-test-' + [guid]::NewGuid().ToString('N'))
$mockLoaded = $false
try {
    $null = [IO.Directory]::CreateDirectory((Join-Path $fixture 'scripts'))
    $fakeCollector = Join-Path $fixture 'collect-all.ps1'
    [IO.File]::Copy($collector,$fakeCollector)
    # Fake local module with version metadata only; no SDK or network commands.
    $mockPath = Join-Path $fixture 'Microsoft.Graph.Authentication.psd1'
    [IO.File]::WriteAllText($mockPath,"@{ ModuleVersion = '2.0.0'; GUID = 'a8ab3eca-bc7e-4491-93b0-cfcbcb29c39a'; RootModule = 'mock.psm1' }")
    [IO.File]::WriteAllText((Join-Path $fixture 'mock.psm1'),'# intentionally empty')
    Import-Module $mockPath -ErrorAction Stop
    $mockLoaded = $true
    $mockGuard = @'
function Assert-TsrEntraContext {
    if ([IO.File]::Exists((Join-Path '__FIXTURE__' 'wrong-context'))) { throw 'Synthetic context failure' }
    [pscustomobject]@{ TenantId = $ExpectedTenantId.ToString(); Environment = 'Global' }
}
'@
    [IO.File]::WriteAllText((Join-Path $fixture 'scripts/_common.ps1'),$mockGuard.Replace('__FIXTURE__',$fixture.Replace("'","''")))
    $header = @'
[CmdletBinding()]
param([guid]$ExpectedTenantId,[string[]]$CheckId,[int]$MaxPages)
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
        ExpectedTenantId = $reported; Environment = 'Global'; CollectionStatus = 'collected'; EvidenceCount = 1; Evidence = @($MaxPages); Diagnostic = 'Synthetic only' }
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
    Assert-Rejected { & $fakeCollector -ExpectedTenantId $target -CheckId ENTRA-SYS-001,ENTRA-SYS-006 } 'Manual ID rejected'
    Assert-Rejected { & $fakeCollector -ExpectedTenantId $target -CheckId ENTRA-SYS-001,ENTRA-SYS-999 } 'Unknown ID rejected'
    Assert-Rejected { & $fakeCollector -ExpectedTenantId ([guid]::Empty) } 'Empty tenant rejected'
    Assert-True (-not [IO.File]::Exists($calls)) 'Invalid plans dispatch nothing'
    $defaults = @(& $fakeCollector -ExpectedTenantId $target)
    Assert-True ($defaults.Count -eq 13 -and @($defaults | Where-Object Mode -ne 'Default').Count -eq 0) 'Default selection'
    $explicit = @(& $fakeCollector -ExpectedTenantId $target -CheckId ENTRA-SYS-003,ENTRA-GOV-001,ENTRA-SYS-003 -MaxPages 2)
    Assert-True ($explicit.Count -eq 2 -and $explicit[0].Evidence[0] -eq 2) 'Exact selection, deduplication and page cap forwarding'
    [IO.File]::Delete($calls)
    [IO.File]::WriteAllText((Join-Path $fixture 'wrong-context'),'')
    Assert-Rejected { & $fakeCollector -ExpectedTenantId $target } 'Context mismatch before dispatch'
    Assert-True (-not [IO.File]::Exists($calls)) 'Context failure dispatches nothing'
    [IO.File]::Delete((Join-Path $fixture 'wrong-context'))
    foreach ($marker in @('fail-ENTRA-SYS-002','wrong-result-ENTRA-SYS-002')) {
        [IO.File]::Delete($calls)
        [IO.File]::WriteAllText((Join-Path $fixture $marker),'')
        $captured = [System.Collections.Generic.List[object]]::new()
        $stopped = $false
        try { & $fakeCollector -ExpectedTenantId $target -CheckId ENTRA-SYS-001,ENTRA-SYS-002,ENTRA-CFG-001 | ForEach-Object { $captured.Add($_) } } catch { $stopped = $true }
        Assert-True ($stopped -and $captured.Count -eq 3) 'Failure surfaced, all selected IDs accounted for'
        Assert-True ($captured[0].CollectionStatus -eq 'collected' -and $captured[1].CollectionStatus -eq 'error' -and $captured[2].CollectionStatus -eq 'not_run') 'Previous evidence preserved; subsequent check not run'
        Assert-True (([IO.File]::ReadAllLines($calls) -join ',') -eq 'ENTRA-SYS-001,ENTRA-SYS-002') 'No later dispatch'
        [IO.File]::Delete((Join-Path $fixture $marker))
    }
    [IO.File]::Delete((Join-Path $fixture 'scripts/identity-governance.ps1'))
    Assert-Rejected { & $fakeCollector -List } 'Missing module rejected'
    'Offline collector tests passed (synthetic only; no Graph requests).'
} finally {
    if ($mockLoaded) { Remove-Module Microsoft.Graph.Authentication -ErrorAction SilentlyContinue }
    if ([IO.Directory]::Exists($fixture)) { [IO.Directory]::Delete($fixture,$true) }
}
