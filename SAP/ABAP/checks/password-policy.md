# Password Policy

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Menus and parameter availability vary by release and kernel. If a display-only path is unavailable, stop and record the limitation; never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, run tests, create jobs, install reports, enable GUI scripting or change settings as part of these procedures. Normal transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary profile dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only.

## SAPABAP-PWD-001 — Password Length and Character Requirements

Inspect the default password composition requirements.

```text
RZ11 -> display each parameter separately:
login/min_password_lng
login/min_password_digits
login/min_password_letters
login/min_password_lowercase
login/min_password_uppercase
login/min_password_specials
Record current values, units (where applicable), availability and instance.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. Record unavailable parameters rather than substituting defaults. Effective requirements depend on assigned security policies, compatibility mode and release. Do not generate or test passwords.

**References:** [SAP logon and password profile parameters (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/f7dd32926c1c4fcf889a4303d833a22b/4ac3f18f8c352470e10000000a42189c.html), [Parameters replaced by security policies](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e815bb97839a4d83be6c4fca48ee5777/fb856430315d4769ac045e03d0670300.html)

## SAPABAP-PWD-002 — Password History and Change Restrictions

Review password reuse and user-initiated password change restrictions.

```text
RZ11 -> display each parameter separately:
login/password_history_size
login/min_password_diff
login/password_change_waittime
Record current values, units (where applicable), availability and instance.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. History, difference and waiting time are distinct controls. Administrator resets may not follow the same history rules as user changes. Record documented units and policy overrides; do not inspect history contents or perform resets.

**References:** [SAP logon and password profile parameters (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/f7dd32926c1c4fcf889a4303d833a22b/4ac3f18f8c352470e10000000a42189c.html), [Security policy attributes](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/c6e6d078ab99452db94ed7b3b7bbcccf/e9c15fb4c06340558898fda99d98cb0d.html), [Password rules](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/4ac3efb58c352470e10000000a42189c.html?locale=en-US)

## SAPABAP-PWD-003 — Password Expiration and Policy Compliance

Review periodic password change and compliance-check defaults.

```text
RZ11 -> display each parameter separately:
login/password_expiration_time
login/password_compliance_to_current_policy
Record current values, units (where applicable), availability and instance.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. A zero expiration interval disables periodic expiration through that parameter; it does not establish that all passwords are usable indefinitely. User types, policy assignments, initial password handling and SSO can affect behavior. Record evidence without assigning a universal password rotation verdict.

**References:** [SAP logon and password profile parameters (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/f7dd32926c1c4fcf889a4303d833a22b/4ac3f18f8c352470e10000000a42189c.html), [Parameters replaced by security policies](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e815bb97839a4d83be6c4fca48ee5777/fb856430315d4769ac045e03d0670300.html)

## SAPABAP-PWD-004 — Initial and Productive Password Idle Validity

Inspect validity periods for unused initial and productive passwords.

```text
RZ11 -> display each parameter separately:
login/password_max_idle_initial
login/password_max_idle_productive
Record current values, units (where applicable), availability and instance.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. Distinguish unused initial credentials from productive passwords and ordinary account expiration. Zero generally disables the corresponding idle check; confirm installed-release semantics. User-specific policy may override these defaults.

**References:** [SAP logon and password profile parameters (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/f7dd32926c1c4fcf889a4303d833a22b/4ac3f18f8c352470e10000000a42189c.html), [Security policy attributes](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/c6e6d078ab99452db94ed7b3b7bbcccf/e9c15fb4c06340558898fda99d98cb0d.html)

## SAPABAP-PWD-005 — Failed Password Logon Lock and Unlock Policy

Inspect the password failure threshold and automatic lock expiration.

```text
RZ11 -> display each parameter separately:
login/fails_to_user_lock
login/failed_user_auto_unlock
Record current values, units (where applicable), availability and instance.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. Automatic unlocking relates to locks caused by incorrect password attempts, not all administrator locks. The installed policy may specify a different threshold or lock behavior. Do not trigger a lock, unlock a user or reset a failure counter.

**References:** [SAP logon and password profile parameters (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/f7dd32926c1c4fcf889a4303d833a22b/4ac3f18f8c352470e10000000a42189c.html), [Security policy attributes](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/c6e6d078ab99452db94ed7b3b7bbcccf/e9c15fb4c06340558898fda99d98cb0d.html)

## SAPABAP-PWD-006 — Password Hash Algorithm and Legacy Compatibility

Review configured password verifier generation and compatibility behavior.

```text
RZ11 -> display each parameter separately:
login/password_hash_algorithm
login/password_downwards_compatibility
Record current values, units (where applicable), availability and instance.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. Interpret the algorithm specification using the installed kernel and SAP documentation (including SAP Note 991968 when available). Compatibility mode can affect generation and acceptance of older formats. Current settings do not establish the format of previously stored verifiers. Do not inspect USR02, password history tables or any verifier values.

**References:** [SAP logon and password profile parameters (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/f7dd32926c1c4fcf889a4303d833a22b/4ac3f18f8c352470e10000000a42189c.html), [Password hash configuration](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e815bb97839a4d83be6c4fca48ee5777/d371a921a12f4f1ebdd27c9800ec59af.html)

## SAPABAP-PWD-007 — Prohibited Password Policy Review

Review whether a prohibited-password list is maintained for the approved client.

```text
Use existing approved evidence from the owner of the USR40 prohibited-password list.
Record whether a maintained list exists, an approved aggregate entry count if available,
review date and ownership. Do not retrieve individual words or patterns.
If the evidence is unavailable, record the limitation.
```

**Notes:** Manual-only. Client scope. SAP documents USR40 as a list of disallowed passwords or patterns. Do not open an unrestricted table browser or use SM30 maintenance. List presence or size does not establish coverage, quality or actual enforcement. Do not test candidate passwords.

**References:** [SAP password rules](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/4ac3efb58c352470e10000000a42189c.html?locale=en-US), [Security measures related to password rules](https://help.sap.com/docs/PRODUCT_ID/ff51e9886c5510149427b1848bddcb32/37926f391a117b14e10000000a11402f.html)

## SAPABAP-PWD-008 — Security Policy Definitions and Effective Attributes

Inspect selected named security policies and applicable logon/password attributes.

```text
SECPOL -> select an explicitly approved existing security policy -> Display.
Use the display of applicable attribute values if available.
Record policy name and only attributes corresponding to AUTH-002 and PWD-001 to PWD-005,
using the installed-release mapping between profile parameters and policy attributes.
Distinguish explicit entries from displayed default values when possible.
Exit without creating, changing, copying or saving a policy.
```

**Notes:** Manual-only. Client scope. Attribute names and defaults can vary by release. Assigned policies can replace corresponding profile values, while other parameters remain instance-wide. An empty attribute list is not proof of absent enforcement. If explicit display is unavailable, obtain sanitized owner evidence.

**References:** [Parameters replaced by security policies](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e815bb97839a4d83be6c4fca48ee5777/fb856430315d4769ac045e03d0670300.html), [Security policy attributes](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/c6e6d078ab99452db94ed7b3b7bbcccf/e9c15fb4c06340558898fda99d98cb0d.html), [Defining security policies](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e815bb97839a4d83be6c4fca48ee5777/41019a4dba8d4afcb9e6a12003e40a2a.html?locale=en-US&state=PRODUCTION&version=202510.001)

## SAPABAP-PWD-009 — Selected User Security Policy Assignment

Correlate an approved user assignment with the applicable policy and instance defaults.

```text
SU01 -> enter one explicitly approved user -> Display -> Logon Data.
Record pseudonymized account reference, user type and Security Policy assignment if shown.
Compare the assigned policy evidence from SAPABAP-PWD-008 with relevant RZ11 values.
Record applicable password/logon attributes, source and unresolved conflicts.
Do not capture other personal fields or select any password or maintenance action.
```

**Notes:** Manual-only. Client / Instance scope. An unassigned policy is distinct from a missing or hidden field. Use the release-specific default behavior, not an assumed precedence rule. A defined policy does not prove assignment or runtime enforcement. Do not change assignments, use SU10 mass maintenance or open additional logons.

**References:** [Assigning security policies to users](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/3028875d5b174869912857b6eafca2c7.html), [Parameters replaced by security policies](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e815bb97839a4d83be6c4fca48ee5777/fb856430315d4769ac045e03d0670300.html), [Security policy attributes](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/c6e6d078ab99452db94ed7b3b7bbcccf/e9c15fb4c06340558898fda99d98cb0d.html)
