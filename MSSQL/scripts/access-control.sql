-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Access Control
-- Draft: intended for traditional SQL Server 2017+; runtime validation pending.
-- Database scope only. Select the intended database before execution. No business rows are queried.
-- Each SELECT is independent. Run selected statements or the complete file.
-- No GO or client-specific directives. Native errors remain visible; a batch error
-- may prevent subsequent statements from running. Re-run checks independently.
-- Empty results / NULL values do not prove absence or security. No automatic verdicts.
-- Manual-only checks are documented in ../checks/access-control.md.

-- MSSQL-ACL-001 | Database Role Inventory | Scope: Database
SELECT
    'MSSQL-ACL-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    r.principal_id,
    r.name AS RoleName,
    r.is_fixed_role,
    r.owning_principal_id,
    o.name AS VisibleOwnerName
FROM sys.database_principals AS r
LEFT JOIN sys.database_principals AS o
    ON r.owning_principal_id = o.principal_id
WHERE r.type = 'R'
ORDER BY r.name;

-- MSSQL-ACL-002 | Database Role Memberships | Scope: Database
SELECT
    'MSSQL-ACL-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    m.role_principal_id,
    r.name AS RoleName,
    r.is_fixed_role,
    m.member_principal_id,
    p.name AS MemberName,
    p.type_desc AS MemberType
FROM sys.database_role_members AS m
LEFT JOIN sys.database_principals AS r
    ON m.role_principal_id = r.principal_id
LEFT JOIN sys.database_principals AS p
    ON m.member_principal_id = p.principal_id
ORDER BY r.name, p.name;

-- MSSQL-ACL-003 | Explicit Database Permissions | Scope: Database
SELECT
    'MSSQL-ACL-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    p.grantee_principal_id,
    g.name AS GranteeName,
    p.grantor_principal_id,
    a.name AS GrantorName,
    p.class,
    p.class_desc AS SecurableClass,
    p.major_id,
    p.minor_id,
    CASE WHEN p.class = 0 THEN DB_NAME()
         WHEN p.class = 1 THEN os.name
         WHEN p.class = 3 THEN s.name END AS VisibleSchemaOrDatabaseName,
    CASE WHEN p.class = 1 THEN o.name
         WHEN p.class = 4 THEN t.name END AS VisibleObjectOrPrincipalName,
    c.name AS VisibleColumnName,
    p.permission_name,
    p.state_desc AS PermissionState
FROM sys.database_permissions AS p
LEFT JOIN sys.database_principals AS g
    ON p.grantee_principal_id = g.principal_id
LEFT JOIN sys.database_principals AS a
    ON p.grantor_principal_id = a.principal_id
LEFT JOIN sys.all_objects AS o
    ON p.class = 1 AND p.major_id = o.object_id
LEFT JOIN sys.schemas AS os
    ON o.schema_id = os.schema_id
LEFT JOIN sys.all_columns AS c
    ON p.class = 1 AND p.major_id = c.object_id AND p.minor_id = c.column_id
LEFT JOIN sys.schemas AS s
    ON p.class = 3 AND p.major_id = s.schema_id
LEFT JOIN sys.database_principals AS t
    ON p.class = 4 AND p.major_id = t.principal_id
ORDER BY g.name, p.class, p.major_id, p.minor_id, p.permission_name;

-- MSSQL-ACL-004 | Schema Ownership | Scope: Database
SELECT
    'MSSQL-ACL-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    s.schema_id,
    s.name AS SchemaName,
    s.principal_id AS OwnerPrincipalId,
    p.name AS VisibleOwnerName,
    p.type_desc AS OwnerType
FROM sys.schemas AS s
LEFT JOIN sys.database_principals AS p
    ON s.principal_id = p.principal_id
ORDER BY s.name;

-- MSSQL-ACL-005 | Current Effective Database Permissions | Scope: Database
SELECT
    'MSSQL-ACL-005' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    USER_NAME() AS CurrentDatabaseUser,
    ORIGINAL_LOGIN() AS OriginalLogin,
    entity_name,
    subentity_name,
    permission_name
FROM sys.fn_my_permissions(NULL, 'DATABASE')
ORDER BY permission_name;
