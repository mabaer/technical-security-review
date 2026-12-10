-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | System Information
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Select the intended database in the client.
-- Includes instance-wide checks; execute only authorized statements.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/system-information.md.

-- MYSQL-SYS-001 | Database Engine Version & Distribution | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-SYS-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VERSION() AS ServerVersion,
    @@GLOBAL.version_comment AS VersionComment;

-- MYSQL-SYS-002 | Server & Platform Information | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-SYS-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.hostname AS ServerHostname,
    @@GLOBAL.server_id AS ServerId,
    @@GLOBAL.version_compile_os AS BuildOperatingSystem,
    @@GLOBAL.version_compile_machine AS BuildArchitecture,
    @@GLOBAL.character_set_server AS ServerCharacterSet,
    @@GLOBAL.collation_server AS ServerCollation;

-- MYSQL-SYS-003 | Current Execution Context | Scope: Connection | Engine: Shared
SELECT
    'MYSQL-SYS-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    USER() AS ConnectionIdentity,
    CURRENT_USER() AS MatchedAccount,
    DATABASE() AS CurrentDatabase,
    CONNECTION_ID() AS ConnectionId;

-- MYSQL-SYS-004 | Visible Database Inventory | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-SYS-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    SCHEMA_NAME AS DatabaseName,
    DEFAULT_CHARACTER_SET_NAME AS DefaultCharacterSet,
    DEFAULT_COLLATION_NAME AS DefaultCollation
FROM information_schema.SCHEMATA
ORDER BY SCHEMA_NAME;

-- MYSQL-SYS-005 | Selected Database Configuration | Scope: Database | Engine: Shared
SELECT
    'MYSQL-SYS-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    SCHEMA_NAME AS DatabaseName,
    DEFAULT_CHARACTER_SET_NAME AS DefaultCharacterSet,
    DEFAULT_COLLATION_NAME AS DefaultCollation
FROM information_schema.SCHEMATA
WHERE CAST(SCHEMA_NAME AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY SCHEMA_NAME;

-- MYSQL-SYS-006 | Storage Engine Inventory | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-SYS-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    ENGINE AS StorageEngine,
    SUPPORT AS SupportStatus,
    TRANSACTIONS AS TransactionSupport,
    XA AS XASupport,
    SAVEPOINTS AS SavepointSupport
FROM information_schema.ENGINES
ORDER BY ENGINE;
