# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read checks/services-and-features.md before use.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateSet('WIN-SVC-001', 'WIN-SVC-002', 'WIN-SVC-005', 'WIN-SVC-006',
        'WIN-SVC-007', 'WIN-SVC-009', 'WIN-SVC-011')]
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

$checks = [ordered]@{
    'WIN-SVC-001' = @{
        Title = 'Windows Service Inventory'
        Mode = 'Default'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-CimInstance -ClassName Win32_Service -Property Name,DisplayName,State,StartMode,DelayedAutoStart,ServiceType,ProcessId -ErrorAction Stop |
                Select-Object Name, DisplayName, State, StartMode, DelayedAutoStart, ServiceType, ProcessId,
                    @{Name='EvidenceStatus';Expression={if ($null -eq $_.DelayedAutoStart) {'partial'} else {'collected'}}}
        }
    }
    'WIN-SVC-002' = @{
        Title = 'Service Account Configuration'
        Mode = 'Opt-in'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-CimInstance -ClassName Win32_Service -Property Name,StartName,StartMode,State -ErrorAction Stop |
                Select-Object Name, StartName, StartMode, State,
                    @{Name='EvidenceStatus';Expression={if ([string]::IsNullOrWhiteSpace($_.StartName)) {'partial'} else {'collected'}}}
        }
    }
    'WIN-SVC-005' = @{
        Title = 'Scheduled Task Inventory'
        Mode = 'Opt-in'
        Requires = @('Get-ScheduledTask')
        Run = {
            $ErrorActionPreference = 'Stop'
            $tasks = @(Get-ScheduledTask -ErrorAction Stop)
            if ($tasks.Count -eq 0) { throw 'No scheduled tasks returned; verify provider visibility.' }
            foreach ($task in $tasks) {
                [pscustomobject]@{
                    TaskPath = $task.TaskPath; TaskName = $task.TaskName; State = [string]$task.State
                    Enabled = $task.Settings.Enabled; Hidden = $task.Settings.Hidden
                    EvidenceStatus = $(if ($null -eq $task.Settings -or $null -eq $task.Settings.Enabled -or $null -eq $task.Settings.Hidden -or $null -eq $task.State) {'partial'} else {'collected'})
                }
            }
        }
    }
    'WIN-SVC-006' = @{
        Title = 'Scheduled Task Security Principals'
        Mode = 'Opt-in'
        Requires = @('Get-ScheduledTask')
        Run = {
            $ErrorActionPreference = 'Stop'
            $tasks = @(Get-ScheduledTask -ErrorAction Stop)
            if ($tasks.Count -eq 0) { throw 'No scheduled tasks returned; verify provider visibility.' }
            foreach ($task in $tasks) {
                $p = $task.Principal
                $rowStatus = if ($null -eq $p -or ($null -eq $p.LogonType) -or ($null -eq $p.RunLevel) -or ([string]::IsNullOrWhiteSpace($p.UserId) -and [string]::IsNullOrWhiteSpace($p.GroupId))) {'partial'} else {'collected'}
                [pscustomobject]@{
                    TaskPath = $task.TaskPath; TaskName = $task.TaskName
                    UserId = $p.UserId; GroupId = $p.GroupId; LogonType = $p.LogonType; RunLevel = $p.RunLevel
                    EvidenceStatus = $rowStatus
                }
            }
        }
    }
    'WIN-SVC-007' = @{
        Title = 'Registry Autorun Entry Inventory'
        Mode = 'Opt-in'
        Requires = @()
        Run = {
            $ErrorActionPreference = 'Stop'
            $views = if ([Environment]::Is64BitOperatingSystem) { @('Registry64','Registry32') } else { @('Registry32') }
            foreach ($hive in @('LocalMachine','CurrentUser')) {
                foreach ($view in $views) {
                    $root = $null
                    try {
                        $root = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]$hive, [Microsoft.Win32.RegistryView]$view)
                        foreach ($suffix in @('Run','RunOnce')) {
                            $path = "SOFTWARE\Microsoft\Windows\CurrentVersion\$suffix"
                            $key = $null
                            try {
                                $key = $root.OpenSubKey($path, $false)
                                $names = @()
                                if ($null -ne $key) { $names = @($key.GetValueNames()) }
                                [pscustomobject]@{ Hive = $hive; RegistryView = $view; Path = $path; KeyPresent = ($null -ne $key); ValueNames = $names; EvidenceStatus = 'collected' }
                            } catch {
                                [pscustomobject]@{ Hive = $hive; RegistryView = $view; Path = $path; EvidenceStatus = (Get-TsrErrorStatus -Record $_); Diagnostic = 'Registry key enumeration failed.' }
                            } finally { if ($null -ne $key) { $key.Dispose() } }
                        }
                    } catch {
                        [pscustomobject]@{ Hive = $hive; RegistryView = $view; EvidenceStatus = (Get-TsrErrorStatus -Record $_); Diagnostic = 'Registry hive access failed.' }
                    } finally { if ($null -ne $root) { $root.Dispose() } }
                }
            }
        }
    }
    'WIN-SVC-009' = @{
        Title = 'Windows Optional Features'
        Mode = 'Default'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-CimInstance -ClassName Win32_OptionalFeature -Property Name,Caption,InstallState -ErrorAction Stop |
                Select-Object Name, Caption, InstallState,
                    @{Name='EvidenceStatus';Expression={if ($null -eq $_.InstallState -or $_.InstallState -notin @(1,2,3)) {'partial'} else {'collected'}}}
        }
    }
    'WIN-SVC-011' = @{
        Title = 'Security-Relevant Service Status'
        Mode = 'Default'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            $names = @('Spooler','RemoteRegistry','WinRM','TermService','LanmanServer','LanmanWorkstation','Schedule','RpcSs','sshd','TlntSvr','W3SVC')
            $filter = ($names | ForEach-Object { "Name='$_'" }) -join ' OR '
            $services = @(Get-CimInstance -ClassName Win32_Service -Filter $filter -Property Name,State,StartMode -ErrorAction Stop)
            foreach ($name in $names) {
                $service = $services | Where-Object Name -eq $name | Select-Object -First 1
                [pscustomobject]@{ Name = $name; ReturnedByProvider = ($null -ne $service); State = $service.State; StartMode = $service.StartMode; EvidenceStatus = 'collected' }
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
