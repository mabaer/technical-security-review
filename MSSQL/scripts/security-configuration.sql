-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Security Configuration
-- Draft: intended for traditional SQL Server 2017+; runtime validation pending.
-- Connect to the authorized instance and select the intended database first.
-- Includes instance-wide metadata; for database-only scope select individual queries.
-- Each SELECT is independent. Run selected statements or the complete file.
-- No GO or client-specific directives. Native errors remain visible; a batch error
-- may prevent subsequent statements from running. Re-run checks independently.
-- Empty results / NULL values do not prove absence or security. No automatic verdicts.
-- Manual-only checks are documented in ../checks/security-configuration.md.

-- MSSQL-CFG-001 | Server Configuration Options | Scope: Instance
SELECT
    'MSSQL-CFG-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name,
    value AS ConfiguredValue,
    value_in_use AS RunningValue,
    is_dynamic,
    is_advanced,
    description
FROM sys.configurations
ORDER BY name;

-- MSSQL-CFG-002 | Database Trust & Ownership Chaining | Scope: Instance
SELECT
    'MSSQL-CFG-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    name AS DatabaseName,
    is_trustworthy_on,
    is_db_chaining_on,
    containment_desc
FROM sys.databases
ORDER BY database_id;

-- MSSQL-CFG-003 | Database Access & Integrity Settings | Scope: Database
SELECT
    'MSSQL-CFG-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    name AS DatabaseName,
    user_access_desc,
    is_read_only,
    is_auto_close_on,
    page_verify_option_desc
FROM sys.databases
WHERE database_id = DB_ID();

-- MSSQL-CFG-004 | Database-Scoped Configuration | Scope: Database
SELECT
    'MSSQL-CFG-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    name,
    value AS PrimaryValue,
    value_for_secondary AS SecondaryValue,
    is_value_default
FROM sys.database_scoped_configurations
ORDER BY name;
