-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Privilege Management
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/privilege-management.md for scope, prerequisites and limitations.

-- SAPHANA-PRV-002 | Direct Role Assignments and Nesting | Scope: Database | Mode: Opt-in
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

-- SAPHANA-PRV-004 | Sensitive System Privilege Grants | Scope: Database | Mode: Opt-in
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

-- SAPHANA-PRV-005 | Privilege Delegation and Invalid Grant Records | Scope: Database | Mode: Opt-in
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

-- SAPHANA-PRV-008 | Broad and Support Role Assignments | Scope: Database | Mode: Opt-in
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
