-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Network Security | Shared
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: Shared. Execute only authorized statements; inspect scope annotations.
-- Select the intended database in the client for database checks; no implicit USE.
-- Independent SELECT statements; no configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/network-security.md.

-- MYSQL-NET-001 | Classic Protocol Network Configuration | Scope: Instance | Engine: Shared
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

-- MYSQL-NET-002 | Secure Transport and Name Resolution Configuration | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-NET-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.require_secure_transport AS RequireSecureTransport,
    @@GLOBAL.skip_name_resolve AS SkipNameResolve;

-- MYSQL-NET-003 | Configured Classic TLS Protocols and Ciphers | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-NET-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.tls_version AS ConfiguredTlsVersions,
    @@GLOBAL.ssl_cipher AS ConfiguredSslCipher;
