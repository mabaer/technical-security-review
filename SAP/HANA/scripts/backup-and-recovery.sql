-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Backup and Recovery
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- Default checks only; see opt-in script and documentation for additional checks.
-- See ../checks/backup-and-recovery.md for scope, prerequisites and limitations.

-- SAPHANA-BAK-001 | Log Backup Interval Configuration | Scope: Database
SELECT
    'SAPHANA-BAK-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "LOG_BACKUP_TIMEOUT" AS "LogBackupTimeoutSeconds",
    "LOG_BACKUP_INTERVAL_MODE" AS "LogBackupIntervalMode"
FROM "SYS"."M_BACKUP_CONFIGURATION";

-- SAPHANA-BAK-002 | Customer-Specific Configuration Backup Setting | Scope: Database
SELECT
    'SAPHANA-BAK-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "INCLUDE_CONFIGURATION_BACKUP" AS "IncludeConfigurationBackup"
FROM "SYS"."M_BACKUP_CONFIGURATION";
