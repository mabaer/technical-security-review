# Password Policy

[Domain SQL script](../scripts/password-policy.sql) | [Opt-in SQL script](../scripts/password-policy.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-PWD-001 — Minimum Password Length and Layout

Retrieve database-level password length and character-class requirements.

```sql
SELECT
    'SAPHANA-PWD-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_PASSWORD_POLICY"
WHERE LOWER("PROPERTY") IN ('minimal_password_length', 'password_layout')
ORDER BY "PROPERTY";
```

**Notes:** Database scope. Length is in characters. Layout expresses character classes and multiplicity, not a literal required password. Compare with approved policy; do not infer actual password strength. This is the database policy, not necessarily the effective user policy; see PWD-007 and PWD-008.

**References:** [M_PASSWORD_POLICY](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b6e99275191014a861df9fb6abb5f5.html), [Password policy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/dce2826dbb571014be628d6279aeeaa3.html), [Password policy configuration options](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/61662e3032ad4f8dbdb5063a21a7d706.html)

## SAPHANA-PWD-002 — Password History and Minimum Lifetime

Retrieve password reuse history and minimum change interval.

```sql
SELECT
    'SAPHANA-PWD-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_PASSWORD_POLICY"
WHERE LOWER("PROPERTY") IN ('last_used_passwords', 'minimum_password_lifetime')
ORDER BY "PROPERTY";
```

**Notes:** Database scope. History is a count; minimum lifetime is in days. Zero minimum lifetime removes that waiting period. No password change or reuse testing. This is the database policy, not necessarily the effective user policy; see PWD-007 and PWD-008.

**References:** [M_PASSWORD_POLICY](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b6e99275191014a861df9fb6abb5f5.html), [Password policy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/dce2826dbb571014be628d6279aeeaa3.html), [Password policy configuration options](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/61662e3032ad4f8dbdb5063a21a7d706.html)

## SAPHANA-PWD-003 — Password Expiration and Warning Policy

Retrieve maximum password age and notification lead time.

```sql
SELECT
    'SAPHANA-PWD-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_PASSWORD_POLICY"
WHERE LOWER("PROPERTY") IN ('maximum_password_lifetime', 'password_expire_warning_time')
ORDER BY "PROPERTY";
```

**Notes:** Database scope. Values are in days. Warning delivery depends on the client; zero warning time disables advance notification. Individual lifetime exceptions are reviewed in PWD-009. This is the database policy, not necessarily the effective user policy; see PWD-007 and PWD-008.

**References:** [M_PASSWORD_POLICY](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b6e99275191014a861df9fb6abb5f5.html), [Password policy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/dce2826dbb571014be628d6279aeeaa3.html), [Password policy configuration options](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/61662e3032ad4f8dbdb5063a21a7d706.html)

## SAPHANA-PWD-004 — Initial Password and Inactivity Lifetime

Retrieve initial and unused productive password lifetime settings.

```sql
SELECT
    'SAPHANA-PWD-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_PASSWORD_POLICY"
WHERE LOWER("PROPERTY") IN ('maximum_unused_initial_password_lifetime', 'maximum_unused_productive_password_lifetime')
ORDER BY "PROPERTY";
```

**Notes:** Database scope. Values are in days. Inactivity can depend on last successful logon using any method; do not equate this with the last password change. Verify applicability for the user type and policy. This is the database policy, not necessarily the effective user policy; see PWD-007 and PWD-008.

**References:** [M_PASSWORD_POLICY](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b6e99275191014a861df9fb6abb5f5.html), [Password policy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/dce2826dbb571014be628d6279aeeaa3.html), [Password policy configuration options](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/61662e3032ad4f8dbdb5063a21a7d706.html)

## SAPHANA-PWD-005 — Failed Logon Threshold and Lock Duration

Retrieve failed-logon threshold and lock duration.

```sql
SELECT
    'SAPHANA-PWD-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_PASSWORD_POLICY"
WHERE LOWER("PROPERTY") IN ('maximum_invalid_connect_attempts', 'password_lock_time')
ORDER BY "PROPERTY";
```

**Notes:** Database scope. Threshold is a count; lock duration is in minutes. Zero lock duration disables effective lockout; -1 denotes indefinite lock until administrative action. Review SYSTEM-specific policy separately in PWD-011. No failed logon testing. This is the database policy, not necessarily the effective user policy; see PWD-007 and PWD-008.

**References:** [M_PASSWORD_POLICY](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b6e99275191014a861df9fb6abb5f5.html), [Password policy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/dce2826dbb571014be628d6279aeeaa3.html), [Password policy configuration options](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/61662e3032ad4f8dbdb5063a21a7d706.html)

## SAPHANA-PWD-006 — Initial Password Change Requirement

Retrieve the database-level first-logon password change requirement.

```sql
SELECT
    'SAPHANA-PWD-006' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_PASSWORD_POLICY"
WHERE LOWER("PROPERTY") IN ('force_first_password_change')
ORDER BY "PROPERTY";
```

**Notes:** Database scope. Applies to database password authentication; individual creation/reset exceptions can exist. A policy flag does not demonstrate current account state or external directory enforcement. This is the database policy, not necessarily the effective user policy; see PWD-007 and PWD-008.

**References:** [M_PASSWORD_POLICY](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b6e99275191014a861df9fb6abb5f5.html), [Password policy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/dce2826dbb571014be628d6279aeeaa3.html), [Password policy configuration options](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/61662e3032ad4f8dbdb5063a21a7d706.html)

## SAPHANA-PWD-007 — User Group Password Policy Configuration

Review group-specific policy assignments and whether the parameter set is enabled.

```text
Use an existing sanitized owner extract of USERGROUP_PARAMETERS or a safely
scoped read-only user group display. Limit to the password policy parameter set
and approved groups. Record parameter set enabled status and values for the
properties in PWD-001 through PWD-006. Identify group membership evidence and
whether the reported value is inherited or group-specific, when distinguishable.
Compare with the database policy and verify selected users using PWD-008.
Do not change group memberships, parameter sets or user configuration.
```

**Notes:** Database scope. Manual-only. An explicitly configured group policy does not take effect unless its parameter set is enabled. A reported value may be inherited; group membership alone is not proof of enforcement. The group view is not scripted pending platform-specific column verification.

**References:** [Password policy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/dce2826dbb571014be628d6279aeeaa3.html), [Password policy and password exclude list](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/dac0582bf0a24edea651c69cf2d75827.html)

## SAPHANA-PWD-008 — Effective Password Policy for an Approved User

Retrieve the resolved policy for one explicitly approved database user.

```text
Replace the example literal APPROVED_USER with exactly one approved database
user name; escape any embedded single quote by doubling it, or use a bound
parameter in an existing trusted client. Do not execute against the example
unless that is the approved account. Run the following standalone SELECT:

SELECT
    'SAPHANA-PWD-008' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_NAME" AS "UserName",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_EFFECTIVE_PASSWORD_POLICY"
WHERE "USER_NAME" = 'APPROVED_USER'
  AND LOWER("PROPERTY") IN (
    'minimal_password_length', 'password_layout', 'last_used_passwords',
    'minimum_password_lifetime', 'maximum_password_lifetime',
    'password_expire_warning_time', 'maximum_unused_initial_password_lifetime',
    'maximum_unused_productive_password_lifetime',
    'maximum_invalid_connect_attempts', 'password_lock_time',
    'force_first_password_change')
ORDER BY "PROPERTY";

Compare with PWD-001 through PWD-007 and the account-specific flags in PWD-009.
Repeat manually only for other individually authorized accounts.
```

**Notes:** Database scope. Manual-only. The view requires an equality predicate on USER_NAME. No automatic enumeration or user substitution is included. This is reported policy, not proof of historical or actual credential compliance; external passwords are governed separately.

**References:** [M_EFFECTIVE_PASSWORD_POLICY](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/388378c0aa6b49dd88e9ee2187705f07.html), [Password policy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/dce2826dbb571014be628d6279aeeaa3.html)

## SAPHANA-PWD-009 — Account Password Lifetime and Initial Change Exceptions

Retrieve password-enabled account metadata relevant to lifetime and pending initial changes.

```sql
SELECT
    'SAPHANA-PWD-009' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_NAME" AS "UserName",
    "USERGROUP_NAME" AS "UserGroupName",
    "USER_DEACTIVATED" AS "UserDeactivated",
    "IS_PASSWORD_LIFETIME_CHECK_ENABLED" AS "PasswordLifetimeCheckEnabled",
    "ADMIN_GIVEN_PASSWORD" AS "AdminGivenPassword",
    "PASSWORD_CHANGE_NEEDED" AS "PasswordChangeNeeded",
    "LAST_PASSWORD_CHANGE_TIME" AS "LastPasswordChangeTime"
FROM "SYS"."USERS"
WHERE "IS_PASSWORD_ENABLED" = 'TRUE'
  AND ("IS_PASSWORD_LIFETIME_CHECK_ENABLED" = 'FALSE'
       OR "ADMIN_GIVEN_PASSWORD" = 'TRUE'
       OR "PASSWORD_CHANGE_NEEDED" = 'TRUE')
ORDER BY "USER_NAME";
```

**Notes:** Database scope. Opt-in. Requires explicit approval for account metadata. Includes candidates for review, not necessarily unauthorized exceptions; a pending password change may be expected. Verify technical account purpose, rotation controls and approval. Preserve native timestamp basis. No password values are selected; do not assume NULL flags mean safe.

**References:** [USERS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/21026099751910148e0cdbddc75652b8.html), [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html), [Password policy configuration options](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/61662e3032ad4f8dbdb5063a21a7d706.html)

## SAPHANA-PWD-010 — Password Exclude List Governance

Review evidence that prohibited passwords are maintained without obtaining list entries.

```text
Request existing sanitized owner evidence of whether the password exclude list
is populated and maintained, its last review date, ownership, coverage criteria,
and exact-match/substring and case-sensitivity policy. An aggregate entry count
may be provided by the owner where approved; do not request the entries.
Record applicable password methods and known exceptions. Do not open the raw
list table, grant access, alter the list or attempt a prohibited password.
```

**Notes:** Database scope. Manual-only. The database password exclude list is separate from group policy and external directory controls. An entry count alone does not establish quality or enforcement. The cockpit maintenance workflow may require write-capable privileges; use owner evidence.

**References:** [Password policy and password exclude list](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/dac0582bf0a24edea651c69cf2d75827.html), [Password policy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/dce2826dbb571014be628d6279aeeaa3.html)

## SAPHANA-PWD-011 — SYSTEM Account Lockout Exception Configuration

Retrieve stored SYSTEM-specific lockout parameter entries.

```sql
SELECT
    'SAPHANA-PWD-011' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('indexserver.ini', 'nameserver.ini')
  AND LOWER("SECTION") = 'password policy'
  AND LOWER("KEY") = 'password_lock_for_system_user'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";
```

**Notes:** System / Database scope. Opt-in. Requires approval for all visible layers and hosts. Verify file applicability for SYSTEMDB versus tenant, installed default and effective value via CFG-007 methodology. SAP documents false as exempting SYSTEM from failed-logon locking. Compare with PWD-005 and approved break-glass controls; account deactivation and recovery arrangements are separate. Missing rows do not establish the default.

**References:** [Password policy configuration options](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/61662e3032ad4f8dbdb5063a21a7d706.html), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07), [Configuration parameter reference](https://help.sap.com/docs/SAP_HANA_PLATFORM/009e68bc5f3c440cb31823a3ec4bb95b/f1b759affa5f444992736273afb7d9fe.html)
