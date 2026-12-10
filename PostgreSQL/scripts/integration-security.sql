-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | Integration Security
-- Draft targets PostgreSQL 15–18 (not runtime-tested).
-- Use an authorized existing connection and trusted search path.
-- Includes instance-wide checks; execute only authorized statements.
-- Independent SELECT statements; no implicit database or role switching.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/integration-security.md.

-- PGSQL-INT-001 | Installed Extension Inventory | Scope: Database
SELECT
    'PGSQL-INT-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    e.extname AS "ExtensionName",
    e.extversion AS "ExtensionVersion",
    n.nspname AS "AssociatedSchema",
    r.rolname AS "OwnerRole",
    e.extrelocatable AS "Relocatable"
FROM pg_catalog.pg_extension AS e
JOIN pg_catalog.pg_namespace AS n ON n.oid = e.extnamespace
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = e.extowner
ORDER BY e.extname;

-- PGSQL-INT-002 | Procedural Language Trust Inventory | Scope: Database
SELECT
    'PGSQL-INT-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    l.lanname AS "LanguageName",
    r.rolname AS "OwnerRole",
    l.lanispl AS "ProceduralLanguageIndicator",
    l.lanpltrusted AS "TrustedLanguage"
FROM pg_catalog.pg_language AS l
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = l.lanowner
ORDER BY l.lanname;

-- PGSQL-INT-003 | Foreign Data Wrapper Inventory | Scope: Database
SELECT
    'PGSQL-INT-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    f.fdwname AS "WrapperName",
    r.rolname AS "OwnerRole",
    f.fdwhandler <> 0 AS "HandlerConfigured",
    f.fdwvalidator <> 0 AS "ValidatorConfigured"
FROM pg_catalog.pg_foreign_data_wrapper AS f
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = f.fdwowner
ORDER BY f.fdwname;

-- PGSQL-INT-004 | Foreign Server Definition Metadata | Scope: Database
SELECT
    'PGSQL-INT-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    s.srvname AS "ServerName",
    f.fdwname AS "WrapperName",
    r.rolname AS "OwnerRole"
FROM pg_catalog.pg_foreign_server AS s
JOIN pg_catalog.pg_foreign_data_wrapper AS f ON f.oid = s.srvfdw
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = s.srvowner
ORDER BY s.srvname;

-- PGSQL-INT-005 | Foreign Table Registration Metadata | Scope: Database
SELECT
    'PGSQL-INT-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName",
    c.relname AS "ForeignTableName",
    s.srvname AS "ServerName",
    f.fdwname AS "WrapperName"
FROM pg_catalog.pg_foreign_table AS t
JOIN pg_catalog.pg_class AS c ON c.oid = t.ftrelid
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
JOIN pg_catalog.pg_foreign_server AS s ON s.oid = t.ftserver
JOIN pg_catalog.pg_foreign_data_wrapper AS f ON f.oid = s.srvfdw
ORDER BY n.nspname, c.relname;

-- PGSQL-INT-006 | Logical Replication Publication Inventory | Scope: Database
SELECT
    'PGSQL-INT-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    p.pubname AS "PublicationName",
    r.rolname AS "OwnerRole",
    p.puballtables AS "AllTables",
    p.pubinsert AS "PublishInsert",
    p.pubupdate AS "PublishUpdate",
    p.pubdelete AS "PublishDelete",
    p.pubtruncate AS "PublishTruncate",
    p.pubviaroot AS "PublishViaPartitionRoot"
FROM pg_catalog.pg_publication AS p
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = p.pubowner
ORDER BY p.pubname;

-- PGSQL-INT-007 | Replication Capacity and Retention Configuration | Scope: Instance
SELECT
    'PGSQL-INT-007' AS "CheckId",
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
    'max_wal_senders',
    'max_replication_slots',
    'max_slot_wal_keep_size',
    'wal_keep_size',
    'max_logical_replication_workers',
    'max_sync_workers_per_subscription',
    'max_parallel_apply_workers_per_subscription',
    'wal_sender_timeout',
    'wal_receiver_timeout',
    'hot_standby',
    'hot_standby_feedback',
    'idle_replication_slot_timeout'
)
ORDER BY name;

-- PGSQL-INT-008 | Replication Slot Inventory and Retention State | Scope: Instance
SELECT
    'PGSQL-INT-008' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    slot_name AS "SlotName",
    slot_type AS "SlotType",
    database AS "DatabaseName",
    plugin AS "OutputPlugin",
    temporary AS "Temporary",
    active AS "Active",
    wal_status AS "WalStatus",
    safe_wal_size AS "SafeWalSizeBytes"
FROM pg_catalog.pg_replication_slots
ORDER BY slot_name;

-- PGSQL-INT-009 | Observed WAL Sender State Summary | Scope: Instance
SELECT
    'PGSQL-INT-009' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    state AS "SenderState",
    sync_state AS "SynchronizationState",
    COUNT(*) AS "VisibleSenderCount"
FROM pg_catalog.pg_stat_replication
GROUP BY state, sync_state
ORDER BY state NULLS LAST, sync_state NULLS LAST;

-- PGSQL-INT-010 | Observed WAL Receiver State | Scope: Instance
SELECT
    'PGSQL-INT-010' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    status AS "ReceiverStatus",
    last_msg_receipt_time AS "LastMessageReceivedAt"
FROM pg_catalog.pg_stat_wal_receiver;
