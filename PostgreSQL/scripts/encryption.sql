-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | Encryption
-- Draft targets PostgreSQL 15–18 (not runtime-tested).
-- Use an authorized existing connection and trusted search path.
-- Includes instance-wide checks; execute only authorized statements.
-- Independent SELECT statements; no implicit database or role switching.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/encryption.md.

-- PGSQL-ENC-001 | TLS Availability Configuration | Scope: Instance
SELECT
    'PGSQL-ENC-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'ssl'
)
ORDER BY name;

-- PGSQL-ENC-002 | TLS Protocol Version Restrictions | Scope: Instance
SELECT
    'PGSQL-ENC-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'ssl_min_protocol_version',
    'ssl_max_protocol_version'
)
ORDER BY name;

-- PGSQL-ENC-003 | TLS Cipher and Curve Configuration | Scope: Instance
SELECT
    'PGSQL-ENC-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'ssl_ciphers',
    'ssl_tls13_ciphers',
    'ssl_prefer_server_ciphers',
    'ssl_ecdh_curve',
    'ssl_groups'
)
ORDER BY name;

-- PGSQL-ENC-004 | Current Session TLS Status | Scope: Connection
SELECT
    'PGSQL-ENC-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    ssl AS "TlsInUse",
    version AS "TlsVersion",
    cipher AS "TlsCipher",
    bits AS "CipherBits",
    CASE WHEN ssl IS TRUE THEN client_serial IS NOT NULL END AS "ClientCertificateReported"
FROM pg_catalog.pg_stat_ssl
WHERE pid = pg_catalog.pg_backend_pid();

-- PGSQL-ENC-005 | TLS Certificate and Trust Configuration Indicators | Scope: Instance
SELECT
    'PGSQL-ENC-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    CASE
        WHEN setting IS NULL THEN 'unknown'
        WHEN setting = '' THEN 'not_configured'
        ELSE 'configured_nonempty'
    END AS "ConfigurationState",
    source AS "Source",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'ssl_cert_file', 'ssl_key_file', 'ssl_ca_file',
    'ssl_crl_file', 'ssl_crl_dir'
)
ORDER BY name;

-- PGSQL-ENC-006 | Selected Database pgcrypto Registration | Scope: Database
SELECT
    'PGSQL-ENC-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    e.extname AS "ExtensionName",
    e.extversion AS "ExtensionVersion",
    n.nspname AS "ExtensionSchema"
FROM pg_catalog.pg_extension AS e
JOIN pg_catalog.pg_namespace AS n ON n.oid = e.extnamespace
WHERE e.extname = 'pgcrypto';
