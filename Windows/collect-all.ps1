# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read Windows/README.md and the selected check documents.
#Requires -Version 5.1
[CmdletBinding(DefaultParameterSetName = 'Modules')]
param(
    [Parameter(ParameterSetName = 'Modules')]
    [ValidateNotNullOrEmpty()]
    [string[]]$Module,

    [Parameter(Mandatory = $true, ParameterSetName = 'Checks')]
    [ValidateNotNullOrEmpty()]
    [ValidatePattern('^WIN-[A-Z]+-[0-9]{3}$')]
    [string[]]$CheckId,

    [Parameter(ParameterSetName = 'Checks')]
    [ValidateNotNullOrEmpty()]
    [string]$Domain,

    [ValidateNotNullOrEmpty()]
    [string]$Path,

    [ValidateRange(1,500)]
    [int]$MaxChildren = 100
)

# Explicit allowlist: do not discover and execute arbitrary .ps1 files.
# Values match the domain script filenames. Modules own their default checks.
$modules = [ordered]@{
    SYS  = 'system-information'
    PWD  = 'password-policy'
    ACC  = 'account-management'
    PRV  = 'privilege-management'
    AUTH = 'authentication'
    NET  = 'network-security'
    LOG  = 'logging-and-auditing'
    PRO  = 'security-protection'
    ENC  = 'encryption'
    SVC  = 'services-and-features'
    PAT  = 'patch-management'
    FS   = 'file-system-security'
}

if ($env:OS -ne 'Windows_NT') { throw 'Windows is required.' }
if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) {
    throw 'Use native 64-bit PowerShell on 64-bit Windows.'
}

$explicit = $PSCmdlet.ParameterSetName -eq 'Checks'
$byModule = @{}
$selectedModules = @()
if ($explicit) {
    foreach ($rawId in $CheckId) {
        $id = $rawId.ToUpperInvariant()
        $code = ($id -split '-')[1]
        if (-not $modules.Contains($code)) { throw "Unknown check domain: $id" }
        if (-not $byModule.ContainsKey($code)) { $byModule[$code] = @() }
        if ($id -notin $byModule[$code]) { $byModule[$code] += $id }
    }
    $selectedModules = @($modules.Keys | Where-Object { $byModule.ContainsKey($_) })
} elseif ($PSBoundParameters.ContainsKey('Module')) {
    foreach ($name in $Module) {
        if ($name -notin $modules.Values) { throw "Unknown module '$name'. Available modules: $($modules.Values -join ', ')." }
    }
    $selectedModules = @($modules.Keys | Where-Object { $modules[$_] -in $Module })
} else {
    $selectedModules = @($modules.Keys)
}

# Validate scope before invoking any collection script.
$adSelected = $explicit -and ('WIN-PWD-003' -in $byModule['PWD'] -or 'WIN-PWD-004' -in $byModule['PWD'])
if ($adSelected -and [string]::IsNullOrWhiteSpace($Domain)) { throw 'Explicit AD checks require an authorized -Domain.' }
if ($PSBoundParameters.ContainsKey('Domain') -and -not $adSelected) { throw '-Domain is only accepted with WIN-PWD-003 or WIN-PWD-004.' }
$fsSelected = 'FS' -in $selectedModules
if ($PSBoundParameters.ContainsKey('Path') -and (-not $fsSelected -or [string]::IsNullOrWhiteSpace($Path))) {
    throw '-Path requires a selected filesystem module/check and a non-empty local path.'
}
if ($fsSelected -and [string]::IsNullOrWhiteSpace($Path)) {
    if ($explicit -or $PSBoundParameters.ContainsKey('Module')) { throw 'Explicit filesystem selection requires -Path.' }
    $selectedModules = @($selectedModules | Where-Object { $_ -ne 'FS' })
    Write-Warning 'File System Security skipped: no explicit -Path was provided.'
}
if ($PSBoundParameters.ContainsKey('MaxChildren') -and (-not $explicit -or 'WIN-FS-002' -notin $byModule['FS'])) {
    throw '-MaxChildren is only accepted when WIN-FS-002 is explicitly selected.'
}

# Resolve known scripts relative to this file (not the caller's working directory).
# The modules are trusted repository code. Inspect parameter metadata and invoke
# their offline inventory switch; never dot-source them.
$plan = @()
foreach ($code in $selectedModules) {
    $name = $modules[$code]
    $scriptPath = Join-Path (Join-Path $PSScriptRoot 'scripts') ($name + '.ps1')
    if (-not (Test-Path -LiteralPath $scriptPath -PathType Leaf -ErrorAction Stop)) {
        throw "Required module is missing: $scriptPath"
    }
    $command = Get-Command -Name $scriptPath -CommandType ExternalScript -ErrorAction Stop
    $parameter = $command.Parameters['CheckId']
    if ($null -eq $parameter) { throw "Module '$name' has no CheckId parameter." }
    $sets = @($parameter.Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateSetAttribute] })
    if ($sets.Count -ne 1 -or $sets[0].ValidValues.Count -eq 0) { throw "Module '$name' has no usable CheckId ValidateSet." }
    $supportedIds = @($sets[0].ValidValues)
    if (-not $command.Parameters.ContainsKey('ListChecks')) { throw "Module '$name' has no offline inventory switch." }
    $inventory = @(& $scriptPath -ListChecks -ErrorAction Stop)
    $inventoryIds = @{}
    $defaultIds = @()
    foreach ($row in $inventory) {
        if ($null -eq $row -or $row.CheckId -isnot [string] -or $row.Mode -isnot [string] -or
            $row.CheckId -notmatch "^WIN-$code-[0-9]{3}$" -or $row.CheckId -notin $supportedIds -or
            $inventoryIds.ContainsKey($row.CheckId) -or $row.Mode -cnotin @('Default','Opt-in')) {
            throw "Invalid or duplicate inventory row from '$name'."
        }
        $inventoryIds[$row.CheckId] = $true
        if ($row.Mode -ceq 'Default') { $defaultIds += $row.CheckId }
    }
    if ($inventoryIds.Count -ne $supportedIds.Count) { throw "Incomplete inventory from '$name'." }
    $expectedIds = $defaultIds
    $invoke = @{ ErrorAction = 'Stop' }
    if ($explicit) {
        $ids = @($byModule[$code])
        foreach ($id in $ids) {
            if ($id -notin $supportedIds) { throw "Unknown or manual-only check: $id (see checks/$name.md)." }
        }
        $invoke.CheckId = $ids
        $expectedIds = $ids
    }
    if ($code -eq 'PWD' -and $adSelected) { $invoke.Domain = $Domain }
    if ($code -eq 'FS') {
        $invoke.Path = $Path
        if ($PSBoundParameters.ContainsKey('MaxChildren')) { $invoke.MaxChildren = $MaxChildren }
    }
    $plan += [pscustomobject]@{ Name = $name; ScriptPath = $scriptPath; Arguments = $invoke; ExpectedIds = @($expectedIds) }
}

# Keep the original module result objects intact. Diagnostics from the orchestrator
# are separate PowerShell errors; never substitute a successful collection result.
foreach ($entry in $plan) {
    Write-Verbose "Collecting $($entry.Name)"
    $seen = @{}
    $invoke = $entry.Arguments
    $scriptPath = $entry.ScriptPath
    $failure = $null
    try {
        & $scriptPath @invoke | ForEach-Object {
            $row = $_
            if ($null -eq $row -or -not $row.PSObject.Properties['CheckId'] -or -not $row.PSObject.Properties['CollectionStatus']) {
                throw "Unexpected success-stream output from '$($entry.Name)'."
            }
            $id = [string]$row.CheckId
            if ($row.CheckId -isnot [string] -or $id -notin $entry.ExpectedIds -or $seen.ContainsKey($id)) {
                throw "Unexpected or duplicate check result '$id' from '$($entry.Name)'."
            }
            if ($row.CollectionStatus -isnot [string] -or $row.CollectionStatus -cnotin @('collected','not_applicable','partial','not_supported','access_denied','error')) {
                throw "Invalid collection status for '$id' from '$($entry.Name)'."
            }
            $seen[$id] = $true
            $row
        }
    } catch { $failure = $_ }
    if ($null -ne $failure) {
        Write-Error -Message "Module '$($entry.Name)' failed: $($failure.Exception.Message)" -ErrorId TsrModuleFailure -Category OperationStopped -ErrorAction Continue
    }
    $missing = @($entry.ExpectedIds | Where-Object { -not $seen.ContainsKey($_) })
    if ($missing.Count -gt 0) {
        Write-Error -Message "Module '$($entry.Name)' returned no result for: $($missing -join ', ')." -ErrorId TsrMissingResults -Category InvalidResult -ErrorAction Continue
    }
}
