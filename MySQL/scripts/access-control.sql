-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Access Control | Shared
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: Shared. Execute only authorized statements; inspect scope annotations.
-- Select the intended database in the client for database checks; no implicit USE.
-- Independent SELECT statements; no configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/access-control.md.

-- MYSQL-ACL-001 | Visible Explicit Database Privileges | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-ACL-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    GRANTEE AS Grantee,
    TABLE_SCHEMA AS GrantedSchema,
    PRIVILEGE_TYPE AS PrivilegeType,
    IS_GRANTABLE AS IsGrantable
FROM information_schema.SCHEMA_PRIVILEGES
ORDER BY GRANTEE, TABLE_SCHEMA, PRIVILEGE_TYPE;

-- MYSQL-ACL-002 | Selected Database Explicit Table Privileges | Scope: Database | Engine: Shared
SELECT
    'MYSQL-ACL-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    GRANTEE AS Grantee,
    TABLE_SCHEMA AS DatabaseName,
    TABLE_NAME AS ObjectName,
    PRIVILEGE_TYPE AS PrivilegeType,
    IS_GRANTABLE AS IsGrantable
FROM information_schema.TABLE_PRIVILEGES
WHERE CAST(TABLE_SCHEMA AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY TABLE_NAME, GRANTEE, PRIVILEGE_TYPE;

-- MYSQL-ACL-003 | Selected Database Explicit Column Privileges | Scope: Database | Engine: Shared
SELECT
    'MYSQL-ACL-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    GRANTEE AS Grantee,
    TABLE_SCHEMA AS DatabaseName,
    TABLE_NAME AS ObjectName,
    COLUMN_NAME AS ColumnName,
    PRIVILEGE_TYPE AS PrivilegeType,
    IS_GRANTABLE AS IsGrantable
FROM information_schema.COLUMN_PRIVILEGES
WHERE CAST(TABLE_SCHEMA AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY TABLE_NAME, COLUMN_NAME, GRANTEE, PRIVILEGE_TYPE;

-- MYSQL-ACL-004 | Selected Database View Security Context | Scope: Database | Engine: Shared
SELECT
    'MYSQL-ACL-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    TABLE_SCHEMA AS DatabaseName,
    TABLE_NAME AS ViewName,
    DEFINER AS Definer,
    SECURITY_TYPE AS SecurityType
FROM information_schema.VIEWS
WHERE CAST(TABLE_SCHEMA AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY TABLE_NAME;

-- MYSQL-ACL-005 | Selected Database Routine Security Context | Scope: Database | Engine: Shared
SELECT
    'MYSQL-ACL-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    ROUTINE_SCHEMA AS DatabaseName,
    ROUTINE_NAME AS RoutineName,
    ROUTINE_TYPE AS RoutineType,
    DEFINER AS Definer,
    SECURITY_TYPE AS SecurityType,
    SQL_DATA_ACCESS AS DeclaredDataAccess
FROM information_schema.ROUTINES
WHERE CAST(ROUTINE_SCHEMA AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY ROUTINE_TYPE, ROUTINE_NAME;

-- MYSQL-ACL-006 | Selected Database Trigger Definers | Scope: Database | Engine: Shared
SELECT
    'MYSQL-ACL-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    TRIGGER_SCHEMA AS DatabaseName,
    TRIGGER_NAME AS TriggerName,
    EVENT_OBJECT_TABLE AS TableName,
    EVENT_MANIPULATION AS TriggerEvent,
    ACTION_TIMING AS ActionTiming,
    DEFINER AS Definer
FROM information_schema.TRIGGERS
WHERE CAST(TRIGGER_SCHEMA AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY TRIGGER_NAME;

-- MYSQL-ACL-007 | Selected Database Event Definers | Scope: Database | Engine: Shared
SELECT
    'MYSQL-ACL-007' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    EVENT_SCHEMA AS DatabaseName,
    EVENT_NAME AS EventName,
    DEFINER AS Definer,
    STATUS AS EventStatus
FROM information_schema.EVENTS
WHERE CAST(EVENT_SCHEMA AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY EVENT_NAME;
