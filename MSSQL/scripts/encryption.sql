-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Encryption
-- Draft: intended for traditional SQL Server 2017+; runtime validation pending.
-- Mixed instance and current-database scope. For a database-only review execute ENC-003 through ENC-009 individually.
-- Each SELECT is independent. Run selected statements or the complete file.
-- No GO or client-specific directives. Native errors remain visible; a batch error
-- may prevent subsequent statements from running. Re-run checks independently.
-- Empty results / NULL values do not prove absence or security. No automatic verdicts.
-- Manual-only checks are documented in ../checks/encryption.md.

-- MSSQL-ENC-001 | Database Encryption Status | Scope: Instance
SELECT
    'MSSQL-ENC-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    database_id,
    name AS DatabaseName,
    state_desc,
    is_encrypted
FROM sys.databases
ORDER BY database_id;

-- MSSQL-ENC-002 | TDE Encryption State & Algorithms | Scope: Instance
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

-- MSSQL-ENC-003 | Database Certificate Metadata | Scope: Database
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

-- MSSQL-ENC-004 | Symmetric Key Metadata | Scope: Database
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

-- MSSQL-ENC-005 | Asymmetric Key Metadata | Scope: Database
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

-- MSSQL-ENC-006 | Always Encrypted Column Configuration | Scope: Database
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

-- MSSQL-ENC-007 | Column Master Key Metadata | Scope: Database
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

-- MSSQL-ENC-008 | Column Encryption Key Metadata | Scope: Database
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
