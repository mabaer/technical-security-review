-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Encryption | MySQL
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MySQL. Execute only authorized statements; inspect scope annotations.
-- Select the intended database in the client for database checks; no implicit USE.
-- Independent SELECT statements; no configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/encryption.md.

-- MYSQL-ENC-002 | MySQL InnoDB Encryption Defaults and Log Settings | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-ENC-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'default_table_encryption',
    'table_encryption_privilege_check',
    'innodb_redo_log_encrypt',
    'innodb_undo_log_encrypt')
ORDER BY VARIABLE_NAME;

-- MYSQL-ENC-003 | MySQL Selected Database Default Encryption | Scope: Database | Engine: MySQL
SELECT
    'MYSQL-ENC-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    SCHEMA_NAME AS DatabaseName,
    DEFAULT_ENCRYPTION AS DefaultEncryption
FROM information_schema.SCHEMATA
WHERE CAST(SCHEMA_NAME AS BINARY) = CAST(DATABASE() AS BINARY);

-- MYSQL-ENC-004 | MySQL Keyring Component Status | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-ENC-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    STATUS_KEY AS PropertyName,
    STATUS_VALUE AS PropertyValue
FROM performance_schema.keyring_component_status
WHERE LOWER(STATUS_KEY) IN ('component_name', 'component_status')
ORDER BY STATUS_KEY;

-- MYSQL-ENC-006 | MySQL Binary and Relay Log Encryption | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-ENC-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'binlog_encryption',
    'log_bin')
ORDER BY VARIABLE_NAME;
