# SPDX-License-Identifier: MIT
# Offline tests using synthetic Az.Accounts commands; no Azure requests.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$PSDefaultParameterValues = @{}
if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'Use PowerShell 7 or later.' }
if (Get-Module Az.Accounts) { throw 'Use a fresh offline process without Az.Accounts loaded.' }
function Assert-True([bool]$Condition,[string]$Message) { if (-not $Condition) { throw "Assertion failed: $Message" } }
function Assert-Rejected([scriptblock]$Action,[string]$Message) {
    $rejected = $false
    try { & $Action | Out-Null } catch { $rejected = $true }
    Assert-True $rejected $Message
}
$collector = Join-Path $PSScriptRoot 'collect-all.ps1'
$inventory = @(& $collector -List)
Assert-True ($inventory.Count -eq 54) '54 automated IDs'
Assert-True (@($inventory | Where-Object Mode -eq 'Default').Count -eq 3) '3 defaults'
Assert-True (@($inventory | Where-Object Mode -eq 'Opt-in').Count -eq 51) '51 opt-ins'
$tenant = [guid]'00000000-0000-0000-0000-000000000001'
$sub = [guid]'00000000-0000-0000-0000-000000000002'
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('tsr-azure-test-' + [guid]::NewGuid().ToString('N'))
$mockLoaded = $false
try {
    $null = [IO.Directory]::CreateDirectory($fixture)
    $mockPath = Join-Path $fixture 'Az.Accounts.psm1'
    # This module exports only local synthetic functions. No SDK import, login or HTTP calls.
    $mock = @'
$script:tenant = '00000000-0000-0000-0000-000000000001'
$script:sub = '00000000-0000-0000-0000-000000000002'
$script:scope = '/subscriptions/' + $script:sub
function Set-TsrMockScenario([string]$Scenario) {
    $script:scenario = $Scenario; $script:requests = 0; $script:pages = 0
}
function Get-TsrMockRequests { $script:requests }
function Get-AzContext {
    [CmdletBinding()]param()
    $actual = if ($script:scenario -eq 'wrong-context') { '00000000-0000-0000-0000-000000000003' } else { $script:sub }
    $account = if ($script:scenario -eq 'context-change' -and $script:requests -gt 0) { 'other' } else { 'fixture' }
    [pscustomobject]@{ Name='fixture'; Environment=[pscustomobject]@{ Name='AzureCloud'; ResourceManagerUrl='https://management.azure.com/' }; Tenant=[pscustomobject]@{Id=$script:tenant}; Subscription=[pscustomobject]@{Id=$actual}; Account=[pscustomobject]@{Id=$account;Type='User'} }
}
function Invoke-AzRestMethod {
    [CmdletBinding()]param([string]$Path,[string]$Method,[string]$Payload,[object]$DefaultProfile)
    $script:requests++
    if ($DefaultProfile.Subscription.Id -ne $script:sub -or $DefaultProfile.Tenant.Id -ne $script:tenant) { throw 'Incorrect synthetic profile' }
    if ($Path -eq ($script:scope + '?api-version=2022-12-01') -and $Method -eq 'GET') {
        $reported = if ($script:scenario -eq 'wrong-arm') { '00000000-0000-0000-0000-000000000003' } else { $script:tenant }
        $response = @{ id=$script:scope; subscriptionId=$script:sub; tenantId=$reported; state='Enabled'; displayName='Fixture'; subscriptionPolicies=@{locationPlacementId='fixture';quotaId='fixture';spendingLimit='On'} }
    } elseif ($Path -eq '/providers/Microsoft.ResourceGraph/resources?api-version=2024-04-01' -and $Method -eq 'POST') {
        $body = $Payload | ConvertFrom-Json -AsHashtable
        if ($body.subscriptions.Count -ne 1 -or $body.subscriptions[0] -ne $script:sub -or $body.options['$top'] -ne 500 -or $body.query -notlike ('*' + $script:scope + '/*')) { throw 'Incorrect synthetic query scope' }
        $script:pages++
        if ($script:scenario -eq 'request-error') { throw 'Synthetic request failure' }
        $n = $script:pages
        $id = $script:scope + '/resourceGroups/fixture' + $n
        if ($script:scenario -eq 'duplicate' -and $n -gt 1) { $id = $script:scope + '/resourceGroups/fixture1' }
        if ($script:scenario -eq 'outside') { $id = '/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/fixture' }
        $row = @{ id=$id; name=('fixture' + $n); location='fixture' }
        if ($script:scenario -eq 'missing-field') { $null = $row.Remove('location') }
        if ($script:scenario -eq 'empty') { $response = @{ count=0; totalRecords=0; resultTruncated='false'; data=@() } }
        else {
            $response = @{ count=1; totalRecords=2; resultTruncated='false'; data=@($row) }
            if ($n -eq 1 -and $script:scenario -ne 'truncated') { $response['$skipToken']='fixture-next' }
            if ($n -eq 2 -and $body.options['$skipToken'] -ne 'fixture-next') { throw 'Missing continuation' }
            if ($script:scenario -eq 'truncated') { $response.resultTruncated='true' }
            if ($script:scenario -eq 'repeated-token') { $response['$skipToken']='fixture-next' }
            if ($script:scenario -eq 'changed-total' -and $n -eq 2) { $response.totalRecords=3 }
        }
    } else { throw 'Unexpected synthetic request; no network implemented.' }
    [pscustomobject]@{StatusCode=200; Content=($response | ConvertTo-Json -Depth 10 -Compress)}
}
Export-ModuleMember -Function Get-AzContext,Invoke-AzRestMethod,Set-TsrMockScenario,Get-TsrMockRequests
'@
    [IO.File]::WriteAllText($mockPath,$mock)
    Import-Module $mockPath -ErrorAction Stop
    $mockLoaded = $true
    Set-TsrMockScenario 'ok'
    Assert-Rejected { & $collector -ExpectedTenantId $tenant -ExpectedSubscriptionId $sub -CheckId AZURE-SYS-001,AZURE-SYS-005 } 'Manual ID rejected before collection'
    Assert-Rejected { & $collector -ExpectedTenantId $tenant -ExpectedSubscriptionId $sub -CheckId AZURE-SYS-001,AZURE-SYS-999 } 'Unknown ID rejected'
    Assert-Rejected { & $collector -ExpectedTenantId ([guid]::Empty) -ExpectedSubscriptionId $sub } 'Empty tenant rejected'
    Assert-Rejected { & $collector -ExpectedTenantId $tenant -ExpectedSubscriptionId ([guid]::Empty) } 'Empty subscription rejected'
    Assert-True ((Get-TsrMockRequests) -eq 0) 'Invalid selections make no requests'
    $defaults = @(& $collector -ExpectedTenantId $tenant -ExpectedSubscriptionId $sub)
    Assert-True (($defaults.CheckId -join ',') -eq 'AZURE-SYS-001,AZURE-SYS-002,AZURE-CFG-001') 'Default selection'
    Assert-True (@($defaults | Where-Object CollectionStatus -ne 'collected').Count -eq 0) 'Default status'
    Assert-True ((Get-TsrMockRequests) -eq 2) 'Only two subscription identity reads'
    Set-TsrMockScenario 'ok'
    $explicit = @(& $collector -ExpectedTenantId $tenant -ExpectedSubscriptionId $sub -CheckId AZURE-SYS-003,AZURE-SYS-001,AZURE-SYS-003)
    Assert-True (($explicit.CheckId -join ',') -eq 'AZURE-SYS-001,AZURE-SYS-003') 'Explicit selection, deduplication and inventory order'
    Assert-True ($explicit[1].EvidenceCount -eq 2 -and $explicit[1].CollectionStatus -eq 'collected' -and (Get-TsrMockRequests) -eq 3) 'Two-page ARG collection'
    Set-TsrMockScenario 'wrong-context'
    Assert-Rejected { & $collector -ExpectedTenantId $tenant -ExpectedSubscriptionId $sub } 'Context mismatch'
    Assert-True ((Get-TsrMockRequests) -eq 0) 'Wrong context makes no remote requests'
    Set-TsrMockScenario 'empty'
    $empty = & $collector -ExpectedTenantId $tenant -ExpectedSubscriptionId $sub -CheckId AZURE-SYS-003
    Assert-True ($empty.CollectionStatus -eq 'partial' -and $empty.EvidenceCount -eq 0) 'Empty visible inventory is partial'
    foreach ($scenario in @('wrong-arm','context-change','request-error','outside','duplicate','missing-field','truncated','repeated-token','changed-total','page-budget')) {
        Set-TsrMockScenario $scenario
        $budget = if ($scenario -eq 'page-budget') { 1 } else { 20 }
        $captured = [System.Collections.Generic.List[object]]::new()
        $stopped = $false
        try {
            & $collector -ExpectedTenantId $tenant -ExpectedSubscriptionId $sub -CheckId AZURE-SYS-001,AZURE-SYS-003,AZURE-CFG-001 -MaxPages $budget | ForEach-Object { $captured.Add($_) }
        } catch { $stopped = $true }
        Assert-True ($stopped -and $captured.Count -eq 3) "Failure and remaining IDs accounted for: $scenario"
        Assert-True ($captured[0].CollectionStatus -eq 'collected' -and $captured[1].CollectionStatus -eq 'error' -and $captured[1].EvidenceCount -eq 0 -and $captured[2].CollectionStatus -eq 'not_run') "Prior evidence preserved, failed evidence discarded: $scenario"
        $expectedRequests = if ($scenario -in @('wrong-arm','context-change')) { 1 } elseif ($scenario -in @('duplicate','changed-total','repeated-token')) { 3 } else { 2 }
        Assert-True ((Get-TsrMockRequests) -eq $expectedRequests) "No subsequent dispatch: $scenario"
    }
    'Offline collector tests passed (synthetic only; no Azure requests).'
} finally {
    if ($mockLoaded) { Remove-Module Az.Accounts -ErrorAction SilentlyContinue }
    if ([IO.Directory]::Exists($fixture)) { [IO.Directory]::Delete($fixture,$true) }
}
