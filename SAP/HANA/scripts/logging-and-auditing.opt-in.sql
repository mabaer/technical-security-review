-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Logging and Auditing
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/logging-and-auditing.md for scope, prerequisites and limitations.

-- SAPHANA-LOG-002 | Database Audit Activation Configuration | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-LOG-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('global.ini', 'nameserver.ini')
  AND LOWER("SECTION") = 'auditing configuration'
  AND LOWER("KEY") IN ('global_auditing_state')
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";

-- SAPHANA-LOG-003 | Audit Trail Destination Configuration | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-LOG-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('global.ini', 'nameserver.ini')
  AND LOWER("SECTION") = 'auditing configuration'
  AND LOWER("KEY") IN ('default_audit_trail_type')
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";

-- SAPHANA-LOG-004 | Audit Policy Action and Outcome Coverage | Scope: Database | Mode: Opt-in
SELECT
    'SAPHANA-LOG-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "AUDIT_POLICY_NAME",
    "EVENT_ACTION",
    "EVENT_STATUS",
    "EVENT_LEVEL",
    "IS_AUDIT_POLICY_ACTIVE",
    "IS_DATABASE_LOCAL"
FROM "SYS"."AUDIT_POLICIES"
GROUP BY "AUDIT_POLICY_NAME", "EVENT_ACTION", "EVENT_STATUS", "EVENT_LEVEL",
         "IS_AUDIT_POLICY_ACTIVE", "IS_DATABASE_LOCAL"
ORDER BY "AUDIT_POLICY_NAME", "EVENT_ACTION", "EVENT_STATUS";
