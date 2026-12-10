-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Password Policy | Shared
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: Shared. Instance-wide checks only; execute only authorized statements.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/password-policy.md.

-- MYSQL-PWD-001 | Global Password Expiration Defaults | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-PWD-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.default_password_lifetime AS DefaultPasswordLifetimeDays,
    @@GLOBAL.disconnect_on_expired_password AS DisconnectOnExpiredPassword;
