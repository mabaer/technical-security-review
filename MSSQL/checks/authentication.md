# Authentication

[Domain SQL script](../scripts/authentication.sql)

**Scope and prerequisites:** Draft collection for traditional SQL Server 2017+ on Windows or Linux (runtime validation pending). Select the authorized instance and intended database first. For database-only authorization, run only the relevant database-scoped queries. Metadata visibility is permission-dependent; empty results, NULL values and SQL errors are not evidence of security or absence. Do not grant additional rights simply to run these checks. Treat output as sensitive. No automatic database switching, login attempts or configuration changes.

## MSSQL-AUTH-001 — SQL Server Authentication Mode

Retrieve the authentication mode reported by the connected database engine.

```sql
SELECT
    'MSSQL-AUTH-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    SERVERPROPERTY('IsIntegratedSecurityOnly') AS IsIntegratedSecurityOnly;
```

**Notes:** Instance scope. 1 = Windows Authentication mode; 0 = mixed mode. This does not inventory individual login types or establish that a specific login can authenticate. Additional authentication capabilities on newer deployments require separate review. Treat NULL as unknown.

**References:** [SERVERPROPERTY](https://learn.microsoft.com/en-us/sql/t-sql/functions/serverproperty-transact-sql), [Authentication modes](https://learn.microsoft.com/en-us/sql/relational-databases/security/choose-an-authentication-mode)

## MSSQL-AUTH-002 — Current Connection Authentication Scheme

Identify the authentication scheme of the current connection without enumerating other sessions.

```sql
SELECT
    'MSSQL-AUTH-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    CONNECTIONPROPERTY('auth_scheme') AS AuthenticationScheme,
    CONNECTIONPROPERTY('net_transport') AS NetworkTransport,
    @@SPID AS SessionId;
```

**Notes:** Current connection only. A local connection may use a different scheme than a remote application connection. NTLM, Kerberos or SQL authentication observed here does not establish instance-wide enforcement; NULL is unknown.

**References:** [CONNECTIONPROPERTY](https://learn.microsoft.com/en-us/sql/t-sql/functions/connectionproperty-transact-sql)

## MSSQL-AUTH-003 — Contained Database Authentication

Retrieve the instance-level contained database authentication option alongside the containment state of the selected database.

```sql
SELECT
    'MSSQL-AUTH-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    c.value AS ConfiguredValue,
    c.value_in_use AS RunningValue,
    d.name AS DatabaseName,
    d.containment_desc
FROM sys.configurations AS c
CROSS JOIN sys.databases AS d
WHERE c.name = 'contained database authentication'
    AND d.database_id = DB_ID();
```

**Notes:** Instance configuration plus current database only. For database-only authorization, omit this check unless instance configuration collection is also authorized. Complements CFG-001 and CFG-002. Enabling containment does not prove that contained password users exist. No rows can indicate restricted visibility.

**References:** [sys.configurations](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-configurations-transact-sql), [sys.databases](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-databases-transact-sql), [Contained database security](https://learn.microsoft.com/en-us/sql/relational-databases/databases/security-best-practices-with-contained-databases)

## MSSQL-AUTH-004 — Database Principal Authentication Types

Summarize visible database principals by type and authentication mechanism in the currently selected database.

```sql
SELECT
    'MSSQL-AUTH-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    type_desc AS PrincipalType,
    authentication_type_desc AS AuthenticationType,
    COUNT_BIG(*) AS PrincipalCount
FROM sys.database_principals
GROUP BY type_desc, authentication_type_desc
ORDER BY type_desc, authentication_type_desc;
```

**Notes:** Current database only. Includes roles and other non-login principals; NONE does not mean anonymous access. Counts reflect visible catalog entries, not active accounts or actual connections. Individual principal inventory will be covered in Account Management.

**References:** [sys.database_principals](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-principals-transact-sql), [Contained database security](https://learn.microsoft.com/en-us/sql/relational-databases/databases/security-best-practices-with-contained-databases)

## MSSQL-AUTH-005 — Observed Connection Authentication Schemes

Summarize authentication schemes reported for current connection rows across the instance.

```sql
SELECT
    'MSSQL-AUTH-005' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    auth_scheme AS AuthenticationScheme,
    net_transport AS NetworkTransport,
    COUNT_BIG(*) AS ConnectionRowCount
FROM sys.dm_exec_connections
GROUP BY auth_scheme, net_transport
ORDER BY ConnectionRowCount DESC;
```

**Notes:** Manual only. Instance-wide scope; requires VIEW SERVER STATE through SQL Server 2019, or VIEW SERVER PERFORMANCE STATE from SQL Server 2022. Snapshot of connection rows, not unique users or historical logins; MARS can add logical connection rows. No client addresses or SQL text collected.

**References:** [sys.dm_exec_connections](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-exec-connections-transact-sql)
