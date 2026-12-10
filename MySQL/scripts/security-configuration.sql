-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Security Configuration
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Select the intended database in the client.
-- Includes instance-wide checks; execute only authorized statements.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/security-configuration.md.

-- MYSQL-CFG-001 | File Import & Export Restrictions | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-CFG-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.local_infile AS LocalInfile,
    CASE
        WHEN @@GLOBAL.secure_file_priv IS NULL THEN 'NULL'
        WHEN @@GLOBAL.secure_file_priv = '' THEN 'EMPTY'
        ELSE 'NONEMPTY'
    END AS SecureFilePrivState;

-- MYSQL-CFG-002 | Global SQL Mode | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-CFG-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.sql_mode AS GlobalSqlMode;

-- MYSQL-CFG-003 | Current Session SQL Mode | Scope: Connection | Engine: Shared
SELECT
    'MYSQL-CFG-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@SESSION.sql_mode AS SessionSqlMode;

-- MYSQL-CFG-004 | Server Read-Only Configuration | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-CFG-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.read_only AS ReadOnly;

-- MYSQL-CFG-005 | Stored Routine Security Settings | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-CFG-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.automatic_sp_privileges AS AutomaticRoutinePrivileges,
    @@GLOBAL.log_bin_trust_function_creators AS TrustFunctionCreators,
    @@GLOBAL.log_bin AS BinaryLoggingEnabled;

-- MYSQL-CFG-006 | Event Scheduler Configuration | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-CFG-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.event_scheduler AS EventScheduler;
