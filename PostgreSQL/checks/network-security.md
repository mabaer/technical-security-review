# Network Security

[Domain SQL script](../scripts/network-security.sql)

**Scope and prerequisites:** Draft targets PostgreSQL 15–18; native syntax and runtime validation pending. Use an authorized, already established connection in a dedicated trusted client session with a trusted search path (pg_catalog first and no untrusted writable schemas). System catalog objects and built-in functions are schema-qualified where practical. Do not change roles, session authorization, search path, or database as part of these scripts. Connect to the approved database explicitly. Instance checks may disclose cluster-wide metadata; for database-only assessments execute only authorized Database and Connection checks. Do not grant privileges solely to run these checks. Missing rows, NULLs and errors are not evidence of secure settings. Protect output outside the repository. No business data, credentials, configuration changes, external connections or security verdicts are intended. Ordinary query logging and resource consumption may occur. Run standalone statements outside an existing transaction; retain native errors.

## PGSQL-NET-001 — TCP Listener Configuration Indicators

Retrieve the configured port and a coarse listen-address category without exposing specific configured addresses.

```sql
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
```

**Notes:** Instance scope. The wildcard category refers to a single literal wildcard entry (all interfaces or all IPv4/IPv6 interfaces, respectively); other nonempty values may also contain wildcards or broad addresses. An empty listen_addresses disables TCP listeners; port alone does not establish a listener. No resolution, socket inspection or network scan. Detailed list review is NET-005.

**References:** [Connection settings (15)](https://www.postgresql.org/docs/15/runtime-config-connection.html), [Connection settings (18)](https://www.postgresql.org/docs/18/runtime-config-connection.html), [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html)

## PGSQL-NET-002 — Unix Socket Configuration Indicators

Retrieve socket permissions and whether socket directories and group settings are configured, without returning paths or group names.

```sql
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
```

**Notes:** Instance scope. Preserve the native permission string; an empty group setting normally means the server process default group, not absence of group ownership. Empty directories disable Unix sockets. Platform and abstract socket behavior differ; filesystem permissions do not apply to abstract namespace sockets. No socket or directory is opened or inspected. Correlate HBA local rules and approved host evidence.

**References:** [Connection settings (15)](https://www.postgresql.org/docs/15/runtime-config-connection.html), [Connection settings (18)](https://www.postgresql.org/docs/18/runtime-config-connection.html), [Host-based authentication](https://www.postgresql.org/docs/17/auth-pg-hba-conf.html)

## PGSQL-NET-003 — Current Session Transport Classification

Classify the current connection using existing address/port indicators and TLS/GSSAPI statistics.

```sql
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
```

**Notes:** Connection scope. Does not return addresses, ports, identities or principal names. No TLS/GSS reported means neither PostgreSQL mechanism reports encryption; a tunnel, proxy or other layer may still protect traffic. Missing rows or NULL flags remain unknown unless positive encryption evidence exists. A Unix socket is not a plaintext TCP connection. Only the server-side view of the existing connection is represented.

**References:** [Statistics views](https://www.postgresql.org/docs/17/monitoring-stats.html), [Encryption options](https://www.postgresql.org/docs/17/encryption-options.html), [GSSAPI authentication](https://www.postgresql.org/docs/17/gssapi-auth.html)

## PGSQL-NET-004 — Current Session TCP Liveness Settings

Retrieve selected TCP keepalive, user timeout and connection checking settings.

```sql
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
```

**Notes:** Connection scope. Values depend on platform and connection type. For TCP keepalive and user timeout settings, zero generally selects OS defaults where supported; zero client_connection_check_interval disables that periodic check. Unix socket sessions may report zero for TCP-only settings. Preserve native units; no network activity is initiated by this query.

**References:** [Connection settings (15)](https://www.postgresql.org/docs/15/runtime-config-connection.html), [Connection settings (18)](https://www.postgresql.org/docs/18/runtime-config-connection.html), [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html)

## PGSQL-NET-005 — Detailed Listener and Socket Configuration

Retrieve exact configured listener and socket settings for an authorized detailed review.

```sql
SELECT
    'PGSQL-NET-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'listen_addresses',
    'port',
    'unix_socket_directories',
    'unix_socket_group',
    'unix_socket_permissions'
)
ORDER BY name;
```

**Notes:** Instance scope. Manual-only. May disclose hostnames, addresses, local paths and group names. Review whether configuration matches authorized interfaces and socket access requirements. Do not resolve hostnames or inspect sockets as part of this SQL procedure. Nonempty configuration does not establish successful binding or external reachability. Protect the output.

**References:** [Connection settings (15)](https://www.postgresql.org/docs/15/runtime-config-connection.html), [Connection settings (18)](https://www.postgresql.org/docs/18/runtime-config-connection.html)

## PGSQL-NET-006 — Host-Based Transport Enforcement Review

Review the ordered HBA entries and applicable client transport requirements using existing approved evidence.

**Notes:** Instance scope. Manual-only. Use AUTH-006 for ordered rules and AUTH-009 for selected authentication option indicators. Review first-match behavior, including host (matches TCP regardless of TLS/GSS encryption), hostssl, hostnossl, hostgssenc, hostnogssenc and local; hostnossl can still match GSS-encrypted traffic and hostnogssenc can match TLS. Distinguish reject rules from rules allowing connections. Review client sslmode/gssencmode and certificate verification requirements through approved evidence. Current file contents may differ from loaded rules. Do not return raw HBA options, passwords, principal names or configuration file contents; no login/handshake attempts.

**References:** [Host-based authentication](https://www.postgresql.org/docs/17/auth-pg-hba-conf.html), [Encryption options](https://www.postgresql.org/docs/17/encryption-options.html), [Client connection parameters](https://www.postgresql.org/docs/17/libpq-connect.html)

## PGSQL-NET-007 — Observed Instance Client Transport Distribution

Aggregate the transport evidence of existing regular client backends across the instance without returning connection identifiers.

```sql
SELECT
    'PGSQL-NET-007' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    CASE
        WHEN a.client_port = -1 THEN 'local_socket'
        WHEN a.client_addr IS NULL OR a.client_port IS NULL OR a.client_port <= 0 THEN 'unknown'
        WHEN s.ssl IS TRUE OR g.encrypted IS TRUE THEN 'encrypted_tcp_reported'
        WHEN s.ssl IS FALSE AND g.encrypted IS FALSE THEN 'no_tls_or_gss_reported'
        ELSE 'unknown'
    END AS "TransportEvidence",
    COUNT(*) AS "ObservedClientBackends"
FROM pg_catalog.pg_stat_activity AS a
LEFT JOIN pg_catalog.pg_stat_ssl AS s ON s.pid = a.pid
LEFT JOIN pg_catalog.pg_stat_gssapi AS g ON g.pid = a.pid
WHERE a.backend_type = 'client backend'
    AND pg_catalog.pg_has_role(CURRENT_USER, 'pg_read_all_stats', 'USAGE')
GROUP BY 3
ORDER BY 3;
```

**Notes:** Instance scope. Manual-only. Instance-wide visibility is required; run only when already authorized with immediately usable pg_read_all_stats privileges (including superuser). The predicate suppresses results when that prerequisite is not met; empty output is not evidence of zero connections. Excludes replication/WAL senders, internal workers and any client-to-proxy leg; includes the review connection. Counts are point-in-time and may be affected by changing sessions, unavailable metadata or a restricted managed-service implementation. No identifiers or query text returned. Unknown remains distinct from no TLS/GSS reported. No new connections.

**References:** [Statistics views](https://www.postgresql.org/docs/17/monitoring-stats.html), [Encryption options](https://www.postgresql.org/docs/17/encryption-options.html)

## PGSQL-NET-008 — Network Exposure and Connection Boundary Review

Correlate existing approved listener, host firewall, network segmentation, proxy and managed-service configuration evidence.

**Notes:** Instance scope. Manual-only. Review authorized host-level listener evidence and network ACLs, firewall policies, private endpoints, proxy/pooler TLS termination and client-to-server trust boundaries. Distinguish intended binding from actual listening and actual reachability. No port scans, DNS requests, connection attempts, firewall modifications or remote management requests are initiated by TSR. Record evidence gaps explicitly.

**References:** [Connections and authentication](https://www.postgresql.org/docs/17/runtime-config-connection.html), [TLS server configuration](https://www.postgresql.org/docs/17/ssl-tcp.html), [Client connection parameters](https://www.postgresql.org/docs/17/libpq-connect.html)
