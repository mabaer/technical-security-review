-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Encryption | MariaDB
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MariaDB. Execute only authorized statements; inspect scope annotations.
-- Select the intended database in the client for database checks; no implicit USE.
-- Independent SELECT statements; no configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/encryption.md.

-- MYSQL-ENC-005 | MariaDB Storage Encryption Configuration | Scope: Instance | Engine: MariaDB
SELECT
    'MYSQL-ENC-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'innodb_encrypt_tables',
    'innodb_encrypt_log',
    'innodb_encrypt_temporary_tables',
    'innodb_encryption_threads',
    'innodb_encryption_rotate_key_age',
    'aria_encrypt_tables',
    'encrypt_tmp_disk_tables',
    'encrypt_tmp_files')
ORDER BY VARIABLE_NAME;

-- MYSQL-ENC-007 | MariaDB Binary and Relay Log Encryption | Scope: Instance | Engine: MariaDB
SELECT
    'MYSQL-ENC-007' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.encrypt_binlog AS EncryptBinlog,
    @@GLOBAL.log_bin AS BinaryLogging;
