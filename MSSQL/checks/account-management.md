# Account Management

[Domain SQL script](../scripts/account-management.sql)

**Scope and prerequisites:** Draft collection for traditional SQL Server 2017+ on Windows or Linux (runtime validation pending). Select the authorized instance and intended database first. Includes instance-wide metadata; if authorization is database-only, run only the relevant database-scoped queries. Metadata visibility is permission-dependent; empty results, NULL values and SQL errors are not evidence of security or absence. Do not grant additional rights simply to run these checks. Treat identity and permission metadata as sensitive. No automatic database switching, directory group expansion, impersonation or configuration changes.

## MSSQL-ACC-001 — Server Login Inventory

Retrieve visible server login principals, account status and default database and language settings.

```sql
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
```

**Notes:** Instance scope. Includes SQL, Windows and other login principal types when present, including certificate/asymmetric-key mapped principals that cannot authenticate directly. Disabled status is catalog metadata, not proof of effective access; Windows groups and external directory membership are not expanded. No password hashes or credential objects are retrieved.

**References:** [sys.server_principals](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-principals-transact-sql)

## MSSQL-ACC-002 — Built-in sa Account

Identify the built-in system administrator login even if its name was changed.

```sql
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
```

**Notes:** Instance scope. The built-in SQL login has SID 0x01. No row may indicate restricted metadata visibility. Disabling or renaming this account does not remove other administrative access paths. See PRV-002 and PRV-004 for assigned privileges.

**References:** [sys.server_principals](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-principals-transact-sql), [SUSER_SNAME (SID example)](https://learn.microsoft.com/en-us/sql/t-sql/functions/suser-sname-transact-sql)

## MSSQL-ACC-003 — Database Principal Inventory

Retrieve visible database principals and their authentication and default schema metadata.

```sql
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
```

**Notes:** Current database only. Includes system users, application roles and non-interactive principals; these are not all login-capable accounts. Database roles are covered separately in Access Control. No server login status is inferred from this catalog.

**References:** [sys.database_principals](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-principals-transact-sql)

## MSSQL-ACC-004 — Contained Database Users

Retrieve visible SQL database users authenticated by the database rather than a server login.

```sql
SELECT
    'MSSQL-ACC-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    principal_id,
    name AS UserName,
    sid AS UserSid,
    authentication_type_desc AS AuthenticationType,
    default_schema_name,
    create_date,
    modify_date
FROM sys.database_principals
WHERE type = 'S' AND authentication_type_desc = 'DATABASE'
ORDER BY name;
```

**Notes:** Manual only. Current database only; targeted subset of ACC-003. Covers contained SQL users with database authentication, not every possible Windows or external identity in a contained database. Review AUTH-003 for containment configuration. No passwords or hashes retrieved.

**References:** [sys.database_principals](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-principals-transact-sql), [Contained database security](https://learn.microsoft.com/en-us/sql/relational-databases/databases/security-best-practices-with-contained-databases)

## MSSQL-ACC-005 — Potentially Orphaned SQL Database Users

Identify instance-authenticated SQL users with no visible matching server login SID.

```sql
SELECT
    'MSSQL-ACC-005' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    d.principal_id,
    d.name AS UserName,
    d.sid AS UserSid,
    d.authentication_type_desc AS AuthenticationType
FROM sys.database_principals AS d
LEFT JOIN sys.server_principals AS s
    ON d.sid = s.sid AND s.type = 'S'
WHERE d.type = 'S'
    AND d.authentication_type_desc = 'INSTANCE'
    AND d.principal_id > 4
    AND s.principal_id IS NULL
ORDER BY d.name;
```

**Notes:** Manual only. Requires authorization for both current database and server login metadata. Restricted login visibility can produce false positives; verify sufficient visibility before interpreting results. Excludes built-in users, contained SQL users and Windows users/groups. No repair or login creation is attempted.

**References:** [Troubleshoot orphaned users](https://learn.microsoft.com/en-us/sql/sql-server/failover-clusters/troubleshoot-orphaned-users-sql-server), [sys.server_principals](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-principals-transact-sql), [sys.database_principals](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-principals-transact-sql)

## MSSQL-ACC-006 — Guest Account CONNECT Permission

Retrieve the visible explicit database-level CONNECT permission for the guest principal.

```sql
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
```

**Notes:** Current database only. A NULL permission state means no visible explicit CONNECT entry, not a proven denial. This does not compute effective access through public or other permissions. Guest CONNECT is expected in master and tempdb; interpret database context. No guest login is attempted.

**References:** [Database Engine principals](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/principals-database-engine), [sys.database_permissions](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-permissions-transact-sql)

## MSSQL-ACC-007 — Database Ownership

Retrieve owner SIDs and visible matching server principals for databases.

```sql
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
```

**Notes:** Instance scope. A NULL owner name can indicate restricted metadata visibility or a missing matching catalog entry; it does not prove orphaned ownership. Uses local catalog joins rather than intentional directory lookups. Database ownership differs from db_owner role membership. Review CFG-002 for trust settings.

**References:** [sys.databases](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-databases-transact-sql), [sys.server_principals](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-principals-transact-sql)
