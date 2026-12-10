# Privilege Management

[Shared domain SQL script](../scripts/privilege-management.sql) · [MySQL-specific script](../scripts/privilege-management.mysql.sql) · [MariaDB-specific script](../scripts/privilege-management.mariadb.sql)

**Scope and prerequisites:** Draft collection targeting MySQL 8.0 / 8.4 and MariaDB 10.11 / 11.4; native syntax and runtime validation pending. Use an authorized, already established connection to the intended server. Confirm engine/version (MYSQL-SYS-001), then run only authorized statements from the shared and applicable engine-specific scripts. Instance checks may expose server-wide metadata; connection checks concern the current session. Do not grant additional rights simply to run these queries. Metadata visibility, privileges and interface availability vary. Empty results, NULL and errors do not establish absence or secure configuration. Keep native errors with the evidence; protect output outside the repository. No database switching, external connections or security verdicts. Disable client auto-reconnect and local file loading where possible; use an appropriately authenticated and verified encrypted connection. Manual-only grant-table checks project specific non-secret fields; use only pre-authorized access, never expand the projection or dump account definitions.

## MYSQL-PRV-001 — Visible Explicit Global Privileges

Retrieve visible global privilege assignments and grantability indicators.

```sql
SELECT
    'MYSQL-PRV-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    GRANTEE AS Grantee,
    PRIVILEGE_TYPE AS PrivilegeType,
    IS_GRANTABLE AS IsGrantable
FROM information_schema.USER_PRIVILEGES
ORDER BY GRANTEE, PRIVILEGE_TYPE;
```

**Notes:** Instance scope. Engine: Shared. Metadata visibility depends on the connected identity. These are explicit global assignments exposed by this interface, not effective privileges or a complete account inventory. MySQL dynamic privileges need PRV-006; role inheritance, partial revokes, proxy mappings and database/object grants require separate review. MariaDB administrative privilege names and semantics differ by release. Protect account/privilege evidence.

**References:** [MySQL USER_PRIVILEGES](https://dev.mysql.com/doc/refman/8.4/en/information-schema-user-privileges-table.html), [MariaDB USER_PRIVILEGES](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-user_privileges-table), [MySQL privilege reference](https://dev.mysql.com/doc/refman/8.4/en/privileges-provided.html), [MariaDB privilege reference](https://mariadb.com/docs/server/reference/sql-statements/account-management-sql-statements/grant)

## MYSQL-PRV-002 — Current Session Role Context

Identify the current account and directly active role context.

```sql
SELECT
    'MYSQL-PRV-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    CURRENT_USER() AS MatchedAccount,
    CURRENT_ROLE() AS CurrentRole,
    CONNECTION_ID() AS ConnectionId;
```

**Notes:** Connection scope. Engine: Shared. Standalone session context only; MySQL returns NONE or a list of active roles, MariaDB may return NULL or the current role. This is not a list of all inherited privileges or all granted roles. No SET ROLE or impersonation is performed.

**References:** [MySQL roles](https://dev.mysql.com/doc/refman/8.4/en/roles.html), [MariaDB CURRENT_ROLE](https://mariadb.com/docs/server/reference/sql-functions/secondary-functions/information-functions/current_role)

## MYSQL-PRV-003 — MySQL Global Role Activation Policy

Retrieve the configured role activation defaults and mandatory role list.

```sql
SELECT
    'MYSQL-PRV-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.activate_all_roles_on_login AS ActivateAllRolesOnLogin,
    @@GLOBAL.mandatory_roles AS MandatoryRoles;
```

**Notes:** Instance scope. Engine: MySQL. Role names are security-relevant metadata. Global activation policy and mandatory role configuration do not prove which roles are active in existing sessions, or that all named roles exist. Correlate with PRV-002, PRV-004, PRV-007 and PRV-008. No role activation is performed.

**References:** [MySQL roles](https://dev.mysql.com/doc/refman/8.4/en/roles.html), [MySQL system variables](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html)

## MYSQL-PRV-004 — MySQL Current Account Applicable Roles

Retrieve role authorizations applicable to the current account, including default and mandatory indicators.

```sql
SELECT
    'MYSQL-PRV-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    GRANTEE AS GranteeUser,
    GRANTEE_HOST AS GranteeHost,
    ROLE_NAME AS RoleUser,
    ROLE_HOST AS RoleHost,
    IS_GRANTABLE AS IsGrantable,
    IS_DEFAULT AS IsDefault,
    IS_MANDATORY AS IsMandatory
FROM information_schema.APPLICABLE_ROLES
ORDER BY GRANTEE, GRANTEE_HOST, ROLE_NAME, ROLE_HOST;
```

**Notes:** Connection scope. Engine: MySQL. MySQL 8.0.19+ and 8.4. Applicable roles are not necessarily active in this session. This view does not enumerate every account role mapping on the instance. Review PRV-007 and PRV-008 for instance-level assignments.

**References:** [MySQL APPLICABLE_ROLES](https://dev.mysql.com/doc/refman/8.4/en/information-schema-applicable-roles-table.html), [MySQL 8.0 APPLICABLE_ROLES](https://dev.mysql.com/doc/refman/8.0/en/information-schema-applicable-roles-table.html), [MySQL roles](https://dev.mysql.com/doc/refman/8.4/en/roles.html)

## MYSQL-PRV-005 — MariaDB Current Account Applicable Roles

Retrieve the role authorizations visible for the current account and their default and grantability indicators.

```sql
SELECT
    'MYSQL-PRV-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    GRANTEE AS Grantee,
    ROLE_NAME AS RoleName,
    IS_GRANTABLE AS IsGrantable,
    IS_DEFAULT AS IsDefault
FROM information_schema.APPLICABLE_ROLES
ORDER BY GRANTEE, ROLE_NAME;
```

**Notes:** Connection scope. Engine: MariaDB. Applicable roles are not necessarily enabled. Role names are not MySQL-style user/host role identities. This view is current-account scoped, not an instance-wide role map. Correlate with PRV-009 and PRV-012.

**References:** [MariaDB APPLICABLE_ROLES](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-applicable_roles-table), [MariaDB roles](https://mariadb.com/docs/server/security/user-account-management/roles/roles_overview)

## MYSQL-PRV-006 — MySQL Explicit Dynamic Global Privileges

Review direct assignments of dynamic privileges and their grant options.

```sql
SELECT
    `USER` AS AccountUser,
    `HOST` AS AccountHost,
    PRIV AS PrivilegeName,
    WITH_GRANT_OPTION AS WithGrantOption
FROM mysql.global_grants
ORDER BY `USER`, `HOST`, PRIV;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. Requires pre-authorized grant-table SELECT access; no credentials are selected. Dynamic privileges include administrative functions such as SYSTEM_USER, SYSTEM_VARIABLES_ADMIN and ROLE_ADMIN, depending on version and installed components. These are direct assignments, not effective privileges; do not equate MariaDB administrative privileges with MySQL dynamic grants.

**References:** [MySQL grant tables](https://dev.mysql.com/doc/refman/8.4/en/grant-tables.html), [MySQL privilege reference](https://dev.mysql.com/doc/refman/8.4/en/privileges-provided.html)

## MYSQL-PRV-007 — MySQL Explicit Role Membership Edges

Retrieve native role membership edges and delegation flags.

```sql
SELECT
    FROM_USER AS FromUser,
    FROM_HOST AS FromHost,
    TO_USER AS ToUser,
    TO_HOST AS ToHost,
    WITH_ADMIN_OPTION AS WithAdminOption
FROM mysql.role_edges
ORDER BY FROM_USER, FROM_HOST, TO_USER, TO_HOST;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. Requires authorized SELECT access. Native FROM and TO fields are preserved to avoid mislabeling relationships; in MySQL role graph storage, FROM is the granted role and TO is the recipient account/role. Verify orientation with known assignments on the actual version before graph analysis. These are direct edges, not transitive closure or active roles. Isolated role-like account records and mandatory roles are not necessarily represented by edges.

**References:** [MySQL grant tables](https://dev.mysql.com/doc/refman/8.4/en/grant-tables.html), [MySQL roles](https://dev.mysql.com/doc/refman/8.4/en/roles.html), [MySQL role implementation worklog](https://dev.mysql.com/worklog/task/?id=988)

## MYSQL-PRV-008 — MySQL Configured Default Role Assignments

Review configured default roles assigned to accounts.

```sql
SELECT
    `USER` AS AccountUser,
    `HOST` AS AccountHost,
    DEFAULT_ROLE_USER AS DefaultRoleUser,
    DEFAULT_ROLE_HOST AS DefaultRoleHost
FROM mysql.default_roles
ORDER BY `USER`, `HOST`, DEFAULT_ROLE_USER, DEFAULT_ROLE_HOST;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. Requires authorized SELECT access. Default roles are not necessarily the active roles of existing sessions; global activation policy may change login behavior. Correlate with PRV-002, PRV-003 and PRV-007.

**References:** [MySQL grant tables](https://dev.mysql.com/doc/refman/8.4/en/grant-tables.html), [MySQL roles](https://dev.mysql.com/doc/refman/8.4/en/roles.html)

## MYSQL-PRV-009 — MariaDB Explicit Role Memberships

Review direct role grants to users or other roles and their delegation flags.

```sql
SELECT
    User AS GranteeUser,
    Host AS GranteeHost,
    `Role` AS GrantedRole,
    Admin_option AS AdminOption
FROM mysql.roles_mapping
ORDER BY User, Host, `Role`;
```

**Notes:** Instance scope. Engine: MariaDB. Manual-only. Requires authorized SELECT access. A role can be granted to a user or another role. This is not a transitive privilege calculation or a runtime role inventory. Compare with ACC-004 for configured default roles and PRV-012 for enabled roles.

**References:** [MariaDB roles_mapping](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-roles_mapping-table), [MariaDB roles](https://mariadb.com/docs/server/security/user-account-management/roles/roles_overview)

## MYSQL-PRV-010 — Explicit Proxy Privilege Mappings

Review configured proxy mappings and delegation options.

```sql
SELECT
    User AS ProxyUser,
    Host AS ProxyHost,
    Proxied_user AS ProxiedUser,
    Proxied_host AS ProxiedHost,
    With_grant AS WithGrant
FROM mysql.proxies_priv
ORDER BY User, Host, Proxied_user, Proxied_host;
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Requires authorized SELECT access to proxy grant metadata. Empty or wildcard values require engine-specific interpretation. A mapping does not prove the configured authentication plugin supports proxying or that proxying actually occurs. No proxy authentication or context switch is attempted.

**References:** [MySQL grant tables](https://dev.mysql.com/doc/refman/8.4/en/grant-tables.html), [MariaDB proxies_priv](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-proxies_priv-table), [MySQL proxy users](https://dev.mysql.com/doc/refman/8.4/en/proxy-users.html)

## MYSQL-PRV-011 — MySQL Current Account Grant Review

Review the grants and role assignments of the current account using the native command.

```sql
SHOW GRANTS FOR CURRENT_USER;
```

**Notes:** Connection scope. Engine: MySQL. Manual-only. MySQL only. Output may include all privilege scopes and role names; use only with authorization for that breadth and retain only necessary evidence. This shows assignments, not an exhaustive effective privilege calculation. Role-derived privileges, partial revokes and current role activation require interpretation. Do not substitute SHOW CREATE USER or use MariaDB SHOW GRANTS, which can include authentication clauses. No role changes are performed.

**References:** [MySQL SHOW GRANTS](https://dev.mysql.com/doc/refman/8.4/en/show-grants.html), [MySQL roles](https://dev.mysql.com/doc/refman/8.4/en/roles.html)

## MYSQL-PRV-012 — MariaDB Enabled Roles in Current Session

Retrieve the currently enabled role names, including nested enabled roles.

```sql
SELECT
    'MYSQL-PRV-012' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    ROLE_NAME AS RoleName
FROM information_schema.ENABLED_ROLES
ORDER BY ROLE_NAME;
```

**Notes:** Connection scope. Engine: MariaDB. A NULL role row may indicate that no role is enabled; directly assigned privileges still apply. The view does not enumerate every effective object privilege. No SET ROLE is issued.

**References:** [MariaDB ENABLED_ROLES](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-enabled_roles-table), [MariaDB roles](https://mariadb.com/docs/server/security/user-account-management/roles/roles_overview)
