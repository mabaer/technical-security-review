-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Account Management
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/account-management.md for scope, prerequisites and limitations.

-- SAPHANA-ACC-002 | Account Inventory and Validity | Scope: Database | Mode: Opt-in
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

-- SAPHANA-ACC-003 | Account Last Successful Connection | Scope: Database | Mode: Opt-in
SELECT
    'SAPHANA-ACC-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_NAME",
    "CREATE_TIME",
    "LAST_SUCCESSFUL_CONNECT",
    "USER_DEACTIVATED"
FROM "SYS"."USERS"
ORDER BY "LAST_SUCCESSFUL_CONNECT", "USER_NAME";

-- SAPHANA-ACC-005 | User Group Administration and Connection Status | Scope: Database | Mode: Opt-in
SELECT
    'SAPHANA-ACC-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USERGROUP_NAME",
    "IS_USER_ADMIN_ENABLED",
    "IS_CLIENT_CONNECT_ENABLED",
    "HAS_CONNECT_RESTRICTION"
FROM "SYS"."USERGROUPS"
ORDER BY "USERGROUP_NAME";
