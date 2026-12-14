# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read checks/system-information.md before use.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateSet('WIN-SYS-001', 'WIN-SYS-002', 'WIN-SYS-003', 'WIN-SYS-004', 'WIN-SYS-005', 'WIN-SYS-006', 'WIN-SYS-007', 'WIN-SYS-008', 'WIN-SYS-009', 'WIN-SYS-010', 'WIN-SYS-011', 'WIN-SYS-012')]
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

function Read-TsrRegistryValues {
    param([string]$Path, [string[]]$Names)
    $key = $null
    try {
        try { $key = Get-Item -LiteralPath $Path -ErrorAction Stop }
        catch [System.Management.Automation.ItemNotFoundException] { $key = $null }
        $available = if ($null -ne $key) { @($key.GetValueNames()) } else { @() }
        foreach ($name in $Names) {
            $present = $null -ne $key -and $name -in $available
            $value = if ($present) { $key.GetValue($name,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames) } else { $null }
            [pscustomobject]@{Path=$Path; Name=$name; KeyPresent=($null -ne $key); ValuePresent=$present; Value=$value; EvidenceStatus='collected'}
        }
    } finally { if ($null -ne $key) { $key.Dispose() } }
}

$checks = [ordered]@{
    'WIN-SYS-001' = @{
        Title = 'Operating System Version & Boot Time'
        Mode = 'Default'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop |
                Select-Object Caption, Version, BuildNumber, OSArchitecture, OperatingSystemSKU, ProductType, LastBootUpTime, InstallDate
        }
    }
    'WIN-SYS-002' = @{
        Title = 'Computer & Hardware Information'
        Mode = 'Default'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop |
                Select-Object Name, Manufacturer, Model, SystemType, TotalPhysicalMemory, NumberOfLogicalProcessors
        }
    }
    'WIN-SYS-003' = @{
        Title = 'Domain Membership & Machine Role'
        Mode = 'Default'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop |
                Select-Object Name, PartOfDomain, Domain, Workgroup, DomainRole
        }
    }
    'WIN-SYS-004' = @{
        Title = 'PowerShell Runtime Information'
        Mode = 'Default'
        Requires = @()
        Run = {
            $ErrorActionPreference = 'Stop'
            [pscustomobject]@{
                Version = $PSVersionTable.PSVersion.ToString()
                Edition = $PSVersionTable.PSEdition
                Is64BitProcess = [Environment]::Is64BitProcess
                Is64BitOperatingSystem = [Environment]::Is64BitOperatingSystem
            }
        }
    }
    'WIN-SYS-005' = @{
        Title = 'PowerShell Execution Policy'
        Mode = 'Default'
        Requires = @('Get-ExecutionPolicy')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-ExecutionPolicy -List -ErrorAction Stop | Select-Object Scope, ExecutionPolicy
            [pscustomobject]@{Scope='Effective'; ExecutionPolicy=(Get-ExecutionPolicy -ErrorAction Stop)}
        }
    }
    'WIN-SYS-006' = @{
        Title = 'Local Fixed Disk Inventory'
        Mode = 'Default'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction Stop |
                Select-Object DeviceID, FileSystem, Size, FreeSpace
        }
    }
    'WIN-SYS-007' = @{
        Title = 'Machine-Wide Installed Applications'
        Mode = 'Opt-in'
        Requires = @()
        Run = {
            $ErrorActionPreference = 'Stop'
            $views = if ([Environment]::Is64BitOperatingSystem) { @('Registry64','Registry32') } else { @('Registry32') }
            foreach ($view in $views) {
                $base = $null; $root = $null; $count = 0
                try {
                    $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, [Microsoft.Win32.RegistryView]$view)
                    $root = $base.OpenSubKey('SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall', $false)
                    if ($null -ne $root) {
                        foreach ($name in $root.GetSubKeyNames()) {
                            $entry = $null
                            try {
                                $entry = $root.OpenSubKey($name, $false)
                                if ($null -eq $entry) { throw 'Entry disappeared during enumeration.' }
                                $option = [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames
                                $display = $entry.GetValue('DisplayName', $null, $option)
                                if (-not [string]::IsNullOrWhiteSpace([string]$display)) {
                                    $count++
                                    [pscustomobject]@{RegistryView=$view; DisplayName=$display; DisplayVersion=$entry.GetValue('DisplayVersion',$null,$option); Publisher=$entry.GetValue('Publisher',$null,$option); InstallDate=$entry.GetValue('InstallDate',$null,$option); EvidenceStatus='collected'}
                                }
                            } catch {
                                [pscustomobject]@{RegistryView=$view; EvidenceStatus=(Get-TsrErrorStatus -Record $_); Diagnostic='An uninstall entry could not be read.'}
                            } finally { if ($null -ne $entry) { $entry.Dispose() } }
                        }
                    }
                    [pscustomobject]@{RegistryView=$view; KeyPresent=($null -ne $root); NamedEntries=$count; EvidenceStatus='collected'}
                } catch {
                    [pscustomobject]@{RegistryView=$view; EvidenceStatus=(Get-TsrErrorStatus -Record $_); Diagnostic='Uninstall registry view could not be enumerated.'}
                } finally { if ($null -ne $root) { $root.Dispose() }; if ($null -ne $base) { $base.Dispose() } }
            }
        }
    }
    'WIN-SYS-008' = @{
        Title = 'Running Process Inventory'
        Mode = 'Opt-in'
        Requires = @('Get-Process')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-Process -ErrorAction Stop | Select-Object ProcessName, Id
        }
    }
    'WIN-SYS-009' = @{
        Title = 'PATH Configuration'
        Mode = 'Opt-in'
        Requires = @()
        Run = {
            $ErrorActionPreference = 'Stop'
            foreach ($scope in @('Machine','User','Process')) {
                try {
                    $path = [Environment]::GetEnvironmentVariable('Path',[System.EnvironmentVariableTarget]$scope)
                    [pscustomobject]@{Scope=$scope; Present=($null -ne $path); Value=$path; EvidenceStatus='collected'}
                } catch {
                    [pscustomobject]@{Scope=$scope; EvidenceStatus=(Get-TsrErrorStatus -Record $_); Diagnostic='PATH could not be read.'}
                }
            }
        }
    }
    'WIN-SYS-010' = @{
        Title = 'Present Plug and Play Devices'
        Mode = 'Opt-in'
        Requires = @('Get-PnpDevice')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-PnpDevice -PresentOnly -ErrorAction Stop | Select-Object Class, FriendlyName, Status
        }
    }
    'WIN-SYS-011' = @{
        Title = 'Machine Inactivity Lock Policy'
        Mode = 'Default'
        Requires = @()
        Run = {
            $ErrorActionPreference = 'Stop'
            Read-TsrRegistryValues -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Names @('InactivityTimeoutSecs')
        }
    }
    'WIN-SYS-012' = @{
        Title = 'Current User Screen Saver Policy'
        Mode = 'Opt-in'
        Requires = @()
        Run = {
            $ErrorActionPreference = 'Stop'
            foreach ($path in @('HKCU:\Software\Policies\Microsoft\Windows\Control Panel\Desktop','HKCU:\Control Panel\Desktop')) {
                try {
                    Read-TsrRegistryValues -Path $path -Names @('ScreenSaveActive','ScreenSaveTimeOut','ScreenSaverIsSecure')
                } catch {
                    [pscustomobject]@{Path=$path; EvidenceStatus=(Get-TsrErrorStatus -Record $_); Diagnostic='Screen saver settings could not be read.'}
                }
            }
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
        if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) { throw 'TSR:not_supported: Use native 64-bit PowerShell on 64-bit Windows.' }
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
