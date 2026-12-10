-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | Password Policy
-- Draft targets PostgreSQL 15–18 (not runtime-tested).
-- Use an authorized existing connection and trusted search path.
-- Includes instance-wide checks; execute only authorized statements.
-- Independent SELECT statements; no implicit database or role switching.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/password-policy.md.

-- PGSQL-PWD-001 | Effective Password Verifier Defaults | Scope: Connection
SELECT
    'PGSQL-PWD-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN ('password_encryption', 'scram_iterations')
ORDER BY name;

-- PGSQL-PWD-002 | Login Role Password Expiration Metadata | Scope: Instance
SELECT
    'PGSQL-PWD-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    rolname AS "RoleName",
    rolvaliduntil AS "PasswordValidUntil",
    CASE
        WHEN rolvaliduntil IS NULL THEN 'no_expiry_timestamp'
        WHEN rolvaliduntil = 'infinity'::timestamptz THEN 'no_finite_expiry'
        WHEN rolvaliduntil <= pg_catalog.statement_timestamp() THEN 'expiry_reached'
        ELSE 'future_expiry'
    END AS "ExpiryTimestampState"
FROM pg_catalog.pg_roles
WHERE rolcanlogin
ORDER BY rolname;

-- PGSQL-PWD-003 | Optional Passwordcheck Minimum Length Setting | Scope: Connection
SELECT
    'PGSQL-PWD-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN ('passwordcheck.min_password_length')
ORDER BY name;
