# Backup & Recovery

[Shared domain SQL script](../scripts/backup-and-recovery.sql) · [MySQL-specific script](../scripts/backup-and-recovery.mysql.sql) · [MariaDB-specific script](../scripts/backup-and-recovery.mariadb.sql)

**Scope and prerequisites:** Draft collection targeting MySQL 8.0 / 8.4 and MariaDB 10.11 / 11.4; native syntax and runtime validation pending. Use an authorized, already established connection to the intended server. Confirm engine/version (MYSQL-SYS-001), then run only authorized statements from shared and applicable engine-specific scripts. All checks require instance-level assessment authorization; do not run for database-only assessments. No implicit database switching, privilege changes or external connections. Do not grant additional access merely for collection. Metadata visibility, privileges and feature availability vary; empty results, NULL and errors do not establish absence or secure configuration. Preserve native errors and protect evidence outside the repository. Disable client auto-reconnect and local file loading where possible; use an authenticated, verified encrypted connection. Normal database logging may record collection queries.

## MYSQL-BAK-001 — Transaction and Binary Log Durability Settings

Retrieve configured InnoDB commit and binary log synchronization settings.

```sql
SELECT
    'MYSQL-BAK-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.innodb_flush_log_at_trx_commit AS InnoDBFlushLogAtTrxCommit,
    @@GLOBAL.innodb_flush_log_at_timeout AS InnoDBFlushTimeoutSeconds,
    @@GLOBAL.sync_binlog AS SyncBinlog,
    @@GLOBAL.log_bin AS BinaryLogging;
```

**Notes:** Instance scope. Engine: Shared. InnoDB and binary log durability settings affect different persistence paths. Sync values alone cannot establish data-loss bounds under OS, storage, power or engine failures. Overlaps LOG-003 for correlation. No writes or flushes.

**References:** [MySQL InnoDB variables](https://dev.mysql.com/doc/refman/8.4/en/innodb-parameters.html), [MySQL binary log options](https://dev.mysql.com/doc/refman/8.4/en/replication-options-binary-log.html), [MariaDB InnoDB variables](https://mariadb.com/docs/server/server-usage/storage-engines/innodb/innodb-system-variables), [MariaDB replication variables](https://mariadb.com/docs/server/ha-and-performance/standard-replication/replication-and-binary-log-system-variables)

## MYSQL-BAK-002 — MySQL Binary Log Retention and Integrity Policy

Retrieve configured binary log expiration, purge and integrity settings.

```sql
SELECT
    'MYSQL-BAK-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'binlog_expire_logs_seconds',
    'binlog_expire_logs_auto_purge',
    'expire_logs_days',
    'binlog_checksum',
    'binlog_error_action')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MySQL. Auto-purge control requires 8.0.29+; legacy expire_logs_days may be absent in newer releases. Zero expiration or disabled auto-purge does not prove indefinite retention; manual purges and external retention still matter. No log files or contents are read. Correlate LOG-003 and ENC-006.

**References:** [MySQL binary log options](https://dev.mysql.com/doc/refman/8.4/en/replication-options-binary-log.html), [MySQL 8.0 binary log options](https://dev.mysql.com/doc/refman/8.0/en/replication-options-binary-log.html)

## MYSQL-BAK-003 — MariaDB Binary Log Retention and Integrity Policy

Retrieve configured binary log expiration and checksum settings.

```sql
SELECT
    'MYSQL-BAK-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.GLOBAL_VARIABLES
WHERE LOWER(VARIABLE_NAME) IN (
    'binlog_expire_logs_seconds',
    'expire_logs_days',
    'binlog_checksum')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MariaDB. For target MariaDB versions the expiration variables are aliases; do not treat them as independent retention policies. Configured expiry is not evidence that required logs survive on disk or in backups. No log files or contents read. Correlate LOG-003 and ENC-007.

**References:** [MariaDB replication variables](https://mariadb.com/docs/server/ha-and-performance/standard-replication/replication-and-binary-log-system-variables), [MariaDB binary log retention](https://mariadb.com/docs/server/server-management/server-monitoring-logs/binary-log/using-and-maintaining-the-binary-log)

## MYSQL-BAK-004 — Visible Backup History Table Metadata

Identify visible optional backup-tool history tables by name only.

```sql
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
```

**Notes:** Instance scope. Engine: Shared. Only metadata for the named local system-schema tables is requested; no table statistics or history records. MySQL Enterprise Backup and MariaDB Backup use different optional history tables. Presence does not establish successful backups; absence can reflect privileges, disabled history or another backup solution. Do not create the tables or elevate privileges.

**References:** [MySQL Enterprise Backup logging](https://dev.mysql.com/doc/mysql-enterprise-backup/8.4/en/trouble.logging.html), [MariaDB Backup overview](https://mariadb.com/docs/server/server-usage/backup-and-restore/mariadb-backup/mariadb-backup-overview)

## MYSQL-BAK-005 — MySQL Enterprise Backup History Review

Review up to 100 recent records from an existing Enterprise Backup history table.

```sql
SELECT start_time, end_time, backup_type, exit_state, last_error_code
FROM mysql.backup_history
ORDER BY start_time DESC, backup_id DESC
LIMIT 100;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. Applies only to existing MySQL Enterprise Backup history with the documented schema; confirm columns and permissions before execution. Timestamps use session timezone. Row limit bounds output, not query cost. A successful record may not reflect a subsequent apply-log failure; verify existing sanitized job completion evidence. Exclude tool_name (full command), last_error (free text), destinations, paths and other unselected fields. Do not run backup tooling.

**References:** [MySQL Enterprise Backup logging](https://dev.mysql.com/doc/mysql-enterprise-backup/8.4/en/trouble.logging.html)

## MYSQL-BAK-006 — MariaDB Backup History Review

Review up to 100 recent records from the optional MariaDB Backup history table.

```sql
SELECT start_time, end_time, incremental, partial
FROM mysql.mariadb_backup_history
ORDER BY start_time DESC, end_time DESC
LIMIT 100;
```

**Notes:** Instance scope. Engine: MariaDB. Manual-only. Target MariaDB 10.11+ with existing history tracking; verify installed backup-tool schema and authorization. Timestamps use session timezone. No exit status is inferred from these columns; confirm actual job results from sanitized external evidence. Row limit bounds output, not query cost. Excludes tool_command, paths, identifiers and log positions. Do not enable history or run backup tooling.

**References:** [MariaDB Backup overview](https://mariadb.com/docs/server/server-usage/backup-and-restore/mariadb-backup/mariadb-backup-overview), [MariaDB Backup options](https://mariadb.com/docs/server/server-usage/backup-and-restore/mariadb-backup/mariadb-backup-options), [MariaDB Backup file metadata](https://mariadb.com/docs/server/server-usage/backup-and-restore/mariadb-backup/files-created-by-mariadb-backup)

## MYSQL-BAK-007 — Point-in-Time Recovery Prerequisites

Correlate existing backup and binary log evidence with recovery objectives.

```sql
-- Reuse LOG-003, BAK-001 through BAK-006 and ENC-006/007 as applicable.
-- Review existing evidence of a consistent base backup, continuous log coverage,
-- recovery coordinates, retention, integrity and access to required recovery keys.
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Manual correlation. Confirm backup scope, log chain continuity and off-host retention against the required RPO. Do not enumerate log files via external storage, read binary log payloads, execute mysqlbinlog, replay logs or perform restores. Current log enablement is not proof of PITR capability.

**References:** [MySQL PITR](https://dev.mysql.com/doc/refman/8.4/en/point-in-time-recovery.html), [MariaDB PITR](https://mariadb.com/docs/server/server-usage/backup-and-restore/mariadb-backup/point-in-time-recovery-pitr-mariadb-backup)

## MYSQL-BAK-008 — Backup Encryption and Storage Protection Review

Review separately approved evidence of backup storage protection.

```sql
-- Review existing sanitized backup policy and storage control evidence.
-- Record encryption at rest/in transit, key custody, access restrictions,
-- independent/off-host copies, immutability and retention enforcement.
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Manual correlation only. Review backup artifacts independently of live database encryption. Include logical exports, physical backups, archived logs, temporary files and backup metadata. Do not retrieve backup data, connect to storage providers, inspect credential files or export recovery keys.

**References:** [MySQL backup methods](https://dev.mysql.com/doc/refman/8.4/en/backup-methods.html), [MariaDB Backup options](https://mariadb.com/docs/server/server-usage/backup-and-restore/mariadb-backup/mariadb-backup-options)

## MYSQL-BAK-009 — Recovery Readiness and Restore Test Evidence

Review existing backup job and recovery exercise evidence.

```sql
-- Review existing approved recovery procedures and completed test reports.
-- Record tested restore scope, recovery point, elapsed recovery time,
-- verification outcomes, dependencies and unresolved gaps.
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Manual correlation only. Compare documented RPO/RTO to tested outcomes; review full/incremental chain preparation, version compatibility and recoverability of required key material without collecting it. Replication availability is not a substitute for backups. No backup, prepare, restore, verification, failover or recovery operation is initiated.

**References:** [MySQL backup and recovery](https://dev.mysql.com/doc/refman/8.4/en/backup-and-recovery.html), [MariaDB full backup and restore](https://mariadb.com/docs/server/server-usage/backup-and-restore/mariadb-backup/full-backup-and-restore-with-mariadb-backup)
