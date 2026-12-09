# System Information

Local configuration and observation only. See the [Windows README](../README.md) for shared prerequisites and evidence handling. Use native-architecture Windows PowerShell 5.1; runtime validation is pending. Protect evidence outside the repository. No installer consistency checks, remote lookups or changes are intended.

Run `./Windows/scripts/system-information.ps1` from the repository root for default checks, or specify `-CheckId` for automated opt-in checks. Manual-only checks are not accepted by the script.

## WIN-SYS-001 — Operating System Version & Boot Time

Retrieve operating system edition, build, architecture and last boot time.

```powershell
Get-CimInstance -ClassName Win32_OperatingSystem |
    Select-Object Caption, Version, BuildNumber, OSArchitecture,
        OperatingSystemSKU, ProductType, LastBootUpTime, InstallDate
```

**Notes:** BuildNumber is the base build, not the cumulative update revision. Fast Startup can affect boot-time interpretation.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-operatingsystem)

## WIN-SYS-002 — Computer & Hardware Information

Retrieve basic host and hardware metadata without serial numbers or current user names.

```powershell
Get-CimInstance -ClassName Win32_ComputerSystem |
    Select-Object Name, Manufacturer, Model, SystemType,
        TotalPhysicalMemory, NumberOfLogicalProcessors
```

**Notes:** Virtual hardware may reflect the hypervisor rather than the physical host.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-computersystem)

## WIN-SYS-003 — Domain Membership & Machine Role

Retrieve local machine membership and role.

```powershell
Get-CimInstance -ClassName Win32_ComputerSystem |
    Select-Object Name, PartOfDomain, Domain, Workgroup, DomainRole
```

**Notes:** Local provider only; does not establish domain connectivity, trust health or Microsoft Entra join state. Domain names are sensitive. DomainRole: 0 standalone workstation, 1 member workstation, 2 standalone server, 3 member server, 4 backup domain controller, 5 primary domain controller (legacy terminology).

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-computersystem)

## WIN-SYS-004 — PowerShell Runtime Information

Identify the current PowerShell runtime and process architecture.

```powershell
$PSVersionTable
[Environment]::Is64BitProcess
[Environment]::Is64BitOperatingSystem
```

**Notes:** This describes the current process, not all installed PowerShell versions.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_automatic_variables)

## WIN-SYS-005 — PowerShell Execution Policy

Retrieve execution policy for all scopes and the effective policy of the current session.

```powershell
Get-ExecutionPolicy -List
Get-ExecutionPolicy
```

**Notes:** Execution policy is not a security boundary or application-control mechanism.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies)

## WIN-SYS-006 — Local Fixed Disk Inventory

Retrieve fixed logical disks, filesystem types and capacity.

```powershell
Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType=3' |
    Select-Object DeviceID, FileSystem, Size, FreeSpace
```

**Notes:** Drive-letter-oriented inventory; not complete for mount-point-only volumes. Does not read file contents or mapped network drives. Encryption is covered separately.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-logicaldisk)

## WIN-SYS-007 — Machine-Wide Installed Applications

Retrieve selected software metadata from both machine uninstall registry views.

```powershell
./Windows/scripts/system-information.ps1 -CheckId WIN-SYS-007
```

**Notes:** Opt-in. Software inventory is sensitive. Named entries only; duplicates possible. Excludes per-user installs, portable applications and MSIX/AppX not registered here. InstallDate may reflect servicing. No uninstall commands or installation paths are collected. Do not query Win32_Product, which can trigger installer consistency checks.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/powershell/scripting/samples/working-with-software-installations)

## WIN-SYS-008 — Running Process Inventory

Retrieve a local snapshot of process names and IDs.

```powershell
Get-Process | Select-Object ProcessName, Id
```

**Notes:** Opt-in. No process command lines, environment, paths, memory or owner information. PIDs can be reused; snapshot is not a historical record.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/get-process)

## WIN-SYS-009 — PATH Configuration

Retrieve PATH values for the machine, current user and current process.

```powershell
[Environment]::GetEnvironmentVariable('Path','Machine')
[Environment]::GetEnvironmentVariable('Path','User')
[Environment]::GetEnvironmentVariable('Path','Process')
```

**Notes:** Opt-in. Paths may contain sensitive names or network locations. No paths are opened or resolved and no other environment variables are collected. PATH ordering alone does not establish exploitable permissions.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_environment_variables)

## WIN-SYS-010 — Present Plug and Play Devices

Retrieve currently present Plug and Play devices.

```powershell
Get-PnpDevice -PresentOnly | Select-Object Class, FriendlyName, Status
```

**Notes:** Opt-in. Device names may be sensitive; instance IDs and serial numbers are omitted. Presence does not establish device-control policy or historical USB activity.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/powershell/module/pnpdevice/get-pnpdevice)

## WIN-SYS-011 — Machine Inactivity Lock Policy

Retrieve the machine inactivity lock policy in seconds.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name InactivityTimeoutSecs
```

**Notes:** A missing setting is not the same as zero. Zero disables this specific policy; other locking mechanisms may apply. Configuration only, not a behavioral test.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/windows/security/threat-protection/security-policy-settings/interactive-logon-machine-inactivity-limit)

## WIN-SYS-012 — Current User Screen Saver Policy

Retrieve policy and preference values for screen saver activation, timeout and password protection.

```powershell
Get-ItemProperty -LiteralPath 'HKCU:\Software\Policies\Microsoft\Windows\Control Panel\Desktop' |
    Select-Object ScreenSaveActive, ScreenSaveTimeOut, ScreenSaverIsSecure
Get-ItemProperty -LiteralPath 'HKCU:\Control Panel\Desktop' |
    Select-Object ScreenSaveActive, ScreenSaveTimeOut, ScreenSaverIsSecure
```

**Notes:** Opt-in. HKCU is the executing identity, which may not be the interactive user. Policy and preferences are distinct; absent values do not prove disabled settings or effective lock behavior.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-admx-controlpaneldisplay)

## WIN-SYS-013 — Password on Resume Policy

Review AC and DC password-on-wake policy and the active power scheme.

```powershell
$path = 'HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\0e796bdb-100d-47d6-a2d5-f7d2daa51f51'
Get-ItemProperty -LiteralPath $path | Select-Object ACSettingIndex, DCSettingIndex
powercfg.exe /query SCHEME_CURRENT
```

**Notes:** Manual only. Review the password-on-wake setting (CONSOLELOCK) where exposed by the active scheme; some settings are hidden or unsupported. Inspect configured policy separately. No power settings are changed.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/windows-hardware/customize/power-settings/no-subgroup-settings-prompt-for-password-on-resume)

## WIN-SYS-014 — Current Execution Identity

Retrieve the current security token identity, group membership and privileges.

```powershell
whoami.exe /all
```

**Notes:** Manual only. Sensitive identities, SIDs, group memberships and privileges. Describes the current token, not all users or effective access to a particular resource.

**References:** [Microsoft documentation](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/whoami)
