-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Password Policy
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/password-policy.md for scope, prerequisites and limitations.

-- SAPHANA-PWD-009 | Account Password Lifetime and Initial Change Exceptions | Scope: Database | Mode: Opt-in
SELECT
    'SAPHANA-PWD-009' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_NAME" AS "UserName",
    "USERGROUP_NAME" AS "UserGroupName",
    "USER_DEACTIVATED" AS "UserDeactivated",
    "IS_PASSWORD_LIFETIME_CHECK_ENABLED" AS "PasswordLifetimeCheckEnabled",
    "ADMIN_GIVEN_PASSWORD" AS "AdminGivenPassword",
    "PASSWORD_CHANGE_NEEDED" AS "PasswordChangeNeeded",
    "LAST_PASSWORD_CHANGE_TIME" AS "LastPasswordChangeTime"
FROM "SYS"."USERS"
WHERE "IS_PASSWORD_ENABLED" = 'TRUE'
  AND ("IS_PASSWORD_LIFETIME_CHECK_ENABLED" = 'FALSE'
       OR "ADMIN_GIVEN_PASSWORD" = 'TRUE'
       OR "PASSWORD_CHANGE_NEEDED" = 'TRUE')
ORDER BY "USER_NAME";

-- SAPHANA-PWD-011 | SYSTEM Account Lockout Exception Configuration | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-PWD-011' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('indexserver.ini', 'nameserver.ini')
  AND LOWER("SECTION") = 'password policy'
  AND LOWER("KEY") = 'password_lock_for_system_user'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";
