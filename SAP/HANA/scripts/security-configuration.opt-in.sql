-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Security Configuration
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/security-configuration.md for scope, prerequisites and limitations.

-- SAPHANA-CFG-002 | Idle Connection Timeout Configuration | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-CFG-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('global.ini', 'indexserver.ini', 'nameserver.ini')
  AND LOWER("SECTION") = 'session'
  AND LOWER("KEY") = 'idle_connection_timeout'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";

-- SAPHANA-CFG-003 | Statement Timeout Configuration | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-CFG-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('global.ini', 'indexserver.ini', 'nameserver.ini')
  AND LOWER("SECTION") = 'session'
  AND LOWER("KEY") = 'statement_timeout'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";

-- SAPHANA-CFG-004 | Secure CLIENT Parameter Policy | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-CFG-004' AS "CheckId",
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
  AND LOWER("SECTION") = 'authorization'
  AND LOWER("KEY") = 'secure_client_parameter'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";

-- SAPHANA-CFG-005 | Internal Support Role Grant Limit | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-CFG-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('indexserver.ini')
  AND LOWER("SECTION") = 'authorization'
  AND LOWER("KEY") = 'internal_support_user_limit'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";

-- SAPHANA-CFG-006 | Effective Security Parameter and Restart Evidence | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-CFG-006' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "HOST" AS "ServiceHost",
    "PORT" AS "ServicePort",
    "FILE_NAME" AS "FileName",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ReportedEffectiveValue",
    "RAW_VALUE" AS "RawConfiguredValue",
    "LAYER_NAME" AS "SourceLayer",
    "RESTART_REQUIRED" AS "RestartRequired"
FROM "SYS"."M_CONFIGURATION_PARAMETER_VALUES"
WHERE ("FILE_NAME" IN ('global.ini', 'indexserver.ini', 'nameserver.ini')
       AND LOWER("SECTION") = 'session'
       AND LOWER("KEY") IN ('idle_connection_timeout', 'statement_timeout'))
   OR ("FILE_NAME" = 'global.ini' AND LOWER("SECTION") = 'authorization'
       AND LOWER("KEY") = 'secure_client_parameter')
   OR ("FILE_NAME" = 'indexserver.ini' AND LOWER("SECTION") = 'authorization'
       AND LOWER("KEY") = 'internal_support_user_limit')
ORDER BY "HOST", "PORT", "FILE_NAME", "SECTION", "KEY";
