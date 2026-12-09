-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Password Policy
-- Draft: intended for traditional SQL Server 2017+; runtime validation pending.
-- Connect to the authorized instance and select the intended database first.
-- Includes instance-wide metadata; for database-only scope select individual queries.
-- Each SELECT is independent. Run selected statements or the complete file.
-- No GO or client-specific directives. Native errors remain visible; a batch error
-- may prevent subsequent statements from running. Re-run checks independently.
-- Empty results / NULL values do not prove absence or security. No automatic verdicts.
-- Manual-only checks are documented in ../checks/password-policy.md.

-- MSSQL-PWD-001 | SQL Login Password Policy Enforcement | Scope: Instance
SELECT
    'MSSQL-PWD-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS LoginName,
    is_disabled,
    is_policy_checked,
    is_expiration_checked
FROM sys.sql_logins
ORDER BY name;

-- MSSQL-PWD-002 | SQL Login Password Last Set Time | Scope: Instance
SELECT
    'MSSQL-PWD-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS LoginName,
    LOGINPROPERTY(name, 'PasswordLastSetTime') AS PasswordLastSetTime
FROM sys.sql_logins
ORDER BY name;

-- MSSQL-PWD-003 | Password Expiration & Account Lockout Status | Scope: Instance
SELECT
    'MSSQL-PWD-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS LoginName,
    is_disabled,
    is_policy_checked,
    is_expiration_checked,
    LOGINPROPERTY(name, 'IsExpired') AS IsExpired,
    LOGINPROPERTY(name, 'IsLocked') AS IsLocked,
    LOGINPROPERTY(name, 'IsMustChange') AS IsMustChange,
    LOGINPROPERTY(name, 'DaysUntilExpiration') AS DaysUntilExpiration
FROM sys.sql_logins
ORDER BY name;
