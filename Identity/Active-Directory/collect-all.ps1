# SPDX-License-Identifier: MIT
# Draft: native PowerShell / AD DS validation pending. Read README.md before use.
[CmdletBinding(DefaultParameterSetName='Collect')]
param(
    [Parameter(Mandatory=$true, ParameterSetName='Collect')][ValidateNotNullOrEmpty()][string]$Server,
    [Parameter(Mandatory=$true, ParameterSetName='Collect')][ValidateNotNullOrEmpty()][string]$ExpectedDomain,
    [Parameter(ParameterSetName='Collect')][ValidateNotNullOrEmpty()][string[]]$CheckId,
    [Parameter(ParameterSetName='Collect')][switch]$AllowForest,
    [Parameter(Mandatory=$true, ParameterSetName='List')][switch]$List
)
$ErrorActionPreference = 'Stop'
$PSDefaultParameterValues = @{}

# Fixed local module paths in review order; no arbitrary script discovery or execution.
$modules = @(
    'system-information', 'security-configuration', 'authentication', 'password-policy',
    'account-management', 'privilege-management', 'access-control-and-delegation',
    'group-policy', 'encryption-and-certificate-services', 'network-and-directory-services',
    'trusts-and-integration', 'security-protection', 'backup-and-recovery'
)
$scriptDir = Join-Path $PSScriptRoot 'scripts'
$guard = Join-Path $scriptDir '_common.ps1'
if (-not [IO.File]::Exists($guard)) { throw 'Shared scope guard missing.' }
# Parse only local trusted source; no module import or script execution in inventory mode.
function Assert-LocalSyntax([string]$Path) {
    $tokens = $null
    $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($Path, [ref]$tokens, [ref]$errors)
    if ($errors.Count -gt 0) { throw "PowerShell parse error in $([IO.Path]::GetFileName($Path))." }
}
Assert-LocalSyntax $guard
$inventory = [ordered]@{}
# Metadata follows the domain-script convention. Reject incomplete or duplicate metadata.
$pattern = "(?m)^    '(?<id>AD-[A-Z]+-[0-9]{3})' = @\{\r?\n        Title = '(?<title>[^'\r\n]+)'\r?\n        Mode = '(?<mode>Default|Opt-in)'\r?\n        Scope = '(?<scope>DC|Domain|Forest)'\r?\n        Run = \{"
foreach ($module in $modules) {
    $path = Join-Path $scriptDir ($module + '.ps1')
    if (-not [IO.File]::Exists($path)) { throw "Required module missing: $module" }
    Assert-LocalSyntax $path
    $source = [IO.File]::ReadAllText($path)
    $metadataMatches = [regex]::Matches($source, $pattern)
    $declarations = [regex]::Matches($source, "(?m)^    'AD-[A-Z]+-[0-9]{3}' = @\{")
    $validate = [regex]::Match($source, '(?m)^    \[ValidateSet\(([^\r\n]+)\)\]')
    $allowed = @([regex]::Matches($validate.Groups[1].Value, "'(?<id>AD-[A-Z]+-[0-9]{3})'") | ForEach-Object { $_.Groups['id'].Value })
    if (-not $validate.Success -or $metadataMatches.Count -eq 0 -or $metadataMatches.Count -ne $declarations.Count -or $metadataMatches.Count -ne $allowed.Count) {
        throw "Incomplete check metadata: $module"
    }
    foreach ($match in $metadataMatches) {
        $id = $match.Groups['id'].Value
        $mode = $match.Groups['mode'].Value
        $scope = $match.Groups['scope'].Value
        if ($inventory.Contains($id) -or $id -notin $allowed -or ($mode -eq 'Default' -and $scope -eq 'Forest')) {
            throw "Invalid check metadata: $id"
        }
        $inventory.Add($id, [pscustomobject]@{
            CheckId = $id; Title = $match.Groups['title'].Value
            Mode = $mode; Scope = $scope; Module = $module
        })
    }
}
if ($List) { $inventory.Values; return }
if ($PSCmdlet.ParameterSetName -eq 'List') { throw 'Specify -List to view local inventory.' }
# Validate the complete plan before invoking any domain script.
$selected = if ($PSBoundParameters.ContainsKey('CheckId')) {
    @($CheckId | Select-Object -Unique)
} else {
    @($inventory.Keys | Where-Object { $inventory[$_].Mode -eq 'Default' })
}
if (-not $selected) { throw 'No automated checks selected.' }
foreach ($id in $selected) {
    if (-not $inventory.Contains($id)) { throw "Unknown or manual-only check ID: $id" }
    if ($inventory[$id].Scope -eq 'Forest' -and -not $AllowForest) {
        throw "Forest approval (-AllowForest) required for $id. No collection started."
    }
}
$plan = @($inventory.Values | Where-Object { $_.CheckId -in $selected })
# Each module performs its own RootDSE scope verification; no shared remote session.
# Emit the original evidence objects. Abort after a terminating module failure;
# distinguish unconfirmed current-module results from subsequent checks not run.
function New-AbortedResult($Item, [string]$Status, [string]$Reason) {
    [pscustomobject]@{
        CheckId = $Item.CheckId; Title = $Item.Title; Mode = $Item.Mode; Scope = $Item.Scope
        CollectionStatus = $Status; CollectedAtUtc = [DateTime]::UtcNow.ToString('o')
        Server = $Server; ExpectedDomain = $ExpectedDomain
        PowerShellVersion = $PSVersionTable.PSVersion.ToString()
        EvidenceCount = 0; Evidence = @(); Diagnostic = $Reason
    }
}
$aborted = $false
foreach ($module in $modules) {
    $batch = @($plan | Where-Object { $_.Module -eq $module })
    if ($batch.Count -eq 0) { continue }
    if ($aborted) {
        foreach ($item in $batch) { New-AbortedResult $item 'not_run' 'Earlier module aborted; no query attempted.' }
        continue
    }
    $arguments = @{
        Server = $Server; ExpectedDomain = $ExpectedDomain
        CheckId = [string[]]@($batch | ForEach-Object { $_.CheckId })
        AllowForest = [bool]$AllowForest
    }
    try {
        $results = @(& (Join-Path $scriptDir ($module + '.ps1')) @arguments)
        $actualIds = @($results | ForEach-Object { $_.CheckId })
        if ($results.Count -ne $batch.Count -or @($actualIds | Select-Object -Unique).Count -ne $batch.Count) {
            throw 'Unexpected result count or duplicate check ID.'
        }
        foreach ($item in $batch) {
            $row = @($results | Where-Object { $_.CheckId -eq $item.CheckId })
            if ($row.Count -ne 1 -or $row[0].Mode -ne $item.Mode -or $row[0].Scope -ne $item.Scope -or
                $row[0].Server -ine $Server -or $row[0].ExpectedDomain -ine $ExpectedDomain -or
                $row[0].CollectionStatus -notin @('collected','partial','access_denied','not_supported','error')) {
                throw 'Unexpected result identity, scope or status.'
            }
        }
        $results
    } catch {
        $aborted = $true
        foreach ($item in $batch) {
            New-AbortedResult $item 'error' 'Module aborted or result validation failed; evidence not confirmed. Inspect protected local diagnostics.'
        }
    }
}
if ($aborted) { throw 'AD collection aborted; inspect emitted statuses. No later modules were invoked.' }
