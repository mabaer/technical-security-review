-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Authentication
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/authentication.md for scope, prerequisites and limitations.

-- SAPHANA-AUTH-002 | Configured Authentication Mechanisms | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-AUTH-002' AS "CheckId",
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
  AND LOWER("SECTION") = 'authentication'
  AND LOWER("KEY") = 'authentication_methods'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";

-- SAPHANA-AUTH-004 | Account Authentication Method Assignments | Scope: Database | Mode: Opt-in
SELECT
    'SAPHANA-AUTH-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_NAME" AS "UserName",
    "USER_DEACTIVATED" AS "UserDeactivated",
    "IS_PASSWORD_ENABLED",
    "IS_KERBEROS_ENABLED",
    "IS_SAML_ENABLED",
    "IS_X509_ENABLED",
    "IS_SAP_LOGON_TICKET_ENABLED",
    "IS_SAP_ASSERTION_TICKET_ENABLED",
    "IS_JWT_ENABLED",
    "IS_LDAP_ENABLED"
FROM "SYS"."USERS"
ORDER BY "USER_NAME";

-- SAPHANA-AUTH-009 | Configured Password Hash Methods | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-AUTH-009' AS "CheckId",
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
  AND LOWER("SECTION") = 'authentication'
  AND LOWER("KEY") = 'password_hash_methods'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";
