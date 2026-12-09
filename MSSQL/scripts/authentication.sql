-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Authentication
-- Draft: intended for traditional SQL Server 2017+; runtime validation pending.
-- Connect to the authorized instance and select the intended database first.
-- Includes instance-wide metadata; for database-only scope select individual queries.
-- Each SELECT is independent. Run selected statements or the complete file.
-- No GO or client-specific directives. Native errors remain visible; a batch error
-- may prevent subsequent statements from running. Re-run checks independently.
-- Empty results / NULL values do not prove absence or security. No automatic verdicts.
-- Manual-only checks are documented in ../checks/authentication.md.

-- MSSQL-AUTH-001 | SQL Server Authentication Mode | Scope: Instance
SELECT
    'MSSQL-AUTH-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    SERVERPROPERTY('IsIntegratedSecurityOnly') AS IsIntegratedSecurityOnly;

-- MSSQL-AUTH-002 | Current Connection Authentication Scheme | Scope: Connection
SELECT
    'MSSQL-AUTH-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    CONNECTIONPROPERTY('auth_scheme') AS AuthenticationScheme,
    CONNECTIONPROPERTY('net_transport') AS NetworkTransport,
    @@SPID AS SessionId;

-- MSSQL-AUTH-003 | Contained Database Authentication | Scope: Both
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

-- MSSQL-AUTH-004 | Database Principal Authentication Types | Scope: Database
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
