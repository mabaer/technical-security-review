-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Access Control
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/access-control.md for scope, prerequisites and limitations.

-- SAPHANA-ACL-002 | Schema Ownership Inventory | Scope: Database | Mode: Opt-in
SELECT
    'SAPHANA-ACL-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "SCHEMA_NAME",
    "SCHEMA_OWNER"
FROM "SYS"."SCHEMAS"
ORDER BY "SCHEMA_NAME";

-- SAPHANA-ACL-003 | Direct Schema and Object Grant Delegation | Scope: Database | Mode: Opt-in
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

-- SAPHANA-ACL-004 | Direct PUBLIC Privilege Grants | Scope: Database | Mode: Opt-in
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
