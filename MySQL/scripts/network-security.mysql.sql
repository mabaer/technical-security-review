-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Network Security | MySQL
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MySQL. Execute only authorized statements; inspect scope annotations.
-- Select the intended database in the client for database checks; no implicit USE.
-- Independent SELECT statements; no configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/network-security.md.

-- MYSQL-NET-004 | MySQL Current Session TLS Status | Scope: Connection | Engine: MySQL
SELECT
    'MYSQL-NET-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.session_status
WHERE LOWER(VARIABLE_NAME) IN (
    'ssl_version',
    'ssl_cipher')
ORDER BY VARIABLE_NAME;

-- MYSQL-NET-006 | MySQL Additional Interface and TLS Configuration | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-NET-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'tls_ciphersuites',
    'admin_port',
    'admin_tls_version',
    'admin_tls_ciphersuites',
    'mysqlx_port',
    'mysqlx_ssl_cipher',
    'mysqlx_tls_version')
ORDER BY VARIABLE_NAME;

-- MYSQL-NET-007 | MySQL Active TLS Channel Status | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-NET-007' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    CHANNEL AS ChannelName,
    PROPERTY AS PropertyName,
    VALUE AS PropertyValue
FROM performance_schema.tls_channel_status
WHERE LOWER(PROPERTY) IN (
    'enabled', 'current_tls_version', 'current_tls_cipher',
    'current_tls_ciphersuites'
)
ORDER BY CHANNEL, PROPERTY;
