-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Backup & Recovery | MariaDB
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MariaDB. All checks are instance scope; do not run for database-only assessments.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/backup-and-recovery.md.

-- MYSQL-BAK-003 | MariaDB Binary Log Retention and Integrity Policy | Scope: Instance | Engine: MariaDB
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
