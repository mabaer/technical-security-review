# Privilege Management

[Domain SQL script](../scripts/privilege-management.sql) | [Opt-in SQL script](../scripts/privilege-management.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-PRV-001 — Direct Role Grant Summary

Count visible direct role grant records by delegation status.

```sql
SELECT
    'SAPHANA-PRV-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "IS_GRANTABLE",
    COUNT(*) AS "VisibleGrantCount"
FROM "SYS"."GRANTED_ROLES"
GROUP BY "IS_GRANTABLE"
ORDER BY "IS_GRANTABLE";
```

**Notes:** Database scope. Counts are grant records, not distinct users or effective roles. WITH ADMIN OPTION concerns role delegation.

**References:** [GRANTED_ROLES](https://help.sap.com/docs/r/4fe29514fd584807ac9f2a04f6754767/2.0.08/en-US/20a5c3b675191014b696cc4ea6ed8362.html), [Privileges and roles](https://learning.sap.com/courses/installing-and-administering-sap-hana/describing-sap-hana-privileges-and-roles_db44e2b0-3dfc-4f70-b832-cbdecbeedfe7)

## SAPHANA-PRV-002 — Direct Role Assignments and Nesting

Retrieve direct role grants to users and roles.

```sql
SELECT
    'SAPHANA-PRV-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "GRANTEE_SCHEMA_NAME",
    "GRANTEE",
    "GRANTEE_TYPE",
    "ROLE_SCHEMA_NAME",
    "ROLE_NAME",
    "GRANTOR",
    "IS_GRANTABLE"
FROM "SYS"."GRANTED_ROLES"
ORDER BY "GRANTEE", "ROLE_SCHEMA_NAME", "ROLE_NAME";
```

**Notes:** Database scope. Opt-in. Requires approval for all visible principal and role names; potentially large. Preserve schema-qualified role identity, and use the installed catalog to disambiguate schema-qualified grantees. Nested roles are not expanded. Role grants identify the recipient schema where present.

**References:** [GRANTED_ROLES](https://help.sap.com/docs/r/4fe29514fd584807ac9f2a04f6754767/2.0.08/en-US/20a5c3b675191014b696cc4ea6ed8362.html), [Privileges and roles](https://learning.sap.com/courses/installing-and-administering-sap-hana/describing-sap-hana-privileges-and-roles_db44e2b0-3dfc-4f70-b832-cbdecbeedfe7)

## SAPHANA-PRV-003 — Direct Privilege Grant Summary

Count visible grants by object type, grantee type and delegation flag.

```sql
SELECT
    'SAPHANA-PRV-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "OBJECT_TYPE",
    "GRANTEE_TYPE",
    "IS_GRANTABLE",
    COUNT(*) AS "VisibleGrantCount"
FROM "SYS"."GRANTED_PRIVILEGES"
GROUP BY "OBJECT_TYPE", "GRANTEE_TYPE", "IS_GRANTABLE"
ORDER BY "OBJECT_TYPE", "GRANTEE_TYPE", "IS_GRANTABLE";
```

**Notes:** Database scope. Counts include direct grant records, not effective principals. Invalid grants may be present; investigate separately. Aggregate queries may still be costly in very large catalogs; skip if owner disallows.

**References:** [GRANTED_PRIVILEGES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a5958e751910149536e9ab4b54dd87.html?locale=zh-CN), [Privileges and roles](https://learning.sap.com/courses/installing-and-administering-sap-hana/describing-sap-hana-privileges-and-roles_db44e2b0-3dfc-4f70-b832-cbdecbeedfe7)

## SAPHANA-PRV-004 — Sensitive System Privilege Grants

Retrieve direct grants of selected administrative and security-sensitive system privileges.

```sql
SELECT
    'SAPHANA-PRV-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "GRANTEE_SCHEMA_NAME",
    "GRANTEE",
    "GRANTEE_TYPE",
    "PRIVILEGE",
    "IS_GRANTABLE",
    "IS_VALID"
FROM "SYS"."GRANTED_PRIVILEGES"
WHERE "OBJECT_TYPE" = 'SYSTEMPRIVILEGE'
  AND "PRIVILEGE" IN ('USER ADMIN', 'ROLE ADMIN', 'DATA ADMIN', 'CATALOG READ',
    'DATABASE ADMIN', 'INIFILE ADMIN', 'AUDIT ADMIN', 'AUDIT OPERATOR',
    'BACKUP ADMIN', 'CREDENTIAL ADMIN', 'CERTIFICATE ADMIN', 'TRUST ADMIN',
    'SSL ADMIN', 'ENCRYPTION ROOT KEY ADMIN', 'TRACE ADMIN', 'SESSION ADMIN',
    'CREATE REMOTE SOURCE', 'LDAP ADMIN', 'STRUCTUREDPRIVILEGE ADMIN')
ORDER BY "PRIVILEGE", "GRANTEE";
```

**Notes:** Database scope. Opt-in. Non-exhaustive candidate list; availability varies by database and installed features. Includes role grants and built-ins without exclusions; direct grants alone do not establish effective users. Requires approval for principal metadata.

**References:** [GRANTED_PRIVILEGES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a5958e751910149536e9ab4b54dd87.html?locale=zh-CN), [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html), [Privileges and roles](https://learning.sap.com/courses/installing-and-administering-sap-hana/describing-sap-hana-privileges-and-roles_db44e2b0-3dfc-4f70-b832-cbdecbeedfe7)

## SAPHANA-PRV-005 — Privilege Delegation and Invalid Grant Records

Retrieve system privilege grants with delegation or invalidity flags.

```sql
SELECT
    'SAPHANA-PRV-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "GRANTEE_SCHEMA_NAME",
    "GRANTEE",
    "GRANTEE_TYPE",
    "GRANTOR_SCHEMA_NAME",
    "GRANTOR",
    "PRIVILEGE",
    "IS_GRANTABLE",
    "IS_VALID"
FROM "SYS"."GRANTED_PRIVILEGES"
WHERE "OBJECT_TYPE" = 'SYSTEMPRIVILEGE'
  AND ("IS_GRANTABLE" = 'TRUE' OR "IS_VALID" = 'FALSE')
ORDER BY "GRANTEE", "PRIVILEGE";
```

**Notes:** Database scope. Opt-in. System privileges only; object delegation is reviewed in ACL-003. Invalid grants are not usable authority merely because present. Evaluate actual delegation paths with PRV-006/007.

**References:** [GRANTED_PRIVILEGES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a5958e751910149536e9ab4b54dd87.html?locale=zh-CN), [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html)

## SAPHANA-PRV-006 — Effective Roles for an Approved User

Inspect direct and inherited role membership.

```text
Replace APPROVED_USER with one explicitly authorized existing user name.
Escape a single quote by doubling it, or use a bound parameter in a trusted
client. Do not execute against the placeholder. Run the standalone SELECT:

SELECT
    'SAPHANA-PRV-006' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_NAME",
    "GRANTEE_SCHEMA_NAME",
    "GRANTEE",
    "ROLE_SCHEMA_NAME",
    "ROLE_NAME"
FROM "SYS"."EFFECTIVE_ROLES"
WHERE "USER_NAME" = 'APPROVED_USER'
ORDER BY "ROLE_SCHEMA_NAME", "ROLE_NAME";

Repeat only for individually approved accounts; no automated enumeration.
```

**Notes:** Database scope. Manual-only. Requires equality on USER_NAME; no login or impersonation. Role membership does not establish runtime use or privileges of the session.

**References:** [EFFECTIVE_ROLES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a3229a75191014a9f0893bb1ea23d5.html), [GRANTED_ROLES](https://help.sap.com/docs/r/4fe29514fd584807ac9f2a04f6754767/2.0.08/en-US/20a5c3b675191014b696cc4ea6ed8362.html)

## SAPHANA-PRV-007 — Effective System Privileges for an Approved User

Inspect effective system privilege paths for one approved account.

```text
Replace APPROVED_USER with one explicitly authorized existing user name.
Escape a single quote by doubling it, or use a bound parameter in a trusted
client. Do not execute against the placeholder. Run the standalone SELECT:

SELECT
    'SAPHANA-PRV-007' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_NAME",
    "GRANTEE_SCHEMA_NAME",
    "GRANTEE",
    "GRANTOR_SCHEMA_NAME",
    "GRANTOR",
    "PRIVILEGE",
    "IS_GRANTABLE",
    "IS_VALID"
FROM "SYS"."EFFECTIVE_PRIVILEGES"
WHERE "USER_NAME" = 'APPROVED_USER'
  AND "OBJECT_TYPE" = 'SYSTEMPRIVILEGE'
ORDER BY "PRIVILEGE", "GRANTEE";

Repeat only for individually approved accounts; no automated enumeration.
```

**Notes:** Database scope. Manual-only. Requires equality on USER_NAME. Evaluate grant validity, ownership and approved duty combinations; rows may represent multiple paths to the same privilege. No active authorization testing.

**References:** [EFFECTIVE_PRIVILEGES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a2f3ea75191014a4c1d9b0859b9917.html), [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html)

## SAPHANA-PRV-008 — Broad and Support Role Assignments

Inspect direct assignments of selected built-in roles.

```sql
SELECT
    'SAPHANA-PRV-008' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "GRANTEE_SCHEMA_NAME",
    "GRANTEE",
    "GRANTEE_TYPE",
    "ROLE_SCHEMA_NAME",
    "ROLE_NAME",
    "IS_GRANTABLE"
FROM "SYS"."GRANTED_ROLES"
WHERE "ROLE_NAME" IN ('SAP_INTERNAL_HANA_SUPPORT', 'CONTENT ADMIN', 'MODELING')
ORDER BY "ROLE_NAME", "GRANTEE";
```

**Notes:** Database scope. Opt-in. Includes legacy roles where installed. Review schema identity and approved support duration. No assumption that these roles are present or equivalent across revisions; nested grants require targeted effective-role evidence.

**References:** [GRANTED_ROLES](https://help.sap.com/docs/r/4fe29514fd584807ac9f2a04f6754767/2.0.08/en-US/20a5c3b675191014b696cc4ea6ed8362.html), [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html), [Privileges and roles](https://learning.sap.com/courses/installing-and-administering-sap-hana/describing-sap-hana-privileges-and-roles_db44e2b0-3dfc-4f70-b832-cbdecbeedfe7)

## SAPHANA-PRV-009 — Separation of Duties and Privileged Access Evidence

Correlate approved responsibilities with actual privilege assignments.

```text
Select a bounded sample of administrators and technical identities. Compare
PRV-002, PRV-004 through PRV-008 with owner-approved duties and entitlement
records. Review combinations of role/user administration, data administration,
audit administration and audit review, and emergency access. Include inherited
roles, delegation and ownership; record exceptions and time limits.
```

**Notes:** Database scope. Manual-only. No automatic segregation-of-duties verdict. External provisioning, HDI or application authorization may require additional evidence.

**References:** [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html), [Privileges and roles](https://learning.sap.com/courses/installing-and-administering-sap-hana/describing-sap-hana-privileges-and-roles_db44e2b0-3dfc-4f70-b832-cbdecbeedfe7), [EFFECTIVE_PRIVILEGES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a2f3ea75191014a4c1d9b0859b9917.html)
