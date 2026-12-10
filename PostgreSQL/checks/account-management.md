# Account Management

[Domain SQL script](../scripts/account-management.sql)

**Scope and prerequisites:** Draft targets PostgreSQL 15–18; native syntax and runtime validation pending. Use an authorized, already established connection in a dedicated trusted client session with a trusted search path (pg_catalog first and no untrusted writable schemas). System catalog objects and built-in functions are schema-qualified where practical. Do not change roles, session authorization, search path, or database as part of these scripts. Connect to the approved database explicitly. Instance checks may disclose cluster-wide metadata; for database-only assessments execute only authorized Database and Connection checks. Do not grant privileges solely to run these checks. Missing rows, NULLs and errors are not evidence of secure settings. Protect output outside the repository. No business data, credentials, configuration changes, external connections or security verdicts are intended. Ordinary query logging and resource consumption may occur. Run standalone statements outside an existing transaction; retain native errors.

## PGSQL-ACC-001 — Configured Role Inventory

List configured database roles and their direct login capability.

```sql
SELECT
    'PGSQL-ACC-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    oid AS "RoleOid",
    rolname AS "RoleName",
    rolcanlogin AS "CanLogin",
    rolinherit AS "RoleInheritAttribute"
FROM pg_catalog.pg_roles
ORDER BY rolname;
```

**Notes:** Instance scope. Roles are cluster-wide. LOGIN is permission to be used as an initial session identity, not proof of successful authentication or current use. NOLOGIN roles can hold privileges and be used through permitted role changes. The INHERIT attribute controls runtime inheritance in 15 and the default for new membership grants in 16–18. Use PGSQL-PRV-002 for actual membership options. Role names and OIDs are sensitive; do not infer human or service ownership from naming alone.

**References:** [pg_roles](https://www.postgresql.org/docs/17/view-pg-roles.html), [Role attributes (15)](https://www.postgresql.org/docs/15/role-attributes.html), [Role attributes (17)](https://www.postgresql.org/docs/17/role-attributes.html)

## PGSQL-ACC-002 — Login Role Connection Limits

Review configured concurrent connection limits for login-capable roles.

```sql
SELECT
    'PGSQL-ACC-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    rolname AS "RoleName",
    rolconnlimit AS "ConnectionLimit"
FROM pg_catalog.pg_roles
WHERE rolcanlogin
ORDER BY rolname;
```

**Notes:** Instance scope. A value of -1 indicates no per-role limit; zero is distinct from NOLOGIN. Limits are approximate, are not enforced for superusers, and do not establish effective capacity or current sessions. Correlate with PGSQL-CFG-001, PGSQL-SYS-004 and PGSQL-PWD-002. No connection tests are performed.

**References:** [pg_roles](https://www.postgresql.org/docs/17/view-pg-roles.html), [CREATE ROLE](https://www.postgresql.org/docs/17/sql-createrole.html), [Role attributes (17)](https://www.postgresql.org/docs/17/role-attributes.html)

## PGSQL-ACC-003 — Database Owner Inventory

Identify configured ownership of databases from the shared catalog.

```sql
SELECT
    'PGSQL-ACC-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    d.datname AS "DatabaseName",
    d.datdba AS "OwnerRoleOid",
    r.rolname AS "OwnerRoleName",
    r.rolcanlogin AS "OwnerCanLogin",
    d.datistemplate AS "IsTemplate"
FROM pg_catalog.pg_database AS d
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = d.datdba
ORDER BY d.datname;
```

**Notes:** Instance scope. Includes cluster-wide database names, even where CONNECT is not available. No other database is accessed. Ownership is a distinct authorization relationship, not an ordinary ACL grant; a NOLOGIN owner can still be controlled through role membership. Template database ownership requires separate contextual review.

**References:** [pg_database](https://www.postgresql.org/docs/17/catalog-pg-database.html), [Role membership (17)](https://www.postgresql.org/docs/17/role-membership.html)

## PGSQL-ACC-004 — Selected Database Owner

Identify the owner of the current approved database.

```sql
SELECT
    'PGSQL-ACC-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    d.datname AS "DatabaseName",
    d.datdba AS "OwnerRoleOid",
    r.rolname AS "OwnerRoleName",
    r.rolcanlogin AS "OwnerCanLogin",
    d.datistemplate AS "IsTemplate"
FROM pg_catalog.pg_database AS d
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = d.datdba
WHERE d.datname = pg_catalog.current_database();
```

**Notes:** Database scope. Only the current database is returned. Use the instance-scoped role membership checks only if separately authorized. Ownership and the implicit pg_database_owner relationship do not establish every effective privilege. No object definitions or business data are read.

**References:** [pg_database](https://www.postgresql.org/docs/17/catalog-pg-database.html), [Predefined roles (18)](https://www.postgresql.org/docs/18/predefined-roles.html)

## PGSQL-ACC-005 — Selected Database Observed Client Sessions by Role

Count visible current client backends in the selected database by recorded login identity.

```sql
SELECT
    'PGSQL-ACC-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    pg_catalog.current_database() AS "DatabaseName",
    usename AS "RecordedLoginRole",
    COUNT(*) AS "ObservedClientBackends"
FROM pg_catalog.pg_stat_activity
WHERE datname = pg_catalog.current_database()
    AND backend_type = 'client backend'
GROUP BY usename
ORDER BY usename;
```

**Notes:** Database scope. Point-in-time observation includes the assessment connection. usename is the logged-in user, not necessarily its current effective role. Visibility and concurrent activity affect results; zero or absent rows are not proof of inactivity or account non-use. No SQL text, client addresses, process IDs, application names or individual session records are returned. No statistics reset or session termination is performed.

**References:** [Statistics views](https://www.postgresql.org/docs/17/monitoring-stats.html), [pg_roles](https://www.postgresql.org/docs/17/view-pg-roles.html)

## PGSQL-ACC-006 — Account Ownership and Lifecycle Review

Review the business ownership and lifecycle of login roles, service identities and non-login role groups using approved existing records.

**Notes:** Instance scope. Manual only. Correlate PGSQL-ACC-001/002, PGSQL-PWD-002 and authorized operational records. Review accountable owner, purpose, service dependencies, onboarding/offboarding, emergency access and stale identities. Core PostgreSQL does not expose a general last-login or role-creation timestamp in pg_roles; do not infer these from OIDs or transaction IDs. Observed sessions are not historical use evidence. Do not query credential catalogs, create accounts or attempt authentication.

**References:** [pg_roles](https://www.postgresql.org/docs/17/view-pg-roles.html), [Role attributes (17)](https://www.postgresql.org/docs/17/role-attributes.html), [Statistics views](https://www.postgresql.org/docs/17/monitoring-stats.html)

## PGSQL-ACC-007 — Role Startup Defaults Review

Review role-specific startup defaults that affect authorization and resource limits using approved configuration evidence.

**Notes:** Instance scope. Manual only. Reuse PGSQL-CFG-008 and PGSQL-PWD-004 within their documented scope. Review search_path, timeouts, row_security and any approved additional setting names. Role-specific and database-role-specific defaults apply at login; changing role does not automatically apply that role’s startup settings. Do not return complete setconfig arrays, unapproved values or arbitrary custom parameters. Do not change session settings or roles.

**References:** [pg_db_role_setting](https://www.postgresql.org/docs/17/catalog-pg-db-role-setting.html), [SET ROLE](https://www.postgresql.org/docs/17/sql-set-role.html), [CREATE ROLE](https://www.postgresql.org/docs/17/sql-createrole.html)
