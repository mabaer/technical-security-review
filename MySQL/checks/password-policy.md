# Password Policy

[Shared domain SQL script](../scripts/password-policy.sql) · [MySQL-specific script](../scripts/password-policy.mysql.sql) · [MariaDB-specific script](../scripts/password-policy.mariadb.sql)

**Scope and prerequisites:** Draft collection targeting MySQL 8.0 / 8.4 and MariaDB 10.11 / 11.4; native syntax and runtime validation pending. All checks in this domain are instance-scoped. Use an authorized, already established connection to the intended server. Confirm the engine and version (MYSQL-SYS-001), then run the shared script and only the matching engine-specific script. Do not grant additional rights simply to run these queries. Metadata visibility, privileges and variable availability vary. Empty results, NULL and errors do not establish absence or secure configuration. Keep native errors with the evidence; protect output outside the repository. No database switching, external connections or security verdicts. Disable client auto-reconnect and local file loading where possible; use an appropriately authenticated and verified encrypted connection. Manual-only checks that require access to credential-bearing tables project specific non-secret fields; use only pre-authorized access, never expand the projection.

## MYSQL-PWD-001 — Global Password Expiration Defaults

Retrieve global password lifetime and expired-password connection behavior.

```sql
SELECT
    'MYSQL-PWD-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.default_password_lifetime AS DefaultPasswordLifetimeDays,
    @@GLOBAL.disconnect_on_expired_password AS DisconnectOnExpiredPassword;
```

**Notes:** Instance scope. Engine: Shared. A lifetime of zero disables automatic expiration by default. Per-account policy can override the default. Expiration is not universally applicable to externally managed credentials. Expired-password connection behavior is not a password complexity setting.

**References:** [MySQL password management](https://dev.mysql.com/doc/refman/8.4/en/password-management.html), [MariaDB password expiry](https://mariadb.com/docs/server/security/user-account-management/user-password-expiry)

## MYSQL-PWD-002 — MySQL Global Password Reuse & Verification Defaults

Retrieve default password history, reuse interval and current-password verification policy.

```sql
SELECT
    'MYSQL-PWD-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.password_history AS PasswordHistoryCount,
    @@GLOBAL.password_reuse_interval AS PasswordReuseIntervalDays,
    @@GLOBAL.password_require_current AS PasswordRequireCurrent;
```

**Notes:** Instance scope. Engine: MySQL. These are global defaults; individual account settings may override them. The query does not read password history contents. Applies to internally managed credentials as documented for the relevant engine and version.

**References:** [MySQL password management](https://dev.mysql.com/doc/refman/8.4/en/password-management.html), [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html)

## MYSQL-PWD-003 — MySQL Password Validation Settings

Retrieve allowlisted password validation component and legacy plugin settings.

```sql
SELECT
    'MYSQL-PWD-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'validate_password.policy', 'validate_password.length',
    'validate_password.mixed_case_count', 'validate_password.number_count',
    'validate_password.special_char_count', 'validate_password.check_user_name',
    'validate_password_policy', 'validate_password_length',
    'validate_password_mixed_case_count', 'validate_password_number_count',
    'validate_password_special_char_count', 'validate_password_check_user_name')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MySQL. Requires approved access to Performance Schema. Dotted names describe the component; underscore names describe the legacy plugin where present. The selected policy controls which rules are applied. Dictionary paths and contents are excluded. No rows can mean the implementation is absent, unavailable or not visible; verify PWD-009. Does not test passwords or establish strength of existing passwords.

**References:** [MySQL validation component](https://dev.mysql.com/doc/refman/8.4/en/validate-password.html), [MySQL validation variables](https://dev.mysql.com/doc/refman/8.4/en/validate-password-options-variables.html), [Performance Schema variables](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-system-variable-tables.html)

## MYSQL-PWD-004 — MariaDB Password Validation Plugin Inventory

Retrieve status of known password validation and reuse plugins.

```sql
SELECT
    'MYSQL-PWD-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    PLUGIN_NAME AS PluginName,
    PLUGIN_STATUS AS PluginStatus,
    LOAD_OPTION AS LoadOption
FROM information_schema.PLUGINS
WHERE LOWER(PLUGIN_NAME) IN (
    'simple_password_check', 'cracklib_password_check', 'password_reuse_check')
ORDER BY PLUGIN_NAME;
```

**Notes:** Instance scope. Engine: MariaDB. The allowlist covers these three documented plugins, not every custom or third-party validator. A missing plugin row is not a universal proof that password validation is absent. Plugin status and configured variables must be reviewed together. No validation plugin is invoked.

**References:** [MariaDB password validation](https://mariadb.com/docs/server/reference/plugins/password-validation-plugins/password-validation), [MariaDB PLUGINS](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/plugins-table-information-schema)

## MYSQL-PWD-005 — MariaDB Password Validation & Reuse Settings

Retrieve selected complexity, reuse and strict validation variables when available.

```sql
SELECT
    'MYSQL-PWD-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.GLOBAL_VARIABLES
WHERE LOWER(VARIABLE_NAME) IN (
    'strict_password_validation', 'simple_password_check_minimal_length',
    'simple_password_check_digits', 'simple_password_check_letters_same_case',
    'simple_password_check_other_characters', 'password_reuse_check_interval',
    'secure_timestamp')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MariaDB. Correlate with PWD-004. strict_password_validation alone does not establish that a validator is installed. password_reuse_check_interval is retention in days (zero means unlimited retention when the plugin is active), not the MySQL password history count. secure_timestamp is relevant to password-age timestamps. Dictionary paths, contents and password reuse history are excluded.

**References:** [MariaDB password validation](https://mariadb.com/docs/server/reference/plugins/password-validation-plugins/password-validation), [MariaDB simple password check](https://mariadb.com/docs/server/reference/plugins/password-validation-plugins/simple-password-check-plugin), [MariaDB password reuse check](https://mariadb.com/docs/server/reference/plugins/password-validation-plugins/password-reuse-check-plugin), [MariaDB password expiry](https://mariadb.com/docs/server/security/user-account-management/user-password-expiry), [MariaDB global variables](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-global_variables-and-session_variables-tables)

## MYSQL-PWD-006 — MySQL Account Password Lifecycle & Policy Overrides

Review account-specific password lifecycle metadata and policy overrides.

```sql
SELECT
    User AS AccountUser,
    Host AS AccountHost,
    password_expired AS PasswordExpiredFlag,
    password_last_changed AS PasswordLastChanged,
    password_lifetime AS PasswordLifetimeDays,
    Password_reuse_history AS PasswordHistoryCount,
    Password_reuse_time AS PasswordReuseIntervalDays,
    Password_require_current AS PasswordRequireCurrent,
    account_locked AS AdministrativeLockFlag
FROM mysql.user
ORDER BY User, Host;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. Requires approved SELECT access to the listed grant-table columns. NULL policy overrides can mean inheritance of global defaults; correlate with PWD-001 and PWD-002. The stored expired flag does not by itself establish age-based expiry. The account_locked flag indicates administrative locking, not the current temporary failed-login lock state. Timestamps retain native semantics. No hashes or historical password records are returned.

**References:** [MySQL grant tables](https://dev.mysql.com/doc/refman/8.4/en/grant-tables.html), [MySQL password management](https://dev.mysql.com/doc/refman/8.4/en/password-management.html), [MySQL account locking](https://dev.mysql.com/doc/refman/8.4/en/account-locking.html)

## MYSQL-PWD-007 — MariaDB Account Password Lifecycle & Lock Metadata

Review selected password-age and administrative lock attributes without returning the full account JSON.

```sql
SELECT
    User AS AccountUser,
    Host AS AccountHost,
    JSON_EXTRACT(Priv, '$.password_last_changed') AS PasswordLastChangedEpoch,
    JSON_EXTRACT(Priv, '$.password_lifetime') AS PasswordLifetimeOverrideDays,
    JSON_EXTRACT(Priv, '$.account_locked') AS AdministrativeLockAttribute
FROM mysql.global_priv
ORDER BY User, Host;
```

**Notes:** Instance scope. Engine: MariaDB. Manual-only. Requires approved SELECT access to User, Host and Priv; the full Priv value must not be returned. MariaDB uses epoch seconds for stored password change metadata. An absent lifetime or -1 means the global lifetime applies; zero means no automatic expiry. Preserve missing fields and special values; do not infer actual expiry or lock state from NULL. Account roles, external authentication, version-specific metadata and password lifecycle behavior require interpretation. No password hashes or authentication strings are returned.

**References:** [MariaDB password expiry](https://mariadb.com/docs/server/security/user-account-management/user-password-expiry), [MariaDB account locking](https://mariadb.com/docs/server/security/user-account-management/account-locking), [MariaDB global privilege table](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-global_priv-table)

## MYSQL-PWD-008 — MySQL Failed Login & Temporary Lock Policy

Retrieve configured failed-login threshold and temporary lock duration for visible account records.

```sql
SELECT
    User AS AccountUser,
    Host AS AccountHost,
    JSON_EXTRACT(User_attributes,
        '$.Password_locking.failed_login_attempts') AS FailedLoginAttemptsThreshold,
    JSON_EXTRACT(User_attributes,
        '$.Password_locking.password_lock_time_days') AS PasswordLockTimeDays
FROM mysql.user
ORDER BY User, Host;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. MySQL 8.0.19+ and 8.4; requires approved grant-table access including User_attributes. A missing key has an implicit zero under the documented policy; preserve NULL to distinguish missing metadata. Both threshold and duration must be nonzero for temporary locking to operate; interpret unbounded duration according to the engine. This is configured policy, not the live failure counter or lock state. No login attempts or unlocks are performed. Never return the complete JSON column.

**References:** [MySQL grant tables](https://dev.mysql.com/doc/refman/8.4/en/grant-tables.html), [MySQL password management](https://dev.mysql.com/doc/refman/8.4/en/password-management.html)

## MYSQL-PWD-009 — MySQL Password Validation Registration

Verify registration of the known password validation component and status of the legacy plugin.

```sql
SELECT component_urn AS ComponentUrn
FROM mysql.component
WHERE component_urn = 'file://component_validate_password';

SELECT PLUGIN_NAME AS PluginName, PLUGIN_STATUS AS PluginStatus,
       LOAD_OPTION AS LoadOption
FROM information_schema.PLUGINS
WHERE LOWER(PLUGIN_NAME) = 'validate_password';
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. The first statement requires authorized SELECT access to mysql.component. Run independently and retain errors. Registration is not proof of successful policy enforcement. Correlate with PWD-003; no password strength test or component installation is performed.

**References:** [MySQL component information](https://dev.mysql.com/doc/refman/8.4/en/obtaining-component-information.html), [MySQL password validation](https://dev.mysql.com/doc/refman/8.4/en/validate-password.html)
