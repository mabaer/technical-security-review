-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | Security Configuration
-- Draft targets PostgreSQL 15–18 (not runtime-tested).
-- Use an authorized existing connection and trusted search path.
-- Includes instance-wide checks; execute only authorized statements.
-- Independent SELECT statements; no implicit database or role switching.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/security-configuration.md.

-- PGSQL-CFG-001 | Instance Connection Limits | Scope: Instance
SELECT
    'PGSQL-CFG-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'max_connections',
    'superuser_reserved_connections',
    'reserved_connections',
    'max_worker_processes',
    'max_prepared_transactions'
)
ORDER BY name;

-- PGSQL-CFG-002 | Current Session Timeout Settings | Scope: Connection
SELECT
    'PGSQL-CFG-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'statement_timeout',
    'lock_timeout',
    'idle_in_transaction_session_timeout',
    'idle_session_timeout',
    'transaction_timeout'
)
ORDER BY name;

-- PGSQL-CFG-003 | Current Schema Search Path | Scope: Connection
SELECT
    'PGSQL-CFG-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
pg_catalog.current_setting('search_path') AS "ConfiguredSearchPath",
    pg_catalog.current_schemas(false) AS "ExplicitResolvedSchemas",
    pg_catalog.current_schemas(true) AS "ResolvedSchemasWithImplicit";

-- PGSQL-CFG-004 | Current Transaction & Row Security Settings | Scope: Connection
SELECT
    'PGSQL-CFG-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'default_transaction_read_only',
    'transaction_read_only',
    'default_transaction_isolation',
    'transaction_isolation',
    'default_transaction_deferrable',
    'transaction_deferrable',
    'row_security'
)
ORDER BY name;

-- PGSQL-CFG-005 | Developer & Integrity Protection Settings | Scope: Connection
SELECT
    'PGSQL-CFG-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'allow_system_table_mods',
    'ignore_system_indexes',
    'ignore_invalid_pages',
    'zero_damaged_pages'
)
ORDER BY name;

-- PGSQL-CFG-006 | Selected Pending Restart Indicators | Scope: Instance
SELECT
    'PGSQL-CFG-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
name AS "SettingName",
    pending_restart AS "PendingRestart",
    source AS "Source",
    context AS "Context"
FROM pg_catalog.pg_settings
WHERE context = 'postmaster'
    AND name IN (
        'max_connections', 'superuser_reserved_connections',
        'reserved_connections', 'max_worker_processes',
        'max_prepared_transactions', 'shared_preload_libraries',
        'listen_addresses', 'port', 'wal_level', 'max_wal_senders'
    )
ORDER BY name;
