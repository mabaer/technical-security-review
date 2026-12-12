-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | System Information
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/system-information.md for scope, prerequisites and limitations.

-- SAPHANA-SYS-005 | System Database Inventory | Scope: System / SystemDB | Mode: Opt-in
SELECT
    'SAPHANA-SYS-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "DATABASE_NAME" AS "DatabaseName",
    "ACTIVE_STATUS" AS "ActiveStatus",
    "RESTART_MODE" AS "RestartMode"
FROM "SYS"."M_DATABASES"
WHERE EXISTS (SELECT 1 FROM "SYS"."M_DATABASE" WHERE "DATABASE_NAME" = 'SYSTEMDB')
ORDER BY "DATABASE_NAME";

-- SAPHANA-SYS-006 | Host Build and Instance Inventory | Scope: Host / System | Mode: Opt-in
SELECT
    'SAPHANA-SYS-006' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "HOST" AS "HostName",
    "KEY" AS "PropertyName",
    "VALUE" AS "PropertyValue"
FROM "SYS"."M_HOST_INFORMATION"
WHERE "KEY" IN ('build_version', 'build_branch', 'sapsystem', 'sid')
ORDER BY "HOST", "KEY";
