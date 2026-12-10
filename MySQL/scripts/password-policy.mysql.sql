-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Password Policy | MySQL
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MySQL. Instance-wide checks only; execute only authorized statements.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/password-policy.md.

-- MYSQL-PWD-002 | MySQL Global Password Reuse & Verification Defaults | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-PWD-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.password_history AS PasswordHistoryCount,
    @@GLOBAL.password_reuse_interval AS PasswordReuseIntervalDays,
    @@GLOBAL.password_require_current AS PasswordRequireCurrent;

-- MYSQL-PWD-003 | MySQL Password Validation Settings | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-PWD-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'validate_password.policy', 'validate_password.length',
    'validate_password.mixed_case_count', 'validate_password.number_count',
    'validate_password.special_char_count', 'validate_password.check_user_name',
    'validate_password_policy', 'validate_password_length',
    'validate_password_mixed_case_count', 'validate_password_number_count',
    'validate_password_special_char_count', 'validate_password_check_user_name')
ORDER BY VARIABLE_NAME;
