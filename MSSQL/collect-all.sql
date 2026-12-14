-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Full collector (generated)
-- Draft; review all selected queries before use on an authorized instance.
-- Source of truth: scripts/*.sql. Regenerate with collect-all.ps1 -GenerateSql.
-- Execute this entire file as one batch in SSMS or another T-SQL client.
-- Edit BOTH settings below. No automatic database switching or enumeration.
-- Instance = instance + current connection; Database = one database + current connection;
-- Both = instance + one database + current connection (including mixed-scope checks).
-- Instance / Both include reads of local msdb backup history.
-- Do not run with an open transaction or implicit transactions enabled.
-- Status rows are separate from native evidence. Empty evidence is not a security verdict.
DECLARE @Scope nvarchar(16) = N'';
DECLARE @ExpectedDatabase sysname = N'';

IF @Scope IS NULL OR @Scope NOT IN (N'Instance', N'Database', N'Both')
    THROW 51000, 'Set @Scope to Instance, Database, or Both before executing.', 1;
IF @ExpectedDatabase IS NULL OR @ExpectedDatabase = N''
    OR DB_ID(@ExpectedDatabase) IS NULL OR DB_ID(@ExpectedDatabase) <> DB_ID()
    THROW 51001, 'Select the authorized database and set @ExpectedDatabase to match.', 1;
IF @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) = 2
    THROW 51002, 'Use a fresh session without active or implicit transactions.', 1;
IF ISNULL(TRY_CONVERT(int, SERVERPROPERTY('ProductMajorVersion')), 0) < 14
    OR ISNULL(TRY_CONVERT(int, SERVERPROPERTY('EngineEdition')), 0) NOT IN (2, 3, 4)
    THROW 51003, 'This draft collector targets traditional SQL Server 2017+ only.', 1;

SELECT @Scope AS CollectionScope, DB_NAME() AS SelectedDatabase,
    SERVERPROPERTY('ServerName') AS ServerName, ORIGINAL_LOGIN() AS OriginalLogin,
    SYSUTCDATETIME() AS StartedAtUtc;

-- MSSQL-SYS-001 | SQL Server Version & Edition | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-SYS-001'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    SERVERPROPERTY(''ProductVersion'') AS ProductVersion,
    SERVERPROPERTY(''ProductLevel'') AS ProductLevel,
    SERVERPROPERTY(''ProductUpdateLevel'') AS ProductUpdateLevel,
    SERVERPROPERTY(''ProductUpdateReference'') AS ProductUpdateReference,
    SERVERPROPERTY(''Edition'') AS Edition,
    SERVERPROPERTY(''EngineEdition'') AS EngineEdition;';
        SELECT N'MSSQL-SYS-001' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-SYS-001' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-SYS-002 | Instance & Deployment Information | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-SYS-002'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    SERVERPROPERTY(''ServerName'') AS ServerName,
    SERVERPROPERTY(''MachineName'') AS MachineName,
    SERVERPROPERTY(''InstanceName'') AS InstanceName,
    SERVERPROPERTY(''IsClustered'') AS IsClustered,
    SERVERPROPERTY(''IsHadrEnabled'') AS IsHadrEnabled,
    SERVERPROPERTY(''Collation'') AS ServerCollation;';
        SELECT N'MSSQL-SYS-002' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-SYS-002' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-SYS-003 | Current Execution Context | Scope: Connection
IF @Scope IN (N'Instance', N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-SYS-003'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    ORIGINAL_LOGIN() AS OriginalLogin,
    SUSER_SNAME() AS CurrentLogin,
    USER_NAME() AS CurrentDatabaseUser,
    DB_NAME() AS CurrentDatabase,
    @@SPID AS SessionId;';
        SELECT N'MSSQL-SYS-003' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-SYS-003' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-SYS-004 | Database Inventory | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-SYS-004'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    name AS DatabaseName,
    state_desc,
    compatibility_level,
    create_date,
    collation_name
FROM sys.databases
ORDER BY database_id;';
        SELECT N'MSSQL-SYS-004' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-SYS-004' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-SYS-005 | Host Operating System | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-SYS-005'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    host_platform,
    host_distribution,
    host_release,
    host_service_pack_level
FROM sys.dm_os_host_info;';
        SELECT N'MSSQL-SYS-005' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-SYS-005' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-CFG-001 | Server Configuration Options | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-CFG-001'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name,
    value AS ConfiguredValue,
    value_in_use AS RunningValue,
    is_dynamic,
    is_advanced,
    description
FROM sys.configurations
ORDER BY name;';
        SELECT N'MSSQL-CFG-001' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-CFG-001' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-CFG-002 | Database Trust & Ownership Chaining | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-CFG-002'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    name AS DatabaseName,
    is_trustworthy_on,
    is_db_chaining_on,
    containment_desc
FROM sys.databases
ORDER BY database_id;';
        SELECT N'MSSQL-CFG-002' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-CFG-002' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-CFG-003 | Database Access & Integrity Settings | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-CFG-003'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    name AS DatabaseName,
    user_access_desc,
    is_read_only,
    is_auto_close_on,
    page_verify_option_desc
FROM sys.databases
WHERE database_id = DB_ID();';
        SELECT N'MSSQL-CFG-003' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-CFG-003' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-CFG-004 | Database-Scoped Configuration | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-CFG-004'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    name,
    value AS PrimaryValue,
    value_for_secondary AS SecondaryValue,
    is_value_default
FROM sys.database_scoped_configurations
ORDER BY name;';
        SELECT N'MSSQL-CFG-004' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-CFG-004' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-AUTH-001 | SQL Server Authentication Mode | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-AUTH-001'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    SERVERPROPERTY(''IsIntegratedSecurityOnly'') AS IsIntegratedSecurityOnly;';
        SELECT N'MSSQL-AUTH-001' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-AUTH-001' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-AUTH-002 | Current Connection Authentication Scheme | Scope: Connection
IF @Scope IN (N'Instance', N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-AUTH-002'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    CONNECTIONPROPERTY(''auth_scheme'') AS AuthenticationScheme,
    CONNECTIONPROPERTY(''net_transport'') AS NetworkTransport,
    @@SPID AS SessionId;';
        SELECT N'MSSQL-AUTH-002' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-AUTH-002' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-AUTH-003 | Contained Database Authentication | Scope: Both
IF @Scope = N'Both'
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-AUTH-003'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    c.value AS ConfiguredValue,
    c.value_in_use AS RunningValue,
    d.name AS DatabaseName,
    d.containment_desc
FROM sys.configurations AS c
CROSS JOIN sys.databases AS d
WHERE c.name = ''contained database authentication''
    AND d.database_id = DB_ID();';
        SELECT N'MSSQL-AUTH-003' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-AUTH-003' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-AUTH-004 | Database Principal Authentication Types | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-AUTH-004'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    type_desc AS PrincipalType,
    authentication_type_desc AS AuthenticationType,
    COUNT_BIG(*) AS PrincipalCount
FROM sys.database_principals
GROUP BY type_desc, authentication_type_desc
ORDER BY type_desc, authentication_type_desc;';
        SELECT N'MSSQL-AUTH-004' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-AUTH-004' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-PWD-001 | SQL Login Password Policy Enforcement | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-PWD-001'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS LoginName,
    is_disabled,
    is_policy_checked,
    is_expiration_checked
FROM sys.sql_logins
ORDER BY name;';
        SELECT N'MSSQL-PWD-001' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-PWD-001' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-PWD-002 | SQL Login Password Last Set Time | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-PWD-002'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS LoginName,
    LOGINPROPERTY(name, ''PasswordLastSetTime'') AS PasswordLastSetTime
FROM sys.sql_logins
ORDER BY name;';
        SELECT N'MSSQL-PWD-002' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-PWD-002' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-PWD-003 | Password Expiration & Account Lockout Status | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-PWD-003'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS LoginName,
    is_disabled,
    is_policy_checked,
    is_expiration_checked,
    LOGINPROPERTY(name, ''IsExpired'') AS IsExpired,
    LOGINPROPERTY(name, ''IsLocked'') AS IsLocked,
    LOGINPROPERTY(name, ''IsMustChange'') AS IsMustChange,
    LOGINPROPERTY(name, ''DaysUntilExpiration'') AS DaysUntilExpiration
FROM sys.sql_logins
ORDER BY name;';
        SELECT N'MSSQL-PWD-003' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-PWD-003' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ACC-001 | Server Login Inventory | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ACC-001'' AS CheckId,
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
WHERE type IN (''S'', ''U'', ''G'', ''C'', ''K'', ''E'', ''X'')
ORDER BY name;';
        SELECT N'MSSQL-ACC-001' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ACC-001' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ACC-002 | Built-in sa Account | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ACC-002'' AS CheckId,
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
WHERE sid = 0x01 AND type = ''S'';';
        SELECT N'MSSQL-ACC-002' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ACC-002' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ACC-003 | Database Principal Inventory | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ACC-003'' AS CheckId,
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
WHERE type <> ''R''
ORDER BY name;';
        SELECT N'MSSQL-ACC-003' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ACC-003' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ACC-006 | Guest Account CONNECT Permission | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ACC-006'' AS CheckId,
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
    AND p.permission_name = ''CONNECT''
WHERE g.name = N''guest'';';
        SELECT N'MSSQL-ACC-006' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ACC-006' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ACC-007 | Database Ownership | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ACC-007'' AS CheckId,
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
ORDER BY d.database_id;';
        SELECT N'MSSQL-ACC-007' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ACC-007' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-PRV-001 | Server Role Inventory | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-PRV-001'' AS CheckId,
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
WHERE r.type = ''R''
ORDER BY r.name;';
        SELECT N'MSSQL-PRV-001' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-PRV-001' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-PRV-002 | Server Role Memberships | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-PRV-002'' AS CheckId,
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
ORDER BY r.name, p.name;';
        SELECT N'MSSQL-PRV-002' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-PRV-002' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-PRV-004 | Explicit Server Permissions | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-PRV-004'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    p.grantee_principal_id,
    g.name AS GranteeName,
    g.type_desc AS GranteeType,
    p.grantor_principal_id,
    a.name AS GrantorName,
    p.class,
    p.class_desc AS SecurableClass,
    p.major_id AS SecurableId,
    CASE WHEN p.class = 100 THEN N''(server)''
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
ORDER BY g.name, p.class, p.major_id, p.permission_name;';
        SELECT N'MSSQL-PRV-004' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-PRV-004' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-PRV-006 | Current Effective Server Permissions | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-PRV-006'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    ORIGINAL_LOGIN() AS OriginalLogin,
    SUSER_SNAME() AS CurrentLogin,
    entity_name,
    subentity_name,
    permission_name
FROM sys.fn_my_permissions(NULL, ''SERVER'')
ORDER BY permission_name;';
        SELECT N'MSSQL-PRV-006' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-PRV-006' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ACL-001 | Database Role Inventory | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ACL-001'' AS CheckId,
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
WHERE r.type = ''R''
ORDER BY r.name;';
        SELECT N'MSSQL-ACL-001' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ACL-001' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ACL-002 | Database Role Memberships | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ACL-002'' AS CheckId,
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
ORDER BY r.name, p.name;';
        SELECT N'MSSQL-ACL-002' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ACL-002' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ACL-003 | Explicit Database Permissions | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ACL-003'' AS CheckId,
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
ORDER BY g.name, p.class, p.major_id, p.minor_id, p.permission_name;';
        SELECT N'MSSQL-ACL-003' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ACL-003' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ACL-004 | Schema Ownership | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ACL-004'' AS CheckId,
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
ORDER BY s.name;';
        SELECT N'MSSQL-ACL-004' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ACL-004' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ACL-005 | Current Effective Database Permissions | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ACL-005'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    USER_NAME() AS CurrentDatabaseUser,
    ORIGINAL_LOGIN() AS OriginalLogin,
    entity_name,
    subentity_name,
    permission_name
FROM sys.fn_my_permissions(NULL, ''DATABASE'')
ORDER BY permission_name;';
        SELECT N'MSSQL-ACL-005' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ACL-005' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-LOG-001 | Server Audit Configuration | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-LOG-001'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    audit_id,
    name AS AuditName,
    audit_guid,
    type_desc AS TargetType,
    is_state_enabled,
    on_failure_desc,
    queue_delay,
    CASE WHEN predicate IS NULL THEN 0 ELSE 1 END AS HasPredicate
FROM sys.server_audits
ORDER BY name;';
        SELECT N'MSSQL-LOG-001' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-LOG-001' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-LOG-002 | Server Audit Specifications | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-LOG-002'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    s.server_specification_id,
    s.name AS SpecificationName,
    s.audit_guid,
    a.name AS VisibleAuditName,
    s.is_state_enabled,
    d.audit_action_id,
    d.audit_action_name,
    d.audited_result
FROM sys.server_audit_specifications AS s
LEFT JOIN sys.server_audits AS a
    ON s.audit_guid = a.audit_guid
LEFT JOIN sys.server_audit_specification_details AS d
    ON s.server_specification_id = d.server_specification_id
ORDER BY s.name, d.audit_action_name;';
        SELECT N'MSSQL-LOG-002' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-LOG-002' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-LOG-003 | Database Audit Specifications | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-LOG-003'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    s.database_specification_id,
    s.name AS SpecificationName,
    s.audit_guid,
    s.is_state_enabled,
    d.audit_action_id,
    d.audit_action_name,
    d.class_desc AS AuditedClass,
    d.major_id,
    d.minor_id,
    d.audited_principal_id,
    p.name AS VisibleAuditedPrincipalName,
    d.audited_result,
    d.is_group
FROM sys.database_audit_specifications AS s
LEFT JOIN sys.database_audit_specification_details AS d
    ON s.database_specification_id = d.database_specification_id
LEFT JOIN sys.database_principals AS p
    ON d.audited_principal_id = p.principal_id
ORDER BY s.name, d.audit_action_name;';
        SELECT N'MSSQL-LOG-003' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-LOG-003' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-LOG-004 | Server Audit Runtime Status | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-LOG-004'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    audit_id,
    name AS AuditName,
    status,
    status_desc,
    status_time,
    audit_file_size
FROM sys.dm_server_audit_status
ORDER BY name;';
        SELECT N'MSSQL-LOG-004' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-LOG-004' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-LOG-006 | Extended Events Session Configuration | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-LOG-006'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    event_session_id,
    name AS SessionName,
    startup_state,
    event_retention_mode_desc,
    max_dispatch_latency,
    max_memory,
    track_causality
FROM sys.server_event_sessions
ORDER BY name;';
        SELECT N'MSSQL-LOG-006' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-LOG-006' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-LOG-007 | Extended Events Event and Target Inventory | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-LOG-007'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    s.name AS SessionName,
    N''Event'' AS ComponentType,
    e.name AS ComponentName,
    e.package AS PackageName
FROM sys.server_event_sessions AS s
JOIN sys.server_event_session_events AS e
    ON s.event_session_id = e.event_session_id
UNION ALL
SELECT
    ''MSSQL-LOG-007'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    s.name AS SessionName,
    N''Target'' AS ComponentType,
    t.name AS ComponentName,
    t.package AS PackageName
FROM sys.server_event_sessions AS s
JOIN sys.server_event_session_targets AS t
    ON s.event_session_id = t.event_session_id
ORDER BY SessionName, ComponentType, ComponentName;';
        SELECT N'MSSQL-LOG-007' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-LOG-007' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-LOG-008 | Extended Events Runtime Status | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-LOG-008'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS SessionName,
    create_time,
    dropped_event_count,
    dropped_buffer_count
FROM sys.dm_xe_sessions
ORDER BY name;';
        SELECT N'MSSQL-LOG-008' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-LOG-008' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ENC-001 | Database Encryption Status | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ENC-001'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    name AS DatabaseName,
    state_desc,
    is_encrypted
FROM sys.databases
ORDER BY database_id;';
        SELECT N'MSSQL-ENC-001' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ENC-001' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ENC-002 | TDE Encryption State & Algorithms | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ENC-002'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    DB_NAME(database_id) AS DatabaseName,
    encryption_state,
    CASE encryption_state
        WHEN 0 THEN ''NO_KEY''
        WHEN 1 THEN ''UNENCRYPTED''
        WHEN 2 THEN ''ENCRYPTION_IN_PROGRESS''
        WHEN 3 THEN ''ENCRYPTED''
        WHEN 4 THEN ''KEY_CHANGE_IN_PROGRESS''
        WHEN 5 THEN ''DECRYPTION_IN_PROGRESS''
        WHEN 6 THEN ''PROTECTION_CHANGE_IN_PROGRESS''
        ELSE ''UNKNOWN''
    END AS EncryptionStateDescription,
    percent_complete,
    key_algorithm,
    key_length,
    encryptor_type,
    encryptor_thumbprint
FROM sys.dm_database_encryption_keys
ORDER BY database_id;';
        SELECT N'MSSQL-ENC-002' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ENC-002' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ENC-003 | Database Certificate Metadata | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ENC-003'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    certificate_id,
    name AS CertificateName,
    principal_id,
    subject,
    issuer_name,
    start_date,
    expiry_date,
    thumbprint,
    key_length,
    pvt_key_encryption_type_desc,
    pvt_key_last_backup_date
FROM sys.certificates
ORDER BY name;';
        SELECT N'MSSQL-ENC-003' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ENC-003' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ENC-004 | Symmetric Key Metadata | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ENC-004'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    symmetric_key_id,
    name AS KeyName,
    principal_id,
    key_length,
    algorithm_desc,
    provider_type,
    create_date,
    modify_date
FROM sys.symmetric_keys
ORDER BY name;';
        SELECT N'MSSQL-ENC-004' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ENC-004' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ENC-005 | Asymmetric Key Metadata | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ENC-005'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    asymmetric_key_id,
    name AS KeyName,
    principal_id,
    key_length,
    algorithm_desc,
    pvt_key_encryption_type_desc
FROM sys.asymmetric_keys
ORDER BY name;';
        SELECT N'MSSQL-ENC-005' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ENC-005' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ENC-006 | Always Encrypted Column Configuration | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ENC-006'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    s.name AS SchemaName,
    t.name AS TableName,
    c.name AS ColumnName,
    c.encryption_type_desc,
    c.encryption_algorithm_name,
    c.column_encryption_key_id,
    c.column_encryption_key_database_name
FROM sys.columns AS c
JOIN sys.tables AS t ON c.object_id = t.object_id
JOIN sys.schemas AS s ON t.schema_id = s.schema_id
WHERE c.encryption_type IS NOT NULL
ORDER BY s.name, t.name, c.column_id;';
        SELECT N'MSSQL-ENC-006' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ENC-006' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ENC-007 | Column Master Key Metadata | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ENC-007'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    column_master_key_id,
    name AS KeyName,
    key_store_provider_name,
    create_date,
    modify_date
FROM sys.column_master_keys
ORDER BY name;';
        SELECT N'MSSQL-ENC-007' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ENC-007' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-ENC-008 | Column Encryption Key Metadata | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-ENC-008'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    column_encryption_key_id,
    name AS KeyName,
    create_date,
    modify_date
FROM sys.column_encryption_keys
ORDER BY name;';
        SELECT N'MSSQL-ENC-008' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-ENC-008' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-NET-001 | Current Connection Encryption | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-NET-001'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    session_id,
    net_transport,
    encrypt_option,
    protocol_type,
    local_tcp_port
FROM sys.dm_exec_connections
WHERE session_id = @@SPID
ORDER BY net_transport;';
        SELECT N'MSSQL-NET-001' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-NET-001' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-NET-002 | Observed TCP Connection Encryption | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-NET-002'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    encrypt_option,
    COUNT_BIG(*) AS ConnectionCount
FROM sys.dm_exec_connections
WHERE net_transport = N''TCP''
GROUP BY encrypt_option
ORDER BY encrypt_option;';
        SELECT N'MSSQL-NET-002' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-NET-002' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-NET-003 | SQL Server Endpoint Inventory | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-NET-003'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    e.endpoint_id,
    e.name AS EndpointName,
    e.principal_id,
    e.protocol_desc,
    e.type_desc,
    e.state_desc,
    e.is_admin_endpoint,
    t.port AS CatalogTcpPort,
    t.is_dynamic_port,
    t.ip_address AS CatalogIpAddress
FROM sys.endpoints AS e
LEFT JOIN sys.tcp_endpoints AS t ON e.endpoint_id = t.endpoint_id
ORDER BY e.endpoint_id;';
        SELECT N'MSSQL-NET-003' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-NET-003' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-NET-004 | TCP Listener Runtime Status | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-NET-004'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    listener_id,
    ip_address,
    is_ipv4,
    port,
    type_desc,
    state_desc,
    start_time
FROM sys.dm_tcp_listener_states
ORDER BY listener_id;';
        SELECT N'MSSQL-NET-004' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-NET-004' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-NET-005 | Database Mirroring & HADR Endpoint Security | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-NET-005'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    endpoint_id,
    name AS EndpointName,
    state_desc,
    role_desc,
    connection_auth_desc,
    certificate_id,
    is_encryption_enabled,
    encryption_algorithm_desc
FROM sys.database_mirroring_endpoints
ORDER BY endpoint_id;';
        SELECT N'MSSQL-NET-005' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-NET-005' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-INT-001 | Linked Server Inventory & RPC Configuration | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-INT-001'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    server_id,
    name AS LinkedServerName,
    product,
    provider,
    is_data_access_enabled,
    is_remote_login_enabled,
    is_rpc_out_enabled,
    is_remote_proc_transaction_promotion_enabled,
    connect_timeout,
    query_timeout
FROM sys.servers
WHERE is_linked = 1
ORDER BY name;';
        SELECT N'MSSQL-INT-001' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-INT-001' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-INT-002 | Linked Server Login Mappings | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-INT-002'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    l.server_id,
    s.name AS LinkedServerName,
    l.local_principal_id,
    p.name AS LocalPrincipalName,
    CASE WHEN l.local_principal_id = 0 THEN 1 ELSE 0 END AS IsDefaultMapping,
    l.uses_self_credential,
    l.modify_date
FROM sys.linked_logins AS l
LEFT JOIN sys.servers AS s ON s.server_id = l.server_id
LEFT JOIN sys.server_principals AS p ON p.principal_id = l.local_principal_id
ORDER BY l.server_id, l.local_principal_id;';
        SELECT N'MSSQL-INT-002' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-INT-002' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-INT-003 | External Data Source Inventory | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-INT-003'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    d.data_source_id,
    d.name AS DataSourceName,
    d.type_desc,
    d.credential_id,
    c.name AS CredentialName
FROM sys.external_data_sources AS d
LEFT JOIN sys.database_scoped_credentials AS c ON c.credential_id = d.credential_id
ORDER BY d.name;';
        SELECT N'MSSQL-INT-003' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-INT-003' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-INT-004 | Server Credential Metadata | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-INT-004'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    credential_id,
    name AS CredentialName,
    create_date,
    modify_date
FROM sys.credentials
ORDER BY name;';
        SELECT N'MSSQL-INT-004' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-INT-004' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-INT-005 | Database-Scoped Credential Metadata | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-INT-005'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    credential_id,
    name AS CredentialName,
    create_date,
    modify_date
FROM sys.database_scoped_credentials
ORDER BY name;';
        SELECT N'MSSQL-INT-005' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-INT-005' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-INT-006 | User-Defined CLR Assemblies | Scope: Database
IF @Scope IN (N'Database', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-INT-006'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    a.assembly_id,
    a.name AS AssemblyName,
    a.principal_id,
    p.name AS OwnerName,
    a.permission_set_desc,
    a.create_date,
    a.modify_date
FROM sys.assemblies AS a
LEFT JOIN sys.database_principals AS p ON p.principal_id = a.principal_id
WHERE a.is_user_defined = 1
ORDER BY a.name;';
        SELECT N'MSSQL-INT-006' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-INT-006' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-INT-007 | External Execution Configuration | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-INT-007'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name,
    value AS ConfiguredValue,
    value_in_use AS RunningValue,
    is_dynamic,
    is_advanced
FROM sys.configurations
WHERE name IN (N''Ad Hoc Distributed Queries'', N''clr enabled'',
               N''clr strict security'', N''external scripts enabled'',
               N''Ole Automation Procedures'', N''xp_cmdshell'',
               N''polybase enabled'', N''remote access'')
ORDER BY name;';
        SELECT N'MSSQL-INT-007' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-INT-007' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-BAK-001 | Database Recovery Models | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-BAK-001'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    name AS DatabaseName,
    state_desc,
    recovery_model_desc,
    log_reuse_wait_desc,
    page_verify_option_desc,
    is_read_only
FROM sys.databases
ORDER BY database_id;';
        SELECT N'MSSQL-BAK-001' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-BAK-001' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-BAK-002 | Latest Recorded Full, Differential & Log Backups | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-BAK-002'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    d.name AS DatabaseName,
    d.recovery_model_desc,
    MAX(CASE WHEN b.type = ''D'' THEN b.backup_finish_date END) AS LastFullBackupLocalTime,
    MAX(CASE WHEN b.type = ''D'' AND b.is_copy_only = 0 THEN b.backup_finish_date END) AS LastNonCopyOnlyFullBackupLocalTime,
    MAX(CASE WHEN b.type = ''I'' THEN b.backup_finish_date END) AS LastDifferentialBackupLocalTime,
    MAX(CASE WHEN b.type = ''L'' THEN b.backup_finish_date END) AS LastLogBackupLocalTime
FROM sys.databases AS d
LEFT JOIN msdb.dbo.backupset AS b
    ON b.database_name COLLATE DATABASE_DEFAULT = d.name COLLATE DATABASE_DEFAULT
    AND b.backup_finish_date >= DATEADD(day, -90, GETDATE())
    AND b.type IN (''D'', ''I'', ''L'')
WHERE d.database_id <> 2
GROUP BY d.name, d.recovery_model_desc
ORDER BY d.name;';
        SELECT N'MSSQL-BAK-002' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-BAK-002' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-BAK-003 | Recent Backup Encryption & Checksum Summary | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-BAK-003'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    type AS BackupType,
    key_algorithm,
    encryptor_type,
    has_backup_checksums,
    is_damaged,
    COUNT_BIG(*) AS BackupSetCount
FROM msdb.dbo.backupset
WHERE backup_finish_date >= DATEADD(day, -30, GETDATE())
GROUP BY type, key_algorithm, encryptor_type, has_backup_checksums, is_damaged
ORDER BY type, key_algorithm, encryptor_type, has_backup_checksums, is_damaged;';
        SELECT N'MSSQL-BAK-003' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-BAK-003' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

-- MSSQL-BAK-004 | Server Backup Configuration Defaults | Scope: Instance
IF @Scope IN (N'Instance', N'Both')
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT
    ''MSSQL-BAK-004'' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name,
    value AS ConfiguredValue,
    value_in_use AS RunningValue,
    is_dynamic
FROM sys.configurations
WHERE name IN (N''backup compression default'', N''backup checksum default'', N''media retention'')
ORDER BY name;';
        SELECT N'MSSQL-BAK-004' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'MSSQL-BAK-004' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;

SELECT N'collection_end' AS CollectionMarker, SYSUTCDATETIME() AS FinishedAtUtc;
