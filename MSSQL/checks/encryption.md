# Encryption

[Domain SQL script](../scripts/encryption.sql)

**Scope and prerequisites:** Draft collection for traditional SQL Server 2017+ on Windows or Linux (runtime validation pending). Mixed instance and current-database scope. For a database-only review execute ENC-003 through ENC-009 individually. Metadata visibility is permission-dependent; empty results, NULL values and SQL errors are not evidence of absence or security. Do not grant additional rights simply to run these checks. Treat collected metadata as sensitive. No automatic database switching or configuration changes.

## MSSQL-ENC-001 — Database Encryption Status

Retrieve the reported database encryption flag for visible databases.

```sql
SELECT
    'MSSQL-ENC-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    name AS DatabaseName,
    state_desc,
    is_encrypted
FROM sys.databases
ORDER BY database_id;
```

**Notes:** Instance scope. The flag is not a complete indication of encryption progress, backup encryption or storage-layer encryption. Compare with ENC-002.

**References:** [sys.databases](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-databases-transact-sql)

## MSSQL-ENC-002 — TDE Encryption State & Algorithms

Retrieve TDE encryption state, progress, key algorithm and protector metadata.

```sql
SELECT
    'MSSQL-ENC-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    DB_NAME(database_id) AS DatabaseName,
    encryption_state,
    CASE encryption_state
        WHEN 0 THEN 'NO_KEY'
        WHEN 1 THEN 'UNENCRYPTED'
        WHEN 2 THEN 'ENCRYPTION_IN_PROGRESS'
        WHEN 3 THEN 'ENCRYPTED'
        WHEN 4 THEN 'KEY_CHANGE_IN_PROGRESS'
        WHEN 5 THEN 'DECRYPTION_IN_PROGRESS'
        WHEN 6 THEN 'PROTECTION_CHANGE_IN_PROGRESS'
        ELSE 'UNKNOWN'
    END AS EncryptionStateDescription,
    percent_complete,
    key_algorithm,
    key_length,
    encryptor_type,
    encryptor_thumbprint
FROM sys.dm_database_encryption_keys
ORDER BY database_id;
```

**Notes:** Instance scope. Requires VIEW SERVER STATE on SQL Server 2019 and earlier or VIEW SERVER SECURITY STATE on 2022 and later. No DMV row is not proof of no encryption; use ENC-001 and consider visibility. TDE may encrypt tempdb automatically. The thumbprint identifies the protector, not its secret. Numeric state is retained for SQL Server 2017 compatibility.

**References:** [sys.dm_database_encryption_keys](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-database-encryption-keys-transact-sql)

## MSSQL-ENC-003 — Database Certificate Metadata

Retrieve certificate identities, validity, key size and private-key protection metadata.

```sql
SELECT
    'MSSQL-ENC-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    certificate_id,
    name AS CertificateName,
    principal_id,
    subject,
    issuer_name,
    start_date,
    expiry_date,
    thumbprint,
    key_length,
    pvt_key_encryption_type_desc,
    pvt_key_last_backup_date
FROM sys.certificates
ORDER BY name;
```

**Notes:** Database scope. Select master explicitly if reviewing certificates protecting TDE keys. SQL database certificates are not necessarily the TLS listener certificate. Backup timestamps do not prove recoverability; expiration does not by itself establish TDE failure. No certificate or private key is exported.

**References:** [sys.certificates](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-certificates-transact-sql)

## MSSQL-ENC-004 — Symmetric Key Metadata

Retrieve symmetric key algorithms, lengths and ownership metadata.

```sql
SELECT
    'MSSQL-ENC-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    symmetric_key_id,
    name AS KeyName,
    principal_id,
    key_length,
    algorithm_desc,
    provider_type,
    create_date,
    modify_date
FROM sys.symmetric_keys
ORDER BY name;
```

**Notes:** Database scope. Inventory only; no key is opened, exported or used. A key definition does not establish how it is used. EKM algorithm descriptions may be NULL.

**References:** [sys.symmetric_keys](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-symmetric-keys-transact-sql)

## MSSQL-ENC-005 — Asymmetric Key Metadata

Retrieve asymmetric key algorithms, lengths and private-key protection descriptions.

```sql
SELECT
    'MSSQL-ENC-005' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    asymmetric_key_id,
    name AS KeyName,
    principal_id,
    key_length,
    algorithm_desc,
    pvt_key_encryption_type_desc
FROM sys.asymmetric_keys
ORDER BY name;
```

**Notes:** Database scope. No public/private key blobs are returned. The protection description does not establish effective access to key material.

**References:** [sys.asymmetric_keys](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-asymmetric-keys-transact-sql)

## MSSQL-ENC-006 — Always Encrypted Column Configuration

Identify visible table columns configured for Always Encrypted.

```sql
SELECT
    'MSSQL-ENC-006' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    s.name AS SchemaName,
    t.name AS TableName,
    c.name AS ColumnName,
    c.encryption_type_desc,
    c.encryption_algorithm_name,
    c.column_encryption_key_id,
    c.column_encryption_key_database_name
FROM sys.columns AS c
JOIN sys.tables AS t ON c.object_id = t.object_id
JOIN sys.schemas AS s ON t.schema_id = s.schema_id
WHERE c.encryption_type IS NOT NULL
ORDER BY s.name, t.name, c.column_id;
```

**Notes:** Database scope. Collects schema metadata only; does not read column values. Deterministic and randomized encryption have different properties. Does not verify client configuration, key-store access or application behavior.

**References:** [sys.columns](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-columns-transact-sql), [Always Encrypted](https://learn.microsoft.com/en-us/sql/relational-databases/security/encryption/always-encrypted-database-engine)

## MSSQL-ENC-007 — Column Master Key Metadata

Retrieve Always Encrypted column master key definitions and provider names.

```sql
SELECT
    'MSSQL-ENC-007' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    column_master_key_id,
    name AS KeyName,
    key_store_provider_name,
    create_date,
    modify_date
FROM sys.column_master_keys
ORDER BY name;
```

**Notes:** Database scope. Key-store paths and signatures are excluded; no external key store is contacted. Does not assess enclave configuration, actual key availability or access control at the key store.

**References:** [sys.column_master_keys](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-column-master-keys-transact-sql)

## MSSQL-ENC-008 — Column Encryption Key Metadata

Retrieve Always Encrypted column encryption key definitions.

```sql
SELECT
    'MSSQL-ENC-008' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    column_encryption_key_id,
    name AS KeyName,
    create_date,
    modify_date
FROM sys.column_encryption_keys
ORDER BY name;
```

**Notes:** Database scope. No encrypted key values are requested; this does not verify the mapping to a column master key or actual access to keys.

**References:** [sys.column_encryption_keys](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-column-encryption-keys-transact-sql)

## MSSQL-ENC-009 — Database Master Key Configuration

Inspect the database master key definition and service-master-key protection flag.

```sql
SELECT
    'MSSQL-ENC-009' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    d.is_master_key_encrypted_by_server,
    k.symmetric_key_id,
    k.name AS MasterKeyName,
    k.algorithm_desc,
    k.key_length
FROM sys.databases AS d
LEFT JOIN sys.symmetric_keys AS k
    ON k.name = N'##MS_DatabaseMasterKey##'
WHERE d.database_id = DB_ID();
```

**Notes:** Manual only. Database scope. A NULL key row may reflect restricted metadata visibility. Do not open the master key, retrieve passwords or export it. The service-master-key protection flag is not a recovery test.

**References:** [sys.databases](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-databases-transact-sql), [sys.symmetric_keys](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-symmetric-keys-transact-sql)
