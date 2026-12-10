# System Information

[Domain SQL script](../scripts/system-information.sql)

**Scope and prerequisites:** Draft collection targeting MySQL 8.0 / 8.4 and MariaDB 10.11 / 11.4; native syntax and runtime validation pending. Use an authorized, already established connection to the intended server. Select the approved database explicitly in the client for database-scoped checks. The domain script includes instance-wide metadata; for database-only assessments execute only authorized individual checks. Do not grant additional rights simply to run these queries. Metadata visibility, privileges and variable availability vary. Empty results, NULL and errors do not establish absence or secure configuration. Keep native errors with the evidence; protect output outside the repository. No database switching, external connections or security verdicts. Disable client auto-reconnect and local file loading where possible; use an appropriately authenticated and verified encrypted connection.

## MYSQL-SYS-001 — Database Engine Version & Distribution

Retrieve the reported database server version and distribution comment.

```sql
SELECT
    'MYSQL-SYS-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VERSION() AS ServerVersion,
    @@GLOBAL.version_comment AS VersionComment;
```

**Notes:** Instance scope. Version strings can be customized or include compatibility prefixes. Confirm the engine and version before using engine-specific queries. Version alone does not establish patch compliance.

**References:** [MySQL information functions](https://dev.mysql.com/doc/refman/8.4/en/information-functions.html), [MariaDB information functions](https://mariadb.com/docs/server/reference/sql-functions/secondary-functions/information-functions), [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables)

## MYSQL-SYS-002 — Server & Platform Information

Retrieve server identity and build platform metadata.

```sql
SELECT
    'MYSQL-SYS-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.hostname AS ServerHostname,
    @@GLOBAL.server_id AS ServerId,
    @@GLOBAL.version_compile_os AS BuildOperatingSystem,
    @@GLOBAL.version_compile_machine AS BuildArchitecture,
    @@GLOBAL.character_set_server AS ServerCharacterSet,
    @@GLOBAL.collation_server AS ServerCollation;
```

**Notes:** Instance scope. Hostname and server ID are internal identifiers; server ID does not prove replication is configured or healthy. Compile OS and architecture describe the binary build, not a verified host OS or hardware inventory.

**References:** [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables)

## MYSQL-SYS-003 — Current Execution Context

Identify the current connection identity, matched account and selected database.

```sql
SELECT
    'MYSQL-SYS-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    USER() AS ConnectionIdentity,
    CURRENT_USER() AS MatchedAccount,
    DATABASE() AS CurrentDatabase,
    CONNECTION_ID() AS ConnectionId;
```

**Notes:** Connection scope. Run as a standalone query, not inside a definer-context routine or view. USER() and CURRENT_USER() can differ. DATABASE() is NULL if none is selected. Account and client host identifiers are sensitive. Does not determine the complete effective privileges.

**References:** [MySQL information functions](https://dev.mysql.com/doc/refman/8.4/en/information-functions.html), [MariaDB information functions](https://mariadb.com/docs/server/reference/sql-functions/secondary-functions/information-functions)

## MYSQL-SYS-004 — Visible Database Inventory

List databases visible to the assessment account with their default character sets and collations.

```sql
SELECT
    'MYSQL-SYS-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    SCHEMA_NAME AS DatabaseName,
    DEFAULT_CHARACTER_SET_NAME AS DefaultCharacterSet,
    DEFAULT_COLLATION_NAME AS DefaultCollation
FROM information_schema.SCHEMATA
ORDER BY SCHEMA_NAME;
```

**Notes:** Instance scope. Instance-wide inventory; visibility is privilege-dependent. Database names are sensitive. Defaults do not establish individual table or column settings.

**References:** [MySQL SCHEMATA](https://dev.mysql.com/doc/refman/8.4/en/information-schema-schemata-table.html), [MariaDB SCHEMATA](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-schemata-table)

## MYSQL-SYS-005 — Selected Database Configuration

Retrieve default character set and collation for the explicitly selected database only.

```sql
SELECT
    'MYSQL-SYS-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    SCHEMA_NAME AS DatabaseName,
    DEFAULT_CHARACTER_SET_NAME AS DefaultCharacterSet,
    DEFAULT_COLLATION_NAME AS DefaultCollation
FROM information_schema.SCHEMATA
WHERE CAST(SCHEMA_NAME AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY SCHEMA_NAME;
```

**Notes:** Database scope. Select the approved database in the client before execution. If no database is selected or visible, the result may be empty; treat that as missing evidence, not a secure result. Exact binary name matching avoids case-insensitive matches to other schemas; name normalization can cause missing evidence. No USE statement is executed.

**References:** [MySQL SCHEMATA](https://dev.mysql.com/doc/refman/8.4/en/information-schema-schemata-table.html), [MariaDB SCHEMATA](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-schemata-table)

## MYSQL-SYS-006 — Storage Engine Inventory

List reported storage engines and their transaction capabilities.

```sql
SELECT
    'MYSQL-SYS-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    ENGINE AS StorageEngine,
    SUPPORT AS SupportStatus,
    TRANSACTIONS AS TransactionSupport,
    XA AS XASupport,
    SAVEPOINTS AS SavepointSupport
FROM information_schema.ENGINES
ORDER BY ENGINE;
```

**Notes:** Instance scope. Support status describes server capability, not actual usage by tables. Does not access table data or contact external engines. NULL capabilities may be inapplicable.

**References:** [MySQL ENGINES](https://dev.mysql.com/doc/refman/8.4/en/information-schema-engines-table.html), [MariaDB ENGINES](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-engines-table)

## MYSQL-SYS-007 — Server Uptime

Retrieve reported uptime in seconds.

```sql
SHOW GLOBAL STATUS LIKE 'Uptime';
```

**Notes:** Instance scope. Manual-only. Run on the approved instance. Uptime is an observation, not proof of patch installation or restart policy compliance. Native SHOW output does not include TSR metadata columns.

**References:** [MySQL status variables](https://dev.mysql.com/doc/refman/8.4/en/server-status-variables.html), [MariaDB status variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-status-variables)
