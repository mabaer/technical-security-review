# Authentication

[Shared domain SQL script](../scripts/authentication.sql) · [MySQL-specific script](../scripts/authentication.mysql.sql) · [MariaDB-specific script](../scripts/authentication.mariadb.sql)

**Scope and prerequisites:** Draft collection targeting MySQL 8.0 / 8.4 and MariaDB 10.11 / 11.4; native syntax and runtime validation pending. All checks in this domain are instance-scoped. Use an authorized, already established connection to the intended server. Confirm the engine and version (MYSQL-SYS-001), then run the shared script and only the matching engine-specific script. Do not grant additional rights simply to run these queries. Metadata visibility, privileges and variable availability vary. Empty results, NULL and errors do not establish absence or secure configuration. Keep native errors with the evidence; protect output outside the repository. No database switching, external connections or security verdicts. Disable client auto-reconnect and local file loading where possible; use an appropriately authenticated and verified encrypted connection. Manual-only checks that require access to credential-bearing tables project specific non-secret fields; use only pre-authorized access, never expand the projection.

## MYSQL-AUTH-001 — Authentication Plugin Inventory

List visible authentication plugins and their reported runtime and load status.

```sql
SELECT
    'MYSQL-AUTH-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    PLUGIN_NAME AS PluginName,
    PLUGIN_STATUS AS PluginStatus,
    LOAD_OPTION AS LoadOption
FROM information_schema.PLUGINS
WHERE PLUGIN_TYPE = 'AUTHENTICATION'
ORDER BY PLUGIN_NAME;
```

**Notes:** Instance scope. Engine: Shared. Plugin availability does not establish account assignment, successful authentication or enforcement. The same plugin name may have different lifecycle and security properties across engines. No plugins are loaded or invoked.

**References:** [MySQL PLUGINS](https://dev.mysql.com/doc/refman/8.4/en/information-schema-plugins-table.html), [MariaDB PLUGINS](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/plugins-table-information-schema)

## MYSQL-AUTH-002 — MySQL Authentication Policy & Compatibility Settings

Retrieve selected authentication policy and legacy compatibility variables when available.

```sql
SELECT
    'MYSQL-AUTH-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'authentication_policy', 'default_authentication_plugin',
    'mysql_native_password', 'disconnect_on_expired_password')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MySQL. Requires access to the Performance Schema variable table. authentication_policy is available from MySQL 8.0.27; default_authentication_plugin was removed in 8.4. mysql_native_password is disabled by default in 8.4, but can be enabled; review AUTH-001 for runtime plugin status. A missing variable is not a disabled setting. The creation policy does not prove that existing accounts comply.

**References:** [MySQL MFA](https://dev.mysql.com/doc/refman/8.4/en/multifactor-authentication.html), [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html), [MySQL native authentication](https://dev.mysql.com/doc/refman/8.4/en/native-pluggable-authentication.html), [MySQL 8.4.0 release notes](https://dev.mysql.com/doc/relnotes/mysql/8.4/en/news-8-4-0.html), [Performance Schema variables](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-system-variable-tables.html)

## MYSQL-AUTH-003 — MariaDB Legacy Authentication Settings

Retrieve available legacy authentication compatibility settings.

```sql
SELECT
    'MYSQL-AUTH-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.GLOBAL_VARIABLES
WHERE LOWER(VARIABLE_NAME) IN ('secure_auth', 'old_passwords')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MariaDB. These settings have version-dependent behavior and deprecations. They do not identify the authentication plugin configured for every account. Do not attempt legacy authentication or infer a secure result from an absent variable.

**References:** [MariaDB system variables](https://mariadb.com/docs/server/server-management/variables-and-modes/server-system-variables), [MariaDB global variables](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-global_variables-and-session_variables-tables)

## MYSQL-AUTH-004 — MySQL Account Authentication Plugin Assignment

Review the first authentication factor for visible account records.

```sql
SELECT
    User AS AccountUser,
    Host AS AccountHost,
    plugin AS FirstFactorPlugin
FROM mysql.user
ORDER BY User, Host;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. Requires authorized SELECT access to the named grant-table columns. Account identity and host restrictions are sensitive. Does not report additional factors, proxy identities or actual login behavior. Do not select authentication_string, use SELECT *, or request account definition dumps.

**References:** [MySQL grant tables](https://dev.mysql.com/doc/refman/8.4/en/grant-tables.html), [MySQL pluggable authentication](https://dev.mysql.com/doc/refman/8.4/en/pluggable-authentication.html)

## MYSQL-AUTH-005 — MariaDB Account Authentication Alternatives

Review the primary plugin and explicitly named alternative plugins for visible accounts.

```sql
SELECT
    User AS AccountUser,
    Host AS AccountHost,
    JSON_UNQUOTE(JSON_EXTRACT(Priv, '$.plugin')) AS PrimaryPlugin,
    JSON_EXTRACT(Priv, '$.auth_or[*].plugin') AS NamedAlternativePlugins
FROM mysql.global_priv
ORDER BY User, Host;
```

**Notes:** Instance scope. Engine: MariaDB. Manual-only. Requires authorized SELECT access to User, Host and Priv; Priv contains credentials and must never be returned as a whole. Extract only the named plugin paths. An empty object in auth_or can refer to the top-level authentication method and is not returned by the plugin-only projection. NULL or an empty result is not proof of no authentication methods. This does not resolve actual plugin selection, role records, socket identity mappings or authentication success. MariaDB alternatives represent OR, not MySQL-style additional required factors.

**References:** [MariaDB global privilege table](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-global_priv-table), [MariaDB authentication since 10.4](https://mariadb.com/docs/server/security/user-account-management/authentication-from-mariadb-10-4)

## MYSQL-AUTH-006 — MySQL Additional Authentication Factors

Review configured additional authentication plugin names and registration indicators without returning credential material.

```sql
SELECT
    User AS AccountUser,
    Host AS AccountHost,
    plugin AS FirstFactorPlugin,
    JSON_UNQUOTE(JSON_EXTRACT(User_attributes,
        '$.multi_factor_authentication[0].plugin')) AS SecondFactorPlugin,
    JSON_UNQUOTE(JSON_EXTRACT(User_attributes,
        '$.multi_factor_authentication[1].plugin')) AS ThirdFactorPlugin,
    JSON_EXTRACT(User_attributes,
        '$.multi_factor_authentication[0].requires_registration') AS SecondFactorRegistrationRequired,
    JSON_EXTRACT(User_attributes,
        '$.multi_factor_authentication[1].requires_registration') AS ThirdFactorRegistrationRequired
FROM mysql.user
ORDER BY User, Host;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. MySQL 8.0.27+ and 8.4; requires approved grant-table access including User_attributes. Never return the entire JSON column or factor objects: they can contain authentication strings and secondary passwords. A configured factor does not establish enrollment completion or successful MFA; missing metadata must be interpreted with the actual version and authentication policy.

**References:** [MySQL grant tables](https://dev.mysql.com/doc/refman/8.4/en/grant-tables.html), [MySQL MFA](https://dev.mysql.com/doc/refman/8.4/en/multifactor-authentication.html)

## MYSQL-AUTH-007 — External and Socket Authentication Review

Review the trust boundary for approved accounts using operating-system or external identity authentication.

```sql
-- Start with the applicable account plugin inventory (AUTH-004 or AUTH-005).
-- Correlate plugin assignments with AUTH-001 and approved configuration evidence.
-- Review the applicable identity mapping and external authentication policy separately.
```

**Notes:** Instance scope. Engine: Shared. Manual-only analyst procedure; no SQL authentication test is provided. Review socket identity mapping, external identity source, external password/MFA policy and fallback behavior with the system owner. Do not dump plugin settings, connection strings or identity mapping secrets. Do not contact external identity services unless separately authorized.

**References:** [MySQL pluggable authentication](https://dev.mysql.com/doc/refman/8.4/en/pluggable-authentication.html), [MariaDB authentication plugins](https://mariadb.com/docs/server/reference/plugins/authentication-plugins)
