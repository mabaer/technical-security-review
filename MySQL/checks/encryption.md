# Encryption

[Shared domain SQL script](../scripts/encryption.sql) · [MySQL-specific script](../scripts/encryption.mysql.sql) · [MariaDB-specific script](../scripts/encryption.mariadb.sql)

**Scope and prerequisites:** Draft collection targeting MySQL 8.0 / 8.4 and MariaDB 10.11 / 11.4; native syntax and runtime validation pending. Use an authorized, already established connection to the intended server. Confirm engine/version (MYSQL-SYS-001), then run only authorized statements from shared and applicable engine-specific scripts. Instance checks may expose server-wide metadata; database checks require explicit selection of the authorized database in the client (MYSQL-SYS-003). Do not run entire mixed-scope scripts for database-only assessments. No implicit database switching, privilege changes, stored object execution or external connections. Do not grant additional access merely for collection. Metadata visibility, privileges and feature availability vary; empty results, NULL and errors do not establish absence or secure configuration. Preserve native errors and protect evidence outside the repository. Disable client auto-reconnect and local file loading where possible; use an authenticated, verified encrypted connection. Normal database logging may record collection queries.

## MYSQL-ENC-001 — Encryption and Key Management Plugin Inventory

Retrieve visible key management and encryption plugin metadata.

```sql
SELECT
    'MYSQL-ENC-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    PLUGIN_NAME AS PluginName,
    PLUGIN_TYPE AS PluginType,
    PLUGIN_STATUS AS PluginStatus,
    LOAD_OPTION AS LoadOption
FROM information_schema.PLUGINS
WHERE PLUGIN_TYPE IN ('KEYRING', 'ENCRYPTION')
ORDER BY PLUGIN_TYPE, PLUGIN_NAME;
```

**Notes:** Instance scope. Engine: Shared. Plugin inventory is not complete component inventory. An active provider does not establish that data is encrypted or that keys are securely managed. MySQL components require ENC-004. No key identifiers, key material, configuration files or backend requests are collected.

**References:** [MySQL keyring](https://dev.mysql.com/doc/refman/8.4/en/keyring.html), [MariaDB encryption](https://mariadb.com/docs/server/security/encryption)

## MYSQL-ENC-002 — MySQL InnoDB Encryption Defaults and Log Settings

Retrieve selected InnoDB encryption and policy defaults.

```sql
SELECT
    'MYSQL-ENC-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'default_table_encryption',
    'table_encryption_privilege_check',
    'innodb_redo_log_encrypt',
    'innodb_undo_log_encrypt')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MySQL. MySQL default_table_encryption and table_encryption_privilege_check require 8.0.16+. Missing variables may reflect version or Performance Schema availability. Defaults do not establish encryption of existing tablespaces. Redo and undo settings are separate; no logs or tablespace contents are read.

**References:** [MySQL InnoDB encryption](https://dev.mysql.com/doc/refman/8.4/en/innodb-data-encryption.html), [MySQL InnoDB variables](https://dev.mysql.com/doc/refman/8.4/en/innodb-parameters.html), [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html)

## MYSQL-ENC-003 — MySQL Selected Database Default Encryption

Retrieve the default encryption flag of the explicitly selected schema.

```sql
SELECT
    'MYSQL-ENC-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    SCHEMA_NAME AS DatabaseName,
    DEFAULT_ENCRYPTION AS DefaultEncryption
FROM information_schema.SCHEMATA
WHERE CAST(SCHEMA_NAME AS BINARY) = CAST(DATABASE() AS BINARY);
```

**Notes:** Database scope. Engine: MySQL. MySQL 8.0.16+. Select the authorized database explicitly in the client (MYSQL-SYS-003). Exact binary matching may omit records in deployments with different name normalization; no database selected returns no rows. The schema default does not establish individual table or shared tablespace encryption. No other schema is enumerated.

**References:** [MySQL SCHEMATA](https://dev.mysql.com/doc/refman/8.4/en/information-schema-schemata-table.html), [MySQL InnoDB encryption](https://dev.mysql.com/doc/refman/8.4/en/innodb-data-encryption.html)

## MYSQL-ENC-004 — MySQL Keyring Component Status

Retrieve allowlisted component name and operational status properties.

```sql
SELECT
    'MYSQL-ENC-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    STATUS_KEY AS PropertyName,
    STATUS_VALUE AS PropertyValue
FROM performance_schema.keyring_component_status
WHERE LOWER(STATUS_KEY) IN ('component_name', 'component_status')
ORDER BY STATUS_KEY;
```

**Notes:** Instance scope. Engine: MySQL. MySQL 8.0.24+. Properties depend on component implementation; empty output may indicate plugin-based keyring, absent component or unavailable instrumentation. No data-file paths, backend configuration or key enumeration. An active component is not proof of data encryption or recoverability.

**References:** [MySQL keyring component status](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-keyring-component-status-table.html), [MySQL InnoDB encryption](https://dev.mysql.com/doc/refman/8.4/en/innodb-data-encryption.html)

## MYSQL-ENC-005 — MariaDB Storage Encryption Configuration

Retrieve selected InnoDB, Aria and temporary-data encryption settings.

```sql
SELECT
    'MYSQL-ENC-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'innodb_encrypt_tables',
    'innodb_encrypt_log',
    'innodb_encrypt_temporary_tables',
    'innodb_encryption_threads',
    'innodb_encryption_rotate_key_age',
    'aria_encrypt_tables',
    'encrypt_tmp_disk_tables',
    'encrypt_tmp_files')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MariaDB. InnoDB and Aria have different encryption mechanisms. Settings may be version-dependent. Background conversion may be incomplete, and explicit table settings can differ from defaults. No key identifiers, files or key store contents collected.

**References:** [MariaDB InnoDB encryption](https://mariadb.com/docs/server/security/encryption/data-at-rest-encryption/innodb-encryption/innodb-encryption-overview), [MariaDB InnoDB variables](https://mariadb.com/docs/server/server-usage/storage-engines/innodb/innodb-system-variables), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables), [MariaDB Aria encryption](https://mariadb.com/docs/server/security/encryption/data-at-rest-encryption/aria-encryption/aria-encryption-overview)

## MYSQL-ENC-006 — MySQL Binary and Relay Log Encryption

Retrieve the global binary and relay log encryption setting and binary logging enablement.

```sql
SELECT
    'MYSQL-ENC-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'binlog_encryption',
    'log_bin')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MySQL. Applies to MySQL 8.0.14+ and 8.4. The current policy does not prove that retained historical files are encrypted. No log records, filenames, keys or rotation operations.

**References:** [MySQL binary log encryption](https://dev.mysql.com/doc/refman/8.4/en/replication-binlog-encryption.html)

## MYSQL-ENC-007 — MariaDB Binary and Relay Log Encryption

Retrieve the global binary log encryption setting and binary logging enablement.

```sql
SELECT
    'MYSQL-ENC-007' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.encrypt_binlog AS EncryptBinlog,
    @@GLOBAL.log_bin AS BinaryLogging;
```

**Notes:** Instance scope. Engine: MariaDB. Current setting does not establish encryption of historical files or protection of exported backups. No log records, files or keys read.

**References:** [MariaDB binary log encryption](https://mariadb.com/docs/server/security/encryption/data-at-rest-encryption/managing-binary-log-encryption)

## MYSQL-ENC-008 — MySQL InnoDB Tablespace Encryption Metadata

Review instance-wide tablespace encryption flags.

```sql
SELECT SPACE, NAME, SPACE_TYPE, ENCRYPTION
FROM information_schema.INNODB_TABLESPACES
ORDER BY NAME;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. MySQL 8.0.13+; ENCRYPTION column availability depends on release (8.0.16+ for documented schema-default encryption baseline). Requires PROCESS privilege and explicit instance-wide authorization; not a database-only query. Shared tablespaces may contain multiple tables. No data-file paths, file contents or key operations. Metadata does not establish encryption of backups, temporary files or all other storage.

**References:** [MySQL INNODB_TABLESPACES](https://dev.mysql.com/doc/refman/8.4/en/information-schema-innodb-tablespaces-table.html), [MySQL InnoDB encryption](https://dev.mysql.com/doc/refman/8.4/en/innodb-data-encryption.html)

## MYSQL-ENC-009 — MariaDB InnoDB Tablespace Encryption Metadata

Review visible tablespace encryption scheme and key version metadata.

```sql
SELECT SPACE, NAME, ENCRYPTION_SCHEME,
       MIN_KEY_VERSION, CURRENT_KEY_VERSION
FROM information_schema.INNODB_TABLESPACES_ENCRYPTION
ORDER BY NAME;
```

**Notes:** Instance scope. Engine: MariaDB. Manual-only. Requires PROCESS privilege and explicit instance-wide authorization. The table describes encryption metadata of tracked tablespaces, not a complete list of all storage. Interpret missing rows and key-version fields using the installed version documentation and rotation state. No key values, key IDs or key provider requests.

**References:** [MariaDB INNODB_TABLESPACES_ENCRYPTION](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-innodb-tables/information-schema-innodb_tablespaces_encryption-table), [MariaDB InnoDB encryption](https://mariadb.com/docs/server/security/encryption/data-at-rest-encryption/innodb-encryption/innodb-encryption-overview)

## MYSQL-ENC-010 — Key Management and Encryption Coverage Review

Correlate existing approved encryption and key management evidence.

```sql
-- Reuse MYSQL-ENC-001 through MYSQL-ENC-009 as applicable.
-- Review approved key custody, access control, rotation and recovery evidence in place.
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Manual correlation only. Review separation of duties, key store protection, key rotation and recovery arrangements using separately authorized evidence. Include backups, exported data, temporary storage and non-InnoDB engines where relevant. Do not query keyring key inventories, invoke key management functions, export keys, inspect key files or contact external key management providers.

**References:** [MySQL InnoDB encryption](https://dev.mysql.com/doc/refman/8.4/en/innodb-data-encryption.html), [MariaDB InnoDB encryption](https://mariadb.com/docs/server/security/encryption/data-at-rest-encryption/innodb-encryption/innodb-encryption-overview), [MySQL keyring](https://dev.mysql.com/doc/refman/8.4/en/keyring.html), [MariaDB encryption](https://mariadb.com/docs/server/security/encryption)
