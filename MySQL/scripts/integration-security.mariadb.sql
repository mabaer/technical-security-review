-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Integration Security | MariaDB
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MariaDB. All checks are instance scope; do not run for database-only assessments.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/integration-security.md.

-- MYSQL-INT-008 | MariaDB Replication Configuration | Scope: Instance | Engine: MariaDB
SELECT
    'MYSQL-INT-008' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.GLOBAL_VARIABLES
WHERE LOWER(VARIABLE_NAME) IN (
    'gtid_strict_mode',
    'log_slave_updates',
    'relay_log_recovery',
    'skip_slave_start',
    'slave_parallel_threads',
    'slave_parallel_mode')
ORDER BY VARIABLE_NAME;

-- MYSQL-INT-009 | MariaDB Galera Configuration | Scope: Instance | Engine: MariaDB
SELECT
    'MYSQL-INT-009' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.GLOBAL_VARIABLES
WHERE LOWER(VARIABLE_NAME) IN (
    'wsrep_on',
    'wsrep_sst_method',
    'wsrep_desync',
    'wsrep_gtid_mode')
ORDER BY VARIABLE_NAME;

-- MYSQL-INT-010 | MariaDB Galera Runtime Status | Scope: Instance | Engine: MariaDB
SELECT
    'MYSQL-INT-010' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.GLOBAL_STATUS
WHERE LOWER(VARIABLE_NAME) IN (
    'wsrep_connected',
    'wsrep_ready',
    'wsrep_cluster_status',
    'wsrep_cluster_size',
    'wsrep_local_state_comment')
ORDER BY VARIABLE_NAME;
