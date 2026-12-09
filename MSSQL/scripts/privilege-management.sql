-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Privilege Management
-- Draft: intended for traditional SQL Server 2017+; runtime validation pending.
-- Connect to the authorized instance and select the intended database first.
-- Instance-level review; do not run for a database-only assessment. Database authorization is covered separately.
-- Each SELECT is independent. Run selected statements or the complete file.
-- No GO or client-specific directives. Native errors remain visible; a batch error
-- may prevent subsequent statements from running. Re-run checks independently.
-- Empty results / NULL values do not prove absence or security. No automatic verdicts.
-- Manual-only checks are documented in ../checks/privilege-management.md.

-- MSSQL-PRV-001 | Server Role Inventory | Scope: Instance
SELECT
    'MSSQL-PRV-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    r.principal_id,
    r.name AS RoleName,
    r.is_fixed_role,
    r.owning_principal_id,
    o.name AS VisibleOwnerName,
    r.create_date,
    r.modify_date
FROM sys.server_principals AS r
LEFT JOIN sys.server_principals AS o
    ON r.owning_principal_id = o.principal_id
WHERE r.type = 'R'
ORDER BY r.name;

-- MSSQL-PRV-002 | Server Role Memberships | Scope: Instance
SELECT
    'MSSQL-PRV-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    m.role_principal_id,
    r.name AS RoleName,
    r.is_fixed_role,
    m.member_principal_id,
    p.name AS MemberName,
    p.type_desc AS MemberType,
    p.is_disabled AS MemberDisabled
FROM sys.server_role_members AS m
LEFT JOIN sys.server_principals AS r
    ON m.role_principal_id = r.principal_id
LEFT JOIN sys.server_principals AS p
    ON m.member_principal_id = p.principal_id
ORDER BY r.name, p.name;

-- MSSQL-PRV-004 | Explicit Server Permissions | Scope: Instance
SELECT
    'MSSQL-PRV-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    p.grantee_principal_id,
    g.name AS GranteeName,
    g.type_desc AS GranteeType,
    p.grantor_principal_id,
    a.name AS GrantorName,
    p.class,
    p.class_desc AS SecurableClass,
    p.major_id AS SecurableId,
    CASE WHEN p.class = 100 THEN N'(server)'
         WHEN p.class = 101 THEN t.name
         WHEN p.class = 105 THEN e.name
         ELSE NULL END AS VisibleSecurableName,
    p.permission_name,
    p.state_desc AS PermissionState
FROM sys.server_permissions AS p
LEFT JOIN sys.server_principals AS g
    ON p.grantee_principal_id = g.principal_id
LEFT JOIN sys.server_principals AS a
    ON p.grantor_principal_id = a.principal_id
LEFT JOIN sys.server_principals AS t
    ON p.class = 101 AND p.major_id = t.principal_id
LEFT JOIN sys.endpoints AS e
    ON p.class = 105 AND p.major_id = e.endpoint_id
ORDER BY g.name, p.class, p.major_id, p.permission_name;

-- MSSQL-PRV-006 | Current Effective Server Permissions | Scope: Instance
SELECT
    'MSSQL-PRV-006' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    ORIGINAL_LOGIN() AS OriginalLogin,
    SUSER_SNAME() AS CurrentLogin,
    entity_name,
    subentity_name,
    permission_name
FROM sys.fn_my_permissions(NULL, 'SERVER')
ORDER BY permission_name;
