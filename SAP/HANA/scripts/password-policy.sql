-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Password Policy
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- Default checks only; see opt-in script and documentation for additional checks.
-- See ../checks/password-policy.md for scope, prerequisites and limitations.

-- SAPHANA-PWD-001 | Minimum Password Length and Layout | Scope: Database
SELECT
    'SAPHANA-PWD-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_PASSWORD_POLICY"
WHERE LOWER("PROPERTY") IN ('minimal_password_length', 'password_layout')
ORDER BY "PROPERTY";

-- SAPHANA-PWD-002 | Password History and Minimum Lifetime | Scope: Database
SELECT
    'SAPHANA-PWD-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_PASSWORD_POLICY"
WHERE LOWER("PROPERTY") IN ('last_used_passwords', 'minimum_password_lifetime')
ORDER BY "PROPERTY";

-- SAPHANA-PWD-003 | Password Expiration and Warning Policy | Scope: Database
SELECT
    'SAPHANA-PWD-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_PASSWORD_POLICY"
WHERE LOWER("PROPERTY") IN ('maximum_password_lifetime', 'password_expire_warning_time')
ORDER BY "PROPERTY";

-- SAPHANA-PWD-004 | Initial Password and Inactivity Lifetime | Scope: Database
SELECT
    'SAPHANA-PWD-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_PASSWORD_POLICY"
WHERE LOWER("PROPERTY") IN ('maximum_unused_initial_password_lifetime', 'maximum_unused_productive_password_lifetime')
ORDER BY "PROPERTY";

-- SAPHANA-PWD-005 | Failed Logon Threshold and Lock Duration | Scope: Database
SELECT
    'SAPHANA-PWD-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_PASSWORD_POLICY"
WHERE LOWER("PROPERTY") IN ('maximum_invalid_connect_attempts', 'password_lock_time')
ORDER BY "PROPERTY";

-- SAPHANA-PWD-006 | Initial Password Change Requirement | Scope: Database
SELECT
    'SAPHANA-PWD-006' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "PROPERTY" AS "PolicyProperty",
    "VALUE" AS "PolicyValue"
FROM "SYS"."M_PASSWORD_POLICY"
WHERE LOWER("PROPERTY") IN ('force_first_password_change')
ORDER BY "PROPERTY";
