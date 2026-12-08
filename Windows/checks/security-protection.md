# Security Protection

Local configuration and observation only. See the [Windows README](../README.md) for shared prerequisites and evidence handling. Run from native-architecture Windows PowerShell 5.1; runtime validation is pending. Defender-specific commands require the local Defender provider and may require authorized elevation. No scans, policy changes, test detections, service starts or network probes are performed. Protect evidence and interpret missing fields as unknown.

## WIN-PRO-001 — Registered Antivirus Products

Review antivirus providers registered with Windows Security on supported client systems.

```powershell
# On a Windows client, optional best-effort registration inventory:
Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction Stop |
    Select-Object displayName
```

**Notes:** Manual only. Alternatively, open Windows Security > Settings > Manage providers (where available). The SecurityCenter2 WMI class is a best-effort client interface, not a supported universal antivirus inventory contract. Do not decode its undocumented productState field. On Windows Server or where registration is unavailable, use authorized vendor inventory/management tools; registration alone does not establish health or EDR coverage.

**References:** [Defender compatibility](https://learn.microsoft.com/en-us/defender-endpoint/microsoft-defender-antivirus-compatibility), [Windows Security Center API platform support](https://learn.microsoft.com/en-us/windows/win32/api/wscapi/nf-wscapi-wscgetsecurityproviderhealth)

## WIN-PRO-002 — Microsoft Defender Antivirus Status

Retrieve reported antivirus operating mode and protection status.

```powershell
Get-MpComputerStatus -ErrorAction Stop |
    Select-Object AMRunningMode, AMServiceEnabled, AntivirusEnabled,
        AntispywareEnabled, RealTimeProtectionEnabled, BehaviorMonitorEnabled,
        IoavProtectionEnabled, OnAccessProtectionEnabled, NISEnabled
```

**Notes:** Passive mode and EDR in block mode are distinct from normal active antivirus operation. A missing provider or field is not evidence that antivirus is disabled. See WIN-PRO-001 for other providers. Elevated rights may be needed.

**References:** [Get-MpComputerStatus](https://learn.microsoft.com/en-us/powershell/module/defender/get-mpcomputerstatus), [Defender operating modes](https://learn.microsoft.com/en-us/defender-endpoint/microsoft-defender-antivirus-compatibility)

## WIN-PRO-003 — Real-Time & Behavior Monitoring Preferences

Retrieve Defender preferences for real-time, behavior and related monitoring.

```powershell
Get-MpPreference -ErrorAction Stop |
    Select-Object DisableRealtimeMonitoring, DisableBehaviorMonitoring, DisableIOAVProtection,
        DisableOnAccessProtection, DisableScriptScanning, DisableIntrusionPreventionSystem
```

**Notes:** These are negative-polarity preference names: do not interpret true as enabled protection. Preferences alone do not prove runtime state; compare WIN-PRO-002.

**References:** [Get-MpPreference](https://learn.microsoft.com/en-us/powershell/module/defender/get-mppreference), [Defender preference reference](https://learn.microsoft.com/en-us/powershell/module/defender/set-mppreference)

## WIN-PRO-004 — Antivirus Signatures & Scan Status

Retrieve reported engine, platform, security intelligence versions and last quick/full scan timestamps.

```powershell
Get-MpComputerStatus -ErrorAction Stop |
    Select-Object AMEngineVersion, AMProductVersion, AntivirusSignatureVersion,
        AntivirusSignatureLastUpdated, AntivirusSignatureAge, NISSignatureVersion,
        NISSignatureLastUpdated, QuickScanEndTime, FullScanEndTime
```

**Notes:** No scans or updates are initiated. Missing timestamps, provider sentinel values and signature ages require interpretation in the context of product mode and update policy.

**References:** [Get-MpComputerStatus](https://learn.microsoft.com/en-us/powershell/module/defender/get-mpcomputerstatus)

## WIN-PRO-005 — Tamper Protection

Retrieve the reported tamper protection state and source, where exposed.

```powershell
Get-MpComputerStatus -ErrorAction Stop |
    Select-Object IsTamperProtected, TamperProtectionSource
```

**Notes:** Version and management dependent; a missing field is unknown, not false. This does not test whether a change would be blocked.

**References:** [Get-MpComputerStatus](https://learn.microsoft.com/en-us/powershell/module/defender/get-mpcomputerstatus), [Tamper protection](https://learn.microsoft.com/en-us/defender-endpoint/prevent-changes-to-security-settings-with-tamper-protection)

## WIN-PRO-006 — Defender Antivirus Exclusions

Retrieve locally visible custom antivirus exclusion preferences.

```powershell
Get-MpPreference -ErrorAction Stop |
    Select-Object ExclusionPath, ExclusionExtension, ExclusionProcess,
        ExclusionIpAddress, DisableAutoExclusions
```

**Notes:** Opt-in. Authorized elevation may be required. Paths, processes and addresses are sensitive. Some exclusions can be hidden from local administrators; automatic, contextual and centrally managed exclusions may not be fully represented. Empty or null lists do not establish that no exclusions are enforced. Do not bypass visibility restrictions; corroborate through authorized management tools.

**References:** [Custom exclusions](https://learn.microsoft.com/en-us/defender-endpoint/configure-exclusions-microsoft-defender-antivirus), [Defender CSP / HideExclusionsFromLocalAdmins](https://learn.microsoft.com/en-us/windows/client-management/mdm/defender-csp)

## WIN-PRO-007 — Attack Surface Reduction Rules

Retrieve locally reported ASR rule IDs and their corresponding configured actions.

```powershell
$p = Get-MpPreference -ErrorAction Stop
$ids = @($p.AttackSurfaceReductionRules_Ids)
$actions = @($p.AttackSurfaceReductionRules_Actions)
if ($null -eq $p.AttackSurfaceReductionRules_Ids -or $null -eq $p.AttackSurfaceReductionRules_Actions) {
    throw 'ASR rule/action values are unavailable or null; no pairs inferred.'
}
if ($ids.Count -ne $actions.Count -or $null -in $ids -or $null -in $actions) {
    throw 'ASR rule/action arrays contain null entries or have different lengths.'
}
for ($i = 0; $i -lt $ids.Count; $i++) {
    [pscustomobject]@{ RuleId = $ids[$i]; Action = $actions[$i] }
}
```

**Notes:** Actions are provider values, not security verdicts. Unlisted rules must not be assumed disabled. A zero-row result is not proof no policies exist. This check does not retrieve ASR exclusions or verify rule execution. Use the script for explicit missing-field/empty-list diagnostics.

**References:** [ASR configuration](https://learn.microsoft.com/en-us/defender-endpoint/attack-surface-reduction-rules-configure), [ASR rule reference](https://learn.microsoft.com/en-us/defender-endpoint/attack-surface-reduction-rules-reference)

## WIN-PRO-008 — Controlled Folder Access

Retrieve the configured Controlled Folder Access mode.

```powershell
Get-MpPreference -ErrorAction Stop |
    Select-Object EnableControlledFolderAccess
```

**Notes:** Mode only; does not collect allowed application paths or protected folder names, nor test enforcement. Availability varies by platform and Defender version.

**References:** [Defender preference reference](https://learn.microsoft.com/en-us/powershell/module/defender/set-mppreference)

## WIN-PRO-009 — Network Protection

Retrieve the configured Defender Network Protection mode.

```powershell
Get-MpPreference -ErrorAction Stop |
    Select-Object EnableNetworkProtection
```

**Notes:** Mode only; supported features and prerequisites differ between client and server platforms. Does not generate any test network traffic.

**References:** [Defender preference reference](https://learn.microsoft.com/en-us/powershell/module/defender/set-mppreference)

## WIN-PRO-010 — Cloud-Delivered Protection

Retrieve Defender cloud reporting, sample submission and cloud blocking preferences.

```powershell
Get-MpPreference -ErrorAction Stop |
    Select-Object MAPSReporting, SubmitSamplesConsent, CloudBlockLevel,
        CloudExtendedTimeout, DisableBlockAtFirstSeen
```

**Notes:** Configuration only. Does not upload samples, verify connectivity or initiate cloud lookups. Interpret sample submission in the context of organizational privacy requirements.

**References:** [Defender preference reference](https://learn.microsoft.com/en-us/powershell/module/defender/set-mppreference)

## WIN-PRO-011 — Defender for Endpoint Sensor & Onboarding

Retrieve local Sense service state and the locally reported onboarding status.

```powershell
Get-CimInstance -ClassName Win32_Service -Filter "Name='Sense'" -ErrorAction Stop |
    Select-Object Name, State, StartMode
Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows Advanced Threat Protection\Status' -Name OnboardingState -ErrorAction Stop |
    Select-Object OnboardingState
```

**Notes:** Local indicators only. Missing service or registry value is not proof of missing EDR; other vendors or older deployments may differ. No tenant identifiers, onboarding blobs or connectivity tests are collected. Confirm sensor health and telemetry in the authorized management portal separately.

**References:** [MDE onboarding troubleshooting](https://learn.microsoft.com/en-us/defender-endpoint/troubleshoot-onboarding), [MDE device inventory](https://learn.microsoft.com/en-us/defender-endpoint/device-inventory-field-reference)

## WIN-PRO-012 — App Control for Business Enforcement

Retrieve aggregate kernel-mode and user-mode code integrity policy enforcement status.

```powershell
Get-CimInstance -Namespace 'root\Microsoft\Windows\DeviceGuard' -ClassName Win32_DeviceGuard -ErrorAction Stop |
    Select-Object CodeIntegrityPolicyEnforcementStatus, UsermodeCodeIntegrityPolicyEnforcementStatus
```

**Notes:** Provider and fields are version-dependent. Microsoft documents 0 = off, 1 = audit and 2 = enforced for these status fields. Aggregate state is not a list of policies or proof of coverage for every application. Compare WIN-PRO-013 for policy inventory.

**References:** [Device Guard runtime status](https://learn.microsoft.com/en-us/windows/security/hardware-security/enable-virtualization-based-protection-of-code-integrity)

## WIN-PRO-013 — App Control Policy Inventory

List App Control for Business policies using the native policy management utility in listing mode.

```powershell
CiTool.exe -lp -json
if ($LASTEXITCODE -ne 0) { throw "CiTool failed: $LASTEXITCODE" }
```

**Notes:** Manual only. Requires a supported Windows version with CiTool and appropriate permissions. Policy inventory can contain internal names and identifiers. Use only the list operation; do not use update, remove or refresh operations. On unsupported platforms consult authorized deployment records.

**References:** [CiTool commands](https://learn.microsoft.com/en-us/windows/security/application-security/application-control/app-control-for-business/operations/citool-commands)

## WIN-PRO-014 — AppLocker Policy & Service Status

Review AppLocker effective Group Policy and Application Identity service status.

```powershell
Get-CimInstance -ClassName Win32_Service -Filter "Name='AppIDSvc'" -ErrorAction Stop |
    Select-Object Name, State, StartMode
Get-AppLockerPolicy -Effective -Xml -ErrorAction Stop
```

**Notes:** Manual only. Policy XML may contain sensitive application paths, identities and rule details. Get-AppLockerPolicy does not understand AppLocker CSP policies, so the result may be incorrect for MDM-managed devices; consult authorized MDM configuration separately. Service state and rule inventory do not prove enforcement. Do not start the service or test execution.

**References:** [Get-AppLockerPolicy](https://learn.microsoft.com/en-us/powershell/module/applocker/get-applockerpolicy)

## WIN-PRO-015 — System-Wide Exploit Protection

Review configured system-wide exploit mitigation settings.

```powershell
Get-ProcessMitigation -System -ErrorAction Stop
```

**Notes:** Manual only. System defaults are not necessarily the effective mitigations of individual processes; per-application overrides require a separately scoped review. No mitigation changes or process execution tests.

**References:** [Exploit protection](https://learn.microsoft.com/en-us/defender-endpoint/enable-exploit-protection)
