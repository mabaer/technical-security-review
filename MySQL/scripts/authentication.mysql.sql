-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Authentication | MySQL
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MySQL. Instance-wide checks only; execute only authorized statements.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/authentication.md.

-- MYSQL-AUTH-002 | MySQL Authentication Policy & Compatibility Settings | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-AUTH-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'authentication_policy', 'default_authentication_plugin',
    'mysql_native_password', 'disconnect_on_expired_password')
ORDER BY VARIABLE_NAME;
