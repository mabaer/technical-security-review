# Encryption

[Domain SQL script](../scripts/encryption.sql)

**Scope and prerequisites:** Draft targets PostgreSQL 15–18; native syntax and runtime validation pending. Use an authorized, already established connection in a dedicated trusted client session with a trusted search path (pg_catalog first and no untrusted writable schemas). System catalog objects and built-in functions are schema-qualified where practical. Do not change roles, session authorization, search path, or database as part of these scripts. Connect to the approved database explicitly. Instance checks may disclose cluster-wide metadata; for database-only assessments execute only authorized Database and Connection checks. Do not grant privileges solely to run these checks. Missing rows, NULLs and errors are not evidence of secure settings. Protect output outside the repository. No business data, credentials, configuration changes, external connections or security verdicts are intended. Ordinary query logging and resource consumption may occur. Run standalone statements outside an existing transaction; retain native errors.

## PGSQL-ENC-001 — TLS Availability Configuration

Retrieve the server TLS enablement setting.

```sql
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
```

**Notes:** Instance scope. The historical parameter name ssl refers to TLS. This is server configuration, not proof that TLS is required or that a given connection uses TLS. Missing settings or inaccessible values are not interpreted as disabled.

**References:** [Connections and authentication](https://www.postgresql.org/docs/17/runtime-config-connection.html), [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [TLS server configuration](https://www.postgresql.org/docs/17/ssl-tcp.html)

## PGSQL-ENC-002 — TLS Protocol Version Restrictions

Retrieve minimum and maximum configured TLS versions.

```sql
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
```

**Notes:** Instance scope. An empty maximum means no explicit maximum from that setting, subject to the TLS library and build. Configuration does not establish negotiated protocol or client certificate verification. Interpret with ENC-001.

**References:** [Connection settings (15)](https://www.postgresql.org/docs/15/runtime-config-connection.html), [Connection settings (18)](https://www.postgresql.org/docs/18/runtime-config-connection.html), [TLS server configuration](https://www.postgresql.org/docs/17/ssl-tcp.html)

## PGSQL-ENC-003 — TLS Cipher and Curve Configuration

Retrieve selected TLS cipher, curve and preference settings with version-tolerant names.

```sql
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
```

**Notes:** Instance scope. ssl_ciphers controls TLS 1.2 and earlier, not TLS 1.3. PostgreSQL 18 adds ssl_tls13_ciphers and replaces ssl_ecdh_curve with ssl_groups (a list); older versions need separate TLS-library configuration review for TLS 1.3. Preserve native strings; absence of a parameter is not a security finding. Actual algorithms depend on the TLS library and negotiated session.

**References:** [Connection settings (15)](https://www.postgresql.org/docs/15/runtime-config-connection.html), [Connection settings (18)](https://www.postgresql.org/docs/18/runtime-config-connection.html), [TLS server configuration](https://www.postgresql.org/docs/17/ssl-tcp.html)

## PGSQL-ENC-004 — Current Session TLS Status

Retrieve negotiated TLS parameters and client certificate presence for the existing backend.

```sql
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
```

**Notes:** Connection scope. Does not return certificate serial numbers, subject or issuer names. Certificate presence is not evidence that the client verified the server or that certificate authentication was required. A non-TLS session may use GSSAPI encryption or a local socket; correlate NET-003 and AUTH-003. NULL and empty results remain unknown.

**References:** [Statistics views](https://www.postgresql.org/docs/17/monitoring-stats.html), [TLS server configuration](https://www.postgresql.org/docs/17/ssl-tcp.html), [Client connection parameters](https://www.postgresql.org/docs/17/libpq-connect.html)

## PGSQL-ENC-005 — TLS Certificate and Trust Configuration Indicators

Retrieve whether selected certificate, key and trust paths are configured, without returning paths.

```sql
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
```

**Notes:** Instance scope. A nonempty path (including a built-in default) does not prove that the file exists, is readable, is loaded, is valid or is required for a connection. Visibility of settings varies. No certificate, private key or file content is accessed. CA/CRL settings are not proof of client certificate enforcement; review HBA policy separately.

**References:** [Connections and authentication](https://www.postgresql.org/docs/17/runtime-config-connection.html), [TLS server configuration](https://www.postgresql.org/docs/17/ssl-tcp.html), [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html)

## PGSQL-ENC-006 — Selected Database pgcrypto Registration

Retrieve pgcrypto extension registration metadata in the connected database.

```sql
SELECT
    'PGSQL-ENC-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    e.extname AS "ExtensionName",
    e.extversion AS "ExtensionVersion",
    n.nspname AS "ExtensionSchema"
FROM pg_catalog.pg_extension AS e
JOIN pg_catalog.pg_namespace AS n ON n.oid = e.extnamespace
WHERE e.extname = 'pgcrypto';
```

**Notes:** Database scope. Registration is database-specific and does not prove encryption of any data. Empty output means no matching visible registration, not absence of all encryption mechanisms. Do not execute extension functions or inspect encrypted columns. Other extensions are outside this check.

**References:** [pg_extension](https://www.postgresql.org/docs/17/catalog-pg-extension.html), [pgcrypto](https://www.postgresql.org/docs/17/pgcrypto.html), [Encryption options](https://www.postgresql.org/docs/17/encryption-options.html)

## PGSQL-ENC-007 — Storage Encryption Coverage Review

Review approved storage or infrastructure evidence for encryption of the database data directory, tablespaces, WAL, temporary storage, backups and snapshots.

**Notes:** Instance scope. Manual-only. Core PostgreSQL does not provide general transparent data encryption for database files in the target versions. Review OS, storage, managed-service or vendor-specific controls using separately authorized evidence; correlate Linux encryption checks where applicable. Record coverage and exceptions, without reading storage contents or opening external management sessions. Checksums are integrity mechanisms, not encryption.

**References:** [Encryption options](https://www.postgresql.org/docs/17/encryption-options.html)

## PGSQL-ENC-008 — TLS Certificate and Key Management Review

Review existing approved certificate inventory, expiry, trust chain, renewal, revocation and key protection evidence.

**Notes:** Instance scope. Manual-only. Review server and client certificate policies, private-key permissions, key ownership, rotation and recovery responsibilities. Client hostname and CA verification must be assessed using approved client configuration evidence; server-side TLS statistics cannot establish them. Do not retrieve private keys, passphrase commands, credential files, certificate subjects or complete trust stores; no handshake tests or reloads.

**References:** [TLS server configuration](https://www.postgresql.org/docs/17/ssl-tcp.html), [Client connection parameters](https://www.postgresql.org/docs/17/libpq-connect.html)

## PGSQL-ENC-009 — Application and Field-Level Encryption Review

Review approved application or data protection design evidence for field-level encryption and key management.

**Notes:** Database scope. Manual-only. Determine which sensitive data classes require encryption, where encryption/decryption occurs, who controls keys, and how rotation and recovery are handled. Distinguish application-side encryption from pgcrypto or vendor-specific mechanisms. Do not execute encryption or decryption functions, retrieve keys, query business data or inspect arbitrary application configuration. Extension registration alone is insufficient.

**References:** [Encryption options](https://www.postgresql.org/docs/17/encryption-options.html), [pgcrypto](https://www.postgresql.org/docs/17/pgcrypto.html)
