-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Logging & Auditing | Shared
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: Shared. Execute only authorized statements; inspect scope annotations.
-- Select the intended database in the client for database checks; no implicit USE.
-- Independent SELECT statements; no configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/logging-and-auditing.md.

-- MYSQL-LOG-001 | General Query Log Configuration | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-LOG-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.general_log AS GeneralLog,
    @@GLOBAL.log_output AS LogOutput;

-- MYSQL-LOG-002 | Slow Query Log Configuration | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-LOG-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.slow_query_log AS SlowQueryLog,
    @@GLOBAL.log_output AS LogOutput,
    @@GLOBAL.long_query_time AS LongQueryTimeSeconds,
    @@GLOBAL.min_examined_row_limit AS MinExaminedRowLimit,
    @@GLOBAL.log_queries_not_using_indexes AS LogQueriesNotUsingIndexes;

-- MYSQL-LOG-003 | Binary Logging Configuration | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-LOG-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.log_bin AS BinaryLogging,
    @@GLOBAL.binlog_format AS BinaryLogFormat,
    @@GLOBAL.sync_binlog AS SyncBinlog;

-- MYSQL-LOG-004 | Audit Plugin Inventory | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-LOG-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    PLUGIN_NAME AS PluginName,
    PLUGIN_STATUS AS PluginStatus,
    LOAD_OPTION AS LoadOption
FROM information_schema.PLUGINS
WHERE PLUGIN_TYPE = 'AUDIT'
ORDER BY PLUGIN_NAME;
