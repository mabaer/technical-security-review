# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read checks/patch-management.md before use.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateSet('WIN-PAT-001', 'WIN-PAT-003', 'WIN-PAT-004', 'WIN-PAT-005', 'WIN-PAT-008', 'WIN-PAT-010')]
    [string[]]$CheckId
)

function Get-TsrErrorStatus {
    param([System.Management.Automation.ErrorRecord]$Record)
    if ($Record.Exception.Message -match '^TSR:(not_applicable|not_supported|access_denied):') { return $Matches[1] }
    if ($Record.CategoryInfo.Category -eq 'PermissionDenied' -or $Record.Exception -is [System.UnauthorizedAccessException] -or
        ($Record.Exception -is [Microsoft.Management.Infrastructure.CimException] -and $Record.Exception.StatusCode.ToString() -eq 'AccessDenied')) { return 'access_denied' }
    if ($Record.Exception -is [Microsoft.Management.Infrastructure.CimException] -and $Record.Exception.StatusCode.ToString() -in @('InvalidNamespace', 'InvalidClass', 'NotSupported')) { return 'not_supported' }
    return 'error'
}


# Read only named policy values. Missing values are evidence, not effective defaults.
function Get-TsrPolicyValue {
    param([string]$Path, [string[]]$Name)
    $key = $null
    $root = $null
    try {
        $view = if ([Environment]::Is64BitOperatingSystem) { [Microsoft.Win32.RegistryView]::Registry64 } else { [Microsoft.Win32.RegistryView]::Registry32 }
        $root = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, $view)
        $key = $root.OpenSubKey($Path, $false)
        $names = if ($null -ne $key) { @($key.GetValueNames()) } else { @() }
        foreach ($n in $Name) {
            $present = $n -in $names
            $value = $null
            $kind = $null
            $rowStatus = 'collected'
            if ($present) {
                $kind = $key.GetValueKind($n).ToString()
                if ($kind -eq 'DWord') { $value = $key.GetValue($n) }
                else { $rowStatus = 'partial' } # Do not expose unexpected string/blob contents.
            }
            [pscustomobject]@{ Path = "HKLM\$Path"; Name = $n; KeyPresent = ($null -ne $key); ValuePresent = $present; ValueKind = $kind; Value = $value; EvidenceStatus = $rowStatus }
        }
    } finally {
        if ($null -ne $key) { $key.Dispose() }
        if ($null -ne $root) { $root.Dispose() }
    }
}
function Get-TsrRestartMarker {
    param([string]$Path, [string]$Name)
    $root = $null; $key = $null
    try {
        $view = if ([Environment]::Is64BitOperatingSystem) { [Microsoft.Win32.RegistryView]::Registry64 } else { [Microsoft.Win32.RegistryView]::Registry32 }
        $root = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, $view)
        $key = $root.OpenSubKey($Path, $false)
        $present = $null -ne $key
        if ($Name) { $present = $present -and ($Name -in $key.GetValueNames()) }
        [pscustomobject]@{ Path = "HKLM\$Path"; Name = $Name; Present = $present; EvidenceStatus = 'collected' }
    } catch {
        [pscustomobject]@{ Path = "HKLM\$Path"; Name = $Name; Present = $null; EvidenceStatus = (Get-TsrErrorStatus -Record $_); Diagnostic = 'Restart marker query failed.' }
    } finally {
        if ($null -ne $key) { $key.Dispose() }
        if ($null -ne $root) { $root.Dispose() }
    }
}

$checks = [ordered]@{
    'WIN-PAT-001' = @{
        Title = 'Installed Windows Hotfixes'
        Mode = 'Default'
        Requires = @('Get-HotFix')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-HotFix -ErrorAction Stop | Select-Object HotFixID, Description, InstalledOn,
                @{Name='EvidenceStatus';Expression={if ($null -eq $_.InstalledOn -or -not $_.HotFixID) {'partial'} else {'collected'}}}
        }
    }
    'WIN-PAT-003' = @{
        Title = 'Automatic Update Policy'
        Mode = 'Default'
        Requires = @()
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrPolicyValue -Path 'SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' -Name @('NoAutoUpdate','AUOptions','ScheduledInstallDay','ScheduledInstallTime','NoAutoRebootWithLoggedOnUsers')
        }
    }
    'WIN-PAT-004' = @{
        Title = 'Update Source Configuration'
        Mode = 'Default'
        Requires = @()
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrPolicyValue -Path 'SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' -Name @('UseWUServer','UseUpdateClassPolicySource')
            Get-TsrPolicyValue -Path 'SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -Name @('SetPolicyDrivenUpdateSourceForFeatureUpdates','SetPolicyDrivenUpdateSourceForQualityUpdates','SetPolicyDrivenUpdateSourceForDriverUpdates','SetPolicyDrivenUpdateSourceForOtherUpdates','DoNotConnectToWindowsUpdateInternetLocations','DisableDualScan')
        }
    }
    'WIN-PAT-005' = @{
        Title = 'Pending Restart Indicators'
        Mode = 'Default'
        Requires = @()
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrRestartMarker -Path 'SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
            Get-TsrRestartMarker -Path 'SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
            Get-TsrRestartMarker -Path 'SYSTEM\CurrentControlSet\Control\Session Manager' -Name 'PendingFileRenameOperations'
        }
    }
    'WIN-PAT-008' = @{
        Title = 'Windows Update Service Status'
        Mode = 'Default'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            $names = @('wuauserv','BITS','UsoSvc','WaaSMedicSvc','TrustedInstaller')
            $filter = ($names | ForEach-Object { "Name='$_'" }) -join ' OR '
            $services = @(Get-CimInstance -ClassName Win32_Service -Filter $filter -Property Name,State,StartMode -ErrorAction Stop)
            foreach ($name in $names) {
                $service = $services | Where-Object Name -eq $name | Select-Object -First 1
                [pscustomobject]@{ Name = $name; ReturnedByProvider = ($null -ne $service); State = $service.State; StartMode = $service.StartMode; EvidenceStatus = 'collected' }
            }
        }
    }
    'WIN-PAT-010' = @{
        Title = 'Update Deferral & Deadline Policies'
        Mode = 'Default'
        Requires = @()
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrPolicyValue -Path 'SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -Name @('DeferFeatureUpdates','DeferFeatureUpdatesPeriodInDays','DeferQualityUpdates','DeferQualityUpdatesPeriodInDays','SetComplianceDeadline','ConfigureDeadlineForQualityUpdates','ConfigureDeadlineForFeatureUpdates','ConfigureDeadlineGracePeriod','ConfigureDeadlineNoAutoReboot')
        }
    }
}

# Explicit IDs opt in; manual-only IDs are not accepted.
# Offline metadata only; do not invoke any Run block or scope lookup.
if ($PSCmdlet.ParameterSetName -eq 'List') {
    if (-not $ListChecks) { throw 'Use -ListChecks without a false value.' }
    foreach ($id in $checks.Keys) {
        [pscustomobject]@{ CheckId = $id; Title = $checks[$id].Title; Mode = $checks[$id].Mode }
    }
    return
}

$selected = if ($CheckId) { @($CheckId | Select-Object -Unique) } else { @($checks.Keys | Where-Object { $checks[$_].Mode -eq 'Default' }) }
foreach ($id in $selected) {
    $check = $checks[$id]
    $data = @()
    $status = 'collected'
    $detail = $null
    try {
        if ($env:OS -ne 'Windows_NT') { throw 'TSR:not_supported: Windows is required.' }
        foreach ($command in $check.Requires) {
            if (-not (Get-Command -Name $command -ErrorAction SilentlyContinue)) { throw "TSR:not_supported: Required command $command is unavailable." }
        }
        # Capture incrementally so successfully retrieved evidence survives a later error.
        & $check.Run | ForEach-Object { $data += $_ }
        if ($data.Count -eq 0) { throw 'No evidence was returned.' }
        $failedRows = @($data | Where-Object { $_.PSObject.Properties['EvidenceStatus'] -and $_.EvidenceStatus -ne 'collected' })
        if ($failedRows.Count -gt 0) {
            if ($failedRows.Count -lt $data.Count -or 'partial' -in @($failedRows | Select-Object -ExpandProperty EvidenceStatus)) { $status = 'partial' }
            else {
                $statuses = @($failedRows | Select-Object -ExpandProperty EvidenceStatus -Unique)
                $status = if ($statuses.Count -eq 1) { $statuses[0] } else { 'error' }
            }
            $detail = "$($failedRows.Count) evidence rows are incomplete or unavailable; see individual evidence."
        }

    } catch {
        $status = Get-TsrErrorStatus -Record $_
        $detail = $_.Exception.Message
        if ($data.Count -gt 0) { $detail = "Partial evidence; $status`: $detail"; $status = 'partial' }
    }
    [pscustomobject]@{
        CheckId = $id
        Title = $check.Title
        CollectionStatus = $status
        CollectedAtUtc = [DateTime]::UtcNow.ToString('o')
        Host = $env:COMPUTERNAME
        PowerShellVersion = $PSVersionTable.PSVersion.ToString()
        EvidenceCount = $data.Count
        Evidence = $data
        Diagnostic = $detail
    }
}
