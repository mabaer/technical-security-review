-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | System Information
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- Default checks only; see opt-in script and documentation for additional checks.
-- See ../checks/system-information.md for scope, prerequisites and limitations.

-- SAPHANA-SYS-001 | Database Identity and Version | Scope: Database
SELECT
    'SAPHANA-SYS-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "SYSTEM_ID" AS "SystemId",
    "DATABASE_NAME" AS "DatabaseName",
    "VERSION" AS "DatabaseVersion",
    "USAGE" AS "UsageType"
FROM "SYS"."M_DATABASE";

-- SAPHANA-SYS-002 | Current Execution Context | Scope: Connection
SELECT
    'SAPHANA-SYS-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    CURRENT_USER AS "CurrentUser",
    SESSION_USER AS "SessionUser",
    CURRENT_SCHEMA AS "CurrentSchema",
    CURRENT_CONNECTION AS "ConnectionId"
FROM "SYS"."DUMMY";

-- SAPHANA-SYS-003 | Database Startup Metadata | Scope: Database
SELECT
    'SAPHANA-SYS-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "DATABASE_NAME" AS "DatabaseName",
    "START_TIME" AS "DatabaseStartTime"
FROM "SYS"."M_DATABASE";

-- SAPHANA-SYS-004 | Database Service Inventory | Scope: Database
SELECT
    'SAPHANA-SYS-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "SERVICE_NAME" AS "ServiceName",
    "ACTIVE_STATUS" AS "ActiveStatus",
    COUNT(*) AS "ServiceCount"
FROM "SYS"."M_SERVICES"
GROUP BY "SERVICE_NAME", "ACTIVE_STATUS"
ORDER BY "SERVICE_NAME", "ACTIVE_STATUS";
