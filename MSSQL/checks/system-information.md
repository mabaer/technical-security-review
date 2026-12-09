# System Information

[Domain SQL script](../scripts/system-information.sql)

**Scope and prerequisites:** Draft collection for traditional SQL Server 2017+ on Windows or Linux (not yet runtime-validated). Connect using an authorized account and explicitly select the intended instance and database in a SQL client. Some queries enumerate instance-wide metadata; if your authorization is database-only, execute only the appropriate individual database-scoped checks. Metadata visibility and permissions vary by version. Empty results, NULL values and SQL errors must not be interpreted as a secure setting or complete inventory. Do not grant additional rights simply to run these checks. Treat output as sensitive; preserve client errors separately from evidence. No automatic database switching or linked-server access.

## MSSQL-SYS-001 — SQL Server Version & Edition

Retrieve the installed database engine version, edition and reported update level.

```sql
SELECT
    'MSSQL-SYS-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    SERVERPROPERTY('ProductVersion') AS ProductVersion,
    SERVERPROPERTY('ProductLevel') AS ProductLevel,
    SERVERPROPERTY('ProductUpdateLevel') AS ProductUpdateLevel,
    SERVERPROPERTY('ProductUpdateReference') AS ProductUpdateReference,
    SERVERPROPERTY('Edition') AS Edition,
    SERVERPROPERTY('EngineEdition') AS EngineEdition;
```

**Notes:** Instance scope. NULL can indicate an unavailable or inapplicable property. Build metadata alone does not establish patch compliance.

**References:** [SERVERPROPERTY](https://learn.microsoft.com/en-us/sql/t-sql/functions/serverproperty-transact-sql)

## MSSQL-SYS-002 — Instance & Deployment Information

Identify the connected SQL Server instance and relevant deployment properties.

```sql
SELECT
    'MSSQL-SYS-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    SERVERPROPERTY('ServerName') AS ServerName,
    SERVERPROPERTY('MachineName') AS MachineName,
    SERVERPROPERTY('InstanceName') AS InstanceName,
    SERVERPROPERTY('IsClustered') AS IsClustered,
    SERVERPROPERTY('IsHadrEnabled') AS IsHadrEnabled,
    SERVERPROPERTY('Collation') AS ServerCollation;
```

**Notes:** Instance scope. A NULL instance name is expected for a default instance. HADR enabled does not prove that availability groups exist or are healthy. Output contains internal infrastructure identifiers.

**References:** [SERVERPROPERTY](https://learn.microsoft.com/en-us/sql/t-sql/functions/serverproperty-transact-sql)

## MSSQL-SYS-003 — Current Execution Context

Identify the current login, database user and selected database for interpreting metadata visibility.

```sql
SELECT
    'MSSQL-SYS-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    ORIGINAL_LOGIN() AS OriginalLogin,
    SUSER_SNAME() AS CurrentLogin,
    USER_NAME() AS CurrentDatabaseUser,
    DB_NAME() AS CurrentDatabase,
    @@SPID AS SessionId;
```

**Notes:** Current session only. Does not enumerate other sessions or establish the full effective permissions of the current identity. Output contains account identifiers.

**References:** [ORIGINAL_LOGIN](https://learn.microsoft.com/en-us/sql/t-sql/functions/original-login-transact-sql), [SUSER_SNAME](https://learn.microsoft.com/en-us/sql/t-sql/functions/suser-sname-transact-sql), [USER_NAME](https://learn.microsoft.com/en-us/sql/t-sql/functions/user-name-transact-sql)

## MSSQL-SYS-004 — Database Inventory

List databases visible to the current login, including state and compatibility level.

```sql
SELECT
    'MSSQL-SYS-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    name AS DatabaseName,
    state_desc,
    compatibility_level,
    create_date,
    collation_name
FROM sys.databases
ORDER BY database_id;
```

**Notes:** Instance-wide metadata scope; only run when authorized to inventory the instance. Database visibility depends on permissions and state; offline databases may be hidden. Compatibility level is not the installed engine version. Database names can be sensitive.

**References:** [sys.databases](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-databases-transact-sql), [Metadata visibility](https://learn.microsoft.com/en-us/sql/relational-databases/security/metadata-visibility-configuration)

## MSSQL-SYS-005 — Host Operating System

Retrieve the operating system platform and release reported by the database engine.

```sql
SELECT
    'MSSQL-SYS-005' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    host_platform,
    host_distribution,
    host_release,
    host_service_pack_level
FROM sys.dm_os_host_info;
```

**Notes:** Instance scope; SQL Server 2017 or later. Access depends on version and permissions. This is SQL Server-reported host metadata, not a complete OS security or patch review.

**References:** [sys.dm_os_host_info](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-os-host-info-transact-sql)

## MSSQL-SYS-006 — SQL Server Startup Information

Retrieve the most recent database engine startup time.

```sql
SELECT
    sqlserver_start_time
FROM sys.dm_os_sys_info;
```

**Notes:** Manual only. Instance scope. Requires VIEW SERVER STATE on SQL Server 2019 and earlier, or VIEW SERVER PERFORMANCE STATE on SQL Server 2022 and later. The timestamp is local server time, not UTC or OS boot time.

**References:** [sys.dm_os_sys_info](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-os-sys-info-transact-sql)
