# Privilege Management

[Domain SQL script](../scripts/privilege-management.sql)

**Scope and prerequisites:** Draft collection for traditional SQL Server 2017+ on Windows or Linux (runtime validation pending). Select the authorized instance and intended database first. Instance-level review; do not run for a database-only assessment. Database authorization is covered separately. Metadata visibility is permission-dependent; empty results, NULL values and SQL errors are not evidence of security or absence. Do not grant additional rights simply to run these checks. Treat identity and permission metadata as sensitive. No automatic database switching, directory group expansion, impersonation or configuration changes.

## MSSQL-PRV-001 — Server Role Inventory

Retrieve visible fixed and user-defined server roles and their recorded owners.

```sql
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
```

**Notes:** Instance scope. Includes version-dependent roles. A fixed role has implicit permissions that need not appear in sys.server_permissions. Role ownership is distinct from membership; missing owner names may reflect metadata visibility.

**References:** [sys.server_principals](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-principals-transact-sql), [Server-level roles](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/server-level-roles)

## MSSQL-PRV-002 — Server Role Memberships

Retrieve visible direct server role membership assignments, including role-to-role assignments.

```sql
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
```

**Notes:** Instance scope. Direct catalog edges only; nested roles and directory groups are not expanded. All logins belong to public implicitly. Visibility of the full membership catalog requires appropriate authorization (for example VIEW ANY DEFINITION or securityadmin); do not change permissions to run this check.

**References:** [sys.server_role_members](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-role-members-transact-sql), [Server-level roles](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/server-level-roles)

## MSSQL-PRV-003 — Direct Sysadmin Membership

Retrieve direct members of the fixed sysadmin server role.

```sql
SELECT
    'MSSQL-PRV-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    m.member_principal_id,
    p.name AS MemberName,
    p.type_desc AS MemberType,
    p.is_disabled AS MemberDisabled
FROM sys.server_role_members AS m
JOIN sys.server_principals AS r
    ON m.role_principal_id = r.principal_id
LEFT JOIN sys.server_principals AS p
    ON m.member_principal_id = p.principal_id
WHERE r.name = N'sysadmin' AND r.is_fixed_role = 1
ORDER BY p.name;
```

**Notes:** Manual only. Instance scope; targeted subset of PRV-002. Does not expand Windows groups or identify every effective administrator. CONTROL SERVER is a separate permission and is not equivalent to membership for all operations. Empty results may reflect restricted visibility.

**References:** [sys.server_role_members](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-role-members-transact-sql), [Server-level roles](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/server-level-roles), [Effective permissions](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/determining-effective-database-engine-permissions)

## MSSQL-PRV-004 — Explicit Server Permissions

Retrieve explicit server-level permission records across visible securable classes.

```sql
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
```

**Notes:** Instance scope. Retains grants, denies and grant options. Fixed-role implicit rights are not listed. Names are resolved only for server, server-principal and endpoint classes; other classes retain class and ID for review. NULL names can reflect restricted visibility. Review together with PRV-002; no effective permission calculation for other identities.

**References:** [sys.server_permissions](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-permissions-transact-sql), [sys.server_principals](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-principals-transact-sql), [sys.endpoints](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-endpoints-transact-sql)

## MSSQL-PRV-005 — Explicit Server Impersonation Permissions

Retrieve explicit IMPERSONATE and IMPERSONATE ANY LOGIN permission records.

```sql
SELECT
    'MSSQL-PRV-005' AS CheckId,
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
WHERE p.permission_name IN ('IMPERSONATE', 'IMPERSONATE ANY LOGIN')
ORDER BY g.name, p.class, p.major_id, p.permission_name;
```

**Notes:** Manual only. Instance scope; targeted subset of PRV-004. Includes DENY records and grant options. Broader rights such as CONTROL SERVER may also allow impersonation; fixed roles, inheritance and effective privileges are not exhaustively represented. No impersonation or execution-context change is performed.

**References:** [sys.server_permissions](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-permissions-transact-sql), [Server principal permissions](https://learn.microsoft.com/en-us/sql/t-sql/statements/grant-server-principal-permissions-transact-sql)

## MSSQL-PRV-006 — Current Effective Server Permissions

Retrieve effective permissions on the server securable for the current execution context.

```sql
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
```

**Notes:** Current execution context on the connected instance only. Does not inspect another identity or list permissions on every subordinate securable. A restricted context can see fewer permissions; no impersonation is performed.

**References:** [sys.fn_my_permissions](https://learn.microsoft.com/en-us/sql/relational-databases/system-functions/sys-fn-my-permissions-transact-sql)

## MSSQL-PRV-007 — Current Login Security Token

Retrieve the server principals participating in the current login security token.

```sql
SELECT
    'MSSQL-PRV-007' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    principal_id,
    name AS PrincipalName,
    sid AS PrincipalSid,
    type AS PrincipalType,
    usage AS TokenUsage
FROM sys.login_token
ORDER BY type, name;
```

**Notes:** Manual only. Current login context; can expose group and identity metadata. This is not a directory-wide group inventory or a list of other users' effective permissions.

**References:** [sys.login_token](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-login-token-transact-sql)

## MSSQL-PRV-008 — Explicit Public Server Role Permissions

Retrieve explicit server permission entries assigned to the public server role.

```sql
SELECT
    'MSSQL-PRV-008' AS CheckId,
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
WHERE g.name = N'public' AND g.type = 'R'
ORDER BY p.class, p.major_id, p.permission_name;
```

**Notes:** Manual only. Instance scope; targeted subset of PRV-004. Every login belongs to public implicitly. Some default permissions are expected; these explicit rows do not represent every effective right or database-level public membership.

**References:** [sys.server_permissions](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-permissions-transact-sql), [Server-level roles](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/server-level-roles)
