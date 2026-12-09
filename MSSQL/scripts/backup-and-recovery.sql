-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Backup & Recovery
-- Draft: intended for traditional SQL Server 2017+; runtime validation pending.
-- Instance scope including msdb for history queries; select the intended database explicitly for manual database history checks. No backup, restore, verification or cleanup operations.
-- Each SELECT is independent. Run selected statements or the complete file.
-- No GO or client-specific directives. Native errors remain visible; a batch error
-- may prevent subsequent statements from running. Re-run checks independently.
-- Empty results / NULL values do not prove absence or security. No automatic verdicts.
-- Manual-only checks are documented in ../checks/backup-and-recovery.md.

-- MSSQL-BAK-001 | Database Recovery Models | Scope: Instance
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

-- MSSQL-BAK-002 | Latest Recorded Full, Differential & Log Backups | Scope: Instance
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

-- MSSQL-BAK-003 | Recent Backup Encryption & Checksum Summary | Scope: Instance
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

-- MSSQL-BAK-004 | Server Backup Configuration Defaults | Scope: Instance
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
