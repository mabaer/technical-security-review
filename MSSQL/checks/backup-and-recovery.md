# Backup & Recovery

[Domain SQL script](../scripts/backup-and-recovery.sql)

**Scope and prerequisites:** Draft collection for traditional SQL Server 2017+ on Windows or Linux (runtime validation pending). Instance scope including msdb for history queries; select the intended database explicitly for manual database history checks. No backup, restore, verification or cleanup operations. Metadata visibility is permission-dependent; empty results, NULL values and SQL errors are not evidence of absence or security. Do not grant additional rights simply to run these checks. Treat collected metadata as sensitive. No automatic database switching or configuration changes.

## MSSQL-BAK-001 — Database Recovery Models

Retrieve recovery models and database state for visible databases.

```sql
SELECT
    'MSSQL-BAK-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    name AS DatabaseName,
    state_desc,
    recovery_model_desc,
    log_reuse_wait_desc,
    page_verify_option_desc,
    is_read_only
FROM sys.databases
ORDER BY database_id;
```

**Notes:** Instance scope. Recovery model describes configured recovery behavior, not backup frequency, recoverability or compliance with recovery objectives. tempdb is not backed up.

**References:** [sys.databases](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-databases-transact-sql)

## MSSQL-BAK-002 — Latest Recorded Full, Differential & Log Backups

Summarize the latest matching backup finish timestamps in the last 90 days of local history for visible databases other than tempdb.

```sql
SELECT
    'MSSQL-BAK-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    d.name AS DatabaseName,
    d.recovery_model_desc,
    MAX(CASE WHEN b.type = 'D' THEN b.backup_finish_date END) AS LastFullBackupLocalTime,
    MAX(CASE WHEN b.type = 'D' AND b.is_copy_only = 0 THEN b.backup_finish_date END) AS LastNonCopyOnlyFullBackupLocalTime,
    MAX(CASE WHEN b.type = 'I' THEN b.backup_finish_date END) AS LastDifferentialBackupLocalTime,
    MAX(CASE WHEN b.type = 'L' THEN b.backup_finish_date END) AS LastLogBackupLocalTime
FROM sys.databases AS d
LEFT JOIN msdb.dbo.backupset AS b
    ON b.database_name COLLATE DATABASE_DEFAULT = d.name COLLATE DATABASE_DEFAULT
    AND b.backup_finish_date >= DATEADD(day, -90, GETDATE())
    AND b.type IN ('D', 'I', 'L')
WHERE d.database_id <> 2
GROUP BY d.name, d.recovery_model_desc
ORDER BY d.name;
```

**Notes:** Instance scope; authorized read access to msdb required. Local history timestamps are not UTC. Name-based matches may include historical, restored or imported records for a different database of the same name; confirm identity, origin and backup chains separately. NULL means no matching visible record in the window, not no backup. Other replicas and external systems may hold history. Copy-only full backups do not establish a differential base. History queries can scan large tables; run individually or reduce the window if necessary.

**References:** [backupset](https://learn.microsoft.com/en-us/sql/relational-databases/system-tables/backupset-transact-sql), [sys.databases](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-databases-transact-sql)

## MSSQL-BAK-003 — Recent Backup Encryption & Checksum Summary

Summarize encryption and checksum metadata for backup sets recorded in the last 30 days.

```sql
SELECT
    'MSSQL-BAK-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    type AS BackupType,
    key_algorithm,
    encryptor_type,
    has_backup_checksums,
    is_damaged,
    COUNT_BIG(*) AS BackupSetCount
FROM msdb.dbo.backupset
WHERE backup_finish_date >= DATEADD(day, -30, GETDATE())
GROUP BY type, key_algorithm, encryptor_type, has_backup_checksums, is_damaged
ORDER BY type, key_algorithm, encryptor_type, has_backup_checksums, is_damaged;
```

**Notes:** Instance scope including msdb. Local history may contain records from other databases or instances. Preserve NULL and NO_Encryption values; missing explicit backup encryption metadata is not proof of plaintext (TDE or storage encryption may apply). Backup checksums and damage indicators are historical metadata, not current media validation. Aggregation may scan history; reduce the window if necessary.

**References:** [backupset](https://learn.microsoft.com/en-us/sql/relational-databases/system-tables/backupset-transact-sql)

## MSSQL-BAK-004 — Server Backup Configuration Defaults

Retrieve configured and running backup compression, checksum and media retention defaults.

```sql
SELECT
    'MSSQL-BAK-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name,
    value AS ConfiguredValue,
    value_in_use AS RunningValue,
    is_dynamic
FROM sys.configurations
WHERE name IN (N'backup compression default', N'backup checksum default', N'media retention')
ORDER BY name;
```

**Notes:** Instance scope. Defaults may be overridden by individual backup operations or external tools. Media retention is not physical deletion or msdb history retention. Missing options may be version-dependent.

**References:** [sys.configurations](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-configurations-transact-sql), [Database settings](https://learn.microsoft.com/en-us/ssms/server-properties/database-settings-page)

## MSSQL-BAK-005 — Detailed Database Backup History

Retrieve the 100 most recent matching backup sets within 90 days for the current database name.

```sql
SELECT TOP (100)
    'MSSQL-BAK-005' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_name AS DatabaseName,
    backup_set_id,
    database_guid,
    server_name AS RecordedServerName,
    backup_start_date,
    backup_finish_date,
    type AS BackupType,
    is_copy_only,
    is_snapshot,
    has_backup_checksums,
    is_damaged,
    key_algorithm,
    encryptor_type,
    expiration_date
FROM msdb.dbo.backupset
WHERE database_name COLLATE DATABASE_DEFAULT = DB_NAME() COLLATE DATABASE_DEFAULT
    AND backup_finish_date >= DATEADD(day, -90, GETDATE())
ORDER BY backup_finish_date DESC, backup_set_id DESC;
```

**Notes:** Manual only. Select the authorized database explicitly before running. Requires msdb read access; match by name, verify database identity and recorded server. Timestamps are local history values. No paths or backup media contents are read. TOP limits returned rows, not query cost.

**References:** [backupset](https://learn.microsoft.com/en-us/sql/relational-databases/system-tables/backupset-transact-sql)

## MSSQL-BAK-006 — Database Restore History

Retrieve up to 100 recent restore records for the current destination database name.

```sql
SELECT TOP (100)
    'MSSQL-BAK-006' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    destination_database_name AS DestinationDatabaseName,
    restore_history_id,
    backup_set_id,
    restore_date,
    restore_type,
    recovery
FROM msdb.dbo.restorehistory
WHERE destination_database_name COLLATE DATABASE_DEFAULT = DB_NAME() COLLATE DATABASE_DEFAULT
    AND restore_date >= DATEADD(day, -90, GETDATE())
ORDER BY restore_date DESC, restore_history_id DESC;
```

**Notes:** Manual only. Select authorized database; requires msdb read access. Local timestamps, name-based association and potentially incomplete history. A recorded restore does not prove a successful current recovery test or achievable RTO/RPO. No restore is performed.

**References:** [restorehistory](https://learn.microsoft.com/en-us/sql/relational-databases/system-tables/restorehistory-transact-sql)

## MSSQL-BAK-007 — Backup History & Media Retention

Review the configured history cleanup and media retention mechanisms.

- Review the intended backup and history retention periods in approved policy and maintenance-plan or backup-tool configuration.
- Inspect schedule metadata for authorized history cleanup jobs; do not run jobs or collect job command text. Compare media retention defaults with BAK-004 and recorded expiration metadata with BAK-005.
- Record separately: msdb history retention, backup media overwrite protection and actual storage lifecycle/retention. None implies the others.

**Notes:** Manual only. May require separately authorized backup management access. Do not execute history cleanup or delete backup files. External retention controls cannot be inferred from local SQL settings.

**References:** [Backup history and header information](https://learn.microsoft.com/en-us/sql/relational-databases/backup-restore/backup-history-and-header-information-sql-server), [History cleanup procedure reference — do not execute](https://learn.microsoft.com/en-us/sql/relational-databases/system-stored-procedures/sp-delete-backuphistory-transact-sql)

## MSSQL-BAK-008 — Backup Storage & Recovery Readiness

Review existing evidence of backup storage protection and recovery testing.

- Obtain approved documentation or existing test results for backup storage access restrictions, encryption/key recovery, immutability or offline copies, and retention.
- Review documented recovery objectives (RPO/RTO), restore test dates and outcomes, and evidence covering the relevant database and backup chain.
- Record gaps or unavailable evidence for analyst follow-up. Do not open backup files, connect to storage systems, run restore verification or initiate backups/restores as part of this check.

**Notes:** Manual only. Requires separately authorized access to existing backup evidence. This review does not itself verify backup integrity or recoverability. Never collect keys, storage credentials or signed URLs.

**References:** [Backup and restore of SQL Server databases](https://learn.microsoft.com/en-us/sql/relational-databases/backup-restore/back-up-and-restore-of-sql-server-databases)
