-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Network Security | MariaDB
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MariaDB. Execute only authorized statements; inspect scope annotations.
-- Select the intended database in the client for database checks; no implicit USE.
-- Independent SELECT statements; no configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/network-security.md.

-- MYSQL-NET-005 | MariaDB Current Session TLS Status | Scope: Connection | Engine: MariaDB
SELECT
    'MYSQL-NET-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.session_status
WHERE LOWER(VARIABLE_NAME) IN (
    'ssl_version',
    'ssl_cipher')
ORDER BY VARIABLE_NAME;

-- MYSQL-NET-008 | MariaDB TLS Availability Indicators | Scope: Instance | Engine: MariaDB
SELECT
    'MYSQL-NET-008' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'have_ssl',
    'have_openssl',
    'version_ssl_library')
ORDER BY VARIABLE_NAME;
