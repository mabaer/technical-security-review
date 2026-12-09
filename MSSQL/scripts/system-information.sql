-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | System Information
-- Draft: intended for traditional SQL Server 2017+; runtime validation pending.
-- Connect to the authorized instance and select the intended database first.
-- Includes instance-wide metadata; for database-only scope select individual queries.
-- Each SELECT is independent. Run selected statements or the complete file.
-- No GO or client-specific directives. Native errors remain visible; a batch error
-- may prevent subsequent statements from running. Re-run checks independently.
-- Empty results / NULL values do not prove absence or security. No automatic verdicts.
-- Manual-only checks are documented in ../checks/system-information.md.

-- MSSQL-SYS-001 | SQL Server Version & Edition | Scope: Instance
SELECT
    'MSSQL-SYS-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    SERVERPROPERTY('ProductVersion') AS ProductVersion,
    SERVERPROPERTY('ProductLevel') AS ProductLevel,
    SERVERPROPERTY('ProductUpdateLevel') AS ProductUpdateLevel,
    SERVERPROPERTY('ProductUpdateReference') AS ProductUpdateReference,
    SERVERPROPERTY('Edition') AS Edition,
    SERVERPROPERTY('EngineEdition') AS EngineEdition;

-- MSSQL-SYS-002 | Instance & Deployment Information | Scope: Instance
SELECT
    'MSSQL-SYS-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    SERVERPROPERTY('ServerName') AS ServerName,
    SERVERPROPERTY('MachineName') AS MachineName,
    SERVERPROPERTY('InstanceName') AS InstanceName,
    SERVERPROPERTY('IsClustered') AS IsClustered,
    SERVERPROPERTY('IsHadrEnabled') AS IsHadrEnabled,
    SERVERPROPERTY('Collation') AS ServerCollation;

-- MSSQL-SYS-003 | Current Execution Context | Scope: Connection
SELECT
    'MSSQL-SYS-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    ORIGINAL_LOGIN() AS OriginalLogin,
    SUSER_SNAME() AS CurrentLogin,
    USER_NAME() AS CurrentDatabaseUser,
    DB_NAME() AS CurrentDatabase,
    @@SPID AS SessionId;

-- MSSQL-SYS-004 | Database Inventory | Scope: Instance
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

-- MSSQL-SYS-005 | Host Operating System | Scope: Instance
SELECT
    'MSSQL-SYS-005' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    host_platform,
    host_distribution,
    host_release,
    host_service_pack_level
FROM sys.dm_os_host_info;
