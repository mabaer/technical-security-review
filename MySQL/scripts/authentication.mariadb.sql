-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Authentication | MariaDB
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MariaDB. Instance-wide checks only; execute only authorized statements.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/authentication.md.

-- MYSQL-AUTH-003 | MariaDB Legacy Authentication Settings | Scope: Instance | Engine: MariaDB
SELECT
    'MYSQL-AUTH-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.GLOBAL_VARIABLES
WHERE LOWER(VARIABLE_NAME) IN ('secure_auth', 'old_passwords')
ORDER BY VARIABLE_NAME;
