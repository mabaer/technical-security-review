# Access Control

[Domain SQL script](../scripts/access-control.sql)

**Scope and prerequisites:** Draft collection for traditional SQL Server 2017+ on Windows or Linux (runtime validation pending). Database scope only. Select the intended database before execution. No business rows are queried. Metadata visibility is permission-dependent; empty results, NULL values and SQL errors are not evidence of absence or security. Do not grant additional rights simply to run these checks. Treat collected metadata as sensitive. No automatic database switching or configuration changes.

## MSSQL-ACL-001 — Database Role Inventory

Retrieve visible fixed and user-defined database roles and their owners.

```sql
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
```

**Notes:** Database scope. Fixed role privileges are not fully represented in the explicit permission catalog.

**References:** [sys.database_principals](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-principals-transact-sql), [Effective permissions](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/determining-effective-database-engine-permissions)

## MSSQL-ACL-002 — Database Role Memberships

Retrieve visible direct database role membership assignments.

```sql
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
```

**Notes:** Database scope. Direct membership only. Nested roles and directory groups are not expanded. Membership in public is implicit.

**References:** [sys.database_role_members](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-role-members-transact-sql), [Effective permissions](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/determining-effective-database-engine-permissions)

## MSSQL-ACL-003 — Explicit Database Permissions

Retrieve explicit grants, denies and other permission records across visible database securable classes.

```sql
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
```

**Notes:** Database scope. Object, column, schema and database-principal names are resolved where visible; other classes retain raw IDs. Fixed-role and ownership-derived permissions are not fully represented. A column-level REVOKE can be an exception to an object-level grant; do not infer effective access from these rows alone. Output may be large in complex databases.

**References:** [sys.database_permissions](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-permissions-transact-sql), [Effective permissions](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/determining-effective-database-engine-permissions)

## MSSQL-ACL-004 — Schema Ownership

Retrieve schemas and their recorded database principal owners.

```sql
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
```

**Notes:** Database scope. Schema ownership is distinct from explicit permissions and can affect ownership chaining.

**References:** [sys.schemas](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-schemas-transact-sql), [Effective permissions](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/determining-effective-database-engine-permissions)

## MSSQL-ACL-005 — Current Effective Database Permissions

Retrieve effective database-scope permissions for the current execution context.

```sql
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
```

**Notes:** Database scope. Current identity only. Does not enumerate effective permissions on every object or for other users.

**References:** [sys.fn_my_permissions](https://learn.microsoft.com/en-us/sql/relational-databases/system-functions/sys-fn-my-permissions-transact-sql), [Effective permissions](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/determining-effective-database-engine-permissions)

## MSSQL-ACL-006 — Targeted Object and Column Permissions

Retrieve explicit permission records for a selected object and its columns.

```sql
SELECT
    'MSSQL-ACL-006' AS CheckId,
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
WHERE p.class = 1
    AND p.major_id = OBJECT_ID(N'dbo.ExampleTable')
ORDER BY g.name, p.class, p.major_id, p.minor_id, p.permission_name;
```

**Notes:** Manual only. Database scope. Replace dbo.ExampleTable with the intended schema-qualified object. NULL from OBJECT_ID may indicate restricted visibility or a missing object. Does not include inherited schema or database permissions.

**References:** [sys.database_permissions](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-permissions-transact-sql), [Effective permissions](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/determining-effective-database-engine-permissions)

## MSSQL-ACL-007 — Explicit Database Impersonation Permissions

Retrieve explicit IMPERSONATE permissions on database principals.

```sql
SELECT
    'MSSQL-ACL-007' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    g.name AS GranteeName,
    p.grantee_principal_id,
    t.name AS TargetPrincipalName,
    p.major_id AS TargetPrincipalId,
    p.permission_name,
    p.state_desc AS PermissionState
FROM sys.database_permissions AS p
LEFT JOIN sys.database_principals AS g
    ON p.grantee_principal_id = g.principal_id
LEFT JOIN sys.database_principals AS t
    ON p.major_id = t.principal_id
WHERE p.class = 4 AND p.permission_name = N'IMPERSONATE'
ORDER BY g.name, t.name;
```

**Notes:** Manual only. Database scope. Targeted subset of ACL-003. Does not impersonate any principal or enumerate all indirect impersonation rights.

**References:** [sys.database_permissions](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-permissions-transact-sql), [Effective permissions](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/determining-effective-database-engine-permissions)

## MSSQL-ACL-008 — Explicit Public Database Role Permissions

Retrieve visible explicit permissions granted or denied to the public database role.

```sql
SELECT
    'MSSQL-ACL-008' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    p.class_desc AS SecurableClass,
    p.major_id,
    p.minor_id,
    p.permission_name,
    p.state_desc AS PermissionState
FROM sys.database_permissions AS p
JOIN sys.database_principals AS g
    ON p.grantee_principal_id = g.principal_id
WHERE g.name = N'public' AND g.type = 'R'
ORDER BY p.class, p.major_id, p.minor_id, p.permission_name;
```

**Notes:** Manual only. Database scope. Targeted subset of ACL-003. All database users are implicitly members of public. Review in combination with other permissions.

**References:** [sys.database_permissions](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-permissions-transact-sql), [Effective permissions](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/determining-effective-database-engine-permissions)

## MSSQL-ACL-009 — Current Effective Object Permissions

Retrieve effective object permissions for the current identity.

```sql
SELECT
    'MSSQL-ACL-009' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    USER_NAME() AS CurrentDatabaseUser,
    entity_name,
    subentity_name,
    permission_name
FROM sys.fn_my_permissions(N'dbo.ExampleTable', 'OBJECT')
ORDER BY subentity_name, permission_name;
```

**Notes:** Manual only. Database scope. Replace dbo.ExampleTable with the intended schema-qualified object. Does not impersonate another user or access application rows.

**References:** [sys.fn_my_permissions](https://learn.microsoft.com/en-us/sql/relational-databases/system-functions/sys-fn-my-permissions-transact-sql), [Effective permissions](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/determining-effective-database-engine-permissions)
