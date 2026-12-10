-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | Account Management
-- Draft targets PostgreSQL 15–18 (not runtime-tested).
-- Use an authorized existing connection and trusted search path.
-- Includes instance-wide checks; execute only authorized statements.
-- Independent SELECT statements; no implicit database or role switching.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/account-management.md.

-- PGSQL-ACC-001 | Configured Role Inventory | Scope: Instance
SELECT
    'PGSQL-ACC-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    oid AS "RoleOid",
    rolname AS "RoleName",
    rolcanlogin AS "CanLogin",
    rolinherit AS "RoleInheritAttribute"
FROM pg_catalog.pg_roles
ORDER BY rolname;

-- PGSQL-ACC-002 | Login Role Connection Limits | Scope: Instance
SELECT
    'PGSQL-ACC-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    rolname AS "RoleName",
    rolconnlimit AS "ConnectionLimit"
FROM pg_catalog.pg_roles
WHERE rolcanlogin
ORDER BY rolname;

-- PGSQL-ACC-003 | Database Owner Inventory | Scope: Instance
SELECT
    'PGSQL-ACC-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    d.datname AS "DatabaseName",
    d.datdba AS "OwnerRoleOid",
    r.rolname AS "OwnerRoleName",
    r.rolcanlogin AS "OwnerCanLogin",
    d.datistemplate AS "IsTemplate"
FROM pg_catalog.pg_database AS d
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = d.datdba
ORDER BY d.datname;

-- PGSQL-ACC-004 | Selected Database Owner | Scope: Database
SELECT
    'PGSQL-ACC-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    d.datname AS "DatabaseName",
    d.datdba AS "OwnerRoleOid",
    r.rolname AS "OwnerRoleName",
    r.rolcanlogin AS "OwnerCanLogin",
    d.datistemplate AS "IsTemplate"
FROM pg_catalog.pg_database AS d
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = d.datdba
WHERE d.datname = pg_catalog.current_database();

-- PGSQL-ACC-005 | Selected Database Observed Client Sessions by Role | Scope: Database
SELECT
    'PGSQL-ACC-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    pg_catalog.current_database() AS "DatabaseName",
    usename AS "RecordedLoginRole",
    COUNT(*) AS "ObservedClientBackends"
FROM pg_catalog.pg_stat_activity
WHERE datname = pg_catalog.current_database()
    AND backend_type = 'client backend'
GROUP BY usename
ORDER BY usename;
