# Integration Security

[Domain SQL script](../scripts/integration-security.sql)

**Scope and prerequisites:** Draft collection for traditional SQL Server 2017+ on Windows or Linux (runtime validation pending). Instance and current database scope; select the intended database explicitly. No remote connections or external execution. Metadata visibility is permission-dependent; empty results, NULL values and SQL errors are not evidence of absence or security. Do not grant additional rights simply to run these checks. Treat collected metadata as sensitive. No automatic database switching or configuration changes.

## MSSQL-INT-001 — Linked Server Inventory & RPC Configuration

Retrieve locally registered linked servers and configured remote execution and data access options.

```sql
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
```

**Notes:** Instance scope. Metadata visibility can be limited by login mappings and permissions. Provider strings and destination addresses are omitted. Enabled options do not prove reachability or effective remote access.

**References:** [sys.servers](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-servers-transact-sql)

## MSSQL-INT-002 — Linked Server Login Mappings

Retrieve local mapping identities and whether the current security context is reused.

```sql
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
```

**Notes:** Instance scope. Local principal ID 0 represents a mapping for all local logins without an overriding specific mapping. A non-self mapping does not by itself establish that a remote identity or password is configured. Remote login names are omitted; see INT-009. Metadata visibility is limited; SQL Server 2022+ requires VIEW SERVER SECURITY STATE for sys.linked_logins. This does not evaluate delegation or remote permissions.

**References:** [sys.linked_logins](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-linked_logins-transact-sql)

## MSSQL-INT-003 — External Data Source Inventory

Retrieve external data source types and their database-scoped credential associations.

```sql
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
```

**Notes:** Current database only. Availability and type values vary by version and installed features. The joined credential catalog requires CONTROL on the current database; a missing credential name may reflect restricted visibility. Locations, connection options and external table contents are excluded.

**References:** [sys.external_data_sources](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-external_data_sources-transact-sql), [sys.database_scoped_credentials](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database_scoped_credentials-transact-sql)

## MSSQL-INT-004 — Server Credential Metadata

Retrieve server credential identifiers, names and creation/modification timestamps.

```sql
SELECT
    'MSSQL-INT-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    credential_id,
    name AS CredentialName,
    create_date,
    modify_date
FROM sys.credentials
ORDER BY name;
```

**Notes:** Instance scope. Requires appropriate metadata permissions (for example VIEW ANY DEFINITION or ALTER ANY CREDENTIAL). Do not grant additional rights for collection. Identity values and secrets are excluded. Modification time is not proof of rotation.

**References:** [sys.credentials](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-credentials-transact-sql)

## MSSQL-INT-005 — Database-Scoped Credential Metadata

Retrieve credential metadata for the selected database.

```sql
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
```

**Notes:** Current database only. Requires CONTROL on the current database. Identity values and secrets are excluded. Names may reveal internal systems; modification time is not proof of rotation.

**References:** [sys.database_scoped_credentials](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database_scoped_credentials-transact-sql)

## MSSQL-INT-006 — User-Defined CLR Assemblies

Retrieve declared CLR assembly permission sets and owners.

```sql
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
```

**Notes:** Current database only. Review together with CLR strict security and TRUSTWORTHY settings (CFG-001/002). Declared permission set is not proof of effective sandboxing; platform support varies. No assembly binaries or code are collected.

**References:** [sys.assemblies](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-assemblies-transact-sql)

## MSSQL-INT-007 — External Execution Configuration

Retrieve configured and running settings for external execution and integration features.

```sql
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
```

**Notes:** Instance scope. Focused subset of CFG-001 for convenience. Unavailable settings are not treated as disabled; version, platform and installed features affect coverage. No feature is invoked or enabled.

**References:** [sys.configurations](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-configurations-transact-sql)

## MSSQL-INT-008 — SQL Server Agent Proxies

Inspect configured Agent proxies and assigned subsystems.

```sql
SELECT
    'MSSQL-INT-008' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    p.proxy_id,
    p.name AS ProxyName,
    p.enabled,
    p.credential_id,
    s.subsystem_id
FROM msdb.dbo.sysproxies AS p
LEFT JOIN msdb.dbo.sysproxysubsystem AS s ON s.proxy_id = p.proxy_id
ORDER BY p.proxy_id, s.subsystem_id;
```

**Notes:** Manual only. Instance scope including msdb; requires existing authorized sysadmin access for these tables. Agent availability varies by edition/platform. Does not enumerate all identities authorized to use a proxy or job commands; inspect relevant assignments in SSMS separately if authorized. No jobs are started.

**References:** [dbo.sysproxies](https://learn.microsoft.com/en-us/sql/relational-databases/system-tables/dbo-sysproxies-transact-sql), [dbo.sysproxysubsystem](https://learn.microsoft.com/en-us/sql/relational-databases/system-tables/dbo-sysproxysubsystem-transact-sql)

## MSSQL-INT-009 — Detailed Linked Server Login Mappings

Inspect the remote login identity for a specifically selected linked server.

```sql
SELECT
    'MSSQL-INT-009' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    l.server_id,
    s.name AS LinkedServerName,
    l.local_principal_id,
    p.name AS LocalPrincipalName,
    l.uses_self_credential,
    l.remote_name AS RemoteLoginName
FROM sys.linked_logins AS l
JOIN sys.servers AS s ON s.server_id = l.server_id
LEFT JOIN sys.server_principals AS p ON p.principal_id = l.local_principal_id
WHERE s.name = N'ExampleLinkedServer'
ORDER BY l.local_principal_id;
```

**Notes:** Manual only. Instance scope. Replace the example with the authorized linked server name (escape embedded quotes as doubled single quotes). SQL Server 2022+ requires VIEW SERVER SECURITY STATE. Sensitive identity metadata; do not retrieve passwords or test remote connections. NULL can reflect mapping configuration or limited visibility.

**References:** [sys.linked_logins](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-linked_logins-transact-sql)

## MSSQL-INT-010 — External Integration Destination Review

Review the intended destination and trust boundary for a selected integration.

- In an approved administrative interface, inspect the selected linked server or external data source configuration locally.
- Record only the non-secret destination identifier, provider, intended authentication mechanism and applicable encryption settings. Redact any sensitive URL components or credentials before recording evidence.
- Compare with INT-001–005 and approved architecture documentation. Do not select or export provider strings or full connection strings, test connectivity, or query remote data.

**Notes:** Manual only. Instance or current database scope, as appropriate. Do not open or export any secret values. Configuration is not proof of successful or secure remote communication.

**References:** [sys.servers](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-servers-transact-sql), [sys.external_data_sources](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-external_data_sources-transact-sql)
