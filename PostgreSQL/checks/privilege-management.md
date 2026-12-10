# Privilege Management

[Domain SQL script](../scripts/privilege-management.sql)

**Scope and prerequisites:** Draft targets PostgreSQL 15–18; native syntax and runtime validation pending. Use an authorized, already established connection in a dedicated trusted client session with a trusted search path (pg_catalog first and no untrusted writable schemas). System catalog objects and built-in functions are schema-qualified where practical. Do not change roles, session authorization, search path, or database as part of these scripts. Connect to the approved database explicitly. Instance checks may disclose cluster-wide metadata; for database-only assessments execute only authorized Database and Connection checks. Do not grant privileges solely to run these checks. Missing rows, NULLs and errors are not evidence of secure settings. Protect output outside the repository. No business data, credentials, configuration changes, external connections or security verdicts are intended. Ordinary query logging and resource consumption may occur. Run standalone statements outside an existing transaction; retain native errors.

## PGSQL-PRV-001 — Privileged Role Attributes

Identify roles with at least one directly configured special administrative attribute.

```sql
SELECT
    'PGSQL-PRV-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    rolname AS "RoleName",
    rolcanlogin AS "CanLogin",
    rolsuper AS "IsSuperuser",
    rolcreaterole AS "CanCreateRole",
    rolcreatedb AS "CanCreateDatabase",
    rolreplication AS "ReplicationAttribute",
    rolbypassrls AS "BypassesRowSecurity"
FROM pg_catalog.pg_roles
WHERE rolsuper OR rolcreaterole OR rolcreatedb OR rolreplication OR rolbypassrls
ORDER BY rolname;
```

**Notes:** Instance scope. These are direct role attributes, not inherited ordinary object permissions. Review allowed role changes, delegation and special attributes in context. CREATEROLE was substantially restricted in 16 relative to 15; it remains powerful. Superusers and BYPASSRLS roles bypass RLS; table ownership also affects RLS and is covered in Access Control. No attribute is modified.

**References:** [pg_roles](https://www.postgresql.org/docs/17/view-pg-roles.html), [Role attributes (15)](https://www.postgresql.org/docs/15/role-attributes.html), [Role attributes (17)](https://www.postgresql.org/docs/17/role-attributes.html), [Role membership (17)](https://www.postgresql.org/docs/17/role-membership.html)

## PGSQL-PRV-002 — Direct Role Memberships and Grant Options

Retrieve direct role membership edges, grantors and supported membership options.

```sql
SELECT
    'PGSQL-PRV-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    granted.rolname AS "GrantedRole",
    member.rolname AS "MemberRole",
    grantor.rolname AS "GrantorRole",
    m.admin_option AS "AdminOption",
    (pg_catalog.to_jsonb(m) ->> 'inherit_option')::boolean AS "InheritOption",
    (pg_catalog.to_jsonb(m) ->> 'set_option')::boolean AS "SetOption"
FROM pg_catalog.pg_auth_members AS m
JOIN pg_catalog.pg_roles AS granted ON granted.oid = m.roleid
JOIN pg_catalog.pg_roles AS member ON member.oid = m.member
LEFT JOIN pg_catalog.pg_roles AS grantor ON grantor.oid = m.grantor
ORDER BY granted.rolname, member.rolname, grantor.rolname;
```

**Notes:** Instance scope. The member receives membership in the granted role. PostgreSQL 15 lacks per-edge INHERIT and SET options; the query extracts only those two keys from the non-credential pg_auth_members row via to_jsonb, returning SQL NULL when the keys are absent. On 15 use the member role INHERIT attribute and 15 membership semantics. On 16–18 the flags describe each grant, not complete transitive authorization. Multiple grantors can create distinct edges. Implicit membership (e.g. pg_database_owner) and superuser behavior are not captured as ordinary edges. No role changes or grant operations.

**References:** [pg_auth_members (15)](https://www.postgresql.org/docs/15/catalog-pg-auth-members.html), [pg_auth_members (16)](https://www.postgresql.org/docs/16/catalog-pg-auth-members.html), [Role membership (15)](https://www.postgresql.org/docs/15/role-membership.html), [Role membership (17)](https://www.postgresql.org/docs/17/role-membership.html), [JSON functions](https://www.postgresql.org/docs/17/functions-json.html)

## PGSQL-PRV-003 — Reserved PostgreSQL Role Inventory

List roles in the reserved pg_ namespace for version-specific predefined-role review.

```sql
SELECT
    'PGSQL-PRV-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    rolname AS "RoleName",
    rolcanlogin AS "CanLogin",
    rolsuper AS "IsSuperuser"
FROM pg_catalog.pg_roles
WHERE pg_catalog.left(rolname::text, 3) = 'pg_'
ORDER BY rolname;
```

**Notes:** Instance scope. The reserved prefix is an inventory heuristic, not a proof of the exact capabilities of a particular role or vendor build. Review against the documentation for the installed version. Role existence alone does not establish assignment or use. pg_database_owner has implicit database-specific membership.

**References:** [Predefined roles (15)](https://www.postgresql.org/docs/15/predefined-roles.html), [Predefined roles (18)](https://www.postgresql.org/docs/18/predefined-roles.html), [pg_roles](https://www.postgresql.org/docs/17/view-pg-roles.html)

## PGSQL-PRV-004 — Direct Reserved Role Memberships

Identify direct assignments of roles in the reserved pg_ namespace.

```sql
SELECT
    'PGSQL-PRV-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    granted.rolname AS "GrantedRole",
    member.rolname AS "MemberRole",
    grantor.rolname AS "GrantorRole",
    m.admin_option AS "AdminOption",
    (pg_catalog.to_jsonb(m) ->> 'inherit_option')::boolean AS "InheritOption",
    (pg_catalog.to_jsonb(m) ->> 'set_option')::boolean AS "SetOption"
FROM pg_catalog.pg_auth_members AS m
JOIN pg_catalog.pg_roles AS granted ON granted.oid = m.roleid
JOIN pg_catalog.pg_roles AS member ON member.oid = m.member
LEFT JOIN pg_catalog.pg_roles AS grantor ON grantor.oid = m.grantor
WHERE pg_catalog.left(granted.rolname::text, 3) = 'pg_'
ORDER BY granted.rolname, member.rolname, grantor.rolname;
```

**Notes:** Instance scope. A focused subset of PGSQL-PRV-002. Review server-file and server-program roles, broad data access, monitoring and operational roles. Built-in role-to-role assignments are expected. NULL membership options on 15 mean unavailable, not false. Nested memberships, superuser rights and implicit pg_database_owner membership need separate consideration. No files, programs or data are accessed.

**References:** [Predefined roles (15)](https://www.postgresql.org/docs/15/predefined-roles.html), [Predefined roles (18)](https://www.postgresql.org/docs/18/predefined-roles.html), [pg_auth_members (15)](https://www.postgresql.org/docs/15/catalog-pg-auth-members.html), [pg_auth_members (16)](https://www.postgresql.org/docs/16/catalog-pg-auth-members.html)

## PGSQL-PRV-005 — Current Effective Role Attributes

Retrieve special attributes of the role effective in the current assessment session.

```sql
SELECT
    'PGSQL-PRV-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    rolname AS "RoleName",
    rolcanlogin AS "CanLogin",
    rolsuper AS "IsSuperuser",
    rolcreaterole AS "CanCreateRole",
    rolcreatedb AS "CanCreateDatabase",
    rolreplication AS "ReplicationAttribute",
    rolbypassrls AS "BypassesRowSecurity"
FROM pg_catalog.pg_roles
WHERE rolname = CURRENT_USER;
```

**Notes:** Connection scope. Execute as standalone SQL, not from SECURITY DEFINER code. Attributes describe CURRENT_USER, which may differ from SESSION_USER. Ordinary inherited object privileges and roles that might be selected are not enumerated. No role switching is performed.

**References:** [pg_roles](https://www.postgresql.org/docs/17/view-pg-roles.html), [System information functions (17)](https://www.postgresql.org/docs/17/functions-info.html), [Role membership (17)](https://www.postgresql.org/docs/17/role-membership.html)

## PGSQL-PRV-006 — Current Effective Role Predefined Privilege Indicators

Check selected existing predefined roles for membership and immediately usable ordinary privileges in the current effective role context.

```sql
SELECT
    'PGSQL-PRV-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    CURRENT_USER AS "EffectiveRole",
    r.rolname AS "PredefinedRole",
    pg_catalog.pg_has_role(u.oid, r.oid, 'MEMBER') AS "MemberIndicator",
    pg_catalog.pg_has_role(u.oid, r.oid, 'USAGE') AS "UsageIndicator"
FROM pg_catalog.pg_roles AS r
CROSS JOIN pg_catalog.pg_roles AS u
WHERE u.rolname = CURRENT_USER
    AND r.rolname IN (
    'pg_read_server_files', 'pg_write_server_files', 'pg_execute_server_program',
    'pg_read_all_data', 'pg_write_all_data', 'pg_monitor', 'pg_read_all_settings',
    'pg_read_all_stats', 'pg_stat_scan_tables', 'pg_signal_backend', 'pg_checkpoint',
    'pg_create_subscription', 'pg_use_reserved_connections', 'pg_maintain',
    'pg_signal_autovacuum_worker', 'pg_database_owner'
    )
ORDER BY r.rolname;
```

**Notes:** Connection scope. Only listed roles existing on the server are tested. MEMBER means membership/right to SET ROLE on 15, but on 16–18 it does not imply SET or USAGE. USAGE indicates immediately available ordinary privileges, not permission to perform every operation; special role attributes and other prerequisites still matter. Superuser, self and implicit database owner semantics can produce true without explicit grant edges. This is not a test of SESSION_USER’s ability to SET ROLE. No role changes or capability tests.

**References:** [System information functions (15)](https://www.postgresql.org/docs/15/functions-info.html), [System information functions (17)](https://www.postgresql.org/docs/17/functions-info.html), [Predefined roles (15)](https://www.postgresql.org/docs/15/predefined-roles.html), [Predefined roles (18)](https://www.postgresql.org/docs/18/predefined-roles.html)

## PGSQL-PRV-007 — Explicit Configuration Parameter Privileges

Retrieve explicit parameter privilege ACL entries including grantee and grantability, without retrieving configuration values.

```sql
SELECT
    'PGSQL-PRV-007' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    p.parname AS "ParameterName",
    a.grantee AS "GranteeOid",
    CASE WHEN a.grantee = 0 THEN 'PUBLIC' ELSE r.rolname::text END AS "GranteeRole",
    g.rolname AS "GrantorRole",
    a.privilege_type AS "PrivilegeType",
    a.is_grantable AS "IsGrantable"
FROM pg_catalog.pg_parameter_acl AS p
CROSS JOIN LATERAL pg_catalog.aclexplode(p.paracl) AS a
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = a.grantee
LEFT JOIN pg_catalog.pg_roles AS g ON g.oid = a.grantor
ORDER BY p.parname, a.grantee, a.grantor, a.privilege_type;
```

**Notes:** Instance scope. Available from 15. The catalog records non-default parameter ACLs; empty output is not proof that no role can change settings. SET and ALTER SYSTEM have different implications and actual authority also depends on parameter context, inherited privileges and superuser status. PUBLIC is represented by grantee OID zero. Parameter names are sensitive; no settings or configuration contents are returned. No SET or ALTER SYSTEM is executed.

**References:** [pg_parameter_acl (15)](https://www.postgresql.org/docs/15/catalog-pg-parameter-acl.html), [System information functions (17)](https://www.postgresql.org/docs/17/functions-info.html), [GRANT](https://www.postgresql.org/docs/17/sql-grant.html)

## PGSQL-PRV-008 — Targeted Indirect Role Reachability

Inspect native membership predicates for one explicitly approved pair of existing roles. Replace the illustrative role names using properly escaped SQL literals or client parameters.

```sql
SELECT
    'PGSQL-PRV-008' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    member.rolname AS "MemberRole",
    target.rolname AS "TargetRole",
    pg_catalog.pg_has_role(member.oid, target.oid, 'MEMBER') AS "MemberIndicator",
    pg_catalog.pg_has_role(member.oid, target.oid, 'USAGE') AS "UsageIndicator"
FROM pg_catalog.pg_roles AS member
CROSS JOIN pg_catalog.pg_roles AS target
WHERE member.rolname = 'example_member'
    AND target.rolname = 'example_target';
```

**PostgreSQL 16–18 alternative (same check ID):**

```sql
SELECT
    'PGSQL-PRV-008' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    member.rolname AS "MemberRole",
    target.rolname AS "TargetRole",
    pg_catalog.pg_has_role(member.oid, target.oid, 'MEMBER') AS "MemberIndicator",
    pg_catalog.pg_has_role(member.oid, target.oid, 'USAGE') AS "UsageIndicator",
    pg_catalog.pg_has_role(member.oid, target.oid, 'SET') AS "SetIndicator"
FROM pg_catalog.pg_roles AS member
CROSS JOIN pg_catalog.pg_roles AS target
WHERE member.rolname = 'example_member'
    AND target.rolname = 'example_target';
```

**Notes:** Instance scope. Manual only. First query targets 15; second targets 16–18 and adds SET. MEMBER on 15 denotes membership/right to SET ROLE; on 16–18 it denotes membership regardless of the options. USAGE reports immediate ordinary privileges, not special attributes. SET is a predicate for the supplied member, not necessarily the actual current session authorization. True may reflect superuser, self or implicit membership; pg_database_owner depends on current database. Missing roles return no rows, not false. Do not expand to all role pairs, traverse remote databases, switch roles or perform test operations.

**References:** [System information functions (15)](https://www.postgresql.org/docs/15/functions-info.html), [System information functions (17)](https://www.postgresql.org/docs/17/functions-info.html), [Role membership (15)](https://www.postgresql.org/docs/15/role-membership.html), [Role membership (17)](https://www.postgresql.org/docs/17/role-membership.html), [SET ROLE](https://www.postgresql.org/docs/17/sql-set-role.html)

## PGSQL-PRV-009 — Administrative Delegation and Inheritance Review

Review administrative delegation and nested membership chains from the collected edges and approved role requirements.

**Notes:** Instance scope. Manual only. Correlate PGSQL-PRV-001/002/004 and targeted PRV-008 predicates. Evaluate paths with version-correct INHERIT and SET semantics, ADMIN OPTION delegation, multiple grantors and CREATEROLE differences between 15 and 16–18. Special attributes are not inherited as ordinary object grants. Do not assume a role is harmless because it lacks LOGIN or because one path blocks SET. Do not change grants, impersonate identities or execute privileged operations. Record incomplete evidence.

**References:** [Role attributes (15)](https://www.postgresql.org/docs/15/role-attributes.html), [Role attributes (17)](https://www.postgresql.org/docs/17/role-attributes.html), [Role membership (15)](https://www.postgresql.org/docs/15/role-membership.html), [Role membership (17)](https://www.postgresql.org/docs/17/role-membership.html), [GRANT](https://www.postgresql.org/docs/17/sql-grant.html)

## PGSQL-PRV-010 — Implicit Database Owner Role Review

Review the implicit membership and authorization implications of pg_database_owner for the current database.

**Notes:** Database scope. Manual only. Use PGSQL-ACC-004 to identify the database owner and PGSQL-PRV-006 for current-role indicators; use later database-specific schema ACL checks for public schema ownership and grants. pg_database_owner has an implicit member that varies by database and is not represented by an ordinary pg_auth_members edge. Existing/upgraded databases may differ from newly initialized defaults. No role change, object access test or other database connection is performed.

**References:** [Predefined roles (15)](https://www.postgresql.org/docs/15/predefined-roles.html), [Predefined roles (18)](https://www.postgresql.org/docs/18/predefined-roles.html), [pg_database](https://www.postgresql.org/docs/17/catalog-pg-database.html)
