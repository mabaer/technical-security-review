-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Logging & Auditing | MySQL
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MySQL. Execute only authorized statements; inspect scope annotations.
-- Select the intended database in the client for database checks; no implicit USE.
-- Independent SELECT statements; no configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/logging-and-auditing.md.

-- MYSQL-LOG-005 | MySQL Error Log Configuration | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-LOG-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.log_error_verbosity AS LogErrorVerbosity,
    @@GLOBAL.log_timestamps AS LogTimestamps;

-- MYSQL-LOG-007 | MySQL Enterprise Audit Configuration | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-LOG-007' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'audit_log_policy',
    'audit_log_connection_policy',
    'audit_log_statement_policy',
    'audit_log_strategy',
    'audit_log_format',
    'audit_log_rotate_on_size',
    'audit_log_rotate_on_time',
    'audit_log_max_size',
    'audit_log_prune_seconds',
    'audit_log_compression',
    'audit_log_encryption')
ORDER BY VARIABLE_NAME;

-- MYSQL-LOG-009 | MySQL Audit Runtime Counters | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-LOG-009' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_status
WHERE LOWER(VARIABLE_NAME) IN (
    'audit_log_events',
    'audit_log_events_filtered',
    'audit_log_events_lost',
    'audit_log_events_written')
ORDER BY VARIABLE_NAME;
