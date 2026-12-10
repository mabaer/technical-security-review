# Security Configuration

[Domain SQL script](../scripts/security-configuration.sql)

**Scope and prerequisites:** Draft collection targeting MySQL 8.0 / 8.4 and MariaDB 10.11 / 11.4; native syntax and runtime validation pending. Use an authorized, already established connection to the intended server. Select the approved database explicitly in the client for database-scoped checks. The domain script includes instance-wide metadata; for database-only assessments execute only authorized individual checks. Do not grant additional rights simply to run these queries. Metadata visibility, privileges and variable availability vary. Empty results, NULL and errors do not establish absence or secure configuration. Keep native errors with the evidence; protect output outside the repository. No database switching, external connections or security verdicts. Disable client auto-reconnect and local file loading where possible; use an appropriately authenticated and verified encrypted connection.

## MYSQL-CFG-001 — File Import & Export Restrictions

Retrieve server-side LOCAL INFILE policy and classify the server file restriction without collecting the directory path.

```sql
SELECT
    'MYSQL-CFG-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.local_infile AS LocalInfile,
    CASE
        WHEN @@GLOBAL.secure_file_priv IS NULL THEN 'NULL'
        WHEN @@GLOBAL.secure_file_priv = '' THEN 'EMPTY'
        ELSE 'NONEMPTY'
    END AS SecureFilePrivState;
```

**Notes:** Instance scope. MySQL: NULL disables affected server-side file operations, empty is unrestricted by this variable, and a directory restricts operations to that directory. MariaDB: interpret according to the installed version; an unset/empty value does not impose a directory restriction. LOCAL refers to client-side file reading and also depends on client settings. Server-side FILE privileges and OS permissions are separate. No file read/write is performed.

**References:** [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables), [MariaDB LOAD DATA INFILE](https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/inserting-loading-data/load-data-into-tables-or-index/load-data-infile)

## MYSQL-CFG-002 — Global SQL Mode

Retrieve SQL mode defaults for new sessions.

```sql
SELECT
    'MYSQL-CFG-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.sql_mode AS GlobalSqlMode;
```

**Notes:** Instance scope. Global configuration does not establish current session or stored routine SQL mode. Interpret modes by engine and version; do not infer a security verdict from strict mode alone.

**References:** [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables)

## MYSQL-CFG-003 — Current Session SQL Mode

Retrieve SQL mode active in the assessment connection.

```sql
SELECT
    'MYSQL-CFG-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@SESSION.sql_mode AS SessionSqlMode;
```

**Notes:** Connection scope. Current connection only. Application sessions and stored programs may use different modes. The query does not change session settings.

**References:** [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables)

## MYSQL-CFG-004 — Server Read-Only Configuration

Retrieve the shared server-wide read-only setting.

```sql
SELECT
    'MYSQL-CFG-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.read_only AS ReadOnly;
```

**Notes:** Instance scope. Not a complete write-prevention control. Exceptions depend on engine/version, privileges and replication. MySQL super_read_only and version-specific extensions are reviewed in CFG-007. Does not attempt writes.

**References:** [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables)

## MYSQL-CFG-005 — Stored Routine Security Settings

Retrieve automatic routine privilege assignment and function creator trust settings.

```sql
SELECT
    'MYSQL-CFG-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.automatic_sp_privileges AS AutomaticRoutinePrivileges,
    @@GLOBAL.log_bin_trust_function_creators AS TrustFunctionCreators,
    @@GLOBAL.log_bin AS BinaryLoggingEnabled;
```

**Notes:** Instance scope. Routine privileges and binary logging constraints are separate. The function creator setting is relevant to binary logging and version-specific restrictions; it is not a general routine trust or execution policy. The variable is deprecated in MySQL 8.4. No routines are invoked.

**References:** [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables), [MariaDB routine privileges](https://mariadb.com/docs/server/server-usage/stored-routines/stored-functions/stored-routine-privileges), [MariaDB binary logging of routines](https://mariadb.com/docs/server/server-usage/stored-routines/binary-logging-of-stored-routines)

## MYSQL-CFG-006 — Event Scheduler Configuration

Retrieve the configured event scheduler state.

```sql
SELECT
    'MYSQL-CFG-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.event_scheduler AS EventScheduler;
```

**Notes:** Instance scope. Does not enumerate or execute scheduled events. ON, OFF and DISABLED describe scheduler settings, not successful event execution. Event ownership and privileges belong to subsequent access-control checks.

**References:** [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables)

## MYSQL-CFG-007 — Additional Engine-Specific Security Settings

Inspect selected optional security variables without referencing unsupported variables directly.

```sql
-- MySQL only
SHOW GLOBAL VARIABLES WHERE Variable_name IN
    ('super_read_only', 'partial_revokes', 'persisted_globals_load');

-- MariaDB only
SHOW GLOBAL VARIABLES WHERE Variable_name IN
    ('secure_auth', 'old_passwords', 'strict_password_validation');
```

**Notes:** Instance scope. Manual-only. Run only the matching engine block. Variables may be absent, deprecated or version-specific. Absence of a row is not evidence that a control is disabled. Authentication-related flags are included as compatibility indicators; detailed authentication and password policy reviews follow in their own domains. Do not execute legacy authentication or password tests.

**References:** [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables), [MySQL SHOW VARIABLES](https://dev.mysql.com/doc/refman/8.4/en/show-variables.html), [MariaDB SHOW VARIABLES](https://mariadb.com/docs/server/reference/sql-statements/administrative-sql-statements/show/show-variables)

## MYSQL-CFG-008 — System Variable Configuration Origins

Retrieve origin metadata for a small allowlist of security-related variables.

```sql
-- MySQL only
SELECT VARIABLE_NAME, VARIABLE_SOURCE
FROM performance_schema.variables_info
WHERE LOWER(VARIABLE_NAME) IN
    ('local_infile', 'secure_file_priv', 'sql_mode', 'read_only',
     'automatic_sp_privileges', 'log_bin_trust_function_creators',
     'event_scheduler')
ORDER BY VARIABLE_NAME;

-- MariaDB only
SELECT VARIABLE_NAME, GLOBAL_VALUE_ORIGIN, VARIABLE_SCOPE, READ_ONLY
FROM information_schema.SYSTEM_VARIABLES
WHERE LOWER(VARIABLE_NAME) IN
    ('local_infile', 'secure_file_priv', 'sql_mode', 'read_only',
     'automatic_sp_privileges', 'log_bin_trust_function_creators',
     'event_scheduler')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Manual-only. Run only the matching engine block; table availability and visibility vary. No arbitrary variable values, configuration paths, setter identities or persisted secret values are returned. Runtime provenance does not prove the next-start configuration.

**References:** [MySQL variables_info](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-variables-info-table.html), [MariaDB SYSTEM_VARIABLES](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-system_variables-table)

## MYSQL-CFG-009 — Persistent Startup Configuration Review

Review approved startup configuration sources manually and compare with the collected live variables.

```sql
-- Obtain live values using MYSQL-CFG-001 through MYSQL-CFG-006.
-- For MySQL only, review names of selected persisted settings, not values:
SELECT VARIABLE_NAME
FROM performance_schema.persisted_variables
WHERE LOWER(VARIABLE_NAME) IN
    ('local_infile', 'secure_file_priv', 'sql_mode', 'read_only',
     'automatic_sp_privileges', 'log_bin_trust_function_creators',
     'event_scheduler')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Manual-only. The SQL example is MySQL-specific; on MariaDB use CFG-008 and the applicable startup configuration. With separate host authorization, inspect only approved option-file settings and include precedence, service startup overrides and managed-service parameter policies where applicable. Do not dump option files, process arguments, mysqld-auto.cnf or all persisted values. Do not change settings or restart the server. Persisted names alone do not reveal their values or establish next-start behavior; verify through approved restricted configuration evidence.

**References:** [MySQL option files](https://dev.mysql.com/doc/refman/8.4/en/option-files.html), [MySQL persisted variables](https://dev.mysql.com/doc/refman/8.4/en/persisted-system-variables.html), [MariaDB option files](https://mariadb.com/docs/server/server-management/install-and-upgrade-mariadb/configuring-mariadb/configuring-mariadb-with-option-files)
