-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Integration Security | MySQL
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MySQL. All checks are instance scope; do not run for database-only assessments.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/integration-security.md.

-- MYSQL-INT-002 | MySQL Replication Configuration | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-INT-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'gtid_mode',
    'enforce_gtid_consistency',
    'log_replica_updates',
    'log_slave_updates',
    'relay_log_recovery',
    'skip_replica_start',
    'skip_slave_start',
    'replica_preserve_commit_order',
    'slave_preserve_commit_order')
ORDER BY VARIABLE_NAME;

-- MYSQL-INT-003 | MySQL Replication Channel Transport Configuration | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-INT-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    CHANNEL_NAME AS ChannelName,
    AUTO_POSITION AS AutoPosition,
    SSL_ALLOWED AS TlsAllowed,
    SSL_VERIFY_SERVER_CERTIFICATE AS VerifyServerCertificate,
    TLS_VERSION AS ConfiguredTlsVersions
FROM performance_schema.replication_connection_configuration
ORDER BY CHANNEL_NAME;

-- MYSQL-INT-004 | MySQL Replication Receiver Status | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-INT-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    CHANNEL_NAME AS ChannelName,
    SERVICE_STATE AS ReceiverState,
    LAST_ERROR_NUMBER AS LastErrorNumber
FROM performance_schema.replication_connection_status
ORDER BY CHANNEL_NAME;

-- MYSQL-INT-005 | MySQL Replication Applier Status | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-INT-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    CHANNEL_NAME AS ChannelName,
    SERVICE_STATE AS ApplierState,
    REMAINING_DELAY AS RemainingConfiguredDelaySeconds,
    COUNT_TRANSACTIONS_RETRIES AS TransactionRetries
FROM performance_schema.replication_applier_status
ORDER BY CHANNEL_NAME;

-- MYSQL-INT-006 | MySQL Group Replication Transport Policy | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-INT-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'group_replication_ssl_mode',
    'group_replication_recovery_use_ssl',
    'group_replication_recovery_ssl_verify_server_cert',
    'group_replication_communication_stack',
    'group_replication_single_primary_mode')
ORDER BY VARIABLE_NAME;

-- MYSQL-INT-007 | MySQL Group Replication Member State Summary | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-INT-007' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    MEMBER_STATE AS MemberState,
    MEMBER_ROLE AS MemberRole,
    COUNT(*) AS MemberCount
FROM performance_schema.replication_group_members
GROUP BY MEMBER_STATE, MEMBER_ROLE
ORDER BY MEMBER_STATE, MEMBER_ROLE;
