-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Account Management
-- Draft: intended for traditional SQL Server 2017+; runtime validation pending.
-- Connect to the authorized instance and select the intended database first.
-- Includes instance-wide metadata; if authorization is database-only, run only the relevant database-scoped queries.
-- Each SELECT is independent. Run selected statements or the complete file.
-- No GO or client-specific directives. Native errors remain visible; a batch error
-- may prevent subsequent statements from running. Re-run checks independently.
-- Empty results / NULL values do not prove absence or security. No automatic verdicts.
-- Manual-only checks are documented in ../checks/account-management.md.

-- MSSQL-ACC-001 | Server Login Inventory | Scope: Instance
SELECT
    'MSSQL-ACC-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    principal_id,
    name AS LoginName,
    sid AS LoginSid,
    type_desc AS PrincipalType,
    is_disabled,
    default_database_name,
    default_language_name,
    create_date,
    modify_date
FROM sys.server_principals
WHERE type IN ('S', 'U', 'G', 'C', 'K', 'E', 'X')
ORDER BY name;

-- MSSQL-ACC-002 | Built-in sa Account | Scope: Instance
SELECT
    'MSSQL-ACC-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    principal_id,
    name AS LoginName,
    sid AS LoginSid,
    is_disabled,
    default_database_name,
    default_language_name,
    create_date,
    modify_date
FROM sys.server_principals
WHERE sid = 0x01 AND type = 'S';

-- MSSQL-ACC-003 | Database Principal Inventory | Scope: Database
SELECT
    'MSSQL-ACC-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    principal_id,
    name AS PrincipalName,
    sid AS PrincipalSid,
    type_desc AS PrincipalType,
    authentication_type_desc AS AuthenticationType,
    default_schema_name,
    create_date,
    modify_date
FROM sys.database_principals
WHERE type <> 'R'
ORDER BY name;

-- MSSQL-ACC-006 | Guest Account CONNECT Permission | Scope: Database
SELECT
    'MSSQL-ACC-006' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    g.principal_id,
    g.name AS PrincipalName,
    p.permission_name,
    p.state_desc AS PermissionState,
    p.grantor_principal_id
FROM sys.database_principals AS g
LEFT JOIN sys.database_permissions AS p
    ON p.grantee_principal_id = g.principal_id
    AND p.class = 0 AND p.major_id = 0
    AND p.permission_name = 'CONNECT'
WHERE g.name = N'guest';

-- MSSQL-ACC-007 | Database Ownership | Scope: Instance
SELECT
    'MSSQL-ACC-007' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    d.database_id,
    d.name AS DatabaseName,
    d.owner_sid AS OwnerSid,
    s.name AS VisibleOwnerName,
    s.type_desc AS VisibleOwnerType,
    s.is_disabled AS VisibleOwnerDisabled,
    d.state_desc AS DatabaseState
FROM sys.databases AS d
LEFT JOIN sys.server_principals AS s
    ON d.owner_sid = s.sid
ORDER BY d.database_id;
