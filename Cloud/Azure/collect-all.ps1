# SPDX-License-Identifier: MIT
# Read README.md and VALIDATION.md before executing.
[CmdletBinding(DefaultParameterSetName='Collect')]
param(
    [Parameter(Mandatory=$true, ParameterSetName='Collect')][guid]$ExpectedTenantId,
    [Parameter(Mandatory=$true, ParameterSetName='Collect')][guid]$ExpectedSubscriptionId,
    [Parameter(ParameterSetName='Collect')][ValidateNotNullOrEmpty()][string[]]$CheckId,
    [Parameter(ParameterSetName='Collect')][ValidateRange(1,100)][int]$MaxPages = 20,
    [Parameter(Mandatory=$true, ParameterSetName='List')][switch]$List
)
$ErrorActionPreference = 'Stop'
$PSDefaultParameterValues = @{}
$VerbosePreference = 'SilentlyContinue'; $DebugPreference = 'SilentlyContinue'
if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'Use PowerShell 7 or later.' }
# Only trusted local modules in review order. Never execute scripts to discover metadata.
$modules = @(
    'system-information','security-configuration','privilege-management',
    'governance-and-azure-policy','network-security','encryption-and-key-management',
    'data-protection-and-storage','resource-access-control','compute-and-container-security',
    'applications-and-workload-identities','supply-chain-and-component-integrity','patch-and-update-management',
    'logging-and-auditing','security-protection','backup-and-recovery',
    'integration-and-trust-boundaries'
)
$scriptDir = Join-Path $PSScriptRoot 'scripts'
$guard = Join-Path $scriptDir '_common.ps1'
function Assert-LocalSyntax([string]$Path) {
    if (-not [IO.File]::Exists($Path)) { throw "Required local file missing: $([IO.Path]::GetFileName($Path))" }
    $tokens = $null; $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($Path,[ref]$tokens,[ref]$errors)
    if ($errors.Count -gt 0) { throw "PowerShell parse error: $([IO.Path]::GetFileName($Path))" }
}
Assert-LocalSyntax $guard
$inventory = [ordered]@{}
$pattern = "(?m)^    '(?<id>AZURE-[A-Z]+-[0-9]{3})' = @\{ Title = '(?<title>[^'\r\n]+)'; Mode = '(?<mode>Default|Opt-in)'; Scope = '(?<scope>Subscription|Connection)'; Run = \{\r?$"
foreach ($module in $modules) {
    $path = Join-Path $scriptDir ($module + '.ps1')
    Assert-LocalSyntax $path
    $source = [IO.File]::ReadAllText($path)
    $entries = [regex]::Matches($source,$pattern)
    $declarations = [regex]::Matches($source,"(?m)^    'AZURE-[A-Z]+-[0-9]{3}' = @\{")
    if ($entries.Count -eq 0 -or $entries.Count -ne $declarations.Count) { throw "Incomplete check metadata: $module" }
    foreach ($entry in $entries) {
        $id = $entry.Groups['id'].Value
        if ($inventory.Contains($id)) { throw "Duplicate check ID: $id" }
        $inventory.Add($id,[pscustomobject]@{
            CheckId = $id; Title = $entry.Groups['title'].Value; Mode = $entry.Groups['mode'].Value
            Scope = $entry.Groups['scope'].Value; Module = $module
        })
    }
}
if ($List) { $inventory.Values; return }
if ($PSCmdlet.ParameterSetName -eq 'List') { throw 'Specify -List for offline inventory.' }
if ($ExpectedTenantId -eq [guid]::Empty -or $ExpectedSubscriptionId -eq [guid]::Empty) { throw 'Expected tenant and subscription GUIDs must not be empty.' }
$selected = if ($PSBoundParameters.ContainsKey('CheckId')) { @($CheckId | Select-Object -Unique) } else {
    @($inventory.Keys | Where-Object { $inventory[$_].Mode -eq 'Default' })
}
if (-not $selected) { throw 'No automated checks selected.' }
foreach ($id in $selected) {
    if (-not $inventory.Contains($id)) { throw 'Unknown or manual-only check ID. No collection started.' }
}
$plan = @($inventory.Values | Where-Object { $_.CheckId -in $selected })
# Pin the caller's context across the run; each domain invocation revalidates it.
if (@(Get-Module Az.Accounts).Count -ne 1) { throw 'Load one supported Az.Accounts module and establish authorized context first.' }
. $guard
$subscriptionScope = '/subscriptions/' + $ExpectedSubscriptionId.ToString()
$initialContext = $null
$initialContext = Assert-TsrAzureContext
$initialAccountId = [string]$initialContext.Account.Id
$initialAccountType = [string]$initialContext.Account.Type
$initialContextName = [string]$initialContext.Name
function New-AbortRow($Item,[string]$Status,[string]$Reason) {
    [pscustomobject]@{
        CheckId = $Item.CheckId; Title = $Item.Title; Mode = $Item.Mode; Scope = $Item.Scope
        CollectionStatus = $Status; CollectedAtUtc = [DateTime]::UtcNow.ToString('o')
        ExpectedTenantId = $ExpectedTenantId.ToString(); ExpectedSubscriptionId = $ExpectedSubscriptionId.ToString()
        EvidenceCount = 0; Evidence = @(); Diagnostic = $Reason
    }
}
$aborted = $false
foreach ($item in $plan) {
    if ($aborted) { New-AbortRow $item 'not_run' 'Earlier check aborted; no request attempted.'; continue }
    # One check per dispatch preserves prior evidence when a later check throws.
    try {
        $null = Assert-TsrAzureContext
        $rows = @(& (Join-Path $scriptDir ($item.Module + '.ps1')) -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $item.CheckId -MaxPages $MaxPages)
        $null = Assert-TsrAzureContext
        if ($rows.Count -ne 1 -or $rows[0].CheckId -ne $item.CheckId -or $rows[0].Title -cne $item.Title -or
            $rows[0].Mode -ne $item.Mode -or $rows[0].Scope -ne $item.Scope -or
            $rows[0].ExpectedTenantId -ine $ExpectedTenantId.ToString() -or $rows[0].ExpectedSubscriptionId -ine $ExpectedSubscriptionId.ToString() -or
            $rows[0].CollectionStatus -notin @('collected','partial')) {
            throw 'Unexpected result identity, count or status.'
        }
        $rows[0]
    } catch {
        $aborted = $true
        New-AbortRow $item 'error' 'Check aborted or result validation failed; evidence not confirmed. Inspect protected local diagnostics.'
    }
}
if ($aborted) { throw 'AZURE collection aborted. Later checks were not run; inspect emitted statuses.' }
