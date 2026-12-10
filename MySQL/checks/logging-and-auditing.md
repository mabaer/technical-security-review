# Logging & Auditing

[Shared domain SQL script](../scripts/logging-and-auditing.sql) · [MySQL-specific script](../scripts/logging-and-auditing.mysql.sql) · [MariaDB-specific script](../scripts/logging-and-auditing.mariadb.sql)

**Scope and prerequisites:** Draft collection targeting MySQL 8.0 / 8.4 and MariaDB 10.11 / 11.4; native syntax and runtime validation pending. Use an authorized, already established connection to the intended server. Confirm engine/version (MYSQL-SYS-001), then run only authorized statements from shared and applicable engine-specific scripts. Instance checks may expose server-wide metadata; database checks require explicit selection of the authorized database in the client (MYSQL-SYS-003). Do not run entire mixed-scope scripts for database-only assessments. No implicit database switching, privilege changes, stored object execution or external connections. Do not grant additional access merely for collection. Metadata visibility, privileges and feature availability vary; empty results, NULL and errors do not establish absence or secure configuration. Preserve native errors and protect evidence outside the repository. Disable client auto-reconnect and local file loading where possible; use an authenticated, verified encrypted connection. Normal database logging may record collection queries.

## MYSQL-LOG-001 — General Query Log Configuration

Retrieve global general query log enablement and output type.

```sql
SELECT
    'MYSQL-LOG-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.general_log AS GeneralLog,
    @@GLOBAL.log_output AS LogOutput;
```

**Notes:** Instance scope. Engine: Shared. The general log may contain sensitive SQL and identities; no records or paths are collected. NONE as destination can prevent output even when enabled. Session-level exceptions and other logging mechanisms are not evaluated.

**References:** [MySQL log destinations](https://dev.mysql.com/doc/refman/8.4/en/log-destinations.html), [MariaDB logs](https://mariadb.com/docs/server/server-management/server-monitoring-logs/overview-of-mariadb-logs)

## MYSQL-LOG-002 — Slow Query Log Configuration

Retrieve global slow query log defaults and thresholds.

```sql
SELECT
    'MYSQL-LOG-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.slow_query_log AS SlowQueryLog,
    @@GLOBAL.log_output AS LogOutput,
    @@GLOBAL.long_query_time AS LongQueryTimeSeconds,
    @@GLOBAL.min_examined_row_limit AS MinExaminedRowLimit,
    @@GLOBAL.log_queries_not_using_indexes AS LogQueriesNotUsingIndexes;
```

**Notes:** Instance scope. Engine: Shared. MariaDB 10.11+ provides renamed variables with compatibility aliases. Global values do not prove existing session thresholds. Slow query logs are performance evidence, not comprehensive security auditing; no log content collected.

**References:** [MySQL slow query log](https://dev.mysql.com/doc/refman/8.4/en/slow-query-log.html), [MariaDB slow query log](https://mariadb.com/docs/server/server-management/server-monitoring-logs/slow-query-log/slow-query-log-overview)

## MYSQL-LOG-003 — Binary Logging Configuration

Retrieve binary log enablement, format and synchronization settings.

```sql
SELECT
    'MYSQL-LOG-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.log_bin AS BinaryLogging,
    @@GLOBAL.binlog_format AS BinaryLogFormat,
    @@GLOBAL.sync_binlog AS SyncBinlog;
```

**Notes:** Instance scope. Engine: Shared. Binary logs support replication and recovery, not comprehensive security auditing. Session settings and filtering can alter coverage. No log records, filenames or positions collected. MySQL binlog_format is deprecated in later 8.0 releases.

**References:** [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables), [MySQL server logs](https://dev.mysql.com/doc/refman/8.4/en/server-logs.html), [MariaDB logs](https://mariadb.com/docs/server/server-management/server-monitoring-logs/overview-of-mariadb-logs)

## MYSQL-LOG-004 — Audit Plugin Inventory

Retrieve visible audit plugin registration and status.

```sql
SELECT
    'MYSQL-LOG-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    PLUGIN_NAME AS PluginName,
    PLUGIN_STATUS AS PluginStatus,
    LOAD_OPTION AS LoadOption
FROM information_schema.PLUGINS
WHERE PLUGIN_TYPE = 'AUDIT'
ORDER BY PLUGIN_NAME;
```

**Notes:** Instance scope. Engine: Shared. Plugin presence or ACTIVE status does not prove event generation or delivery. Edition-specific components or external audit mechanisms may not be represented. No plugin loading or configuration changes.

**References:** [MySQL Enterprise Audit](https://dev.mysql.com/doc/refman/8.4/en/audit-log.html), [MariaDB audit configuration](https://mariadb.com/docs/server/reference/plugins/mariadb-audit-plugin/mariadb-audit-plugin-configuration)

## MYSQL-LOG-005 — MySQL Error Log Configuration

Retrieve selected error logging settings without returning log destinations or suppression rules.

```sql
SELECT
    'MYSQL-LOG-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.log_error_verbosity AS LogErrorVerbosity,
    @@GLOBAL.log_timestamps AS LogTimestamps;
```

**Notes:** Instance scope. Engine: MySQL. Verbosity applies to the internal priority filter when in use, not necessarily every configured sink or filter. Review the actual component chain manually; error logs are not read.

**References:** [MySQL error log configuration](https://dev.mysql.com/doc/refman/8.4/en/error-log-configuration.html), [MySQL priority filtering](https://dev.mysql.com/doc/refman/8.4/en/error-log-priority-based-filtering.html)

## MYSQL-LOG-006 — MariaDB Error Log Configuration

Retrieve the configured error logging warning level.

```sql
SELECT
    'MYSQL-LOG-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.log_warnings AS LogWarnings;
```

**Notes:** Instance scope. Engine: MariaDB. Meaning varies by release and message class. Not proof of a functioning sink; no paths or log payloads collected.

**References:** [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables), [MariaDB logs](https://mariadb.com/docs/server/server-management/server-monitoring-logs/overview-of-mariadb-logs)

## MYSQL-LOG-007 — MySQL Enterprise Audit Configuration

Retrieve selected audit policy, write strategy and retention settings.

```sql
SELECT
    'MYSQL-LOG-007' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'audit_log_policy',
    'audit_log_connection_policy',
    'audit_log_statement_policy',
    'audit_log_strategy',
    'audit_log_format',
    'audit_log_rotate_on_size',
    'audit_log_rotate_on_time',
    'audit_log_max_size',
    'audit_log_prune_seconds',
    'audit_log_compression',
    'audit_log_encryption')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MySQL. Optional Enterprise Audit interface. Legacy policy variables apply only in the documented legacy filtering mode; JSON filter rules must be reviewed separately. Missing variables may reflect plugin absence, version, visibility or unavailable Performance Schema. No paths, filters or key material.

**References:** [MySQL Audit Log Reference](https://dev.mysql.com/doc/refman/8.4/en/audit-log-reference.html), [MySQL audit logging configuration](https://dev.mysql.com/doc/refman/8.4/en/audit-log-logging-configuration.html)

## MYSQL-LOG-008 — MariaDB Audit Plugin Configuration

Retrieve selected audit event, destination type and rotation settings.

```sql
SELECT
    'MYSQL-LOG-008' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'server_audit_logging',
    'server_audit_events',
    'server_audit_output_type',
    'server_audit_file_rotate_size',
    'server_audit_file_rotations',
    'server_audit_query_log_limit')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MariaDB. Optional plugin; Enterprise Audit versions may use different filters. No destination paths, user inclusion/exclusion lists or syslog message fields are returned. Empty output is not proof of disabled auditing.

**References:** [MariaDB audit settings](https://mariadb.com/docs/server/reference/plugins/mariadb-audit-plugin/mariadb-audit-plugin-options-and-system-variables), [MariaDB Enterprise Audit](https://mariadb.com/docs/server/reference/plugins/mariadb-enterprise-audit)

## MYSQL-LOG-009 — MySQL Audit Runtime Counters

Retrieve selected audit plugin event counters.

```sql
SELECT
    'MYSQL-LOG-009' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_status
WHERE LOWER(VARIABLE_NAME) IN (
    'audit_log_events',
    'audit_log_events_filtered',
    'audit_log_events_lost',
    'audit_log_events_written')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MySQL. Counters are optional and version-dependent; lost counts have specific semantics (including oversized events in performance mode), not all possible loss. Zero does not prove delivery, and counters can reset. No event records collected.

**References:** [MySQL Audit Log Reference](https://dev.mysql.com/doc/refman/8.4/en/audit-log-reference.html), [MySQL status reference](https://dev.mysql.com/doc/refman/8.4/en/server-status-variable-reference.html)

## MYSQL-LOG-010 — MariaDB Audit Runtime Status

Retrieve visible audit plugin activity and write failure indicators.

```sql
SELECT
    'MYSQL-LOG-010' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.global_status
WHERE LOWER(VARIABLE_NAME) IN (
    'server_audit_active',
    'server_audit_writes_failed')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MariaDB. Optional plugin. Active and zero failed writes do not establish completeness or central delivery. Missing rows may indicate absent plugin, version or access limitations. Current destination and last error text are deliberately excluded.

**References:** [MariaDB audit status](https://mariadb.com/docs/server/reference/plugins/mariadb-audit-plugin/mariadb-audit-plugin-status-variables)

## MYSQL-LOG-011 — MySQL Audit Filter Assignment Metadata

Review audit filter names and account assignments without retrieving filter JSON.

```sql
SELECT NAME AS FilterName FROM mysql.audit_log_filter ORDER BY NAME;
SELECT USER AS AccountUser, HOST AS AccountHost, FILTERNAME AS FilterName
FROM mysql.audit_log_user ORDER BY USER, HOST;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. Optional Enterprise Audit rule-based filtering tables; require authorized SELECT access. Examples assume the default mysql schema; confirm the configured audit_log_database and adapt only to the explicitly authorized schema if different. In legacy filtering mode, review include/exclude account policy in place without exporting account lists. Names and assignments alone do not describe the event classes or rules; separately review approved filter policy in place, without exporting expressions or sensitive values. Do not call audit functions or install the plugin.

**References:** [MySQL Audit Log Reference](https://dev.mysql.com/doc/refman/8.4/en/audit-log-reference.html), [MySQL audit filtering](https://dev.mysql.com/doc/refman/8.4/en/audit-log-filtering.html)

## MYSQL-LOG-012 — MariaDB Audit Account Filter Review

Review whether account inclusion/exclusion filters are configured without exporting their contents.

```sql
SELECT VARIABLE_NAME,
       CASE WHEN VARIABLE_VALUE IS NULL THEN 'NULL'
            WHEN VARIABLE_VALUE = '' THEN 'EMPTY'
            ELSE 'NONEMPTY' END AS ConfiguredState
FROM information_schema.GLOBAL_VARIABLES
WHERE LOWER(VARIABLE_NAME) IN
    ('server_audit_incl_users', 'server_audit_excl_users')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MariaDB. Manual-only. Community audit plugin variables; Enterprise Audit may use mysql.server_audit_filters and mysql.server_audit_users instead. Review the applicable policy in place with authorized access, including exclusions and event types; do not export filter expressions or raw user lists. Missing variables do not prove no filtering.

**References:** [MariaDB audit settings](https://mariadb.com/docs/server/reference/plugins/mariadb-audit-plugin/mariadb-audit-plugin-options-and-system-variables), [MariaDB Enterprise Audit](https://mariadb.com/docs/server/reference/plugins/mariadb-enterprise-audit)

## MYSQL-LOG-013 — Log Destinations, Retention & Forwarding Review

Review approved existing configuration and operational evidence for storage and forwarding.

```sql
-- Review MYSQL-LOG-001 through MYSQL-LOG-010 as applicable.
-- Inspect approved service/collector configuration in place;
-- verify retention, access permissions, transport and delivery evidence.
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Manual procedure only. Review log destination, retention, rotation, access controls, protected transport, failure handling and existing SIEM ingestion evidence. Do not retrieve raw logs, connection strings or credentials, read arbitrary paths, refresh/rotate logs, generate test events or contact remote collectors as part of this check. Host-side evidence and central delivery verification require separately authorized scope. Binary log retention and backup applicability will also be covered by Backup & Recovery.

**References:** [MySQL server logs](https://dev.mysql.com/doc/refman/8.4/en/server-logs.html), [MariaDB logs](https://mariadb.com/docs/server/server-management/server-monitoring-logs/overview-of-mariadb-logs), [MySQL audit logging configuration](https://dev.mysql.com/doc/refman/8.4/en/audit-log-logging-configuration.html), [MariaDB log rotation](https://mariadb.com/docs/server/reference/plugins/mariadb-audit-plugin/mariadb-audit-plugin-location-and-rotation-of-logs)
