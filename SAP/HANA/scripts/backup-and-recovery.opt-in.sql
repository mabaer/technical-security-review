-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Backup and Recovery
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/backup-and-recovery.md for scope, prerequisites and limitations.

-- SAPHANA-BAK-003 | Log Mode and Automatic Log Backup Configuration | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-BAK-003' AS "CheckId",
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
  AND LOWER("SECTION") = 'persistence'
  AND LOWER("KEY") IN ('log_mode', 'enable_auto_log_backup')
ORDER BY "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";

-- SAPHANA-BAK-004 | Recent Backup Catalog Status Summary | Scope: Database | Mode: Opt-in
SELECT
    'SAPHANA-BAK-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "ENTRY_TYPE_NAME" AS "EntryType",
    "STATE_NAME" AS "StateName",
    COUNT(*) AS "EntryCount",
    MAX("UTC_START_TIME") AS "LatestStartUtc",
    MAX("UTC_END_TIME") AS "LatestEndUtc"
FROM "SYS"."M_BACKUP_CATALOG"
WHERE "UTC_START_TIME" >= ADD_DAYS(CURRENT_UTCTIMESTAMP, -7)
  AND "UTC_START_TIME" <= CURRENT_UTCTIMESTAMP
GROUP BY "ENTRY_TYPE_NAME", "STATE_NAME"
ORDER BY "ENTRY_TYPE_NAME", "STATE_NAME";

-- SAPHANA-BAK-005 | Reported Backup History Interruptions | Scope: Database | Mode: Opt-in
SELECT
    'SAPHANA-BAK-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "UTC_TIME" AS "DetectedAtUtc"
FROM "SYS"."M_BACKUP_HISTORY_BROKEN"
WHERE "UTC_TIME" >= ADD_DAYS(CURRENT_UTCTIMESTAMP, -30)
  AND "UTC_TIME" <= CURRENT_UTCTIMESTAMP
ORDER BY "UTC_TIME" DESC
LIMIT 100;
