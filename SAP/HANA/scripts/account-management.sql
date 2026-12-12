-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Account Management
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- Default checks only; see opt-in script and documentation for additional checks.
-- See ../checks/account-management.md for scope, prerequisites and limitations.

-- SAPHANA-ACC-001 | Visible Account Status Summary | Scope: Database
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

-- SAPHANA-ACC-004 | SYSTEM Account Status | Scope: Database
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

-- SAPHANA-ACC-006 | Account Group Assignment Summary | Scope: Database
SELECT
    'SAPHANA-ACC-006' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    CASE WHEN "USERGROUP_NAME" IS NULL THEN 'UNASSIGNED' ELSE 'ASSIGNED' END AS "GroupAssignment",
    COUNT(*) AS "VisibleAccountCount"
FROM "SYS"."USERS"
GROUP BY CASE WHEN "USERGROUP_NAME" IS NULL THEN 'UNASSIGNED' ELSE 'ASSIGNED' END;
