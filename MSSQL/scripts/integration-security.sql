-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Integration Security
-- Draft: intended for traditional SQL Server 2017+; runtime validation pending.
-- Instance and current database scope; select the intended database explicitly. No remote connections or external execution.
-- Each SELECT is independent. Run selected statements or the complete file.
-- No GO or client-specific directives. Native errors remain visible; a batch error
-- may prevent subsequent statements from running. Re-run checks independently.
-- Empty results / NULL values do not prove absence or security. No automatic verdicts.
-- Manual-only checks are documented in ../checks/integration-security.md.

-- MSSQL-INT-001 | Linked Server Inventory & RPC Configuration | Scope: Instance
SELECT
    'MSSQL-INT-001' AS CheckId,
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
ORDER BY name;

-- MSSQL-INT-002 | Linked Server Login Mappings | Scope: Instance
SELECT
    'MSSQL-INT-002' AS CheckId,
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
ORDER BY l.server_id, l.local_principal_id;

-- MSSQL-INT-003 | External Data Source Inventory | Scope: Database
SELECT
    'MSSQL-INT-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    d.data_source_id,
    d.name AS DataSourceName,
    d.type_desc,
    d.credential_id,
    c.name AS CredentialName
FROM sys.external_data_sources AS d
LEFT JOIN sys.database_scoped_credentials AS c ON c.credential_id = d.credential_id
ORDER BY d.name;

-- MSSQL-INT-004 | Server Credential Metadata | Scope: Instance
SELECT
    'MSSQL-INT-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    credential_id,
    name AS CredentialName,
    create_date,
    modify_date
FROM sys.credentials
ORDER BY name;

-- MSSQL-INT-005 | Database-Scoped Credential Metadata | Scope: Database
SELECT
    'MSSQL-INT-005' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    credential_id,
    name AS CredentialName,
    create_date,
    modify_date
FROM sys.database_scoped_credentials
ORDER BY name;

-- MSSQL-INT-006 | User-Defined CLR Assemblies | Scope: Database
SELECT
    'MSSQL-INT-006' AS CheckId,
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
ORDER BY a.name;

-- MSSQL-INT-007 | External Execution Configuration | Scope: Instance
SELECT
    'MSSQL-INT-007' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name,
    value AS ConfiguredValue,
    value_in_use AS RunningValue,
    is_dynamic,
    is_advanced
FROM sys.configurations
WHERE name IN (N'Ad Hoc Distributed Queries', N'clr enabled',
               N'clr strict security', N'external scripts enabled',
               N'Ole Automation Procedures', N'xp_cmdshell',
               N'polybase enabled', N'remote access')
ORDER BY name;
