# Account Management

[Shared domain SQL script](../scripts/account-management.sql)

**Scope and prerequisites:** Draft collection targeting MySQL 8.0 / 8.4 and MariaDB 10.11 / 11.4; native syntax and runtime validation pending. Use an authorized, already established connection to the intended server. Confirm engine/version (MYSQL-SYS-001), then run only authorized statements from the shared and applicable engine-specific scripts. Instance checks may expose server-wide metadata; connection checks concern the current session. Do not grant additional rights simply to run these queries. Metadata visibility, privileges and interface availability vary. Empty results, NULL and errors do not establish absence or secure configuration. Keep native errors with the evidence; protect output outside the repository. No database switching, external connections or security verdicts. Disable client auto-reconnect and local file loading where possible; use an appropriately authenticated and verified encrypted connection. Manual-only grant-table checks project specific non-secret fields; use only pre-authorized access, never expand the projection or dump account definitions.

## MYSQL-ACC-001 — Observed Client Account Statistics

Summarize locally recorded connection statistics without returning individual usernames or client hosts.

```sql
SELECT
    'MYSQL-ACC-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.performance_schema AS PerformanceSchemaEnabled,
    COUNT(*) AS RecordedClientAccountRows,
    COUNT(CASE WHEN CURRENT_CONNECTIONS > 0 THEN 1 END) AS RowsWithCurrentConnections,
    SUM(CURRENT_CONNECTIONS) AS RecordedCurrentConnections,
    SUM(TOTAL_CONNECTIONS) AS RecordedTotalConnections
FROM performance_schema.accounts
WHERE `USER` IS NOT NULL AND `HOST` IS NOT NULL;
```

**Notes:** Instance scope. Engine: Shared. Requires access to Performance Schema. The rows describe observed client user/host combinations, not configured grant-table account identities. Counters may reset or be incomplete due to instrumentation, sizing, server restarts or visibility. NULL sums or zero rows are not proof that no accounts exist. Internal/unknown rows are excluded; no connection details or payloads are returned.

**References:** [MySQL accounts table](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-accounts-table.html), [MariaDB accounts table](https://mariadb.com/docs/server/reference/system-tables/performance-schema/performance-schema-tables/performance-schema-accounts-table)

## MYSQL-ACC-002 — Global Connection Resource Defaults

Retrieve server-wide connection limits relevant to account resource policy.

```sql
SELECT
    'MYSQL-ACC-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.max_connections AS MaxConnections,
    @@GLOBAL.max_user_connections AS MaxUserConnections;
```

**Notes:** Instance scope. Engine: Shared. Global defaults do not establish an individual account limit. Account overrides, administrative exceptions and engine-specific zero or negative value semantics must be considered. See ACC-006 for account-level settings.

**References:** [MySQL account resource limits](https://dev.mysql.com/doc/refman/8.4/en/user-resources.html), [MariaDB CREATE USER](https://mariadb.com/docs/server/reference/sql-statements/account-management-sql-statements/create-user), [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables)

## MYSQL-ACC-003 — MySQL Configured Account Inventory

Review configured account identifiers and administrative lock flags.

```sql
SELECT
    User AS AccountUser,
    Host AS AccountHost,
    account_locked AS AccountLocked
FROM mysql.user
ORDER BY User, Host;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. Requires authorized SELECT access to the named columns of the credential-bearing grant table. MySQL users and roles share an account representation; a locked account is not necessarily a role, and role-only accounts cannot be identified from the lock flag alone. This is administrative locking, not the current temporary failed-login lock state. Cross-reference AUTH-004, PWD-006 and PRV-007. Never expand the projection.

**References:** [MySQL grant tables](https://dev.mysql.com/doc/refman/8.4/en/grant-tables.html), [MySQL roles](https://dev.mysql.com/doc/refman/8.4/en/roles.html)

## MYSQL-ACC-004 — MariaDB Configured Account and Role Inventory

Review configured account identifiers, role flags and configured default roles.

```sql
SELECT
    User AS AccountUser,
    Host AS AccountHost,
    is_role AS IsRole,
    default_role AS DefaultRole
FROM mysql.user
ORDER BY User, Host;
```

**Notes:** Instance scope. Engine: MariaDB. Manual-only. Uses the compatibility view over mysql.global_priv because the targeted MariaDB 10.11 / 11.4 baseline does not provide the newer Information Schema USERS table. Requires authorized access to these specific columns. Role rows are not ordinary login accounts. Review PWD-007 for lock and lifecycle metadata; do not return the full view or JSON.

**References:** [MariaDB mysql.user view](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-user-table), [MariaDB global privileges](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-global_priv-table), [MariaDB roles](https://mariadb.com/docs/server/security/user-account-management/roles/roles_overview), [MariaDB USERS table (11.5+)](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-users-table)

## MYSQL-ACC-005 — Anonymous, Root-Named and Broad Host Account Indicators

Identify candidate account entries for a targeted identity and host restriction review.

```sql
SELECT
    User AS AccountUser,
    Host AS AccountHost,
    CASE WHEN User = '' THEN 1 ELSE 0 END AS AnonymousUserIndicator,
    CASE WHEN User = 'root' THEN 1 ELSE 0 END AS RootNameIndicator,
    CASE WHEN Host = '' OR Host = '%' THEN 1 ELSE 0 END AS BroadHostIndicator,
    CASE WHEN LOCATE('%', Host) > 0 OR LOCATE('_', Host) > 0
        THEN 1 ELSE 0 END AS HostPatternCharacterIndicator
FROM mysql.user
WHERE User IN ('', 'root') OR Host IN ('', '%')
    OR LOCATE('%', Host) > 0 OR LOCATE('_', Host) > 0
ORDER BY User, Host;
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Requires authorized access to User and Host only. Literal pattern-character detection is not a host matching parser; escaped characters, netmasks, CIDR, DNS and account precedence require separate interpretation. Role entries can match these indicators. A root name does not prove administrative privileges, and other names can have equivalent privileges. No authentication or reachability tests are performed.

**References:** [MySQL grant tables](https://dev.mysql.com/doc/refman/8.4/en/grant-tables.html), [MariaDB mysql.user view](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-user-table), [MySQL connection verification](https://dev.mysql.com/doc/refman/8.4/en/connection-access.html), [MariaDB CREATE USER](https://mariadb.com/docs/server/reference/sql-statements/account-management-sql-statements/create-user)

## MYSQL-ACC-006 — Account Resource Limit Configuration

Review configured resource limits by account identity.

```sql
SELECT
    User AS AccountUser,
    Host AS AccountHost,
    max_questions AS MaxQuestionsPerHour,
    max_updates AS MaxUpdatesPerHour,
    max_connections AS MaxConnectionsPerHour,
    max_user_connections AS MaxSimultaneousConnections
FROM mysql.user
ORDER BY User, Host;
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Requires authorized access to the selected grant-table/view columns. Zero and other special values must be interpreted using engine documentation and global defaults (ACC-002); privileged accounts may be exempt. The projection is configuration, not usage counters or current enforcement. MariaDB-specific max_statement_time may be reviewed separately using only its named column. Role records may appear.

**References:** [MySQL account resource limits](https://dev.mysql.com/doc/refman/8.4/en/user-resources.html), [MariaDB CREATE USER](https://mariadb.com/docs/server/reference/sql-statements/account-management-sql-statements/create-user), [MariaDB mysql.user view](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-user-table)

## MYSQL-ACC-007 — Account TLS Requirement Configuration

Review the configured account-level transport or client certificate requirement category.

```sql
SELECT
    User AS AccountUser,
    Host AS AccountHost,
    ssl_type AS SslRequirementType
FROM mysql.user
ORDER BY User, Host;
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Requires authorized SELECT access to the named columns. Do not select certificate subjects, issuer strings, cipher restrictions or credential fields. The category alone does not establish negotiated encryption, client certificate validation or the complete account policy; correlate with future NET/ENC checks and approved detailed policy evidence. An empty category is not proof of unencrypted connections, because global requirements may apply. Role rows can appear.

**References:** [MySQL grant tables](https://dev.mysql.com/doc/refman/8.4/en/grant-tables.html), [MariaDB mysql.user view](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-user-table), [MySQL CREATE USER](https://dev.mysql.com/doc/refman/8.4/en/create-user.html), [MariaDB CREATE USER](https://mariadb.com/docs/server/reference/sql-statements/account-management-sql-statements/create-user)

## MYSQL-ACC-008 — Internal and Service Account Review

Review the purpose, ownership, authentication restrictions and assigned privileges of approved internal or service identities.

```sql
-- Start with ACC-003 or ACC-004 and the relevant AUTH and PRV checks.
-- Correlate known service identities with approved application ownership records.
-- Review intended interactive access, lifecycle and assigned privileges separately.
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Analyst procedure; no additional SQL operation is required. MySQL reserved identities include mysql.sys, mysql.session and mysql.infoschema; MariaDB has mariadb.sys and deployment-specific service identities. Names are candidates, not proof of identity purpose. Do not retrieve credential material, attempt login or disable accounts.

**References:** [MySQL reserved accounts](https://dev.mysql.com/doc/refman/8.4/en/reserved-accounts.html), [MariaDB mysql.user view](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-user-table)
