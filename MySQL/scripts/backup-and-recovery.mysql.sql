-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Backup & Recovery | MySQL
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MySQL. All checks are instance scope; do not run for database-only assessments.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/backup-and-recovery.md.

-- MYSQL-BAK-002 | MySQL Binary Log Retention and Integrity Policy | Scope: Instance | Engine: MySQL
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
