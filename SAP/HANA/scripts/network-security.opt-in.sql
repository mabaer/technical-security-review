-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Network Security
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/network-security.md for scope, prerequisites and limitations.

-- SAPHANA-NET-001 | SQL Service Port Inventory | Scope: Database / Host | Mode: Opt-in
SELECT
    'SAPHANA-NET-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "HOST" AS "HostName",
    "SERVICE_NAME" AS "ServiceName",
    "PORT" AS "ServicePort",
    "SQL_PORT" AS "SqlPort",
    "ACTIVE_STATUS" AS "ActiveStatus"
FROM "SYS"."M_SERVICES"
ORDER BY "HOST", "SERVICE_NAME", "PORT";

-- SAPHANA-NET-002 | Internal Network Interface Configuration | Scope: System / SystemDB / Host | Mode: Opt-in
SELECT
    'SAPHANA-NET-002' AS "CheckId",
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
  AND LOWER("SECTION") = 'communication'
  AND LOWER("KEY") IN ('listeninterface')
  AND EXISTS (SELECT 1 FROM "SYS"."M_DATABASE" WHERE "DATABASE_NAME" = 'SYSTEMDB')
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";

-- SAPHANA-NET-003 | Visible Remote Connection Encryption Summary | Scope: Database | Mode: Opt-in
SELECT
    'SAPHANA-NET-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "IS_ENCRYPTED",
    COUNT(*) AS "VisibleRemoteConnectionCount"
FROM "SYS"."M_CONNECTIONS"
WHERE "CONNECTION_TYPE" = 'Remote'
  AND "END_TIME" IS NULL
GROUP BY "IS_ENCRYPTED"
ORDER BY "IS_ENCRYPTED";
