# Backup and Recovery

[Domain SQL script](../scripts/backup-and-recovery.sql)

**Scope and prerequisites:** Draft targets PostgreSQL 15–18; native syntax and runtime validation pending. Use an authorized, already established connection in a dedicated trusted client session with a trusted search path (pg_catalog first and no untrusted writable schemas). System catalog objects and built-in functions are schema-qualified where practical. Do not change roles, session authorization, search path, or database as part of these scripts. Connect to the approved database explicitly. Instance checks may disclose cluster-wide metadata; for database-only assessments execute only authorized Database and Connection checks. Do not grant privileges solely to run these checks. Missing rows, NULLs and errors are not evidence of secure settings. Protect output outside the repository. No business data, credentials, configuration changes, external connections or security verdicts are intended. Ordinary query logging and resource consumption may occur. Run standalone statements outside an existing transaction; retain native errors.

## PGSQL-BAK-001 — Instance WAL Durability Configuration

Retrieve settings that influence WAL generation and persistent transaction durability.

```sql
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
```

**Notes:** Instance scope. Configuration evidence only. Data checksums detect some corruption, not encryption or backup integrity. Actual durability depends on storage and OS guarantees. A checksum setting is not a verification of all pages; no disk reads or integrity verification are initiated.

**References:** [WAL settings](https://www.postgresql.org/docs/15/runtime-config-wal.html), [Preset options](https://www.postgresql.org/docs/15/runtime-config-preset.html)

## PGSQL-BAK-002 — Current Session Commit Durability Settings

Retrieve effective synchronous commit mode for the existing session.

```sql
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
```

**Notes:** Connection scope. Session-specific value; application roles, database defaults or individual transactions may differ. Synchronous replication guarantees also depend on standby configuration and operational state. No transaction or settings change is performed.

**References:** [WAL settings](https://www.postgresql.org/docs/15/runtime-config-wal.html), [Replication settings](https://www.postgresql.org/docs/15/runtime-config-replication.html)

## PGSQL-BAK-003 — WAL Archive and Recovery Configuration Indicators

Retrieve archive mode and timeout; categorize selected command and library settings without returning their values.

```sql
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
```

**Notes:** Instance scope. Nonempty is only a string category, including possible disabled/sentinel values, not proof of a functioning command or library. Restricted values may be hidden or missing. No command, library path, recovery target or destination value is returned; none is executed. Correlate with BAK-004 and existing archive evidence.

**References:** [WAL settings](https://www.postgresql.org/docs/15/runtime-config-wal.html), [Continuous archiving](https://www.postgresql.org/docs/15/continuous-archiving.html), [WAL settings (18)](https://www.postgresql.org/docs/18/runtime-config-wal.html)

## PGSQL-BAK-004 — WAL Archiving Runtime Statistics

Retrieve local archiver counters and timestamps without WAL file names.

```sql
SELECT
    'PGSQL-BAK-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    archived_count AS "ArchivedCount",
    last_archived_time AS "LastArchivedAt",
    failed_count AS "FailedCount",
    last_failed_time AS "LastFailureAt",
    stats_reset AS "StatisticsResetAt"
FROM pg_catalog.pg_stat_archiver;
```

**Notes:** Instance scope. Counters may reset and some failures are not counted. A successful archive operation does not prove continuous coverage, remote retention, backup validity or restore readiness. Zero activity can be normal on an idle or non-archiving server. Do not reset counters or force WAL switches.

**References:** [Statistics views](https://www.postgresql.org/docs/15/monitoring-stats.html), [Continuous archiving](https://www.postgresql.org/docs/15/continuous-archiving.html)

## PGSQL-BAK-005 — WAL Retention and Checkpoint Configuration

Retrieve WAL size and checkpoint settings relevant to recovery and capacity.

```sql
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
```

**Notes:** Instance scope. WAL size limits are not guaranteed retention durations or hard caps. Replication slots and archiving failures may retain additional WAL; correlate INT-007/008. No disk enumeration, checkpoint or WAL switch is performed.

**References:** [WAL configuration](https://www.postgresql.org/docs/15/wal-configuration.html), [WAL settings](https://www.postgresql.org/docs/15/runtime-config-wal.html)

## PGSQL-BAK-006 — Observed Streaming Base Backup Progress Summary

Aggregate currently reported BASE_BACKUP activity by phase.

```sql
SELECT
    'PGSQL-BAK-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    phase AS "BackupPhase",
    COUNT(*) AS "VisibleBackupCount"
FROM pg_catalog.pg_stat_progress_basebackup
GROUP BY phase
ORDER BY phase NULLS LAST;
```

**Notes:** Instance scope. Point-in-time progress, not backup history or a completion verdict. Statistics visibility may be restricted; NULL phases are unknown. Empty results do not prove absence of backups (other tools and completed operations are not represented). No backup is started or inspected.

**References:** [Progress reporting (15)](https://www.postgresql.org/docs/15/progress-reporting.html), [Progress reporting (18)](https://www.postgresql.org/docs/18/progress-reporting.html)

## PGSQL-BAK-007 — Point-in-Time Recovery Prerequisites Review

Review approved recovery documentation for continuous WAL coverage and a usable base backup.

**Notes:** Instance scope. Manual only. Compare the recorded base backup and required recovery timeline, continuous archive coverage, retention and timeline history, recovery objective, and available recovery dependencies. Consider required configuration-file backups separately because WAL does not reconstruct manual configuration file changes. Use existing redacted inventory and backup reports; do not read WAL payloads, retrieve archive or restore commands, or initiate restore operations.

**References:** [Continuous archiving and PITR](https://www.postgresql.org/docs/18/continuous-archiving.html)

## PGSQL-BAK-008 — Backup Execution History Review

Review existing records from the deployed backup tooling.

**Notes:** Instance scope. Manual only. PostgreSQL core has no universal completed-backup history catalog. Identify approved tooling (for example pgBackRest, Barman, pg_basebackup or logical dumps), examine existing timestamps, backup type, status, scope and documented verification results. Distinguish logical dumps from physical backups and recovery capabilities. Do not run tools, list remote repositories, retrieve credentials, full command lines or logs. Missing evidence is unknown, not absence of backups.

**References:** [Backup and restore](https://www.postgresql.org/docs/18/backup.html), [Base backup](https://www.postgresql.org/docs/15/app-pgbasebackup.html)

## PGSQL-BAK-009 — Backup Encryption and Storage Protection Review

Review approved non-secret evidence of backup protection and retention.

**Notes:** Instance scope. Manual only. Assess encryption at rest and in transit, restricted backup access, key recovery and rotation, immutability or isolated copies where applicable, retention and deletion controls. Include archived WAL, configuration files and logical exports. Do not access backup contents, keys, remote repositories or external providers. Record evidence scope and gaps.

**References:** [Backup and restore](https://www.postgresql.org/docs/18/backup.html), [Encryption options](https://www.postgresql.org/docs/15/encryption-options.html)

## PGSQL-BAK-010 — Recovery Readiness and Restore Test Evidence

Review existing recovery exercises and readiness evidence.

**Notes:** Instance scope. Manual only. Compare documented RPO/RTO with existing completed recovery exercise reports, recovery point and elapsed time, integrity checks, application validation, dependencies and unresolved gaps. Replication alone is not independent recovery evidence. Do not start a restore, verify backup files, promote a standby, perform failover or trigger a recovery exercise. No recovery verdict is generated automatically.

**References:** [Backup and restore](https://www.postgresql.org/docs/18/backup.html), [Continuous archiving and PITR](https://www.postgresql.org/docs/18/continuous-archiving.html)
