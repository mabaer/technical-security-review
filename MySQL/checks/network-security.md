# Network Security

[Shared domain SQL script](../scripts/network-security.sql) · [MySQL-specific script](../scripts/network-security.mysql.sql) · [MariaDB-specific script](../scripts/network-security.mariadb.sql)

**Scope and prerequisites:** Draft collection targeting MySQL 8.0 / 8.4 and MariaDB 10.11 / 11.4; native syntax and runtime validation pending. Use an authorized, already established connection to the intended server. Confirm engine/version (MYSQL-SYS-001), then run only authorized statements from shared and applicable engine-specific scripts. Instance checks may expose server-wide metadata; database checks require explicit selection of the authorized database in the client (MYSQL-SYS-003). Do not run entire mixed-scope scripts for database-only assessments. No implicit database switching, privilege changes, stored object execution or external connections. Do not grant additional access merely for collection. Metadata visibility, privileges and feature availability vary; empty results, NULL and errors do not establish absence or secure configuration. Preserve native errors and protect evidence outside the repository. Disable client auto-reconnect and local file loading where possible; use an authenticated, verified encrypted connection. Normal database logging may record collection queries.

## MYSQL-NET-001 — Classic Protocol Network Configuration

Retrieve configured classic TCP port, bind configuration category and networking flag.

```sql
SELECT
    'MYSQL-NET-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.port AS ClassicPort,
    @@GLOBAL.skip_networking AS SkipNetworking,
    CASE
        WHEN @@GLOBAL.bind_address IS NULL THEN 'NULL'
        WHEN @@GLOBAL.bind_address = '' THEN 'EMPTY'
        WHEN @@GLOBAL.bind_address IN ('*', '0.0.0.0', '::') THEN 'WILDCARD'
        ELSE 'OTHER'
    END AS BindAddressCategory;
```

**Notes:** Instance scope. Engine: Shared. Bind category deliberately omits specific addresses. OTHER can contain a list, namespace-qualified address, hostname or interface-specific configuration; it is not proof of restricted access. These are configuration indicators, not listener or firewall evidence. Review exact values manually (NET-009).

**References:** [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables)

## MYSQL-NET-002 — Secure Transport and Name Resolution Configuration

Retrieve secure transport requirement and hostname resolution policy.

```sql
SELECT
    'MYSQL-NET-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.require_secure_transport AS RequireSecureTransport,
    @@GLOBAL.skip_name_resolve AS SkipNameResolve;
```

**Notes:** Instance scope. Engine: Shared. Secure transport includes local transport mechanisms considered secure by the engine (such as Unix sockets; Windows behavior varies). This does not prove every connection uses TLS or that clients verify certificates. Account-specific TLS requirements (ACC-007) can add restrictions. No name resolution or new connections performed.

**References:** [MySQL encrypted connections](https://dev.mysql.com/doc/refman/8.4/en/using-encrypted-connections.html), [MariaDB TLS](https://mariadb.com/docs/server/security/encryption/data-in-transit-encryption/data-in-transit-encryption-enabling-tls-on-mariadb-server), [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables)

## MYSQL-NET-003 — Configured Classic TLS Protocols and Ciphers

Retrieve configured TLS version and cipher policy for the classic server interface.

```sql
SELECT
    'MYSQL-NET-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.tls_version AS ConfiguredTlsVersions,
    @@GLOBAL.ssl_cipher AS ConfiguredSslCipher;
```

**Notes:** Instance scope. Engine: Shared. Empty or NULL cipher configuration may mean library defaults; this is not a negotiated cipher list. TLS 1.3 cipher suite handling is engine/library dependent and MySQL exposes an additional variable (NET-006). Runtime TLS context may differ from configured variables. No certificate paths or key material collected.

**References:** [MySQL encrypted connections](https://dev.mysql.com/doc/refman/8.4/en/using-encrypted-connections.html), [MariaDB TLS](https://mariadb.com/docs/server/security/encryption/data-in-transit-encryption/data-in-transit-encryption-enabling-tls-on-mariadb-server), [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables)

## MYSQL-NET-004 — MySQL Current Session TLS Status

Retrieve negotiated TLS version and cipher for the current session.

```sql
SELECT
    'MYSQL-NET-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.session_status
WHERE LOWER(VARIABLE_NAME) IN (
    'ssl_version',
    'ssl_cipher')
ORDER BY VARIABLE_NAME;
```

**Notes:** Connection scope. Engine: MySQL. Current connection only. Empty cipher/version can indicate a non-TLS connection including a local socket. Empty result rows may indicate unavailable instrumentation; do not treat as plaintext. TLS does not prove client certificate or hostname validation. No peer identities or connection attributes.

**References:** [MySQL status variable tables](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-status-variable-tables.html), [MySQL encrypted connections](https://dev.mysql.com/doc/refman/8.4/en/using-encrypted-connections.html)

## MYSQL-NET-005 — MariaDB Current Session TLS Status

Retrieve negotiated TLS version and cipher for the current session.

```sql
SELECT
    'MYSQL-NET-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.session_status
WHERE LOWER(VARIABLE_NAME) IN (
    'ssl_version',
    'ssl_cipher')
ORDER BY VARIABLE_NAME;
```

**Notes:** Connection scope. Engine: MariaDB. Current connection only. Empty cipher/version can indicate a non-TLS connection including a local socket. Missing rows are not proof of unencrypted transport. TLS does not prove client certificate or hostname validation. No peer identities or connection attributes.

**References:** [MariaDB status tables](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-global_status-and-session_status-tables), [MariaDB TLS](https://mariadb.com/docs/server/security/encryption/data-in-transit-encryption/data-in-transit-encryption-enabling-tls-on-mariadb-server)

## MYSQL-NET-006 — MySQL Additional Interface and TLS Configuration

Retrieve selected classic, administrative and X Protocol port and TLS policy settings.

```sql
SELECT
    'MYSQL-NET-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'tls_ciphersuites',
    'admin_port',
    'admin_tls_version',
    'admin_tls_ciphersuites',
    'mysqlx_port',
    'mysqlx_ssl_cipher',
    'mysqlx_tls_version')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MySQL. Optional, version-dependent variables; absent X Plugin variables do not prove disabled listeners. Administrative port configuration does not establish that the interface is enabled. No bind addresses or certificate paths collected. X Protocol security and runtime availability require separate verification.

**References:** [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MySQL X Plugin variables](https://dev.mysql.com/doc/refman/8.4/en/x-plugin-options-system-variables.html)

## MYSQL-NET-007 — MySQL Active TLS Channel Status

Retrieve allowlisted runtime TLS channel properties.

```sql
SELECT
    'MYSQL-NET-007' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    CHANNEL AS ChannelName,
    PROPERTY AS PropertyName,
    VALUE AS PropertyValue
FROM performance_schema.tls_channel_status
WHERE LOWER(PROPERTY) IN (
    'enabled', 'current_tls_version', 'current_tls_cipher',
    'current_tls_ciphersuites'
)
ORDER BY CHANNEL, PROPERTY;
```

**Notes:** Instance scope. Engine: MySQL. MySQL 8.0.21+; property availability depends on channel instrumentation. Enabled indicates TLS support for the interface, not mandatory TLS for every connection. Administrative interface can inherit main TLS context. No certificate paths or peer identities; no X Protocol completeness claim.

**References:** [MySQL TLS channel status](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-tls-channel-status-table.html), [MySQL encrypted connections](https://dev.mysql.com/doc/refman/8.4/en/using-encrypted-connections.html)

## MYSQL-NET-008 — MariaDB TLS Availability Indicators

Retrieve selected TLS availability and library metadata.

```sql
SELECT
    'MYSQL-NET-008' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'have_ssl',
    'have_openssl',
    'version_ssl_library')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MariaDB. Optional or build-dependent variables. MariaDB 11.4 introduces automatic TLS behavior for supported deployments; lack of configured certificate paths does not establish lack of TLS. Availability does not prove actual negotiated protocol or policy enforcement. No paths or keys collected.

**References:** [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables), [MariaDB TLS](https://mariadb.com/docs/server/security/encryption/data-in-transit-encryption/data-in-transit-encryption-enabling-tls-on-mariadb-server)

## MYSQL-NET-009 — Detailed Network Bind and TLS Certificate Configuration

Review configured network addresses and certificate configuration locally.

```sql
SELECT @@GLOBAL.bind_address AS BindAddress,
       @@GLOBAL.port AS ClassicPort;
SELECT CASE WHEN @@GLOBAL.ssl_cert IS NULL OR @@GLOBAL.ssl_cert = ''
            THEN 'EMPTY_OR_NULL' ELSE 'CONFIGURED' END AS CertificateSetting,
       CASE WHEN @@GLOBAL.ssl_ca IS NULL OR @@GLOBAL.ssl_ca = ''
            THEN 'EMPTY_OR_NULL' ELSE 'CONFIGURED' END AS CaSetting;
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Explicit instance authorization required. Bind addresses are sensitive infrastructure metadata. Certificate setting presence is not certificate validity or active use; auto-generated/default TLS configuration may be used. Review approved public certificate validity, trust chain and hostname verification separately in place. Do not read private keys or arbitrary paths, perform handshake tests or contact other hosts.

**References:** [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables), [MySQL encrypted connections](https://dev.mysql.com/doc/refman/8.4/en/using-encrypted-connections.html), [MariaDB TLS](https://mariadb.com/docs/server/security/encryption/data-in-transit-encryption/data-in-transit-encryption-enabling-tls-on-mariadb-server)

## MYSQL-NET-010 — MySQL Observed Session TLS Distribution

Aggregate TLS status of visible instrumented foreground sessions without returning identities.

```sql
SELECT CASE WHEN s.VARIABLE_VALUE IS NULL THEN 'UNKNOWN'
            WHEN s.VARIABLE_VALUE = '' THEN 'NO_TLS_REPORTED'
            ELSE 'TLS_REPORTED' END AS TlsStatus,
       COUNT(*) AS SessionCount
FROM performance_schema.threads AS t
LEFT JOIN performance_schema.status_by_thread AS s
    ON s.THREAD_ID = t.THREAD_ID
   AND LOWER(s.VARIABLE_NAME) = 'ssl_cipher'
WHERE t.TYPE = 'FOREGROUND'
  AND t.PROCESSLIST_ID IS NOT NULL
GROUP BY TlsStatus
ORDER BY TlsStatus;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. Explicit instance-wide authorization and appropriate Performance Schema visibility required. Snapshot of visible instrumented foreground sessions, including local transport, not TCP-only coverage. Uninstrumented or invisible sessions may be missing; NULL remains unknown. No user/host, SQL text, thread IDs or individual connection details returned. No new connections or network probing.

**References:** [MySQL status variable tables](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-status-variable-tables.html), [MySQL threads](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-threads-table.html)

## MYSQL-NET-011 — Network Exposure and TLS Enforcement Review

Correlate configured interfaces, existing connection evidence and separately authorized host/network evidence.

```sql
-- Reuse MYSQL-NET-001 through MYSQL-NET-010 as applicable.
-- Correlate with approved host listener and firewall evidence.
-- Review client transport and certificate validation policy in place.
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Manual correlation only. Use existing authorized host evidence (e.g. LIN-NET-004 or Windows network checks) for actual listeners and firewall policy. Consider proxies, X Protocol, administrative interfaces, local sockets and replication channels separately. MariaDB does not use the MySQL-specific aggregation here; use separately authorized existing telemetry where available. Do not establish additional connections or actively test reachability or TLS negotiation.

**References:** [MySQL encrypted connections](https://dev.mysql.com/doc/refman/8.4/en/using-encrypted-connections.html), [MariaDB TLS](https://mariadb.com/docs/server/security/encryption/data-in-transit-encryption/data-in-transit-encryption-enabling-tls-on-mariadb-server)
