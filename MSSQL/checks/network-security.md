# Network Security

[Domain SQL script](../scripts/network-security.sql)

**Scope and prerequisites:** Draft collection for traditional SQL Server 2017+ on Windows or Linux (runtime validation pending). Instance scope; manual host checks require separately authorized host access. Metadata visibility is permission-dependent; empty results, NULL values and SQL errors are not evidence of absence or security. Do not grant additional rights simply to run these checks. Treat collected metadata as sensitive. No automatic database switching or configuration changes.

## MSSQL-NET-001 — Current Connection Encryption

Retrieve reported encryption and transport for the current SQL session.

```sql
SELECT
    'MSSQL-NET-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    session_id,
    net_transport,
    encrypt_option,
    protocol_type,
    local_tcp_port
FROM sys.dm_exec_connections
WHERE session_id = @@SPID
ORDER BY net_transport;
```

**Notes:** Instance DMV filtered to the current session. Requires VIEW SERVER STATE through SQL Server 2019 or VIEW SERVER PERFORMANCE STATE on 2022+. MARS may expose multiple rows. Shared memory is not a TCP TLS connection. This does not establish certificate validation, negotiated TLS version or cipher suite.

**References:** [sys.dm_exec_connections](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-exec-connections-transact-sql)

## MSSQL-NET-002 — Observed TCP Connection Encryption

Count visible TCP connection rows by reported encryption status.

```sql
SELECT
    'MSSQL-NET-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    encrypt_option,
    COUNT_BIG(*) AS ConnectionCount
FROM sys.dm_exec_connections
WHERE net_transport = N'TCP'
GROUP BY encrypt_option
ORDER BY encrypt_option;
```

**Notes:** Instance scope. Same permissions as NET-001. Snapshot only; MARS logical sessions are excluded by the TCP transport filter. No remote addresses, login names or client application details are returned. Not evidence of forced encryption, historical coverage or certificate validation.

**References:** [sys.dm_exec_connections](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-exec-connections-transact-sql)

## MSSQL-NET-003 — SQL Server Endpoint Inventory

Retrieve endpoint protocols, types, ownership and catalog state.

```sql
SELECT
    'MSSQL-NET-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    e.endpoint_id,
    e.name AS EndpointName,
    e.principal_id,
    e.protocol_desc,
    e.type_desc,
    e.state_desc,
    e.is_admin_endpoint,
    t.port AS CatalogTcpPort,
    t.is_dynamic_port,
    t.ip_address AS CatalogIpAddress
FROM sys.endpoints AS e
LEFT JOIN sys.tcp_endpoints AS t ON e.endpoint_id = t.endpoint_id
ORDER BY e.endpoint_id;
```

**Notes:** Instance scope. SQL Server 2022+ requires VIEW SERVER SECURITY STATE. Catalog port/address values may not match actual protocol configuration; compare NET-004 and NET-008. Endpoint state does not establish external reachability. Addresses are sensitive.

**References:** [sys.endpoints](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-endpoints-transact-sql), [sys.tcp_endpoints](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-tcp-endpoints-transact-sql)

## MSSQL-NET-004 — TCP Listener Runtime Status

Retrieve active listener addresses, ports and reported runtime states.

```sql
SELECT
    'MSSQL-NET-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    listener_id,
    ip_address,
    is_ipv4,
    port,
    type_desc,
    state_desc,
    start_time
FROM sys.dm_tcp_listener_states
ORDER BY listener_id;
```

**Notes:** Instance scope. Requires VIEW SERVER STATE through SQL Server 2019 or VIEW SERVER SECURITY STATE on 2022+. IPv4/IPv6 wildcard listeners and separate availability-group listener rows may appear. Offline listeners may not be represented. This is not a port scan or proof of network reachability.

**References:** [sys.dm_tcp_listener_states](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-tcp-listener-states-transact-sql)

## MSSQL-NET-005 — Database Mirroring & HADR Endpoint Security

Retrieve configured mirroring/availability-group endpoint authentication and encryption options.

```sql
SELECT
    'MSSQL-NET-005' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    endpoint_id,
    name AS EndpointName,
    state_desc,
    role_desc,
    connection_auth_desc,
    certificate_id,
    is_encryption_enabled,
    encryption_algorithm_desc
FROM sys.database_mirroring_endpoints
ORDER BY endpoint_id;
```

**Notes:** Instance scope. SQL Server 2022+ requires VIEW SERVER SECURITY STATE. Role description applies to mirroring; the endpoint also supports availability groups. Enabled encryption is not necessarily required: algorithm lists containing NONE can permit unencrypted traffic. Configuration only, not a connection test.

**References:** [sys.database_mirroring_endpoints](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-mirroring-endpoints-transact-sql)

## MSSQL-NET-006 — Force Encryption Configuration

Inspect the instance-level transport encryption policy on the SQL Server host.

**Notes:** Manual only. Host scope; obtain explicit authorization for host access.

- Windows: Open SQL Server Configuration Manager → SQL Server Network Configuration → Protocols for the intended instance → Properties → Flags. Record Force Encryption and, if available, Force Strict Encryption (SQL Server 2022+). Close without applying changes.
- Linux: Inspect only the relevant `[network]` settings in `/var/opt/mssql/mssql.conf`, notably `forceencryption` and any version-supported strict encryption setting. Record missing values as unspecified, not disabled. Do not export the entire file.

Configured policy may differ from running state after changes; compare NET-001/002. Client-requested encryption does not prove a server requirement.

**References:** [Configure SQL Server encryption on Windows](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/configure-sql-server-encryption), [Configure SQL Server settings on Linux](https://learn.microsoft.com/en-us/sql/linux/configure/mssql-conf), [Encrypt connections on Linux](https://learn.microsoft.com/en-us/sql/linux/security/encrypted-connections)

## MSSQL-NET-007 — TLS Certificate Configuration

Inspect the certificate selected for SQL Server TLS and its metadata.

**Notes:** Manual only. Host scope.

- Windows: In the intended instance's SQL Server Configuration Manager network protocol properties, inspect the Certificate tab. Compare the selected certificate with local certificate-store metadata if authorized.
- Linux: Inspect only `network.tlscert` and, if relevant, `network.tlsprotocols` in `mssql.conf`. Review public certificate metadata separately using an approved local tool. Do not access or export the private-key file.

Record configured selection, validity, issuer, subject/SAN and key usage where available. A missing explicit certificate may mean a fallback certificate is used. This does not prove certificate trust, hostname verification or actual negotiation. No remote certificate validation or connection attempts.

**References:** [Configure SQL Server encryption on Windows](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/configure-sql-server-encryption), [Encrypt connections on Linux](https://learn.microsoft.com/en-us/sql/linux/security/encrypted-connections), [Configure SQL Server settings on Linux](https://learn.microsoft.com/en-us/sql/linux/configure/mssql-conf)

## MSSQL-NET-008 — Configured Network Protocols & Ports

Inspect host-level SQL Server protocol and listener settings.

**Notes:** Manual only. Host scope.

- Windows: Open SQL Server Configuration Manager → SQL Server Network Configuration → Protocols for the intended instance. Inspect enabled protocols and TCP/IP properties (IP Addresses tab, static and dynamic ports). Close without changes.
- Linux: Inspect only `network.tcpport` and applicable binding settings such as `network.ipaddress` in `/var/opt/mssql/mssql.conf`. A missing value may use a version-dependent default.

Compare configured values with NET-003/004. Do not start SQL Browser, change protocols, restart SQL Server, or test remote connections.

**References:** [Server network configuration](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/server-network-configuration), [Configure SQL Server settings on Linux](https://learn.microsoft.com/en-us/sql/linux/configure/mssql-conf)
