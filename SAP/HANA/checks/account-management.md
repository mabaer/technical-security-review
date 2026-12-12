# Account Management

[Domain SQL script](../scripts/account-management.sql) | [Opt-in SQL script](../scripts/account-management.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-ACC-001 — Visible Account Status Summary

Summarize visible account types and deactivation flags without names.

```sql
SELECT
    'SAPHANA-ACC-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_MODE",
    "IS_RESTRICTED",
    "USER_DEACTIVATED",
    COUNT(*) AS "VisibleAccountCount"
FROM "SYS"."USERS"
GROUP BY "USER_MODE", "IS_RESTRICTED", "USER_DEACTIVATED"
ORDER BY "USER_MODE", "IS_RESTRICTED", "USER_DEACTIVATED";
```

**Notes:** Database scope. Restricted, external and deactivated are separate dimensions. Counts include technical and internal users; visibility is privilege-filtered. No account purpose is inferred.

**References:** [USERS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/21026099751910148e0cdbddc75652b8.html), [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html)

## SAPHANA-ACC-002 — Account Inventory and Validity

Retrieve account lifecycle metadata for the approved database.

```sql
SELECT
    'SAPHANA-ACC-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_NAME",
    "USERGROUP_NAME",
    "USER_MODE",
    "IS_RESTRICTED",
    "USER_DEACTIVATED",
    "CREATE_TIME",
    "VALID_FROM",
    "VALID_UNTIL"
FROM "SYS"."USERS"
ORDER BY "USER_NAME";
```

**Notes:** Database scope. Opt-in. Requires approval for all visible account identifiers. Preserve native timestamp basis; compare validity windows with the owner’s time reference. Deactivation is not the same as expiry or temporary password lock.

**References:** [USERS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/21026099751910148e0cdbddc75652b8.html)

## SAPHANA-ACC-003 — Account Last Successful Connection

Retrieve last successful connection timestamps for lifecycle review.

```sql
SELECT
    'SAPHANA-ACC-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_NAME",
    "CREATE_TIME",
    "LAST_SUCCESSFUL_CONNECT",
    "USER_DEACTIVATED"
FROM "SYS"."USERS"
ORDER BY "LAST_SUCCESSFUL_CONNECT", "USER_NAME";
```

**Notes:** Database scope. Opt-in. Use the approved inactivity threshold offline. NULL may indicate no recorded connection or unavailable history; do not conclude that an account is unused. Technical users and external provisioning require separate interpretation.

**References:** [USERS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/21026099751910148e0cdbddc75652b8.html), [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html)

## SAPHANA-ACC-004 — SYSTEM Account Status

Inspect the standard SYSTEM account in this database.

```sql
SELECT
    'SAPHANA-ACC-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_NAME",
    "USER_DEACTIVATED",
    "IS_PASSWORD_ENABLED",
    "VALID_FROM",
    "VALID_UNTIL"
FROM "SYS"."USERS"
WHERE "USER_NAME" = 'SYSTEM';
```

**Notes:** Database scope. SYSTEMDB and tenant SYSTEM accounts are distinct. Correlate with PWD-011; a deactivated account does not establish that privileged access or emergency recovery is adequately controlled. Missing row is not evidence of absence.

**References:** [USERS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/21026099751910148e0cdbddc75652b8.html), [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html)

## SAPHANA-ACC-005 — User Group Administration and Connection Status

Retrieve group-level administration and connection control flags.

```sql
SELECT
    'SAPHANA-ACC-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USERGROUP_NAME",
    "IS_USER_ADMIN_ENABLED",
    "IS_CLIENT_CONNECT_ENABLED",
    "HAS_CONNECT_RESTRICTION"
FROM "SYS"."USERGROUPS"
ORDER BY "USERGROUP_NAME";
```

**Notes:** Database scope. Opt-in. Requires approval for group identifiers. IS_USER_ADMIN_ENABLED describes whether USER ADMIN can manage this group, not every possible group administrator. Correlate with ACL-006 and PWD-007; group flags do not describe individual connection restrictions.

**References:** [USERGROUPS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/ac342d0868b244b0b42e16b3dbb5d7bc.html?locale=ko-kr), [USERGROUP_CONNECT_RESTRICTIONS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/57d3364557d140c291e6cc5fb09eef7c.html)

## SAPHANA-ACC-006 — Account Group Assignment Summary

Count visible assigned and unassigned users without exposing group names.

```sql
SELECT
    'SAPHANA-ACC-006' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    CASE WHEN "USERGROUP_NAME" IS NULL THEN 'UNASSIGNED' ELSE 'ASSIGNED' END AS "GroupAssignment",
    COUNT(*) AS "VisibleAccountCount"
FROM "SYS"."USERS"
GROUP BY CASE WHEN "USERGROUP_NAME" IS NULL THEN 'UNASSIGNED' ELSE 'ASSIGNED' END;
```

**Notes:** Database scope. Unassigned accounts may be valid built-in or technical accounts; this is not a finding by itself.

**References:** [USERS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/21026099751910148e0cdbddc75652b8.html), [USERGROUPS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/ac342d0868b244b0b42e16b3dbb5d7bc.html?locale=ko-kr)

## SAPHANA-ACC-007 — Technical and Internal Account Governance

Review ownership and usage constraints for technical and built-in accounts.

```text
Review ACC-002 and AUTH-004 only where already approved. Request the owner’s
sanitized account-purpose register for application, replication, service,
internal and emergency accounts. Compare expected account type, permitted
connection path, ownership, rotation or external identity lifecycle, and
interactive-use exceptions. Record applicable SAP-managed accounts separately.
Do not extract credentials or disable built-in accounts.
```

**Notes:** Database scope. Manual-only. Do not identify technical accounts solely by name prefix or restricted-user flag. Use product-specific requirements and existing owner evidence.

**References:** [USERS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/21026099751910148e0cdbddc75652b8.html), [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html)

## SAPHANA-ACC-008 — Account Lifecycle and Emergency Access Evidence

Review existing approvals and recertification evidence.

```text
Request sanitized joiner/mover/leaver, external provisioning and periodic
recertification records for an approved sample. Correlate validity, deactivation
and last connection evidence with approved lifecycle policy. Review emergency
access custody, authorization, expiry, monitoring and recovery arrangements.
Do not activate, unlock or impersonate an account.
```

**Notes:** Database scope. Manual-only. Existing records may not cover all accounts or historical activity. Audit evidence will be handled in LOG.

**References:** [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html), [USERS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/21026099751910148e0cdbddc75652b8.html)
