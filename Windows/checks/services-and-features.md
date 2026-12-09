# Services & Features

Local configuration and observation only. See the [Windows README](../README.md) for shared prerequisites and evidence handling. Use native-architecture Windows PowerShell 5.1 and authorized elevation where required; runtime validation is pending. No services or tasks are started, stopped, created or changed. No software or features are installed. Protect evidence outside the repository.

Run `./Windows/scripts/services-and-features.ps1` from the repository root for the default checks. Select opt-in checks explicitly using `-CheckId`. Manual-only checks are not part of automated collection. Do not retain raw command lines, task arguments, registry command values or credentials in assessment evidence; some native providers may return full objects internally, so use the projections shown below and never dump the unfiltered objects.

## WIN-SVC-001 — Windows Service Inventory

Retrieve service names, runtime states, startup modes and process identifiers from the local service provider.

```powershell
Get-CimInstance -ClassName Win32_Service -Property Name,DisplayName,State,StartMode,DelayedAutoStart,ServiceType,ProcessId -ErrorAction Stop |
    Select-Object Name, DisplayName, State, StartMode, DelayedAutoStart, ServiceType, ProcessId
```

**Notes:** Includes stopped services. DelayedAutoStart is version-dependent; if unsupported, omit that property from the query and record the coverage limitation. A process ID is a point-in-time observation. Drivers and trigger-start details are outside this check.

**References:** [Win32_Service](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-service)

## WIN-SVC-002 — Service Account Configuration

Retrieve configured service logon identities and startup/runtime states.

```powershell
Get-CimInstance -ClassName Win32_Service -Property Name,StartName,StartMode,State -ErrorAction Stop |
    Select-Object Name, StartName, StartMode, State
```

**Notes:** Opt-in. Account names are sensitive. Does not resolve group memberships or determine effective privileges, password management or account type with certainty. No passwords are requested.

**References:** [Win32_Service](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-service)

## WIN-SVC-003 — Service Executable & Path Configuration

Inspect the configured executable path and quoting of one authorized service.

```powershell
# Replace with the exact service name, not the display name.
$serviceName = 'Spooler'
sc.exe qc $serviceName
if ($LASTEXITCODE -ne 0) { throw 'Service configuration query failed.' }
```

**Notes:** Manual only. Inspect locally; BINARY_PATH_NAME may include sensitive arguments. Do not copy raw output into evidence. Record only the executable path and relevant quoting observations after redaction. Consider path and directory ACLs separately; an unquoted path alone is not a vulnerability verdict. Do not launch the service or executable, resolve remote paths or test write access.

**References:** [Service control commands](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-server-2012-r2-and-2012/cc754599(v=ws.11)), [Win32_Service](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-service)

## WIN-SVC-004 — Automatically Started Services

List services configured for automatic startup independently of whether they are running.

```powershell
Get-CimInstance -ClassName Win32_Service -Filter "StartMode='Auto'" -Property Name,DisplayName,State,StartMode -ErrorAction Stop |
    Select-Object Name, DisplayName, State, StartMode
```

**Notes:** Manual only; a focused view of WIN-SVC-001, not a separate automated inventory. Does not cover trigger-start services, drivers, tasks or other autostart mechanisms.

**References:** [Win32_Service](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-service)

## WIN-SVC-005 — Scheduled Task Inventory

Retrieve visible task identities, state and selected settings without exporting actions or triggers.

```powershell
Get-ScheduledTask -ErrorAction Stop |
    Select-Object TaskPath, TaskName, State,
        @{Name='Enabled';Expression={$_.Settings.Enabled}},
        @{Name='Hidden';Expression={$_.Settings.Hidden}}
```

**Notes:** Opt-in. Task names and paths may reveal internal applications. Visibility depends on permissions and platform support. Hidden is a configuration flag, not proof of malicious activity. The provider may return full definitions in memory; do not export them.

**References:** [Get-ScheduledTask](https://learn.microsoft.com/en-us/powershell/module/scheduledtasks/get-scheduledtask)

## WIN-SVC-006 — Scheduled Task Security Principals

Retrieve configured task execution identities, logon types and run levels.

```powershell
Get-ScheduledTask -ErrorAction Stop | Select-Object TaskPath, TaskName,
    @{Name='UserId';Expression={$_.Principal.UserId}},
    @{Name='GroupId';Expression={$_.Principal.GroupId}},
    @{Name='LogonType';Expression={$_.Principal.LogonType}},
    @{Name='RunLevel';Expression={$_.Principal.RunLevel}}
```

**Notes:** Opt-in. Account identifiers are sensitive. UserId and GroupId may be alternatives. RunLevel is a configured setting, not proof of the effective privileges of a running task. No password or task action is exported.

**References:** [Task principal](https://learn.microsoft.com/en-us/windows/win32/taskschd/taskschedulerschema-principal-principaltype-element), [Get-ScheduledTask](https://learn.microsoft.com/en-us/powershell/module/scheduledtasks/get-scheduledtask)

## WIN-SVC-007 — Registry Autorun Entry Inventory

Retrieve value names (not command values) from local machine and current-user Run and RunOnce keys in applicable registry views.

```powershell
.\Windows\scripts\services-and-features.ps1 -CheckId WIN-SVC-007
```

**Notes:** Opt-in. CurrentUser is the executing identity, not all users. On 64-bit Windows the script reads both logical registry views; shared keys can appear twice. Missing keys are recorded separately from access errors. Names alone do not establish executable identity or security. Other autostart locations are outside this check.

**References:** [Run and RunOnce registry keys](https://learn.microsoft.com/en-us/windows/win32/setupapi/run-and-runonce-registry-keys), [Alternate registry views](https://learn.microsoft.com/en-us/windows/win32/winprog64/accessing-an-alternate-registry-view)

## WIN-SVC-008 — Startup Folder Inventory

Inspect the current-user and common Startup folders without executing or resolving shortcuts.

```powershell
[Environment]::GetFolderPath('Startup')
[Environment]::GetFolderPath('CommonStartup')
```

**Notes:** Manual only. Confirm that the returned directories are non-empty, authorized local directories and do not resolve through network redirection or reparse points before listing. For each confirmed path, use `Get-ChildItem -LiteralPath 'C:\path\to\Startup' -Force -ErrorAction Stop | Select-Object Name, Attributes` (replace the placeholder). No recursion or shortcut target resolution. Current-user scope does not include other profiles.

**References:** [Autoruns overview](https://learn.microsoft.com/en-us/sysinternals/downloads/autoruns), [Environment.GetFolderPath](https://learn.microsoft.com/en-us/dotnet/api/system.environment.getfolderpath)

## WIN-SVC-009 — Windows Optional Features

Retrieve optional feature names and installation states visible to the local CIM provider.

```powershell
Get-CimInstance -ClassName Win32_OptionalFeature -Property Name,Caption,InstallState -ErrorAction Stop |
    Select-Object Name, Caption, InstallState
```

**Notes:** InstallState: 1 enabled, 2 disabled, 3 absent, 4 unknown. Feature availability varies by OS version and edition. For servicing details, an authorized manual alternative is `Get-WindowsOptionalFeature -Online | Select-Object FeatureName, State`; DISM may require elevation and write servicing logs. Feature installation does not prove a service is running or externally reachable.

**References:** [Win32_OptionalFeature](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-optionalfeature), [Get-WindowsOptionalFeature](https://learn.microsoft.com/en-us/powershell/module/dism/get-windowsoptionalfeature)

## WIN-SVC-010 — Windows Server Roles & Features

Retrieve roles and features reported by the local Windows Server ServerManager module.

```powershell
Get-WindowsFeature -ErrorAction Stop | Select-Object Name, DisplayName, InstallState
```

**Notes:** Manual only. Windows Server with ServerManager support; authorized elevation may be needed. No remote computer or offline image is specified. Does not establish effective configuration or network reachability of installed roles.

**References:** [Get-WindowsFeature](https://learn.microsoft.com/en-us/powershell/module/servermanager/get-windowsfeature)

## WIN-SVC-011 — Security-Relevant Service Status

Retrieve runtime and startup state for a bounded set of common infrastructure and remote-management services.

```powershell
$names = @('Spooler','RemoteRegistry','WinRM','TermService','LanmanServer','LanmanWorkstation','Schedule','RpcSs','sshd','TlntSvr','W3SVC')
$filter = ($names | ForEach-Object { "Name='$_'" }) -join ' OR '
Get-CimInstance -ClassName Win32_Service -Filter $filter -Property Name,State,StartMode -ErrorAction Stop |
    Select-Object Name, State, StartMode
```

**Notes:** The script additionally records names not returned by the provider. A missing row is not definitive proof of absence. Service necessity depends on host role and compensating controls; running status does not establish exposure. This is not a complete service inventory; see WIN-SVC-001.

**References:** [Win32_Service](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-service)

## WIN-SVC-012 — Service Security Descriptors

Retrieve the security descriptor of one authorized service for review of service object permissions.

```powershell
$serviceName = 'Spooler' # Replace with the exact service name.
sc.exe sdshow $serviceName
if ($LASTEXITCODE -ne 0) { throw 'Service security descriptor query failed.' }
```

**Notes:** Manual only. Requires appropriate descriptor read access. Output is SDDL and may include account SIDs. Does not calculate effective access or cover executable and registry ACLs. Do not attempt to modify service permissions to test access.

**References:** [Service control commands](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-server-2012-r2-and-2012/cc754599(v=ws.11))

## WIN-SVC-013 — Scheduled Task Security Descriptors

Retrieve owner, group and discretionary ACL for one authorized registered task using the local Task Scheduler API.

```powershell
$taskFolder = '\Microsoft\Windows\Defrag' # Replace with exact folder.
$taskName = 'ScheduledDefrag' # Replace with exact task name.
$scheduler = New-Object -ComObject 'Schedule.Service'
$scheduler.Connect()
$scheduler.GetFolder($taskFolder).GetTask($taskName).GetSecurityDescriptor(7)
```

**Notes:** Manual only. Local Task Scheduler service must already be running. Requires descriptor read access; may require elevation. Flag 7 requests owner, group and DACL, not the SACL. Does not evaluate effective permissions, folder ACLs or action target ACLs. No remote connection or task execution is requested.

**References:** [RegisteredTask.GetSecurityDescriptor](https://learn.microsoft.com/en-us/windows/win32/taskschd/registeredtask-getsecuritydescriptor)

## WIN-SVC-014 — Scheduled Task Runtime Information

Retrieve last and next scheduled execution metadata for one authorized task.

```powershell
Get-ScheduledTaskInfo -TaskPath '\Microsoft\Windows\Defrag\' -TaskName 'ScheduledDefrag' -ErrorAction Stop |
    Select-Object LastRunTime, LastTaskResult, NextRunTime, NumberOfMissedRuns
```

**Notes:** Manual only. Replace task path/name with exact values. LastTaskResult is a native result code; interpret according to the task and scheduler. No task is started. The output does not establish that the task performed its intended security function.

**References:** [Get-ScheduledTaskInfo](https://learn.microsoft.com/en-us/powershell/module/scheduledtasks/get-scheduledtaskinfo)

## WIN-SVC-015 — Scheduled Task Action Configuration

Inspect the actions configured for one authorized task without executing them.

Open Task Scheduler (`taskschd.msc`), navigate to the exact task under Task Scheduler Library, and inspect its **Actions** tab without saving changes. Record the action type and relevant executable path only after redaction. For COM-handler or other action types, document the type and relevant non-secret identifiers without activating them.

**Notes:** Manual only. Action arguments, working directories and identifiers may contain secrets or internal infrastructure details. Do not export task XML or copy raw arguments. Inspect target permissions separately without testing writes. Do not run or modify the task.

**References:** [Task Scheduler schema](https://learn.microsoft.com/en-us/windows/win32/taskschd/task-scheduler-schema)
