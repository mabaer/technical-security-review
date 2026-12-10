-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | Backup and Recovery
-- Draft targets PostgreSQL 15–18 (not runtime-tested).
-- Use an authorized existing connection and trusted search path.
-- Includes instance-wide checks; execute only authorized statements.
-- Independent SELECT statements; no implicit database or role switching.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/backup-and-recovery.md.

-- PGSQL-BAK-001 | Instance WAL Durability Configuration | Scope: Instance
SELECT
    'PGSQL-BAK-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'wal_level',
    'fsync',
    'full_page_writes',
    'wal_sync_method',
    'wal_log_hints',
    'data_checksums'
)
ORDER BY name;

-- PGSQL-BAK-002 | Current Session Commit Durability Settings | Scope: Connection
SELECT
    'PGSQL-BAK-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'synchronous_commit'
)
ORDER BY name;

-- PGSQL-BAK-003 | WAL Archive and Recovery Configuration Indicators | Scope: Instance
SELECT
    'PGSQL-BAK-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    CASE
        WHEN name IN ('archive_mode', 'archive_timeout') THEN setting
        WHEN setting IS NULL THEN 'unknown'
        WHEN setting = '' THEN 'empty'
        ELSE 'nonempty'
    END AS "ValueOrPresenceIndicator",
    CASE WHEN name IN ('archive_mode', 'archive_timeout')
        THEN 'native_value' ELSE 'presence_only' END AS "EvidenceType",
    unit AS "Unit",
    source AS "Source",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'archive_mode', 'archive_timeout', 'archive_command',
    'archive_library', 'restore_command'
)
ORDER BY name;

-- PGSQL-BAK-004 | WAL Archiving Runtime Statistics | Scope: Instance
SELECT
    'PGSQL-BAK-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    archived_count AS "ArchivedCount",
    last_archived_time AS "LastArchivedAt",
    failed_count AS "FailedCount",
    last_failed_time AS "LastFailureAt",
    stats_reset AS "StatisticsResetAt"
FROM pg_catalog.pg_stat_archiver;

-- PGSQL-BAK-005 | WAL Retention and Checkpoint Configuration | Scope: Instance
SELECT
    'PGSQL-BAK-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'min_wal_size',
    'max_wal_size',
    'checkpoint_timeout',
    'checkpoint_completion_target'
)
ORDER BY name;

-- PGSQL-BAK-006 | Observed Streaming Base Backup Progress Summary | Scope: Instance
SELECT
    'PGSQL-BAK-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    phase AS "BackupPhase",
    COUNT(*) AS "VisibleBackupCount"
FROM pg_catalog.pg_stat_progress_basebackup
GROUP BY phase
ORDER BY phase NULLS LAST;
