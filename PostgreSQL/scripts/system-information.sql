-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | System Information
-- Draft targets PostgreSQL 15–18 (not runtime-tested).
-- Use an authorized existing connection and trusted search path.
-- Includes instance-wide checks; execute only authorized statements.
-- Independent SELECT statements; no implicit database or role switching.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/system-information.md.

-- PGSQL-SYS-001 | PostgreSQL Server Version & Build | Scope: Instance
SELECT
    'PGSQL-SYS-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
pg_catalog.current_setting('server_version') AS "ServerVersion",
    pg_catalog.current_setting('server_version_num') AS "ServerVersionNumber",
    pg_catalog.version() AS "BuildDescription";

-- PGSQL-SYS-002 | Current Execution Context | Scope: Connection
SELECT
    'PGSQL-SYS-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
pg_catalog.current_database() AS "DatabaseName",
    SESSION_USER AS "SessionUser",
    CURRENT_USER AS "CurrentUser",
    pg_catalog.pg_backend_pid() AS "BackendPid";

-- PGSQL-SYS-003 | Instance Startup & Recovery State | Scope: Instance
SELECT
    'PGSQL-SYS-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
pg_catalog.timezone('UTC', pg_catalog.pg_postmaster_start_time()) AS "ServerStartUtc",
    pg_catalog.pg_is_in_recovery() AS "InRecovery";

-- PGSQL-SYS-004 | Database Inventory | Scope: Instance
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

-- PGSQL-SYS-005 | Selected Database Configuration | Scope: Database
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

-- PGSQL-SYS-006 | Instance Initialization Metadata | Scope: Instance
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
