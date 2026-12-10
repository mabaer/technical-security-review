# Security Configuration

[Domain SQL script](../scripts/security-configuration.sql)

**Scope and prerequisites:** Draft targets PostgreSQL 15–18; native syntax and runtime validation pending. Use an authorized, already established connection in a dedicated trusted client session with a trusted search path (pg_catalog first and no untrusted writable schemas). System catalog objects and built-in functions are schema-qualified where practical. Do not change roles, session authorization, search path, or database as part of these scripts. Connect to the approved database explicitly. Instance checks may disclose cluster-wide metadata; for database-only assessments execute only authorized Database and Connection checks. Do not grant privileges solely to run these checks. Missing rows, NULLs and errors are not evidence of secure settings. Protect output outside the repository. No business data, credentials, configuration changes, external connections or security verdicts are intended. Ordinary query logging and resource consumption may occur. Run standalone statements outside an existing transaction; retain native errors.

## PGSQL-CFG-001 — Instance Connection Limits

Retrieve selected instance-wide connection and worker capacity settings.

```sql
SELECT
    'PGSQL-CFG-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'max_connections',
    'superuser_reserved_connections',
    'reserved_connections',
    'max_worker_processes',
    'max_prepared_transactions'
)
ORDER BY name;
```

**Notes:** Instance scope. reserved_connections is available from PostgreSQL 16; missing rows on earlier versions are expected. Limits do not measure current utilization or role-specific limits. Prepared transactions are separate from SQL prepared statements.

**References:** [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Connections and authentication](https://www.postgresql.org/docs/17/runtime-config-connection.html), [Resource consumption](https://www.postgresql.org/docs/17/runtime-config-resource.html)

## PGSQL-CFG-002 — Current Session Timeout Settings

Retrieve effective statement, lock and transaction timeout settings for this session.

```sql
SELECT
    'PGSQL-CFG-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'statement_timeout',
    'lock_timeout',
    'idle_in_transaction_session_timeout',
    'idle_session_timeout',
    'transaction_timeout'
)
ORDER BY name;
```

**Notes:** Connection scope. transaction_timeout is available from PostgreSQL 17. Zero generally disables the respective timeout; preserve units. These are session-effective values, not verified cluster-wide policy. Appropriate limits depend on workload and client pooling.

**References:** [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Client connection defaults](https://www.postgresql.org/docs/17/runtime-config-client.html)

## PGSQL-CFG-003 — Current Schema Search Path

Retrieve the configured search path and resolved schema order in the current session.

```sql
SELECT
    'PGSQL-CFG-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
pg_catalog.current_setting('search_path') AS "ConfiguredSearchPath",
    pg_catalog.current_schemas(false) AS "ExplicitResolvedSchemas",
    pg_catalog.current_schemas(true) AS "ResolvedSchemasWithImplicit";
```

**Notes:** Connection scope. The resolved order can depend on current role, schema visibility and implicit schemas such as pg_catalog or a temporary schema. A writable schema on a search path can introduce a trust boundary. This does not evaluate schema CREATE privileges or SECURITY DEFINER function settings; review those in Access Control. Schema names are sensitive.

**References:** [System information functions](https://www.postgresql.org/docs/17/functions-info.html), [Client connection defaults](https://www.postgresql.org/docs/17/runtime-config-client.html), [Schemas and search path](https://www.postgresql.org/docs/17/ddl-schemas.html)

## PGSQL-CFG-004 — Current Transaction & Row Security Settings

Retrieve effective transaction defaults, read-only status and row-security setting.

```sql
SELECT
    'PGSQL-CFG-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'default_transaction_read_only',
    'transaction_read_only',
    'default_transaction_isolation',
    'transaction_isolation',
    'default_transaction_deferrable',
    'transaction_deferrable',
    'row_security'
)
ORDER BY name;
```

**Notes:** Connection scope. The transaction settings reflect this collection session and may differ in other transactions. row_security=off does not bypass RLS; it requests an error when a policy would otherwise apply. Superusers, BYPASSRLS roles and normally table owners have separate behavior. Read-only status is not a privilege boundary.

**References:** [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Client connection defaults](https://www.postgresql.org/docs/17/runtime-config-client.html)

## PGSQL-CFG-005 — Developer & Integrity Protection Settings

Retrieve selected developer/recovery settings that can alter integrity-related behavior.

```sql
SELECT
    'PGSQL-CFG-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'allow_system_table_mods',
    'ignore_system_indexes',
    'ignore_invalid_pages',
    'zero_damaged_pages'
)
ORDER BY name;
```

**Notes:** Connection scope. Treat this as a session-context check because settings have different contexts and visibility. Some parameters are privileged or startup-only; absent rows are not evidence of disabled settings. No changes or corruption tests are performed.

**References:** [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Developer options](https://www.postgresql.org/docs/17/runtime-config-developer.html)

## PGSQL-CFG-006 — Selected Pending Restart Indicators

Inspect restart indicators for selected startup-only instance settings.

```sql
SELECT
    'PGSQL-CFG-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
name AS "SettingName",
    pending_restart AS "PendingRestart",
    source AS "Source",
    context AS "Context"
FROM pg_catalog.pg_settings
WHERE context = 'postmaster'
    AND name IN (
        'max_connections', 'superuser_reserved_connections',
        'reserved_connections', 'max_worker_processes',
        'max_prepared_transactions', 'shared_preload_libraries',
        'listen_addresses', 'port', 'wal_level', 'max_wal_senders'
    )
ORDER BY name;
```

**Notes:** Instance scope. Reports the server-known pending-restart flag, not a fresh inspection of file contents. False does not prove that on-disk files match live configuration, especially before reload. Actual bind addresses and library paths are excluded.

**References:** [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Setting parameters](https://www.postgresql.org/docs/17/config-setting.html)

## PGSQL-CFG-007 — Persistent Configuration File Review

Inspect selected configuration-file entries and aggregate parse-error indicators without returning file paths or arbitrary error text.

```sql
SELECT
    'PGSQL-CFG-007' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
f.name AS "SettingName",
    f.seqno AS "EntrySequence",
    f.applied AS "AppliedIndicator",
    (f.error IS NOT NULL) AS "HasError"
FROM pg_catalog.pg_file_settings AS f
WHERE f.name IN (
    'max_connections', 'superuser_reserved_connections',
    'reserved_connections', 'shared_preload_libraries', 'ssl',
    'search_path', 'row_security', 'statement_timeout'
)
ORDER BY f.seqno;
```

**Notes:** Instance scope. Manual only. Access is normally restricted to superusers unless explicitly granted. The view reads current configuration files (including includes), not necessarily the values last applied. Applied=false can mean a later setting overrides an entry. Errors for unrelated or unidentified entries are not shown by this filtered query; if authorized, use the separate count below. Never reload or edit configuration during collection.

For an instance-wide aggregate of file-setting entries reporting errors (including entries outside the allowlist):

```sql
SELECT
    COUNT(*) FILTER (WHERE error IS NOT NULL) AS "EntriesWithErrors"
FROM pg_catalog.pg_file_settings;
```

This counts entries, not necessarily distinct underlying problems.

**References:** [pg_file_settings](https://www.postgresql.org/docs/17/view-pg-file-settings.html), [Setting parameters](https://www.postgresql.org/docs/17/config-setting.html)

## PGSQL-CFG-008 — Database & Role Configuration Overrides

Review explicitly configured overrides for the selected database and selected non-secret parameter names.

```sql
SELECT
    'PGSQL-CFG-008' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
d.datname AS "DatabaseName",
    CASE WHEN s.setrole = 0 THEN '[all roles]' ELSE r.rolname::text END AS "RoleName",
    pg_catalog.split_part(v.entry, '=', 1) AS "SettingName",
    pg_catalog.substr(v.entry, pg_catalog.strpos(v.entry, '=') + 1) AS "ConfiguredValue"
FROM pg_catalog.pg_db_role_setting AS s
JOIN pg_catalog.pg_database AS d ON d.oid = s.setdatabase
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = s.setrole
CROSS JOIN LATERAL pg_catalog.unnest(s.setconfig) AS v(entry)
WHERE d.datname = pg_catalog.current_database()
    AND pg_catalog.split_part(v.entry, '=', 1) IN (
        'search_path', 'row_security', 'statement_timeout', 'lock_timeout',
        'idle_in_transaction_session_timeout', 'idle_session_timeout',
        'transaction_timeout', 'default_transaction_read_only'
    )
ORDER BY r.rolname, "SettingName";
```

**Notes:** Database scope. Manual only. Role identities and configured search paths are sensitive. This covers database-specific defaults and database/role combinations, not cluster-wide role defaults (setdatabase=0). Do not dump setconfig arrays; arbitrary custom settings can contain secrets. Overrides are login defaults, not proof of effective current values; compare with session evidence.

**References:** [pg_db_role_setting](https://www.postgresql.org/docs/17/catalog-pg-db-role-setting.html), [Setting parameters](https://www.postgresql.org/docs/17/config-setting.html)

## PGSQL-CFG-009 — Library Loading Configuration

Review configured library preload lists and dynamic library search path in the current context.

```sql
SELECT
    'PGSQL-CFG-009' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'shared_preload_libraries',
    'session_preload_libraries',
    'local_preload_libraries',
    'dynamic_library_path'
)
ORDER BY name;
```

**Notes:** Instance and Connection scope. Manual only. Settings may contain internal filesystem paths and some require elevated visibility. shared_preload_libraries is instance-level; this manual procedure includes instance and current-session settings and requires both scopes to be approved. A configured library is not proof of active extension behavior. No libraries are loaded by this query.

**References:** [Client connection defaults](https://www.postgresql.org/docs/17/runtime-config-client.html), [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html)
