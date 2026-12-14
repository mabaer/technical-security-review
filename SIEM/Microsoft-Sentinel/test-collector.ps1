# SPDX-License-Identifier: MIT
# Synthetic offline fixtures only; no SDK login or network requests.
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
Assert-True ($inventory.Count -eq 14) '14 automated IDs'
Assert-True (@($inventory | Where-Object Mode -eq 'Default').Count -eq 9) '9 defaults'
Assert-True (@($inventory | Where-Object Mode -eq 'Opt-in').Count -eq 5) '5 opt-ins'
$tenant = [guid]'00000000-0000-0000-0000-000000000001'
$sub = [guid]'00000000-0000-0000-0000-000000000002'
$workspace = '/subscriptions/' + $sub + '/resourceGroups/rg-fixture/providers/Microsoft.OperationalInsights/workspaces/la-fixture'
$scope = @{ ExpectedTenantId=$tenant; ExpectedSubscriptionId=$sub; ExpectedWorkspaceResourceId=$workspace }
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('tsr-sentinel-test-' + [guid]::NewGuid().ToString('N'))
$mockLoaded = $false
try {
    $null = [IO.Directory]::CreateDirectory($fixture)
    $mockPath = Join-Path $fixture 'Az.Accounts.psm1'
    $mock = @'
$script:tenant = '00000000-0000-0000-0000-000000000001'
$script:sub = '00000000-0000-0000-0000-000000000002'
$script:ws = '/subscriptions/' + $script:sub + '/resourceGroups/rg-fixture/providers/Microsoft.OperationalInsights/workspaces/la-fixture'
function Set-TsrMockScenario([string]$Scenario) {
    $script:scenario = $Scenario; $script:requests = 0; $script:pages = 0
}
function Get-TsrMockRequests { $script:requests }
function Get-AzContext {
    [CmdletBinding()]param()
    $actual = if ($script:scenario -eq 'wrong-context') { '00000000-0000-0000-0000-000000000003' } else { $script:sub }
    $account = if ($script:scenario -eq 'context-change' -and $script:requests -gt 0) { 'other' } else { 'fixture' }
    [pscustomobject]@{ Name='fixture'; Environment=[pscustomobject]@{Name='AzureCloud';ResourceManagerUrl='https://management.azure.com/'}; Tenant=[pscustomobject]@{Id=$script:tenant}; Subscription=[pscustomobject]@{Id=$actual}; Account=[pscustomobject]@{Id=$account;Type='User'} }
}
function Invoke-AzRestMethod {
    [CmdletBinding()]param([string]$Path,[string]$Method,[object]$DefaultProfile)
    $script:requests++
    if ($Method -ne 'GET' -or $DefaultProfile.Subscription.Id -ne $script:sub -or $DefaultProfile.Tenant.Id -ne $script:tenant) { throw 'Unexpected synthetic method or profile.' }
    $onboarding = $script:ws + '/providers/Microsoft.SecurityInsights/onboardingStates/default'
    if ($Path -ceq ($script:ws + '?api-version=2023-09-01')) {
        $id = if ($script:scenario -eq 'wrong-workspace') { $script:ws + '-other' } else { $script:ws }
        $response = @{ id=$id; type='Microsoft.OperationalInsights/workspaces'; location='fixture'; properties=@{ provisioningState='Succeeded'; sku=@{name='PerGB2018'}; features=@{disableLocalAuth=$true;enableLogAccessUsingOnlyResourcePermissions=$false}; workspaceCapping=@{dailyQuotaGb=5}; defaultDataCollectionRuleResourceId='/fixture'; retentionInDays=90; forceCmkForQuery=$false; publicNetworkAccessForIngestion='Disabled'; publicNetworkAccessForQuery='Disabled' } }
        if ($script:scenario -eq 'null-metadata') { $null = $response.properties.Remove('retentionInDays') }
    } elseif ($Path -ceq ($onboarding + '?api-version=2025-09-01')) {
        $response = @{id=$onboarding;type='Microsoft.SecurityInsights/onboardingStates';properties=@{}}
    } else {
        $collection = $null; $version = $null; $type = $null
        foreach ($candidate in @('tables','alertRules','automationRules','contentPackages')) {
            $candidatePath = if ($candidate -eq 'tables') { $script:ws + '/tables' } else { $script:ws + '/providers/Microsoft.SecurityInsights/' + $candidate }
            $candidateVersion = if ($candidate -eq 'tables') { '2025-07-01' } else { '2025-09-01' }
            $base = $candidatePath + '?api-version=' + $candidateVersion
            if ($Path -ceq $base -or $Path -ceq ($base + '&skiptoken=fixture-next')) {
                $collection = $candidate; $version = $candidateVersion; $resourcePath = $candidatePath
                $type = if ($candidate -eq 'tables') { 'Microsoft.OperationalInsights/workspaces/tables' } else { 'Microsoft.SecurityInsights/' + $candidate }
                break
            }
        }
        if (-not $collection) { throw 'Unexpected synthetic path; no network implemented.' }
        $script:pages++
        if ($script:scenario -eq 'request-error') { throw 'Synthetic request failure.' }
        $name = 'Fixture' + $script:pages
        if ($script:scenario -eq 'duplicate') { $name = 'Fixture1' }
        $id = $resourcePath + '/' + $name
        if ($script:scenario -eq 'outside') { $id = $script:ws + '-other/' + $name }
        $properties = switch ($collection) {
            'tables' { @{plan='Analytics';provisioningState='Succeeded';retentionInDays=90;totalRetentionInDays=90;retentionInDaysAsDefault=$true;totalRetentionInDaysAsDefault=$true;schema=@{secret='fixture-sensitive'}} }
            'alertRules' { @{enabled=$true;severity='High';suppressionEnabled=$false;incidentConfiguration=@{createIncident=$true};query='fixture-sensitive'} }
            'automationRules' { @{order=1;triggeringLogic=@{isEnabled=$true;triggersOn='Incidents';triggersWhen='Created';conditions=@('fixture-sensitive')};actions=@('fixture-sensitive')} }
            'contentPackages' { @{contentKind='Solution';version='1.0.0';dependencies=@('fixture-sensitive')} }
        }
        $row = @{id=$id;name=$name;type=$type;kind='Scheduled';properties=$properties}
        $response = @{value=@($row)}
        if ($script:scenario -eq 'empty') { $response.value = @() }
        if (($script:scenario -in @('two-page','duplicate','repeated')) -and ($script:pages -eq 1 -or $script:scenario -eq 'repeated')) {
            $response.nextLink = 'https://management.azure.com' + $resourcePath + '?api-version=' + $version + '&skiptoken=fixture-next'
        }
        if ($script:scenario -eq 'foreign-next') { $response.nextLink = 'https://example.invalid' + $resourcePath + '?api-version=' + $version + '&skiptoken=fixture-next' }
    }
    [pscustomobject]@{StatusCode=200;Content=($response | ConvertTo-Json -Depth 15 -Compress)}
}
Export-ModuleMember -Function Get-AzContext,Invoke-AzRestMethod,Set-TsrMockScenario,Get-TsrMockRequests
'@
    [IO.File]::WriteAllText($mockPath,$mock)
    Import-Module $mockPath -ErrorAction Stop
    $mockLoaded = $true
    Set-TsrMockScenario 'ok'
    Assert-Rejected { & $collector @scope -CheckId SENTINEL-SYS-001,SENTINEL-PRV-001 } 'Manual check rejected'
    Assert-Rejected { & $collector @scope -CheckId SENTINEL-SYS-999 } 'Unknown ID rejected'
    Assert-Rejected { & $collector -ExpectedTenantId ([guid]::Empty) -ExpectedSubscriptionId $sub -ExpectedWorkspaceResourceId $workspace } 'Empty GUID rejected'
    Assert-Rejected { & $collector -ExpectedTenantId $tenant -ExpectedSubscriptionId $sub -ExpectedWorkspaceResourceId ($workspace + '?x=1') } 'Invalid workspace rejected'
    Assert-True ((Get-TsrMockRequests) -eq 0) 'Invalid selections make no requests'
    $defaults = @(& $collector @scope)
    Assert-True (($defaults.CheckId -join ',') -eq (($inventory | Where-Object Mode -eq 'Default').CheckId -join ',')) 'Default inventory order'
    Assert-True (@($defaults | Where-Object CollectionStatus -ne 'collected').Count -eq 0) 'Default status'
    Assert-True ((Get-TsrMockRequests) -eq 9) 'Eight workspace reads and one onboarding read'
    Set-TsrMockScenario 'ok'
    $explicit = @(& $collector @scope -CheckId SENTINEL-ACL-002,SENTINEL-SYS-001,SENTINEL-ACL-002)
    Assert-True (($explicit.CheckId -join ',') -eq 'SENTINEL-SYS-001,SENTINEL-ACL-002') 'Deduplicated explicit selection'
    Assert-True ((Get-TsrMockRequests) -eq 1) 'No implicit default requests'
    Set-TsrMockScenario 'wrong-context'
    Assert-Rejected { & $collector @scope } 'Context mismatch'
    Assert-True ((Get-TsrMockRequests) -eq 0) 'Wrong context makes no requests'
    foreach ($id in @('SENTINEL-DAT-002','SENTINEL-SVC-001','SENTINEL-APP-001','SENTINEL-SUP-001')) {
        Set-TsrMockScenario 'two-page'
        $row = & $collector @scope -CheckId $id
        Assert-True ($row.CollectionStatus -eq 'collected' -and $row.EvidenceCount -eq 2 -and (Get-TsrMockRequests) -eq 3) 'Two-page inventory'
        Assert-True (($row | ConvertTo-Json -Depth 15) -notmatch 'fixture-sensitive') 'Sensitive fixture not exported'
    }
    Set-TsrMockScenario 'empty'
    $row = & $collector @scope -CheckId SENTINEL-SVC-001
    Assert-True ($row.CollectionStatus -eq 'partial' -and $row.EvidenceCount -eq 0) 'Empty visible inventory is partial'
    Set-TsrMockScenario 'null-metadata'
    $row = & $collector @scope -CheckId SENTINEL-DAT-001
    Assert-True ($row.CollectionStatus -eq 'partial') 'Missing metadata is partial'
    foreach ($scenario in @('wrong-workspace','context-change','request-error','outside','duplicate','repeated','foreign-next')) {
        Set-TsrMockScenario $scenario
        $captured = [System.Collections.Generic.List[object]]::new()
        $failed = $false
        try { & $collector @scope -CheckId SENTINEL-SYS-001,SENTINEL-SVC-001,SENTINEL-APP-001 | ForEach-Object { $captured.Add($_) } } catch { $failed = $true }
        Assert-True ($failed -and ($captured.CollectionStatus -join ',') -eq 'collected,error,not_run') "Failure propagation: $scenario"
    }
    'Synthetic Sentinel collector tests passed.'
} finally {
    if ($mockLoaded) { Remove-Module Az.Accounts -Force }
    if ([IO.Directory]::Exists($fixture)) { [IO.Directory]::Delete($fixture,$true) }
}
