# Security Configuration

[Domain SQL script](../scripts/security-configuration.sql)

**Scope and prerequisites:** Draft collection for traditional SQL Server 2017+ on Windows or Linux (not yet runtime-validated). Connect using an authorized account and explicitly select the intended instance and database in a SQL client. Some queries enumerate instance-wide metadata; if your authorization is database-only, execute only the appropriate individual database-scoped checks. Metadata visibility and permissions vary by version. Empty results, NULL values and SQL errors must not be interpreted as a secure setting or complete inventory. Do not grant additional rights simply to run these checks. Treat output as sensitive; preserve client errors separately from evidence. No automatic database switching or linked-server access.

## MSSQL-CFG-001 — Server Configuration Options

Retrieve configured and running values for all visible instance configuration options.

```sql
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
```

**Notes:** Instance scope. Includes security-related options such as xp_cmdshell, OLE Automation Procedures, Ad Hoc Distributed Queries, CLR integration, remote access and cross db ownership chaining when present. SQL Server 2022 and later require VIEW SERVER PERFORMANCE STATE; see version-specific permissions. Some configured/running differences are expected. No configuration is changed.

**References:** [sys.configurations](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-configurations-transact-sql), [Server configuration options](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/server-configuration-options-sql-server)

## MSSQL-CFG-002 — Database Trust & Ownership Chaining

Retrieve trust, ownership chaining and containment settings for visible databases.

```sql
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
```

**Notes:** Instance-wide metadata scope; requires authorization for the instance inventory. Review chaining together with the running instance-level cross db ownership chaining setting (MSSQL-CFG-001); database flags alone do not describe the effective chaining behavior. TRUSTWORTHY has database-specific implications; do not infer a finding without ownership and privilege context. Missing databases or NULL values are not proof of disabled settings.

**References:** [sys.databases](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-databases-transact-sql), [TRUSTWORTHY database property](https://learn.microsoft.com/en-us/sql/relational-databases/security/trustworthy-database-property), [ALTER DATABASE SET options](https://learn.microsoft.com/en-us/sql/t-sql/statements/alter-database-transact-sql-set-options)

## MSSQL-CFG-003 — Database Access & Integrity Settings

Retrieve access mode, read-only status, automatic closure and page verification settings of the selected database.

```sql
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
```

**Notes:** Current database only. Select the intended database in your SQL client before execution. PAGE_VERIFY configuration does not establish that pages are free of corruption; no integrity scan is performed.

**References:** [sys.databases](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-databases-transact-sql)

## MSSQL-CFG-004 — Database-Scoped Configuration

Retrieve the database-scoped settings for the selected database, including primary and secondary values.

```sql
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
```

**Notes:** Current database only; select it explicitly before execution. SQL Server 2017 or later for is_value_default. NULL in value_for_secondary means the secondary uses PRIMARY. The values describe configured settings rather than observed query behavior.

**References:** [sys.database_scoped_configurations](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-scoped-configurations-transact-sql)

## MSSQL-CFG-005 — Active Trace Flags

Inspect global and current-session trace flag status.

```sql
DBCC TRACESTATUS(-1);
```

**Notes:** Manual only. Review the Global and Session columns; this is not an inventory of other sessions or a startup parameter audit. Run only the status command; do not enable or disable flags. Interpret individual flags against the SQL Server version.

**References:** [DBCC TRACESTATUS](https://learn.microsoft.com/en-us/sql/t-sql/database-console-commands/dbcc-tracestatus-transact-sql), [Trace flags](https://learn.microsoft.com/en-us/sql/t-sql/database-console-commands/dbcc-traceon-trace-flags-transact-sql)
