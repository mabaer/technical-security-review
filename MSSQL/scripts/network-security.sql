-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Network Security
-- Draft: intended for traditional SQL Server 2017+; runtime validation pending.
-- Instance scope; manual host checks require separately authorized host access.
-- Each SELECT is independent. Run selected statements or the complete file.
-- No GO or client-specific directives. Native errors remain visible; a batch error
-- may prevent subsequent statements from running. Re-run checks independently.
-- Empty results / NULL values do not prove absence or security. No automatic verdicts.
-- Manual-only checks are documented in ../checks/network-security.md.

-- MSSQL-NET-001 | Current Connection Encryption | Scope: Instance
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

-- MSSQL-NET-002 | Observed TCP Connection Encryption | Scope: Instance
SELECT
    'MSSQL-NET-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    encrypt_option,
    COUNT_BIG(*) AS ConnectionCount
FROM sys.dm_exec_connections
WHERE net_transport = N'TCP'
GROUP BY encrypt_option
ORDER BY encrypt_option;

-- MSSQL-NET-003 | SQL Server Endpoint Inventory | Scope: Instance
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

-- MSSQL-NET-004 | TCP Listener Runtime Status | Scope: Instance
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

-- MSSQL-NET-005 | Database Mirroring & HADR Endpoint Security | Scope: Instance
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
