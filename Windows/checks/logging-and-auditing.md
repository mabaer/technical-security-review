# Logging and Auditing

Local configuration and observation only. See the [Windows README](../README.md) for shared prerequisites and evidence handling. Run from native-architecture Windows PowerShell 5.1; runtime validation is pending. No audit policy changes, service starts, event message exports or network probes are performed. Existing logging policies may record the assessment. Missing registry values are not proof that a control is disabled.

## WIN-LOG-001 — Advanced Audit Policy

Retrieve the local system audit policy for all categories and subcategories.

```powershell
auditpol.exe /get /category:* /r
if ($LASTEXITCODE -ne 0) { throw "auditpol failed: $LASTEXITCODE" }
```

**Notes:** Authorized elevation or audit-policy read permissions may be required. The report is localized; automation preserves native CSV text without assuming English column names. System policy only; per-user audit policy and event delivery are separate.

**References:** [auditpol get](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/auditpol-get)

## WIN-LOG-002 — Audit Policy Subcategory Override

Retrieve the registry setting controlling whether advanced audit subcategories override legacy category policy.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -ErrorAction Stop |
    Select-Object SCENoApplyLegacyAuditPolicy
```

**Notes:** A value of 1 enables the override. An absent value is not proof of effective policy; compare WIN-LOG-001.

**References:** [Audit subcategory override](https://learn.microsoft.com/en-us/windows/security/threat-protection/security-policy-settings/audit-force-audit-policy-subcategory-settings-to-override), [Windows baseline registry reference](https://learn.microsoft.com/en-us/azure/osconfig/server2025machineconfigdoc)

## WIN-LOG-003 — Core Event Log Configuration & Retention

Retrieve local Security, System and Application channel status, size limits, retention modes and record counts.

```powershell
$logs = @(
    'Security',
    'System',
    'Application'
)
foreach ($log in $logs) {
    Get-WinEvent -ListLog $log -ErrorAction Continue |
        Select-Object LogName, IsEnabled, LogMode, MaximumSizeInBytes, RecordCount, LogType
}
```

**Notes:** Security log access may require elevated privileges or delegated rights. LogMode is a retention behavior, not a retention period in days. Record count alone does not establish monitoring coverage. No event records are read.

**References:** [Get-WinEvent](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.diagnostics/get-winevent?view=powershell-5.1)

## WIN-LOG-004 — Security-Relevant Operational Channels

Inspect selected PowerShell, Defender, Task Scheduler, WMI, WinRM, WEF and Sysmon channels.

```powershell
$logs = @(
    'Microsoft-Windows-PowerShell/Operational',
    'PowerShellCore/Operational',
    'Windows PowerShell',
    'Microsoft-Windows-Windows Defender/Operational',
    'Microsoft-Windows-TaskScheduler/Operational',
    'Microsoft-Windows-WMI-Activity/Operational',
    'Microsoft-Windows-WinRM/Operational',
    'Microsoft-Windows-Eventlog-ForwardingPlugin/Operational',
    'ForwardedEvents',
    'Microsoft-Windows-Sysmon/Operational'
)
foreach ($log in $logs) {
    Get-WinEvent -ListLog $log -ErrorAction Continue |
        Select-Object LogName, IsEnabled, LogMode, MaximumSizeInBytes, RecordCount, LogType
}
```

**Notes:** Opt-in. Some channels are optional or role/version-dependent; missing channels and access failures must not be interpreted as disabled logging. This is a fixed list, not an exhaustive inventory; no event records are read.

**References:** [Get-WinEvent](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.diagnostics/get-winevent?view=powershell-5.1)

## WIN-LOG-005 — PowerShell Script Block Logging

Retrieve Windows PowerShell script block and invocation logging policy for the machine and current user.

```powershell
foreach ($path in @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging', 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging')) {
    Get-ItemProperty -LiteralPath $path -ErrorAction Continue |
        Select-Object PSPath, EnableScriptBlockLogging, EnableScriptBlockInvocationLogging
}
```

**Notes:** Policy evidence only. HKCU is the executing user, not all users. Machine policy takes precedence where applicable. PowerShell 7 requires separate review (WIN-LOG-014).

**References:** [Windows PowerShell policy](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-windowspowershell), [PowerShell administrative policy](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-admx-powershellexecutionpolicy)

## WIN-LOG-006 — PowerShell Module Logging

Retrieve Windows PowerShell module logging policy and configured module selectors for the machine and current user.

```powershell
foreach ($path in @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging', 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging')) {
    Get-ItemProperty -LiteralPath $path -ErrorAction Continue |
        Select-Object PSPath, EnableModuleLogging
}
foreach ($path in @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging\ModuleNames', 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging\ModuleNames')) {
    Get-ItemProperty -LiteralPath $path -ErrorAction Continue
}
```

**Notes:** Policy evidence only; module selectors can reveal internal names. HKCU is the executing user. Runtime/session settings can differ; PowerShell 7 is separate.

**References:** [Windows PowerShell policy](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-windowspowershell), [PowerShell administrative policy](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-admx-powershellexecutionpolicy)

## WIN-LOG-007 — PowerShell Transcription

Retrieve Windows PowerShell transcription policy, invocation headers and configured output directory.

```powershell
foreach ($path in @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\Transcription', 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\Transcription')) {
    Get-ItemProperty -LiteralPath $path -ErrorAction Continue |
        Select-Object PSPath, EnableTranscripting, EnableInvocationHeader, OutputDirectory
}
```

**Notes:** Opt-in. OutputDirectory can reveal internal paths or shares. No transcript files are accessed, and the script does not start transcription. Existing logging policies may record the assessment itself. HKCU is the executing user; PowerShell 7 is separate.

**References:** [Windows PowerShell policy](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-windowspowershell), [PowerShell administrative policy](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-admx-powershellexecutionpolicy)

## WIN-LOG-008 — Process Creation Command Line Auditing

Retrieve the machine policy controlling command line inclusion in process creation audit events.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit' -ErrorAction Stop |
    Select-Object ProcessCreationIncludeCmdLine_Enabled
```

**Notes:** Review together with the Audit Process Creation subcategory in WIN-LOG-001. A configured value does not establish that event 4688 is generated. Command lines can contain secrets; this check does not read them.

**References:** [Command line process auditing](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/component-updates/command-line-process-auditing), [Audit policy registry mapping](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-admx-auditsettings)

## WIN-LOG-009 — Windows Event Forwarding Configuration

Retrieve local source-initiated WEF subscription manager policy entries.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\EventLog\EventForwarding\SubscriptionManager' -ErrorAction Stop
```

**Notes:** Opt-in. Values may expose internal collector URLs and certificate thumbprints. No network request is made by this query. An absent key does not exclude collector-initiated subscriptions or third-party forwarders; configured destinations do not prove delivery.

**References:** [WEF subscription manager registry path](https://learn.microsoft.com/en-us/troubleshoot/windows-server/admin-development/configure-eventlog-forwarding-performance), [Source-initiated subscriptions](https://learn.microsoft.com/en-us/windows/win32/wec/setting-up-a-source-initiated-subscription)

## WIN-LOG-010 — Event Logging & Forwarding Services

Retrieve state and startup mode for the Windows Event Log, WinRM and Windows Event Collector services.

```powershell
Get-CimInstance -ClassName Win32_Service -Filter "Name='EventLog' OR Name='WinRM' OR Name='Wecsvc'" -ErrorAction Stop |
    Select-Object Name, State, StartMode
```

**Notes:** A service can be stopped or absent on systems that do not use that role. A running service does not prove forwarding or ingestion. No services are started.

**References:** [Windows Event Forwarding](https://learn.microsoft.com/en-us/windows/security/operating-system-security/device-management/use-windows-event-forwarding-to-assist-in-intrusion-detection)

## WIN-LOG-011 — Sysmon Service & Event Channel

Inspect common Sysmon service names and the standard Sysmon operational event channel.

```powershell
Get-CimInstance -ClassName Win32_Service -Filter "Name='Sysmon' OR Name='Sysmon64'" -ErrorAction Stop |
    Select-Object Name, State, StartMode
Get-WinEvent -ListLog 'Microsoft-Windows-Sysmon/Operational' -ErrorAction Continue |
    Select-Object LogName, IsEnabled, LogMode, MaximumSizeInBytes, RecordCount, LogType
```

**Notes:** Common service names only; customized names may be missed. Missing service matches or an unavailable channel do not prove Sysmon is absent. This does not inspect the driver, ruleset, event payloads or downstream ingestion. No Sysmon executable is invoked.

**References:** [Sysmon](https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon), [Get-WinEvent](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.diagnostics/get-winevent?view=powershell-5.1)

## WIN-LOG-012 — Windows Event Collector Subscriptions

Inspect configured subscriptions and their runtime status on an authorized local collector.

```powershell
# Run only on a collector where Wecsvc is already running.
Get-Service -Name Wecsvc -ErrorAction Stop
# Continue only if Status is Running.
wecutil.exe es
# Replace the placeholder with a subscription ID returned above.
wecutil.exe gs '<SubscriptionId>'
wecutil.exe gr '<SubscriptionId>'
```

**Notes:** Manual only. Do not initialize the collector or start its service. Subscription definitions and status can contain source identities, queries and internal infrastructure details. Check each native exit code and stop on failure. Runtime status is not proof of SIEM ingestion.

**References:** [wecutil](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/wecutil)

## WIN-LOG-013 — Observed Security Event Metadata

Inspect a bounded sample of existing process creation audit event metadata without displaying event messages or payload fields.

```powershell
Get-WinEvent -FilterHashtable @{
    LogName = 'Security'
    Id = 4688
    StartTime = (Get-Date).AddHours(-24)
} -MaxEvents 10 -ErrorAction Stop |
    Select-Object Id, TimeCreated, ProviderName, RecordId
```

**Notes:** Manual only. Requires authorized Security log access. Adjust the time window or event ID for a specific check. No match is not proof that auditing is disabled; consider activity, rollover and access. The query reads existing records but outputs metadata only. Do not generate test events or export messages.

**References:** [Get-WinEvent](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.diagnostics/get-winevent?view=powershell-5.1), [Event 4688](https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/event-4688)

## WIN-LOG-014 — PowerShell 7 Logging Configuration

Review PowerShell Core logging policies and applicable configuration files separately from Windows PowerShell 5.1.

```text
Run in the PowerShell 7 installation being assessed.
Inspect $PSHOME\powershell.config.json and the current user's
powershell.config.json under the PowerShell user configuration directory
(see the reference for locating it).
Review PowerShellPolicies: ScriptBlockLogging, ModuleLogging,
Transcription and applicable protected event logging settings.
Review Computer/User Configuration > Administrative Templates > PowerShell Core,
including any "Use Windows PowerShell Policy setting" options.
```

**Notes:** Manual only. Review only the relevant policy fields; do not dump whole configuration files or transcript content. Group Policy can override JSON configuration; current-user evidence applies only to that user. Check the relevant PowerShellCore/Operational channel separately.

**References:** [PowerShell configuration](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_powershell_config), [PowerShell Group Policy](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_group_policy_settings)
