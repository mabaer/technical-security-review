# Patch Management

Local evidence only; no update searches, downloads, installations or policy changes. Use native-architecture Windows PowerShell 5.1; see the [Windows README](../README.md). Draft; runtime validation pending. No update inventory is a patch compliance verdict. Registry values are configured policy only, not necessarily effective settings (e.g. MDM, WSUS and version-specific behavior).

Run `./Windows/scripts/patch-management.ps1` for the six default checks; use `-CheckId` to select individual automated checks.

## WIN-PAT-001 — Installed Windows Hotfixes

Retrieve installed hotfix metadata exposed by the local CBS/QFE provider.

```powershell
Get-HotFix -ErrorAction Stop | Select-Object HotFixID, Description, InstalledOn
```

**Notes:** CBS/QFE is not a complete update or software inventory. Missing dates are possible; an absent KB is not proof of missing remediation (e.g. supersedence). No installer account names are retained.

**References:** [Get-HotFix](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/get-hotfix), [Win32_QuickFixEngineering](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-quickfixengineering)

## WIN-PAT-002 — Updates Installed in the Last 90 Days

Filter installed hotfixes with a known installation date to a rolling 90-day period.

```powershell
$cutoff = (Get-Date).AddDays(-90)
$now = Get-Date
Get-HotFix -ErrorAction Stop | Where-Object {
    $_.InstalledOn -is [datetime] -and $_.InstalledOn -ge $cutoff -and $_.InstalledOn -le $now
} | Select-Object HotFixID, Description, InstalledOn
```

**Notes:** Manual only; undated/unparsed records are excluded, not assumed old. This is a view of WIN-PAT-001, not independent evidence of compliance.

**References:** [Get-HotFix](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/get-hotfix)

## WIN-PAT-003 — Automatic Update Policy

Read selected machine Group Policy registry values governing automatic updates and scheduled installation/restarts.

```powershell
.\Windows\scripts\patch-management.ps1 -CheckId WIN-PAT-003
```

**Notes:** Missing DWORDs are recorded explicitly; do not infer disabled updates. MDM and other management systems may differ. The script reads only named values from the native registry view.

**References:** [Windows Update settings](https://learn.microsoft.com/en-us/windows/deployment/update/waas-wu-settings)

## WIN-PAT-004 — Update Source Configuration

Retrieve numeric WSUS selection, per-update-class source and Internet-update restriction policies.

```powershell
.\Windows\scripts\patch-management.ps1 -CheckId WIN-PAT-004
```

**Notes:** Does not collect server URLs or contact a service. Interpret the scan source switch and category settings together; older dual-scan policies are version-dependent. Does not prove actual source or connectivity.

**References:** [Windows Update client policies and WSUS](https://learn.microsoft.com/en-us/windows/deployment/update/wufb-wsus), [Update CSP](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-update)

## WIN-PAT-005 — Pending Restart Indicators

Check for common CBS, Windows Update and pending file rename registry markers.

```powershell
.\Windows\scripts\patch-management.ps1 -CheckId WIN-PAT-005
```

**Notes:** Heuristic only. Presence may be unrelated to patching; absence does not prove no restart is pending. Only marker presence is retrieved, never pending rename paths. Access errors are not treated as absence.

## WIN-PAT-006 — Windows Update History

Review existing update history through Settings > Windows Update > Update history (navigation varies by Windows version); on supported systems review the existing management console history instead.

**Notes:** Manual only. Do not select Check for updates, Retry, Download or Install. The UI can initialize components or generate logs. History includes failures/uninstalls and may be truncated; it is not installed-state evidence. Avoid opening the UI when a strictly passive assessment is required.

**References:** [Windows Update Agent API](https://learn.microsoft.com/en-us/windows/win32/api/_wua/)

## WIN-PAT-007 — Windows Servicing Package Inventory

Retrieve local online-image package metadata using the native DISM PowerShell module.

```powershell
Get-WindowsPackage -Online -ErrorAction Stop |
    Select-Object PackageName, PackageState, ReleaseType, InstallTime
```

**Notes:** Manual only; requires authorized elevation and DISM support. May write servicing logs and initialize servicing components. No packages are installed or removed; avoid if such local side effects are not approved. Does not include every application update.

**References:** [Get-WindowsPackage](https://learn.microsoft.com/en-us/powershell/module/dism/get-windowspackage)

## WIN-PAT-008 — Windows Update Service Status

Inspect runtime and startup states of common update/servicing services.

```powershell
Get-CimInstance -ClassName Win32_Service -Filter "Name='wuauserv' OR Name='BITS' OR Name='UsoSvc' OR Name='WaaSMedicSvc' OR Name='TrustedInstaller'" -ErrorAction Stop |
    Select-Object Name, State, StartMode
```

**Notes:** The script additionally records names not returned. Service availability and trigger-start behavior vary; a stopped service alone does not establish a problem. No service is started.

**References:** [Win32_Service](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-service)

## WIN-PAT-009 — Configured WSUS Endpoints

Read configured intranet update and reporting endpoint values, if present.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -ErrorAction Stop |
    Select-Object WUServer, WUStatusServer, UpdateServiceUrlAlternate
```

**Notes:** Manual only; sensitive internal URLs, potentially including embedded credentials. Inspect locally and redact before retaining or sharing. Do not connect to returned endpoints. Use native architecture. A missing key/value is not a connectivity result. Correlate with WIN-PAT-004.

**References:** [Windows Update settings](https://learn.microsoft.com/en-us/windows/deployment/update/waas-wu-settings)

## WIN-PAT-010 — Update Deferral & Deadline Policies

Read selected machine policy values for quality/feature update deferrals and installation deadlines.

```powershell
.\Windows\scripts\patch-management.ps1 -CheckId WIN-PAT-010
```

**Notes:** Version- and edition-dependent policy names; missing entries do not establish effective defaults. Pause state, MDM arbitration and management-server policy are not fully covered. No update action is initiated.

**References:** [Update CSP](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-update)
