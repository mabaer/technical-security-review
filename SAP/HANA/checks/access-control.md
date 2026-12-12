# Access Control

[Domain SQL script](../scripts/access-control.sql) | [Opt-in SQL script](../scripts/access-control.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-ACL-001 — Visible Schema Inventory Count

Count visible schemas without exposing names.

```sql
SELECT
    'SAPHANA-ACL-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    COUNT(*) AS "VisibleSchemaCount"
FROM "SYS"."SCHEMAS";
```

**Notes:** Database scope. Includes system schemas and may be filtered. Does not measure application data access.

**References:** [SCHEMAS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20cde599751910149fc2954ef99edcd6.html?locale=zh-CN), [Object ownership rules](https://learning.sap.com/courses/authorizations-scenarios-security-requirements-sap-hana-and-sap-hana-cloud/describing-object-ownership-rules)

## SAPHANA-ACL-002 — Schema Ownership Inventory

Retrieve visible schemas and their owners.

```sql
SELECT
    'SAPHANA-ACL-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "SCHEMA_NAME",
    "SCHEMA_OWNER"
FROM "SYS"."SCHEMAS"
ORDER BY "SCHEMA_NAME";
```

**Notes:** Database scope. Opt-in. Requires approval for all visible schema and owner names. Ownership may confer rights not represented by explicit grants; distinguish SAP-managed schemas from application schemas.

**References:** [SCHEMAS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20cde599751910149fc2954ef99edcd6.html?locale=zh-CN), [Object ownership rules](https://learning.sap.com/courses/authorizations-scenarios-security-requirements-sap-hana-and-sap-hana-cloud/describing-object-ownership-rules)

## SAPHANA-ACL-003 — Direct Schema and Object Grant Delegation

Review selected direct grants with delegation on schema or object types.

```sql
SELECT
    'SAPHANA-ACL-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "GRANTEE_SCHEMA_NAME",
    "GRANTEE",
    "GRANTEE_TYPE",
    "SCHEMA_NAME",
    "OBJECT_NAME",
    "COLUMN_NAME",
    "OBJECT_TYPE",
    "PRIVILEGE",
    "IS_GRANTABLE",
    "IS_VALID"
FROM "SYS"."GRANTED_PRIVILEGES"
WHERE "OBJECT_TYPE" IN ('SCHEMA', 'TABLE', 'VIEW', 'PROCEDURE', 'FUNCTION')
  AND "IS_GRANTABLE" = 'TRUE'
ORDER BY "SCHEMA_NAME", "OBJECT_NAME", "GRANTEE", "PRIVILEGE";
```

**Notes:** Database scope. Opt-in. Non-exhaustive object types; includes technical grants. Requires approval for object and principal identifiers; potentially large. Compare with ownership and approved delegation; not an effective access report.

**References:** [GRANTED_PRIVILEGES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a5958e751910149536e9ab4b54dd87.html?locale=zh-CN), [Object ownership rules](https://learning.sap.com/courses/authorizations-scenarios-security-requirements-sap-hana-and-sap-hana-cloud/describing-object-ownership-rules)

## SAPHANA-ACL-004 — Direct PUBLIC Privilege Grants

Retrieve direct privilege records granted to PUBLIC.

```sql
SELECT
    'SAPHANA-ACL-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "GRANTEE_SCHEMA_NAME",
    "GRANTEE",
    "GRANTEE_TYPE",
    "OBJECT_TYPE",
    "SCHEMA_NAME",
    "OBJECT_NAME",
    "PRIVILEGE",
    "IS_GRANTABLE",
    "IS_VALID"
FROM "SYS"."GRANTED_PRIVILEGES"
WHERE "GRANTEE" = 'PUBLIC' AND "GRANTEE_TYPE" = 'ROLE'
ORDER BY "OBJECT_TYPE", "SCHEMA_NAME", "OBJECT_NAME", "PRIVILEGE";
```

**Notes:** Database scope. Opt-in. Confirm the returned role identity is the built-in PUBLIC role; it has intended baseline grants. Review deviations against the installed revision and approved baseline; restricted users need not have PUBLIC. Nested role effects and ownership require separate evidence. Requires approval for catalog identifiers.

**References:** [GRANTED_PRIVILEGES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a5958e751910149536e9ab4b54dd87.html?locale=zh-CN), [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html), [Privileges and roles](https://learning.sap.com/courses/installing-and-administering-sap-hana/describing-sap-hana-privileges-and-roles_db44e2b0-3dfc-4f70-b832-cbdecbeedfe7)

## SAPHANA-ACL-005 — Procedure Execution Context Summary

Count visible procedures by SQL security and read-only flags.

```sql
SELECT
    'SAPHANA-ACL-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "SQL_SECURITY",
    "READ_ONLY",
    "IS_VALID",
    COUNT(*) AS "VisibleProcedureCount"
FROM "SYS"."PROCEDURES"
GROUP BY "SQL_SECURITY", "READ_ONLY", "IS_VALID"
ORDER BY "SQL_SECURITY", "READ_ONLY", "IS_VALID";
```

**Notes:** Database scope. Includes SAP and application procedures visible to the caller. DEFINER is not inherently unsafe and READ_ONLY is not an access boundary. No source or procedure execution.

**References:** [SYS.PROCEDURES](https://help.sap.com/docs/SAP_HANA_PLATFORM/de2486ee947e43e684d39702027f8a94/a7b1261516ae4166883e6bc373733de5.html)

## SAPHANA-ACL-006 — User Group Connection Restrictions

Review approved connection restrictions for selected groups.

```text
Use ACC-005 for approved group flags. For selected groups, request a sanitized
read-only display of USERGROUP_CONNECT_RESTRICTIONS from the owner, limited
to the approved groups and rule types. Compare permitted connection paths,
restriction logic and exceptions against expected client access. Do not collect
raw network identifiers unless separately approved; do not attempt a connection.
```

**Notes:** Database scope. Manual-only. Group connection rules are distinct from network perimeter policy and account authentication. If a safe scoped display is unavailable, stop and request owner evidence.

**References:** [USERGROUPS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/ac342d0868b244b0b42e16b3dbb5d7bc.html?locale=ko-kr), [USERGROUP_CONNECT_RESTRICTIONS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/57d3364557d140c291e6cc5fb09eef7c.html)

## SAPHANA-ACL-007 — Effective Object Access for an Approved User

Review catalog-reported object privileges for one approved user and schema.

```text
Replace APPROVED_USER with one explicitly authorized existing user name.
Escape a single quote by doubling it, or use a bound parameter in a trusted
client. Do not execute against the placeholder. Replace APPROVED_SCHEMA with one authorized schema using the same escaping rules.
Run the standalone SELECT:

SELECT
    'SAPHANA-ACL-007' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_NAME",
    "GRANTEE_SCHEMA_NAME",
    "GRANTEE",
    "SCHEMA_NAME",
    "OBJECT_NAME",
    "COLUMN_NAME",
    "OBJECT_TYPE",
    "PRIVILEGE",
    "IS_GRANTABLE",
    "IS_VALID"
FROM "SYS"."EFFECTIVE_PRIVILEGES"
WHERE "USER_NAME" = 'APPROVED_USER'
  AND "SCHEMA_NAME" = 'APPROVED_SCHEMA'
ORDER BY "OBJECT_NAME", "PRIVILEGE", "GRANTEE";

Repeat only for individually approved accounts; no automated enumeration.
```

**Notes:** Database scope. Manual-only. Replace APPROVED_SCHEMA too with exactly one approved schema before execution. Schema-level grants, ownership, nested procedures and analytic restrictions may affect actual access. No application SELECT or execution.

**References:** [EFFECTIVE_PRIVILEGES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a2f3ea75191014a4c1d9b0859b9917.html), [Object ownership rules](https://learning.sap.com/courses/authorizations-scenarios-security-requirements-sap-hana-and-sap-hana-cloud/describing-object-ownership-rules), [Runtime authorization check of analytic privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/db925756bb5710148dc1a517b80bc3bc.html)

## SAPHANA-ACL-008 — Definer Rights and Object Access Boundaries

Review selected definer-rights routines without executing them.

```text
Use ACL-005 to identify whether definer-context routines are visible. Ask the
owner for bounded metadata on approved routines: schema, owner, SQL security,
read-only status, intended callers and approved EXECUTE grants. Review existing
sanitized code-review evidence for dynamic SQL, object references and input
validation; do not retrieve definitions, invoke routines or test access.
```

**Notes:** Database scope. Manual-only. Metadata does not prove that the routine is safe; use existing code review rather than opening raw source.

**References:** [SYS.PROCEDURES](https://help.sap.com/docs/SAP_HANA_PLATFORM/de2486ee947e43e684d39702027f8a94/a7b1261516ae4166883e6bc373733de5.html), [Object ownership rules](https://learning.sap.com/courses/authorizations-scenarios-security-requirements-sap-hana-and-sap-hana-cloud/describing-object-ownership-rules), [EFFECTIVE_PRIVILEGES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a2f3ea75191014a4c1d9b0859b9917.html)

## SAPHANA-ACL-009 — HDI and Repository Authorization Boundaries

Review deployment and runtime access for applicable container-based or classic repository applications.

```text
Request existing sanitized owner evidence of approved HDI container roles,
runtime identities, deployment identities and cross-container grants, or
classic repository activation and runtime roles where applicable. Compare
expected schema ownership and deployment/runtime separation with ACL-002.
Do not invoke HDI APIs, deploy artifacts or read application object definitions.
```

**Notes:** Database scope. Manual-only. HDI and classic repository are conditional; do not assume both are installed. Database catalog grants are not a complete application authorization model.

**References:** [Object ownership rules](https://learning.sap.com/courses/authorizations-scenarios-security-requirements-sap-hana-and-sap-hana-cloud/describing-object-ownership-rules), [Privileges and roles](https://learning.sap.com/courses/installing-and-administering-sap-hana/describing-sap-hana-privileges-and-roles_db44e2b0-3dfc-4f70-b832-cbdecbeedfe7)
