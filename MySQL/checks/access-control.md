# Access Control

[Shared domain SQL script](../scripts/access-control.sql) · [MySQL-specific script](../scripts/access-control.mysql.sql)

**Scope and prerequisites:** Draft collection targeting MySQL 8.0 / 8.4 and MariaDB 10.11 / 11.4; native syntax and runtime validation pending. Use an authorized, already established connection to the intended server. Confirm engine/version (MYSQL-SYS-001), then run only authorized statements from shared and applicable engine-specific scripts. Instance checks may expose server-wide metadata; database checks require explicit selection of the authorized database in the client (MYSQL-SYS-003). Do not run entire mixed-scope scripts for database-only assessments. No implicit database switching, privilege changes, stored object execution or external connections. Do not grant additional access merely for collection. Metadata visibility, privileges and feature availability vary; empty results, NULL and errors do not establish absence or secure configuration. Preserve native errors and protect evidence outside the repository. Disable client auto-reconnect and local file loading where possible; use an authenticated, verified encrypted connection. Normal database logging may record collection queries.

## MYSQL-ACL-001 — Visible Explicit Database Privileges

Retrieve visible explicit privilege assignments and grantability indicators.

```sql
SELECT
    'MYSQL-ACL-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    GRANTEE AS Grantee,
    TABLE_SCHEMA AS GrantedSchema,
    PRIVILEGE_TYPE AS PrivilegeType,
    IS_GRANTABLE AS IsGrantable
FROM information_schema.SCHEMA_PRIVILEGES
ORDER BY GRANTEE, TABLE_SCHEMA, PRIVILEGE_TYPE;
```

**Notes:** Instance scope. Engine: Shared. Instance inventory retains literal schema grant names and patterns; do not assume exact names or expand wildcard grants automatically. MySQL partial_revokes changes wildcard interpretation. Metadata visibility depends on the connected identity. Explicit assignments are not effective privileges; global grants, roles and engine-specific restrictions must be evaluated separately. Protect identity and object metadata.

**References:** [MySQL SCHEMA_PRIVILEGES](https://dev.mysql.com/doc/refman/8.4/en/information-schema-schema-privileges-table.html), [MariaDB SCHEMA_PRIVILEGES](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-schema_privileges-table)

## MYSQL-ACL-002 — Selected Database Explicit Table Privileges

Retrieve visible explicit privilege assignments and grantability indicators.

```sql
SELECT
    'MYSQL-ACL-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    GRANTEE AS Grantee,
    TABLE_SCHEMA AS DatabaseName,
    TABLE_NAME AS ObjectName,
    PRIVILEGE_TYPE AS PrivilegeType,
    IS_GRANTABLE AS IsGrantable
FROM information_schema.TABLE_PRIVILEGES
WHERE CAST(TABLE_SCHEMA AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY TABLE_NAME, GRANTEE, PRIVILEGE_TYPE;
```

**Notes:** Database scope. Engine: Shared. Requires an explicitly selected authorized database; exact binary name matching avoids including differently cased schemas. No database selected returns no rows; check MYSQL-SYS-003 first. Case normalization on some deployments may cause omissions. Metadata visibility depends on the connected identity. Explicit assignments are not effective privileges; global grants, roles and engine-specific restrictions must be evaluated separately. Protect identity and object metadata.

**References:** [MySQL TABLE_PRIVILEGES](https://dev.mysql.com/doc/refman/8.4/en/information-schema-table-privileges-table.html), [MariaDB TABLE_PRIVILEGES](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-table_privileges-table)

## MYSQL-ACL-003 — Selected Database Explicit Column Privileges

Retrieve visible explicit privilege assignments and grantability indicators.

```sql
SELECT
    'MYSQL-ACL-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    GRANTEE AS Grantee,
    TABLE_SCHEMA AS DatabaseName,
    TABLE_NAME AS ObjectName,
    COLUMN_NAME AS ColumnName,
    PRIVILEGE_TYPE AS PrivilegeType,
    IS_GRANTABLE AS IsGrantable
FROM information_schema.COLUMN_PRIVILEGES
WHERE CAST(TABLE_SCHEMA AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY TABLE_NAME, COLUMN_NAME, GRANTEE, PRIVILEGE_TYPE;
```

**Notes:** Database scope. Engine: Shared. Requires an explicitly selected authorized database; exact binary name matching avoids including differently cased schemas. No database selected returns no rows; check MYSQL-SYS-003 first. Case normalization on some deployments may cause omissions. Metadata visibility depends on the connected identity. Explicit assignments are not effective privileges; global grants, roles and engine-specific restrictions must be evaluated separately. Protect identity and object metadata.

**References:** [MySQL COLUMN_PRIVILEGES](https://dev.mysql.com/doc/refman/8.4/en/information-schema-column-privileges-table.html), [MariaDB COLUMN_PRIVILEGES](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-column_privileges-table)

## MYSQL-ACL-004 — Selected Database View Security Context

Retrieve visible stored-object security metadata without reading object definitions.

```sql
SELECT
    'MYSQL-ACL-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    TABLE_SCHEMA AS DatabaseName,
    TABLE_NAME AS ViewName,
    DEFINER AS Definer,
    SECURITY_TYPE AS SecurityType
FROM information_schema.VIEWS
WHERE CAST(TABLE_SCHEMA AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY TABLE_NAME;
```

**Notes:** Database scope. Engine: Shared. Requires an explicitly selected authorized database; exact binary name matching avoids including differently cased schemas. No database selected returns no rows; check MYSQL-SYS-003 first. Case normalization on some deployments may cause omissions. DEFINER and INVOKER specify the execution security context; a definer identity alone is not proof of excessive privilege. View definitions are excluded. Visibility is privilege-dependent; missing objects do not prove absence.

**References:** [MySQL VIEWS](https://dev.mysql.com/doc/refman/8.4/en/information-schema-views-table.html), [MariaDB VIEWS](https://mariadb.com/docs/server/server-usage/views/information-schema-views-table), [MySQL stored object access control](https://dev.mysql.com/doc/refman/8.4/en/stored-objects-security.html)

## MYSQL-ACL-005 — Selected Database Routine Security Context

Retrieve visible stored-object security metadata without reading object definitions.

```sql
SELECT
    'MYSQL-ACL-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    ROUTINE_SCHEMA AS DatabaseName,
    ROUTINE_NAME AS RoutineName,
    ROUTINE_TYPE AS RoutineType,
    DEFINER AS Definer,
    SECURITY_TYPE AS SecurityType,
    SQL_DATA_ACCESS AS DeclaredDataAccess
FROM information_schema.ROUTINES
WHERE CAST(ROUTINE_SCHEMA AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY ROUTINE_TYPE, ROUTINE_NAME;
```

**Notes:** Database scope. Engine: Shared. Requires an explicitly selected authorized database; exact binary name matching avoids including differently cased schemas. No database selected returns no rows; check MYSQL-SYS-003 first. Case normalization on some deployments may cause omissions. Declared data access is not a verified description of routine behavior. Routine definitions and parameters are excluded. Visibility is privilege-dependent; missing objects do not prove absence.

**References:** [MySQL ROUTINES](https://dev.mysql.com/doc/refman/8.4/en/information-schema-routines-table.html), [MariaDB ROUTINES](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-routines-table), [MySQL stored object access control](https://dev.mysql.com/doc/refman/8.4/en/stored-objects-security.html)

## MYSQL-ACL-006 — Selected Database Trigger Definers

Retrieve visible stored-object security metadata without reading object definitions.

```sql
SELECT
    'MYSQL-ACL-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    TRIGGER_SCHEMA AS DatabaseName,
    TRIGGER_NAME AS TriggerName,
    EVENT_OBJECT_TABLE AS TableName,
    EVENT_MANIPULATION AS TriggerEvent,
    ACTION_TIMING AS ActionTiming,
    DEFINER AS Definer
FROM information_schema.TRIGGERS
WHERE CAST(TRIGGER_SCHEMA AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY TRIGGER_NAME;
```

**Notes:** Database scope. Engine: Shared. Requires an explicitly selected authorized database; exact binary name matching avoids including differently cased schemas. No database selected returns no rows; check MYSQL-SYS-003 first. Case normalization on some deployments may cause omissions. Triggers execute in their definer context, not a configurable SQL SECURITY INVOKER context. Trigger bodies are excluded. Visibility is privilege-dependent; missing objects do not prove absence.

**References:** [MySQL TRIGGERS](https://dev.mysql.com/doc/refman/8.4/en/information-schema-triggers-table.html), [MariaDB TRIGGERS](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-triggers-table), [MySQL stored object access control](https://dev.mysql.com/doc/refman/8.4/en/stored-objects-security.html)

## MYSQL-ACL-007 — Selected Database Event Definers

Retrieve visible stored-object security metadata without reading object definitions.

```sql
SELECT
    'MYSQL-ACL-007' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    EVENT_SCHEMA AS DatabaseName,
    EVENT_NAME AS EventName,
    DEFINER AS Definer,
    STATUS AS EventStatus
FROM information_schema.EVENTS
WHERE CAST(EVENT_SCHEMA AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY EVENT_NAME;
```

**Notes:** Database scope. Engine: Shared. Requires an explicitly selected authorized database; exact binary name matching avoids including differently cased schemas. No database selected returns no rows; check MYSQL-SYS-003 first. Case normalization on some deployments may cause omissions. Events execute in their definer context; event status does not establish that the event scheduler is running (CFG-006). Event definitions and schedules are excluded. Visibility is privilege-dependent; missing objects do not prove absence.

**References:** [MySQL EVENTS](https://dev.mysql.com/doc/refman/8.4/en/information-schema-events-table.html), [MariaDB EVENTS](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-events-table), [MySQL stored object access control](https://dev.mysql.com/doc/refman/8.4/en/stored-objects-security.html)

## MYSQL-ACL-008 — MySQL Partial Revokes Configuration

Retrieve whether partial privilege revocation is enabled.

```sql
SELECT
    'MYSQL-ACL-008' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.partial_revokes AS PartialRevokes;
```

**Notes:** Instance scope. Engine: MySQL. MySQL 8.0.16+ and 8.4. This global setting does not enumerate actual restrictions. When enabled, schema grant wildcard interpretation differs from traditional behavior. Correlate with ACL-001 and ACL-010.

**References:** [MySQL partial revokes](https://dev.mysql.com/doc/refman/8.4/en/partial-revokes.html)

## MYSQL-ACL-009 — Selected Database Explicit Routine Privileges

Review direct procedure and function privilege grants.

```sql
SELECT Host, Db, User, Routine_name, Routine_type, Proc_priv
FROM mysql.procs_priv
WHERE CAST(Db AS BINARY) = CAST(DATABASE() AS BINARY)
ORDER BY Routine_type, Routine_name, User, Host;
```

**Notes:** Database scope. Engine: Shared. Manual-only. Requires an explicitly selected authorized database; exact binary name matching avoids including differently cased schemas. No database selected returns no rows; check MYSQL-SYS-003 first. Case normalization on some deployments may cause omissions. Requires authorized grant-table SELECT access. Does not include privileges inherited globally, through schema grants or through roles. No routine execution.

**References:** [MySQL grant tables](https://dev.mysql.com/doc/refman/8.4/en/grant-tables.html), [MariaDB procs_priv](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-procs_priv-table)

## MYSQL-ACL-010 — MySQL Account Partial Revocation Restrictions

Inspect only the documented database and privilege fields of partial revocation records.

```sql
SELECT u.User, u.Host, r.RestrictedDatabase, r.RestrictedPrivilege
FROM mysql.user AS u
JOIN JSON_TABLE(
    u.User_attributes, '$.Restrictions[*]'
    COLUMNS (
        RestrictedDatabase VARCHAR(64) PATH '$.Database',
        NESTED PATH '$.Privileges[*]' COLUMNS (
            RestrictedPrivilege VARCHAR(128) PATH '$'
        )
    )
) AS r ON TRUE
ORDER BY u.User, u.Host, r.RestrictedDatabase, r.RestrictedPrivilege;
```

**Notes:** Instance scope. Engine: MySQL. Manual-only. MySQL 8.0.16+; JSON null handling differs before 8.0.21, so use 8.0.21+ for this procedure. Requires explicitly authorized access to mysql.user. Credential-bearing source; never project the entire User_attributes column or authentication_string. Output is limited to expected restriction fields; review unexpected custom or malformed metadata locally rather than expanding collection. Restrictions are not a complete effective authorization calculation.

**References:** [MySQL partial revokes](https://dev.mysql.com/doc/refman/8.4/en/partial-revokes.html), [MySQL JSON_TABLE](https://dev.mysql.com/doc/refman/8.4/en/json-table-functions.html)

## MYSQL-ACL-011 — Stored Object Definer Authorization Review

Correlate stored-object identities and grants without invoking stored objects.

```sql
-- Reuse ACL-004 through ACL-007 in the authorized database.
-- Compare definer identities with the applicable ACC-003 or ACC-004
-- account inventory and PRV/ACL grant evidence, if separately authorized.
```

**Notes:** Database scope. Engine: Shared. Manual-only. Manual correlation only; no extra query required. Evaluate missing or overly privileged definers, role activation rules, INVOKER context, dependencies and applicable permissions. Do not infer orphaned definers from restricted account visibility. Never execute routines, triggers, events or views to test access; object definitions may contain secrets and are outside this collection.

**References:** [MySQL stored object access control](https://dev.mysql.com/doc/refman/8.4/en/stored-objects-security.html), [MariaDB views](https://mariadb.com/docs/server/server-usage/views/create-view)
