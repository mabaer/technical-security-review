-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | Logging & Auditing
-- Draft targets PostgreSQL 15–18 (not runtime-tested).
-- Use an authorized existing connection and trusted search path.
-- Execute only authorized statements; no implicit database or role switching.
-- Independent SELECT statements; native errors remain visible.
-- Manual-only checks are documented in ../checks/logging-and-auditing.md.

-- PGSQL-LOG-001 | Log Collector and Destination Configuration | Scope: Instance
SELECT
    'PGSQL-LOG-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'logging_collector',
    'log_destination',
    'syslog_facility',
    'syslog_sequence_numbers',
    'syslog_split_messages'
)
ORDER BY name;

-- PGSQL-LOG-002 | Connection and Disconnection Logging | Scope: Connection
SELECT
    'PGSQL-LOG-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'log_connections',
    'log_disconnections',
    'log_hostname'
)
ORDER BY name;

-- PGSQL-LOG-003 | Statement and Duration Logging | Scope: Connection
SELECT
    'PGSQL-LOG-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'log_statement',
    'log_duration',
    'log_min_duration_statement',
    'log_min_duration_sample',
    'log_statement_sample_rate',
    'log_transaction_sample_rate'
)
ORDER BY name;

-- PGSQL-LOG-004 | Error and Security-Relevant Diagnostic Logging | Scope: Connection
SELECT
    'PGSQL-LOG-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'log_min_messages',
    'log_min_error_statement',
    'log_error_verbosity',
    'log_lock_waits',
    'log_temp_files',
    'log_checkpoints'
)
ORDER BY name;

-- PGSQL-LOG-005 | Statement Parameter Logging Exposure | Scope: Connection
SELECT
    'PGSQL-LOG-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'log_parameter_max_length',
    'log_parameter_max_length_on_error'
)
ORDER BY name;

-- PGSQL-LOG-006 | Local Log Rotation and File Permissions | Scope: Instance
SELECT
    'PGSQL-LOG-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'log_rotation_age',
    'log_rotation_size',
    'log_truncate_on_rotation',
    'log_file_mode'
)
ORDER BY name;

-- PGSQL-LOG-007 | pgAudit Extension Registration | Scope: Database
SELECT
    'PGSQL-LOG-007' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    e.extname AS "ExtensionName",
    e.extversion AS "ExtensionVersion",
    n.nspname AS "ExtensionSchema",
    pg_catalog.pg_get_userbyid(e.extowner) AS "Owner"
FROM pg_catalog.pg_extension AS e
JOIN pg_catalog.pg_namespace AS n ON n.oid = e.extnamespace
WHERE e.extname = 'pgaudit';

-- PGSQL-LOG-008 | Effective pgAudit Settings | Scope: Connection
SELECT
    'PGSQL-LOG-008' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'pgaudit.log',
    'pgaudit.log_catalog',
    'pgaudit.log_relation',
    'pgaudit.log_parameter',
    'pgaudit.log_parameter_max_size',
    'pgaudit.log_statement',
    'pgaudit.log_statement_once',
    'pgaudit.log_rows',
    'pgaudit.log_level',
    'pgaudit.log_client'
)
ORDER BY name;
