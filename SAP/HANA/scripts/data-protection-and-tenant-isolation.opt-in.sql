-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Data Protection and Tenant Isolation
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/data-protection-and-tenant-isolation.md for scope, prerequisites and limitations.

-- SAPHANA-DAT-001 | Tenant OS Isolation Configuration | Scope: System | Mode: Opt-in
SELECT
    'SAPHANA-DAT-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" = 'global.ini'
  AND LOWER("SECTION") = 'multidb'
  AND LOWER("KEY") = 'database_isolation'
ORDER BY "LAYER_NAME", "TENANT_NAME", "HOST";

-- SAPHANA-DAT-002 | Cross-Database Access Enablement | Scope: System | Mode: Opt-in
SELECT
    'SAPHANA-DAT-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" = 'global.ini'
  AND LOWER("SECTION") = 'cross_database_access'
  AND LOWER("KEY") = 'enabled'
ORDER BY "LAYER_NAME", "TENANT_NAME", "HOST";

-- SAPHANA-DAT-003 | Cross-Database Target Allowlist | Scope: System | Mode: Opt-in
SELECT
    'SAPHANA-DAT-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" = 'global.ini'
  AND LOWER("SECTION") = 'cross_database_access'
  AND SUBSTRING(LOWER("KEY"), 1, 12) = 'targets_for_'
ORDER BY "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";
