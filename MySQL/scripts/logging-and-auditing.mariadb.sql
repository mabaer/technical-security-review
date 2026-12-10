-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Logging & Auditing | MariaDB
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MariaDB. Execute only authorized statements; inspect scope annotations.
-- Select the intended database in the client for database checks; no implicit USE.
-- Independent SELECT statements; no configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/logging-and-auditing.md.

-- MYSQL-LOG-006 | MariaDB Error Log Configuration | Scope: Instance | Engine: MariaDB
SELECT
    'MYSQL-LOG-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.log_warnings AS LogWarnings;

-- MYSQL-LOG-008 | MariaDB Audit Plugin Configuration | Scope: Instance | Engine: MariaDB
SELECT
    'MYSQL-LOG-008' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'server_audit_logging',
    'server_audit_events',
    'server_audit_output_type',
    'server_audit_file_rotate_size',
    'server_audit_file_rotations',
    'server_audit_query_log_limit')
ORDER BY VARIABLE_NAME;

-- MYSQL-LOG-010 | MariaDB Audit Runtime Status | Scope: Instance | Engine: MariaDB
SELECT
    'MYSQL-LOG-010' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.global_status
WHERE LOWER(VARIABLE_NAME) IN (
    'server_audit_active',
    'server_audit_writes_failed')
ORDER BY VARIABLE_NAME;
