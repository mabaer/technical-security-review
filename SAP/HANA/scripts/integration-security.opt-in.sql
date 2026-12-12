-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Integration Security
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/integration-security.md for scope, prerequisites and limitations.

-- SAPHANA-INT-002 | Remote Source Inventory | Scope: Database | Mode: Opt-in
SELECT
    'SAPHANA-INT-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "REMOTE_SOURCE_NAME",
    "ADAPTER_NAME"
FROM "SYS"."REMOTE_SOURCES"
ORDER BY "REMOTE_SOURCE_NAME", "ADAPTER_NAME";

-- SAPHANA-INT-004 | Remote Source Object Privilege Grants | Scope: Database | Mode: Opt-in
SELECT
    'SAPHANA-INT-004' AS "CheckId",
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
WHERE "PRIVILEGE" = 'CREATE VIRTUAL TABLE'
ORDER BY "OBJECT_NAME", "GRANTEE", "PRIVILEGE";

-- SAPHANA-INT-009 | System Replication TLS and Network Configuration | Scope: System / SystemDB / Landscape | Mode: Opt-in
SELECT
    'SAPHANA-INT-009' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('global.ini')
  AND LOWER("SECTION") = 'system_replication_communication'
  AND LOWER("KEY") IN ('enable_ssl', 'listeninterface')
  AND EXISTS (SELECT 1 FROM "SYS"."M_DATABASE" WHERE "DATABASE_NAME" = 'SYSTEMDB')
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";
