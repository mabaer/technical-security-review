-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | Network Security
-- Draft targets PostgreSQL 15–18 (not runtime-tested).
-- Use an authorized existing connection and trusted search path.
-- Includes instance-wide checks; execute only authorized statements.
-- Independent SELECT statements; no implicit database or role switching.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/network-security.md.

-- PGSQL-NET-001 | TCP Listener Configuration Indicators | Scope: Instance
SELECT
    'PGSQL-NET-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    CASE
        WHEN name = 'port' THEN setting
        WHEN setting IS NULL THEN 'unknown'
        WHEN setting = '' THEN 'empty'
        WHEN pg_catalog.btrim(setting) IN ('*', '0.0.0.0', '::') THEN 'single_wildcard_entry'
        ELSE 'other_nonempty_configuration'
    END AS "ValueOrCategory",
    source AS "Source",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN ('listen_addresses', 'port')
ORDER BY name;

-- PGSQL-NET-002 | Unix Socket Configuration Indicators | Scope: Instance
SELECT
    'PGSQL-NET-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    CASE
        WHEN name = 'unix_socket_permissions' THEN setting
        WHEN setting IS NULL THEN 'unknown'
        WHEN setting = '' THEN 'empty'
        ELSE 'configured_nonempty'
    END AS "ValueOrCategory",
    source AS "Source",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'unix_socket_permissions', 'unix_socket_directories', 'unix_socket_group'
)
ORDER BY name;

-- PGSQL-NET-003 | Current Session Transport Classification | Scope: Connection
SELECT
    'PGSQL-NET-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    CASE
        WHEN a.client_port = -1 THEN 'unix_socket'
        WHEN a.client_addr IS NOT NULL AND a.client_port > 0 THEN 'tcp'
        ELSE 'unknown'
    END AS "TransportType",
    s.ssl AS "TlsInUse",
    g.encrypted AS "GssEncrypted",
    CASE
        WHEN a.client_port = -1 THEN 'local_socket'
        WHEN a.client_addr IS NULL OR a.client_port IS NULL OR a.client_port <= 0 THEN 'unknown'
        WHEN s.ssl IS TRUE OR g.encrypted IS TRUE THEN 'encrypted_tcp_reported'
        WHEN s.ssl IS FALSE AND g.encrypted IS FALSE THEN 'no_tls_or_gss_reported'
        ELSE 'unknown'
    END AS "TransportEvidence"
FROM pg_catalog.pg_stat_activity AS a
LEFT JOIN pg_catalog.pg_stat_ssl AS s ON s.pid = a.pid
LEFT JOIN pg_catalog.pg_stat_gssapi AS g ON g.pid = a.pid
WHERE a.pid = pg_catalog.pg_backend_pid();

-- PGSQL-NET-004 | Current Session TCP Liveness Settings | Scope: Connection
SELECT
    'PGSQL-NET-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'tcp_keepalives_idle',
    'tcp_keepalives_interval',
    'tcp_keepalives_count',
    'tcp_user_timeout',
    'client_connection_check_interval'
)
ORDER BY name;
