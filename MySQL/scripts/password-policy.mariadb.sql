-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Password Policy | MariaDB
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MariaDB. Instance-wide checks only; execute only authorized statements.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/password-policy.md.

-- MYSQL-PWD-004 | MariaDB Password Validation Plugin Inventory | Scope: Instance | Engine: MariaDB
SELECT
    'MYSQL-PWD-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    PLUGIN_NAME AS PluginName,
    PLUGIN_STATUS AS PluginStatus,
    LOAD_OPTION AS LoadOption
FROM information_schema.PLUGINS
WHERE LOWER(PLUGIN_NAME) IN (
    'simple_password_check', 'cracklib_password_check', 'password_reuse_check')
ORDER BY PLUGIN_NAME;

-- MYSQL-PWD-005 | MariaDB Password Validation & Reuse Settings | Scope: Instance | Engine: MariaDB
SELECT
    'MYSQL-PWD-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.GLOBAL_VARIABLES
WHERE LOWER(VARIABLE_NAME) IN (
    'strict_password_validation', 'simple_password_check_minimal_length',
    'simple_password_check_digits', 'simple_password_check_letters_same_case',
    'simple_password_check_other_characters', 'password_reuse_check_interval',
    'secure_timestamp')
ORDER BY VARIABLE_NAME;
