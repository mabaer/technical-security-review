# SPDX-License-Identifier: MIT
#Requires -Version 5.1
# Synthetic orchestration regression tests; never invoke real collection blocks.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Run this harness on Windows.' }
if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) { throw 'Use native 64-bit PowerShell.' }

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw $Message }
}

# Verify native parsing and the production metadata interface without collecting.
$files = @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'scripts') -Filter '*.ps1' -File)
foreach ($file in @($files) + @(Get-Item -LiteralPath (Join-Path $PSScriptRoot 'collect-all.ps1')) + @(Get-Item -LiteralPath $PSCommandPath)) {
    $tokens = $null; $parseErrors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$parseErrors)
    Assert-True ($parseErrors.Count -eq 0) "Parser error in $($file.Name)"
}
$productionInventory = @(foreach ($file in $files) { & $file.FullName -ListChecks })
Assert-True ($productionInventory.Count -eq 86) 'Unexpected baseline inventory count; review changes before updating the test.'
Assert-True (@($productionInventory | Where-Object Mode -eq 'Default').Count -eq 61) 'Unexpected default count.'
Assert-True (@($productionInventory | Where-Object Mode -eq 'Opt-in').Count -eq 25) 'Unexpected opt-in count.'
Assert-True (@($productionInventory.CheckId | Sort-Object -Unique).Count -eq 86) 'Duplicate production ID.'
$fs = Join-Path (Join-Path $PSScriptRoot 'scripts') 'file-system-security.ps1'
$failed = $false
try { $null = & $fs -ListChecks:$false } catch { $failed = $true }
Assert-True $failed 'A false listing switch must not fall through to collection.'
$failed = $false
try { $null = & $fs -ListChecks -Path 'C:\SyntheticOnly' } catch { $failed = $true }
Assert-True $failed 'Listing and collection parameters must be exclusive.'

# All actual collection invocations below target stubs in an isolated copy.
$root = Join-Path ([System.IO.Path]::GetTempPath()) ('tsr-qa01-' + [guid]::NewGuid().ToString('N'))
try {
    $null = New-Item -ItemType Directory -Path $root
    $null = New-Item -ItemType Directory -Path (Join-Path $root 'scripts')
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'collect-all.ps1') -Destination $root
    $collector = Join-Path $root 'collect-all.ps1'
    $sys = Join-Path (Join-Path $root 'scripts') 'system-information.ps1'
    $auth = Join-Path (Join-Path $root 'scripts') 'authentication.ps1'
    # No provider calls; environment variable selects the synthetic result shape.
    @'
[CmdletBinding(DefaultParameterSetName='Collect')]
param(
    [Parameter(Mandatory=$true, ParameterSetName='List')][switch]$ListChecks,
    [Parameter(ParameterSetName='Collect')]
    [ValidateSet('WIN-SYS-001','WIN-SYS-002','WIN-SYS-003')][string[]]$CheckId
)
if ($ListChecks) {
    [pscustomobject]@{CheckId='WIN-SYS-001'; Mode='Default'; Title='One'}
    if ($env:TSR_QA01_FIXTURE -ne 'bad_inventory') {
        [pscustomobject]@{CheckId='WIN-SYS-002'; Mode='Default'; Title='Two'}
    }
    [pscustomobject]@{CheckId='WIN-SYS-003'; Mode='Opt-in'; Title='Three'}
    return
}
$ids = if ($CheckId) { $CheckId } else { 'WIN-SYS-001','WIN-SYS-002' }
switch ($env:TSR_QA01_FIXTURE) {
    'missing' { $ids = @($ids | Select-Object -First 1) }
    'unexpected' { $ids += 'WIN-SYS-003' }
    'duplicate' { $ids += 'WIN-SYS-001' }
    'empty' { return }
    'bad_status' { [pscustomobject]@{CheckId='WIN-SYS-001'; CollectionStatus='bogus'}; return }
    'arbitrary' { 'not a result object'; return }
    'throw' { [pscustomobject]@{CheckId='WIN-SYS-001'; CollectionStatus='collected'}; throw 'Synthetic failure' }
}
foreach ($id in $ids) {
    $status = if ($env:TSR_QA01_FIXTURE -eq 'valid_error') { 'error' } else { 'collected' }
    [pscustomobject]@{CheckId=$id; CollectionStatus=$status; EvidenceCount=0; Evidence=@()}
}
'@ | Set-Content -LiteralPath $sys -Encoding UTF8
    @'
[CmdletBinding(DefaultParameterSetName='Collect')]
param(
    [Parameter(Mandatory=$true, ParameterSetName='List')][switch]$ListChecks,
    [Parameter(ParameterSetName='Collect')][ValidateSet('WIN-AUTH-001')][string[]]$CheckId
)
if ($ListChecks) {
    [pscustomobject]@{CheckId='WIN-AUTH-001'; Mode='Default'; Title='Auth'}
    return
}
[pscustomobject]@{CheckId='WIN-AUTH-001'; CollectionStatus='collected'}
'@ | Set-Content -LiteralPath $auth -Encoding UTF8
    $oldFixture = [Environment]::GetEnvironmentVariable('TSR_QA01_FIXTURE','Process')
    try {
        foreach ($case in @('normal','missing','unexpected','duplicate','empty','bad_status','arbitrary','throw','valid_error')) {
            $env:TSR_QA01_FIXTURE = $case
            $errors = @()
            $rows = @(& $collector -Module system-information,authentication -ErrorAction Continue -ErrorVariable +errors 2>$null)
            Assert-True ('WIN-AUTH-001' -in $rows.CheckId) "Later module did not run: $case"
            Assert-True ('WIN-SYS-003' -notin $rows.CheckId) "Opt-in leaked: $case"
            Assert-True (@($rows.CheckId | Sort-Object -Unique).Count -eq $rows.Count) "Duplicate leaked: $case"
            Assert-True (@($rows | Where-Object CollectionStatus -eq 'bogus').Count -eq 0) "Invalid status leaked: $case"
            if ($case -in @('normal','valid_error')) {
                Assert-True ($rows.Count -eq 3 -and $errors.Count -eq 0) "Valid result rejected: $case"
                if ($case -eq 'valid_error') { Assert-True (@($rows | Where-Object CollectionStatus -eq 'error').Count -eq 2) 'Structured error rows were lost.' }
            } else {
                $expectedError = if ($case -in @('missing','empty')) { 'TsrMissingResults*' } else { 'TsrModuleFailure*' }
                Assert-True (@($errors | Where-Object FullyQualifiedErrorId -like $expectedError).Count -gt 0) "Expected diagnostic absent: $case"
                if ($case -in @('missing','throw')) { Assert-True ('WIN-SYS-001' -in $rows.CheckId) "Prior evidence lost: $case" }
            }
        }
        $env:TSR_QA01_FIXTURE = 'normal'
        $errors = @()
        $rows = @(& $collector -CheckId WIN-SYS-003,WIN-SYS-003 -ErrorVariable +errors)
        Assert-True ($rows.Count -eq 1 -and $rows[0].CheckId -eq 'WIN-SYS-003' -and $errors.Count -eq 0) 'Explicit opt-in or deduplication failed.'
        $env:TSR_QA01_FIXTURE = 'bad_inventory'
        $failed = $false; $rows = @()
        try { & $collector -Module system-information,authentication | ForEach-Object { $rows += $_ } } catch { $failed = $true }
        Assert-True ($failed -and $rows.Count -eq 0) 'Malformed inventory must reject before any collection.'
    } finally { [Environment]::SetEnvironmentVariable('TSR_QA01_FIXTURE',$oldFixture,'Process') }
} finally { if (Test-Path -LiteralPath $root) { Remove-Item -LiteralPath $root -Recurse -Force } }
'Windows QA-FIX-01 synthetic regression tests passed.'
