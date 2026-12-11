# Security Configuration

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Menus and parameter availability vary by release and kernel. If a display-only path is unavailable, stop and record the limitation; never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, run tests, create jobs, install reports, enable GUI scripting or change settings as part of these procedures. Normal transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary profile dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only.

## SAPABAP-CFG-001 — Active Profile Parameter Evidence

Inspect the effective value and metadata of a selected security-related profile parameter.

```text
RZ11 -> enter rdisp/gui_auto_logout -> Display
Record the parameter name, current value and instance context.
Record the default/profile values, parameter documentation, dynamic-change capability
and source information only where the release exposes them.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. This is a reusable evidence procedure; repeat only for named parameters in authorized checks. Dynamic-change capability is not evidence that a parameter was dynamically changed. RZ11 may display a resolved value that differs from saved profile entries. No wildcard searches or unrestricted parameter listings.

**References:** [Working with transaction RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html), [Checking active instance parameters](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/2e900a509ece466ce10000000a423f68.html)

## SAPABAP-CFG-002 — SAP GUI Idle Session Timeout

Review automatic logoff configuration for inactive SAP GUI sessions.

```text
RZ11 -> rdisp/gui_auto_logout -> Display
Record current value (seconds), instance and default/profile information if shown.
Do not change the setting or wait for a session to expire as a test.
```

**Notes:** Manual-only. Instance scope. Zero denotes no automatic idle logoff through this parameter. It does not describe HTTP/Fiori, RFC, SSO or every frontend session timeout. Correlate with business requirements and other layers; do not assign a verdict.

**References:** [Profile parameters for logon and password](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/f7dd32926c1c4fcf889a4303d833a22b/4ac3f18f8c352470e10000000a42189c.html), [Logging off inactive users](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/526717e0439b11d1896f0000e8322d00.html?version=202210.latest)

## SAPABAP-CFG-003 — Authorization Check Indicator Configuration

Review whether configured transaction-specific authorization check indicators can take effect.

```text
RZ11 -> auth/no_check_in_some_cases -> Display
Record the current value and release-specific documentation.
Refer detailed transaction/object indicator inspection to Authorization Management.
```

**Notes:** Manual-only. Instance scope. SAP documents Y as enabling the SU24/SU25 check-indicator mechanism; do not interpret this as a universal authorization bypass or a general switch to disable all checks. Actual indicators and application logic must be assessed separately. Do not run SU25 initialization or change check indicators.

**References:** [Authorization checks](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4ca0ac7a68243b9ee10000000a42189b.html), [Working with transaction RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-CFG-004 — Indirect Transaction Call Authorization Settings

Inspect the profile setting relevant to authorization checks for legacy indirect transaction calls.

```text
RZ11 -> auth/check/calltransaction -> Display
Record current value, instance and release-specific parameter documentation.
Do not execute called transactions or change SE97 settings.
```

**Notes:** Manual-only. Instance scope. Interpret the value with the installed kernel and ABAP release. Explicit WITH/WITHOUT AUTHORITY-CHECK additions and legacy SE97 settings are separate evidence; application-level checks remain relevant. No test calls or code execution.

**References:** [Authorization checks in own developments](https://help.sap.com/saphelp_snc700_ehp04/helpdata/en/52/67167f439b11d1896f0000e8322d00/content.htm), [CALL TRANSACTION authorization check](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/call-transaction-authority-check), [Working with transaction RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-CFG-005 — SAP GUI Scripting Server Policy

Review server-side controls governing SAP GUI scripting.

```text
RZ11 -> display each parameter separately:
sapgui/user_scripting
sapgui/user_scripting_per_user
sapgui/user_scripting_set_readonly
sapgui/user_scripting_disable_recording
Record current values, availability and instance.
Do not enable scripting or record/play back any script.
```

**Notes:** Manual-only. Instance scope. Interpret combinations using documentation for the installed GUI/kernel. Read-only and per-user settings can interact differently across versions. Disabling recording is not the same as disabling playback. Frontend policy and user authorizations are separate evidence; server settings alone do not prove scripting access.

**References:** [Security for SAP GUI Scripting](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/1e4f30c2cbfd4ba5bc7f5d56f3ca5117/4938dea6c657200be10000000a42189c.html), [Server-side scripting mode combinations](https://help.sap.com/docs/sap_gui_for_windows/1f190e2f59db43e192cba638ea29870b/76d8d2b932ce4e71b91c313d818a51f2.html), [Working with transaction RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-CFG-006 — Persisted Profile Configuration Review

Compare selected saved profile entries with effective runtime values using existing display access.

```text
RZ10 -> select the approved DEFAULT or instance profile and existing version
Choose Extended maintenance -> Display (only if an explicit display action is available).
Record profile/version and only these parameter entries if present:
  rdisp/gui_auto_logout
  auth/no_check_in_some_cases
  auth/check/calltransaction
  sapgui/user_scripting
Compare with corresponding RZ11 observations on the approved instance.
Exit without saving, importing, copying, checking or activating profiles.
```

**Notes:** Manual-only. System / Instance scope. RZ10 works with stored profile versions; these may differ from filesystem profiles, selected startup profiles and current values. Missing entries may indicate inheritance or defaults. Do not capture other parameters shown on screen. If display-only access cannot be assured, request a redacted existing extract from the profile owner instead.

**References:** [Changing and activating profile parameters](https://help.sap.com/docs/ABAP_PLATFORM_NEW/d528eef3dca14679bcb47b069aa17a9d/87af0d50a40af26be10000000a423f68.html), [Changing profile files](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/c1bf434761a8493381631db50e41a3bb.html?version=202310.000), [Profile database and file correspondence](https://help.sap.com/saphelp_snc700_ehp04/helpdata/en/5d/8d7ab1f3994f09a1e7d4cabaa2c477/content.htm)

## SAPABAP-CFG-007 — Security Parameter Consistency Across Approved Instances

Compare existing parameter evidence for the approved application servers without opening additional connections.

```text
Gather already collected, authorized RZ11 evidence for each approved instance.
Compare same-name values for rdisp/gui_auto_logout,
auth/no_check_in_some_cases, auth/check/calltransaction and sapgui/user_scripting.
Record instance, UTC observation time, reported values and unavailable fields.
Note differences and documented intended instance-specific overrides.
```

**Notes:** Manual-only. System / Instance scope. No automatic iteration, remote logon or new session is part of this check. If some instances lack evidence, record partial coverage. A difference is an observation, not proof of misconfiguration; collection times and approved roles may differ.

**References:** [Checking active instance parameters](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/2e900a509ece466ce10000000a423f68.html), [Working with transaction RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-CFG-008 — Global System Changeability Review

Inspect the global repository changeability setting without entering change or setup workflows.

```text
SE06 -> System Change Option
Use only an explicitly available display-only path under display permissions.
Record the global changeability setting and approved system role (DEV/QAS/PRD or local equivalent).
If the release does not provide a safe display-only path, use an existing
approved configuration extract from the CTS owner instead.
Exit without saving or executing any setup function.
```

**Notes:** Manual-only. System scope. The global setting is distinct from client-specific SCC4 settings, component and namespace settings, and transport authorizations. A modifiable development system may be expected. Do not initialize CTS, change the global setting or open SCC4 maintenance in this check. Detailed transport and client security checks follow in separate domains.

**References:** [Setting the system change option](https://help.sap.com/docs/ABAP_PLATFORM_NEW/46a2cfc13d25463b8b9a3d2a3c3ba0d9/5738de9b4eb711d182bf0000e829fbfe.html), [System and client changeability](https://help.sap.com/docs/SUPPORT_CONTENT/abap/3353523685.html?locale=en-US)
