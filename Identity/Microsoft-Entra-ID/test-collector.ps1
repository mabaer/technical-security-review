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
# Exercise the real paging helper in a child scope. Only its response boundary is mocked.
& {
    . (Join-Path $PSScriptRoot 'scripts/_common.ps1')
    function Assert-PagingCase {
        param([string]$Name,[object[]]$Pages,[int]$ExpectedCount = 0,
              [string[]]$ExpectedErrors,[int]$MaxPages = 5,[string]$IdentityKey = 'id',
              [string]$Path = '/users?$select=id')
        $queue = [System.Collections.Generic.Queue[object]]::new()
        foreach ($page in $Pages) { $queue.Enqueue($page) }
        function Get-TsrEntraResponse {
            param([string]$Uri,[string]$ExpectedPath)
            if ($ExpectedPath -cne ([Uri]('https://graph.microsoft.com/v1.0' + $Path)).AbsolutePath) {
                throw 'Synthetic expected-path mismatch'
            }
            if ($queue.Count -eq 0) { throw 'Synthetic response queue exhausted' }
            $queue.Dequeue()
        }
        $captured = [System.Collections.Generic.List[object]]::new()
        $failure = $null
        try {
            Get-TsrEntraPages -Path $Path -IdentityKey $IdentityKey | ForEach-Object { $captured.Add($_) }
        } catch { $failure = $_.Exception.Message }
        if ($ExpectedErrors) {
            Assert-True ($failure -cin $ExpectedErrors -and $captured.Count -eq 0) "$Name rejects for the expected reason without emitting inventory"
        } else {
            Assert-True ($null -eq $failure -and $captured.Count -eq $ExpectedCount -and $queue.Count -eq 0) "$Name returns complete inventory"
        }
    }
    $next = 'https://graph.microsoft.com/v1.0/users?$skiptoken=synthetic'
    $first = @{ value = @(@{ id = 'resource-a' }); '@odata.nextLink' = $next }
    Assert-PagingCase -Name 'Unique pages' -Pages @($first,@{ value = @(@{ id = 'resource-b' }) }) -ExpectedCount 2
    Assert-PagingCase -Name 'Empty first page with continuation' -Pages @(@{ value = @(); '@odata.nextLink' = $next },@{ value = @(@{ id = 'resource-b' }) }) -ExpectedCount 1
    Assert-PagingCase -Name 'Empty final page' -Pages @($first,@{ value = @() }) -ExpectedCount 1
    Assert-PagingCase -Name 'Empty collection' -Pages @(@{ value = @() })
    Assert-PagingCase -Name 'Duplicate across pages' -Pages @($first,@{ value = @(@{ id = 'resource-a' }) }) -ExpectedErrors 'Duplicate Graph resource identity; collection discarded.'
    Assert-PagingCase -Name 'Case variant across pages' -Pages @($first,@{ value = @(@{ id = 'RESOURCE-A' }) }) -ExpectedErrors 'Duplicate Graph resource identity; collection discarded.'
    Assert-PagingCase -Name 'Duplicate within page' -Pages @(@{ value = @(@{ id = 'resource-a' },@{ id = 'resource-a' }) }) -ExpectedErrors 'Duplicate Graph resource identity; collection discarded.'
    foreach ($bad in @(@{},@{ id = $null },@{ id = 42 },@{ id = '' },@{ id = ' ' },@{ id = ' padded ' },@{ id = @('array-id') },'not-an-object')) {
        Assert-PagingCase -Name 'Malformed identity after valid page' -Pages @($first,@{ value = @($bad) }) -ExpectedErrors @('Expected Graph resource identity missing.','Invalid Graph resource identity.')
    }
    $partnerPath = '/policies/crossTenantAccessPolicy/partners?$select=tenantId'
    $partnerNext = 'https://graph.microsoft.com/v1.0/policies/crossTenantAccessPolicy/partners?$skiptoken=synthetic'
    $partnerFirst = @{ value = @(@{ tenantId = 'partner-a' }); '@odata.nextLink' = $partnerNext }
    Assert-PagingCase -Name 'Partner key' -Path $partnerPath -IdentityKey tenantId -Pages @($partnerFirst,@{ value = @(@{ tenantId = 'partner-b' }) }) -ExpectedCount 2
    Assert-PagingCase -Name 'Partner duplicate' -Path $partnerPath -IdentityKey tenantId -Pages @($partnerFirst,@{ value = @(@{ tenantId = 'partner-a' }) }) -ExpectedErrors 'Duplicate Graph resource identity; collection discarded.'
    Assert-PagingCase -Name 'Distinct SKU objects sharing skuId' -Path '/subscribedSkus?$select=id,skuId' -Pages @(@{ value = @(@{ id = 'sku-a'; skuId = 'product-a' },@{ id = 'sku-b'; skuId = 'product-a' }) }) -ExpectedCount 2
    Assert-PagingCase -Name 'Repeated continuation' -Pages @($first,@{ value = @(@{ id = 'resource-b' }); '@odata.nextLink' = $next }) -ExpectedErrors 'Repeated Graph continuation.'
    Assert-PagingCase -Name 'Exhausted page budget' -Pages @($first) -MaxPages 1 -ExpectedErrors 'Graph page limit reached; collection discarded rather than presenting incomplete inventory.'
    Assert-PagingCase -Name 'Malformed page' -Pages @($first,@{ value = 'not-a-list' }) -ExpectedErrors 'Expected a Graph collection response.'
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
