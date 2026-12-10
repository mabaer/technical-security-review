-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | Authentication
-- Draft targets PostgreSQL 15–18 (not runtime-tested).
-- Use an authorized existing connection and trusted search path.
-- Includes instance-wide checks; execute only authorized statements.
-- Independent SELECT statements; no implicit database or role switching.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/authentication.md.

-- PGSQL-AUTH-001 | Authentication Timeout | Scope: Instance
SELECT
    'PGSQL-AUTH-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN ('authentication_timeout')
ORDER BY name;

-- PGSQL-AUTH-002 | GSSAPI Authentication Configuration Indicators | Scope: Instance
SELECT
    'PGSQL-AUTH-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN ('krb_caseins_users', 'gss_accept_delegation')
ORDER BY name;

-- PGSQL-AUTH-003 | Current Session GSSAPI Status | Scope: Connection
SELECT
    'PGSQL-AUTH-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    gss_authenticated AS "GssAuthenticated",
    encrypted AS "GssEncrypted"
FROM pg_catalog.pg_stat_gssapi
WHERE pid = pg_catalog.pg_backend_pid();

-- PGSQL-AUTH-004 | Authentication Failure Delay Configuration | Scope: Instance
SELECT
    'PGSQL-AUTH-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN ('auth_delay.milliseconds')
ORDER BY name;
