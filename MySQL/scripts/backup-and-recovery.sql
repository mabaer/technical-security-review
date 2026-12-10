-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Backup & Recovery | Shared
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: Shared. All checks are instance scope; do not run for database-only assessments.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/backup-and-recovery.md.

-- MYSQL-BAK-001 | Transaction and Binary Log Durability Settings | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-BAK-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.innodb_flush_log_at_trx_commit AS InnoDBFlushLogAtTrxCommit,
    @@GLOBAL.innodb_flush_log_at_timeout AS InnoDBFlushTimeoutSeconds,
    @@GLOBAL.sync_binlog AS SyncBinlog,
    @@GLOBAL.log_bin AS BinaryLogging;

-- MYSQL-BAK-004 | Visible Backup History Table Metadata | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-BAK-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    TABLE_SCHEMA AS SchemaName,
    TABLE_NAME AS HistoryTable
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'mysql'
    AND TABLE_NAME IN ('backup_history', 'mariadb_backup_history')
    AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
