# System Information

[Domain SQL script](../scripts/system-information.sql)

**Scope and prerequisites:** Draft targets PostgreSQL 15–18; native syntax and runtime validation pending. Use an authorized, already established connection in a dedicated trusted client session with a trusted search path (pg_catalog first and no untrusted writable schemas). System catalog objects and built-in functions are schema-qualified where practical. Do not change roles, session authorization, search path, or database as part of these scripts. Connect to the approved database explicitly. Instance checks may disclose cluster-wide metadata; for database-only assessments execute only authorized Database and Connection checks. Do not grant privileges solely to run these checks. Missing rows, NULLs and errors are not evidence of secure settings. Protect output outside the repository. No business data, credentials, configuration changes, external connections or security verdicts are intended. Ordinary query logging and resource consumption may occur. Run standalone statements outside an existing transaction; retain native errors.

## PGSQL-SYS-001 — PostgreSQL Server Version & Build

Retrieve the reported server version, numeric version and build description.

```sql
SELECT
    'PGSQL-SYS-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
pg_catalog.current_setting('server_version') AS "ServerVersion",
    pg_catalog.current_setting('server_version_num') AS "ServerVersionNumber",
    pg_catalog.version() AS "BuildDescription";
```

**Notes:** Instance scope. Version output describes the server binary build, not a verified host OS inventory. Vendor backports and managed-service builds may differ. Version alone does not establish patch compliance.

**References:** [System information functions](https://www.postgresql.org/docs/17/functions-info.html), [Preset options](https://www.postgresql.org/docs/17/runtime-config-preset.html)

## PGSQL-SYS-002 — Current Execution Context

Identify the current database, session authorization, effective role and backend process.

```sql
SELECT
    'PGSQL-SYS-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
pg_catalog.current_database() AS "DatabaseName",
    SESSION_USER AS "SessionUser",
    CURRENT_USER AS "CurrentUser",
    pg_catalog.pg_backend_pid() AS "BackendPid";
```

**Notes:** Connection scope. Execute as standalone SQL, not inside a SECURITY DEFINER function. SESSION_USER can be changed by privileged session authorization; CURRENT_USER may differ due to role changes. Neither field calculates effective privileges. Role and database names are sensitive.

**References:** [System information functions](https://www.postgresql.org/docs/17/functions-info.html)

## PGSQL-SYS-003 — Instance Startup & Recovery State

Retrieve the server start time and current recovery indicator.

```sql
SELECT
    'PGSQL-SYS-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
pg_catalog.timezone('UTC', pg_catalog.pg_postmaster_start_time()) AS "ServerStartUtc",
    pg_catalog.pg_is_in_recovery() AS "InRecovery";
```

**Notes:** Instance scope. Recovery state does not establish replication topology, health or backup availability. A false value does not prove that the server is a designated primary.

**References:** [System information functions](https://www.postgresql.org/docs/17/functions-info.html), [System administration functions](https://www.postgresql.org/docs/17/functions-admin.html)

## PGSQL-SYS-004 — Database Inventory

List database metadata from the shared catalog, without connecting to any other database.

```sql
SELECT
    'PGSQL-SYS-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
d.datname AS "DatabaseName",
    pg_catalog.pg_encoding_to_char(d.encoding) AS "Encoding",
    d.datcollate AS "Collation",
    d.datctype AS "CharacterClassification",
    d.datistemplate AS "IsTemplate",
    d.datallowconn AS "AllowsConnections",
    d.datconnlimit AS "ConnectionLimit"
FROM pg_catalog.pg_database AS d
ORDER BY d.datname;
```

**Notes:** Instance scope. This is cluster-wide metadata and can include databases to which the current role cannot connect. Database names are sensitive. Connection flags and limits do not establish effective CONNECT permission. Locale fields are not a complete description of ICU or built-in locale providers.

**References:** [pg_database](https://www.postgresql.org/docs/17/catalog-pg-database.html)

## PGSQL-SYS-005 — Selected Database Configuration

Retrieve the database-level metadata for the current approved database only.

```sql
SELECT
    'PGSQL-SYS-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
d.datname AS "DatabaseName",
    pg_catalog.pg_encoding_to_char(d.encoding) AS "Encoding",
    d.datcollate AS "Collation",
    d.datctype AS "CharacterClassification",
    d.datistemplate AS "IsTemplate",
    d.datallowconn AS "AllowsConnections",
    d.datconnlimit AS "ConnectionLimit"
FROM pg_catalog.pg_database AS d
WHERE d.datname = pg_catalog.current_database()
ORDER BY d.datname;
```

**Notes:** Database scope. Connect to the approved database explicitly before execution. Database-level flags do not calculate effective privileges or all session settings. Locale-provider-specific attributes vary by major version.

**References:** [pg_database](https://www.postgresql.org/docs/17/catalog-pg-database.html), [System information functions](https://www.postgresql.org/docs/17/functions-info.html)

## PGSQL-SYS-006 — Instance Initialization Metadata

Retrieve selected initialization and build-related configuration settings.

```sql
SELECT
    'PGSQL-SYS-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'block_size',
    'wal_block_size',
    'wal_segment_size',
    'data_checksums',
    'max_identifier_length'
)
ORDER BY name;
```

**Notes:** Instance scope. Read-only preset values describe the instance or binary. Data checksums detect some accidental corruption; they do not encrypt or authenticate data. Missing rows may reflect version or visibility differences.

**References:** [Preset options](https://www.postgresql.org/docs/17/runtime-config-preset.html), [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html)

## PGSQL-SYS-007 — Database Cluster System Identifier

Review the physical cluster identifier and control-file version metadata.

```sql
SELECT
    'PGSQL-SYS-007' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
c.system_identifier AS "SystemIdentifier",
    c.pg_control_version AS "ControlVersion",
    c.catalog_version_no AS "CatalogVersion"
FROM pg_catalog.pg_control_system() AS c;
```

**Notes:** Instance scope. Manual only. Function execution can require additional privileges; do not grant them simply for collection. The identifier is sensitive and can be shared by physical replicas or copies; it is not a unique identifier for a running server.

**References:** [System information functions](https://www.postgresql.org/docs/17/functions-info.html)
