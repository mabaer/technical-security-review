# Access Control

[Domain SQL script](../scripts/access-control.sql)

**Scope and prerequisites:** Draft targets PostgreSQL 15–18; native syntax and runtime validation pending. Use an authorized, already established connection in a dedicated trusted client session with a trusted search path (pg_catalog first and no untrusted writable schemas). System catalog objects and built-in functions are schema-qualified where practical. Do not change roles, session authorization, search path, or database as part of these scripts. Connect to the approved database explicitly. Instance checks may disclose cluster-wide metadata; for database-only assessments execute only authorized Database and Connection checks. Do not grant privileges solely to run these checks. Missing rows, NULLs and errors are not evidence of secure settings. Protect output outside the repository. No business data, credentials, configuration changes, external connections or security verdicts are intended. Ordinary query logging and resource consumption may occur. Run standalone statements outside an existing transaction; retain native errors.

## PGSQL-ACL-001 — Selected Database Access Privileges

Retrieve database-level ACL entries and their grant options for the connected database.

```sql
SELECT
    'PGSQL-ACL-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    d.datname AS "DatabaseName", d.oid AS "DatabaseOid",
    pg_catalog.pg_get_userbyid(d.datdba) AS "Owner",
    CASE WHEN d.datacl IS NULL THEN 'built_in_default'
         ELSE 'stored_acl' END AS "AclSource",
    a.grantee AS "GranteeOid",
    CASE WHEN a.grantee = 0 THEN 'PUBLIC'
         ELSE pg_catalog.pg_get_userbyid(a.grantee)::text END AS "Grantee",
    a.grantor AS "GrantorOid",
    pg_catalog.pg_get_userbyid(a.grantor) AS "Grantor",
    a.privilege_type AS "Privilege",
    a.is_grantable AS "Grantable"
FROM pg_catalog.pg_database AS d
LEFT JOIN LATERAL pg_catalog.aclexplode(
    COALESCE(d.datacl, pg_catalog.acldefault('d', d.datdba))
) AS a ON true
WHERE d.datname = pg_catalog.current_database()
ORDER BY a.grantee, a.privilege_type, a.grantor;
```

**Notes:** Database scope. NULL ACL means built-in defaults; a stored ACL is not necessarily a deliberate grant (it may reflect creation-time default privileges). LEFT JOIN preserves objects with no exploded entries; NULL grantee is not PUBLIC (OID 0). Rows are direct ACL evidence, not effective access; ownership, membership, predefined roles, superuser status and other privilege layers also matter. CONNECT grants do not establish HBA access; CREATE and TEMPORARY deserve separate review.

**References:** [ddl-priv](https://www.postgresql.org/docs/17/ddl-priv.html), [functions-info](https://www.postgresql.org/docs/17/functions-info.html), [catalog-pg-database](https://www.postgresql.org/docs/17/catalog-pg-database.html)

## PGSQL-ACL-002 — Schema Access Privileges

Inspect schema ACLs, including PUBLIC USAGE and CREATE on the public schema.

```sql
SELECT
    'PGSQL-ACL-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName", n.oid AS "SchemaOid",
    pg_catalog.pg_get_userbyid(n.nspowner) AS "Owner",
    CASE WHEN n.nspacl IS NULL THEN 'built_in_default'
         ELSE 'stored_acl' END AS "AclSource",
    a.grantee AS "GranteeOid",
    CASE WHEN a.grantee = 0 THEN 'PUBLIC'
         ELSE pg_catalog.pg_get_userbyid(a.grantee)::text END AS "Grantee",
    a.grantor AS "GrantorOid",
    pg_catalog.pg_get_userbyid(a.grantor) AS "Grantor",
    a.privilege_type AS "Privilege",
    a.is_grantable AS "Grantable"
FROM pg_catalog.pg_namespace AS n
LEFT JOIN LATERAL pg_catalog.aclexplode(
    COALESCE(n.nspacl, pg_catalog.acldefault('n', n.nspowner))
) AS a ON true
WHERE n.nspname <> 'information_schema'
  AND pg_catalog.left(n.nspname::text, 3) <> 'pg_'
ORDER BY n.nspname, a.grantee, a.privilege_type, a.grantor;
```

**Notes:** Database scope. NULL ACL means built-in defaults; a stored ACL is not necessarily a deliberate grant (it may reflect creation-time default privileges). LEFT JOIN preserves objects with no exploded entries; NULL grantee is not PUBLIC (OID 0). Rows are direct ACL evidence, not effective access; ownership, membership, predefined roles, superuser status and other privilege layers also matter. Non-system namespace filter excludes information_schema and names beginning pg_ (including temporary schemas); this is a deliberate coverage limit, not a finding about excluded objects. Extension objects in other schemas remain included. PUBLIC CREATE on public depends on database creation and upgrade history. Evaluate schema writability with PGSQL-CFG-003; do not infer safety from server version.

**References:** [ddl-priv](https://www.postgresql.org/docs/17/ddl-priv.html), [functions-info](https://www.postgresql.org/docs/17/functions-info.html), [catalog-pg-namespace](https://www.postgresql.org/docs/17/catalog-pg-namespace.html), [ddl-schemas](https://www.postgresql.org/docs/17/ddl-schemas.html)

## PGSQL-ACL-003 — Table and View Access Privileges

Retrieve table-like object ACLs and owners without reading any relation contents.

```sql
SELECT
    'PGSQL-ACL-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName", c.relname AS "ObjectName",
    c.oid AS "ObjectOid", c.relkind AS "ObjectKind",
    pg_catalog.pg_get_userbyid(c.relowner) AS "Owner",
    CASE WHEN c.relacl IS NULL THEN 'built_in_default'
         ELSE 'stored_acl' END AS "AclSource",
    a.grantee AS "GranteeOid",
    CASE WHEN a.grantee = 0 THEN 'PUBLIC'
         ELSE pg_catalog.pg_get_userbyid(a.grantee)::text END AS "Grantee",
    a.grantor AS "GrantorOid",
    pg_catalog.pg_get_userbyid(a.grantor) AS "Grantor",
    a.privilege_type AS "Privilege",
    a.is_grantable AS "Grantable"
FROM pg_catalog.pg_class AS c
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
LEFT JOIN LATERAL pg_catalog.aclexplode(
    COALESCE(c.relacl, pg_catalog.acldefault('r', c.relowner))
) AS a ON true
WHERE c.relkind IN ('r', 'p', 'v', 'm', 'f')
  AND n.nspname <> 'information_schema'
  AND pg_catalog.left(n.nspname::text, 3) <> 'pg_'
ORDER BY n.nspname, c.relname, a.grantee, a.privilege_type, a.grantor;
```

**Notes:** Database scope. NULL ACL means built-in defaults; a stored ACL is not necessarily a deliberate grant (it may reflect creation-time default privileges). LEFT JOIN preserves objects with no exploded entries; NULL grantee is not PUBLIC (OID 0). Rows are direct ACL evidence, not effective access; ownership, membership, predefined roles, superuser status and other privilege layers also matter. Non-system namespace filter excludes information_schema and names beginning pg_ (including temporary schemas); this is a deliberate coverage limit, not a finding about excluded objects. Extension objects in other schemas remain included. Includes ordinary and partitioned tables, views, materialized views and foreign tables. Does not access foreign tables or remote servers. Large catalogs can produce many rows; run independently within an approved resource budget.

**References:** [ddl-priv](https://www.postgresql.org/docs/17/ddl-priv.html), [functions-info](https://www.postgresql.org/docs/17/functions-info.html), [catalog-pg-class](https://www.postgresql.org/docs/17/catalog-pg-class.html)

## PGSQL-ACL-004 — Sequence Access Privileges

Review sequence owners and privileges separately from table privileges.

```sql
SELECT
    'PGSQL-ACL-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName", c.relname AS "SequenceName",
    c.oid AS "SequenceOid",
    pg_catalog.pg_get_userbyid(c.relowner) AS "Owner",
    CASE WHEN c.relacl IS NULL THEN 'built_in_default'
         ELSE 'stored_acl' END AS "AclSource",
    a.grantee AS "GranteeOid",
    CASE WHEN a.grantee = 0 THEN 'PUBLIC'
         ELSE pg_catalog.pg_get_userbyid(a.grantee)::text END AS "Grantee",
    a.grantor AS "GrantorOid",
    pg_catalog.pg_get_userbyid(a.grantor) AS "Grantor",
    a.privilege_type AS "Privilege",
    a.is_grantable AS "Grantable"
FROM pg_catalog.pg_class AS c
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
LEFT JOIN LATERAL pg_catalog.aclexplode(
    COALESCE(c.relacl, pg_catalog.acldefault('s', c.relowner))
) AS a ON true
WHERE c.relkind = 'S'
  AND n.nspname <> 'information_schema'
  AND pg_catalog.left(n.nspname::text, 3) <> 'pg_'
ORDER BY n.nspname, c.relname, a.grantee, a.privilege_type, a.grantor;
```

**Notes:** Database scope. NULL ACL means built-in defaults; a stored ACL is not necessarily a deliberate grant (it may reflect creation-time default privileges). LEFT JOIN preserves objects with no exploded entries; NULL grantee is not PUBLIC (OID 0). Rows are direct ACL evidence, not effective access; ownership, membership, predefined roles, superuser status and other privilege layers also matter. Non-system namespace filter excludes information_schema and names beginning pg_ (including temporary schemas); this is a deliberate coverage limit, not a finding about excluded objects. Extension objects in other schemas remain included. No sequence values are read or advanced.

**References:** [ddl-priv](https://www.postgresql.org/docs/17/ddl-priv.html), [functions-info](https://www.postgresql.org/docs/17/functions-info.html), [catalog-pg-class](https://www.postgresql.org/docs/17/catalog-pg-class.html)

## PGSQL-ACL-005 — Routine Execution Privileges

Inspect routine ACLs, including default PUBLIC EXECUTE grants.

```sql
SELECT
    'PGSQL-ACL-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName", p.proname AS "RoutineName",
    p.oid AS "RoutineOid", p.prokind AS "RoutineKind",
    pg_catalog.pg_get_userbyid(p.proowner) AS "Owner",
    CASE WHEN p.proacl IS NULL THEN 'built_in_default'
         ELSE 'stored_acl' END AS "AclSource",
    a.grantee AS "GranteeOid",
    CASE WHEN a.grantee = 0 THEN 'PUBLIC'
         ELSE pg_catalog.pg_get_userbyid(a.grantee)::text END AS "Grantee",
    a.grantor AS "GrantorOid",
    pg_catalog.pg_get_userbyid(a.grantor) AS "Grantor",
    a.privilege_type AS "Privilege",
    a.is_grantable AS "Grantable"
FROM pg_catalog.pg_proc AS p
JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
LEFT JOIN LATERAL pg_catalog.aclexplode(
    COALESCE(p.proacl, pg_catalog.acldefault('f', p.proowner))
) AS a ON true
WHERE n.nspname <> 'information_schema'
  AND pg_catalog.left(n.nspname::text, 3) <> 'pg_'
ORDER BY n.nspname, p.proname, p.oid, a.grantee, a.privilege_type, a.grantor;
```

**Notes:** Database scope. NULL ACL means built-in defaults; a stored ACL is not necessarily a deliberate grant (it may reflect creation-time default privileges). LEFT JOIN preserves objects with no exploded entries; NULL grantee is not PUBLIC (OID 0). Rows are direct ACL evidence, not effective access; ownership, membership, predefined roles, superuser status and other privilege layers also matter. Non-system namespace filter excludes information_schema and names beginning pg_ (including temporary schemas); this is a deliberate coverage limit, not a finding about excluded objects. Extension objects in other schemas remain included. OID distinguishes overloaded routines within this database snapshot. No routine bodies, defaults, arguments or calls are retrieved. Large catalogs can produce many rows.

**References:** [catalog-pg-proc](https://www.postgresql.org/docs/17/catalog-pg-proc.html), [sql-createfunction](https://www.postgresql.org/docs/17/sql-createfunction.html), [ddl-priv](https://www.postgresql.org/docs/17/ddl-priv.html), [ddl-priv](https://www.postgresql.org/docs/17/ddl-priv.html), [functions-info](https://www.postgresql.org/docs/17/functions-info.html)

## PGSQL-ACL-006 — Configured Default Privilege Entries

Inspect altered default privileges for future objects.

```sql
SELECT
    'PGSQL-ACL-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    pg_catalog.pg_get_userbyid(d.defaclrole) AS "CreatingRole",
    d.defaclnamespace AS "SchemaOid",
    n.nspname AS "SchemaName",
    d.defaclobjtype AS "ObjectType",
    a.grantee AS "GranteeOid",
    CASE WHEN a.grantee = 0 THEN 'PUBLIC'
         ELSE pg_catalog.pg_get_userbyid(a.grantee)::text END AS "Grantee",
    a.grantor AS "GrantorOid",
    pg_catalog.pg_get_userbyid(a.grantor) AS "Grantor",
    a.privilege_type AS "Privilege",
    a.is_grantable AS "Grantable"
FROM pg_catalog.pg_default_acl AS d
LEFT JOIN pg_catalog.pg_namespace AS n ON n.oid = d.defaclnamespace
LEFT JOIN LATERAL pg_catalog.aclexplode(d.defaclacl) AS a ON true
WHERE d.defaclnamespace = 0 OR (
    n.nspname <> 'information_schema'
  AND pg_catalog.left(n.nspname::text, 3) <> 'pg_'
)
ORDER BY d.defaclrole, d.defaclnamespace, d.defaclobjtype,
         a.grantee, a.privilege_type, a.grantor;
```

**Notes:** Database scope. Schema OID zero denotes global defaults within this database; schema-specific entries add to global defaults. Missing rows do not mean no default grants; built-in defaults may apply. Entries affect future objects, not existing objects. A stored empty ACL remains visible through the LEFT JOIN. Non-system namespace filter excludes information_schema and names beginning pg_ (including temporary schemas); this is a deliberate coverage limit, not a finding about excluded objects. Extension objects in other schemas remain included.

**References:** [catalog-pg-default-acl](https://www.postgresql.org/docs/17/catalog-pg-default-acl.html), [sql-alterdefaultprivileges](https://www.postgresql.org/docs/17/sql-alterdefaultprivileges.html), [functions-info](https://www.postgresql.org/docs/17/functions-info.html)

## PGSQL-ACL-007 — Row-Level Security Table Configuration

Inventory ordinary and partitioned tables and their RLS flags.

```sql
SELECT
    'PGSQL-ACL-007' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName",
    c.relname AS "TableName",
    c.oid AS "TableOid",
    c.relkind AS "RelationKind",
    pg_catalog.pg_get_userbyid(c.relowner) AS "Owner",
    c.relrowsecurity AS "RlsEnabled",
    c.relforcerowsecurity AS "RlsForced"
FROM pg_catalog.pg_class AS c
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
WHERE c.relkind IN ('r', 'p')
  AND n.nspname <> 'information_schema'
  AND pg_catalog.left(n.nspname::text, 3) <> 'pg_'
ORDER BY n.nspname, c.relname;
```

**Notes:** Database scope. RLS is not required for every table. Enabled RLS with no applicable policy uses default deny for subject roles. Owners normally bypass RLS unless FORCE applies; superusers and BYPASSRLS roles bypass it. Policies on partitioned parents and direct partition access require contextual review. Non-system namespace filter excludes information_schema and names beginning pg_ (including temporary schemas); this is a deliberate coverage limit, not a finding about excluded objects. Extension objects in other schemas remain included.

**References:** [ddl-rowsecurity](https://www.postgresql.org/docs/17/ddl-rowsecurity.html), [catalog-pg-policy](https://www.postgresql.org/docs/17/catalog-pg-policy.html), [catalog-pg-class](https://www.postgresql.org/docs/17/catalog-pg-class.html)

## PGSQL-ACL-008 — Row-Level Security Policy Metadata

Inspect policy names, commands, role assignments and permissive/restrictive modes without policy expressions.

```sql
SELECT
    'PGSQL-ACL-008' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName",
    c.relname AS "TableName",
    c.oid AS "TableOid",
    p.polname AS "PolicyName",
    p.polcmd AS "CommandCode",
    p.polpermissive AS "Permissive",
    r.role_oid AS "PolicyRoleOid",
    CASE WHEN r.role_oid = 0 THEN 'PUBLIC'
         ELSE pg_catalog.pg_get_userbyid(r.role_oid)::text END AS "PolicyRole",
    (p.polqual IS NOT NULL) AS "HasUsingExpression",
    (p.polwithcheck IS NOT NULL) AS "HasWithCheckExpression"
FROM pg_catalog.pg_policy AS p
JOIN pg_catalog.pg_class AS c ON c.oid = p.polrelid
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
CROSS JOIN LATERAL pg_catalog.unnest(p.polroles) AS r(role_oid)
WHERE n.nspname <> 'information_schema'
  AND pg_catalog.left(n.nspname::text, 3) <> 'pg_'
ORDER BY n.nspname, c.relname, p.polname, r.role_oid;
```

**Notes:** Database scope. Command codes: * all, r SELECT, a INSERT, w UPDATE, d DELETE. A policy can exist while RLS is disabled. Presence flags do not expose expressions or prove enforcement. Permissive policies combine with OR and restrictive policies with AND; at least one applicable permissive policy is necessary. A missing WITH CHECK can inherit USING depending on policy type. Non-system namespace filter excludes information_schema and names beginning pg_ (including temporary schemas); this is a deliberate coverage limit, not a finding about excluded objects. Extension objects in other schemas remain included.

**References:** [ddl-rowsecurity](https://www.postgresql.org/docs/17/ddl-rowsecurity.html), [catalog-pg-policy](https://www.postgresql.org/docs/17/catalog-pg-policy.html), [catalog-pg-class](https://www.postgresql.org/docs/17/catalog-pg-class.html)

## PGSQL-ACL-009 — Security Definer Routine Inventory

Identify security-definer routines and whether a routine-local search_path setting exists.

```sql
SELECT
    'PGSQL-ACL-009' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName",
    p.proname AS "RoutineName",
    p.oid AS "RoutineOid",
    p.prokind AS "RoutineKind",
    pg_catalog.pg_get_userbyid(p.proowner) AS "Owner",
    EXISTS (
        SELECT 1 FROM pg_catalog.unnest(p.proconfig) AS cfg(entry)
        WHERE pg_catalog.split_part(cfg.entry, '=', 1) = 'search_path'
    ) AS "HasRoutineSearchPath"
FROM pg_catalog.pg_proc AS p
JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
WHERE p.prosecdef
  AND n.nspname <> 'information_schema'
  AND pg_catalog.left(n.nspname::text, 3) <> 'pg_'
ORDER BY n.nspname, p.proname, p.oid;
```

**Notes:** Database scope. SECURITY DEFINER uses the owner authorization context. A local search_path setting is not proof of a safe path. Correlate with schema CREATE permissions and routine ACLs; pg_temp requires special care. Only the presence of the setting is returned, not configuration values, routine source or argument defaults. Non-system namespace filter excludes information_schema and names beginning pg_ (including temporary schemas); this is a deliberate coverage limit, not a finding about excluded objects. Extension objects in other schemas remain included.

**References:** [catalog-pg-proc](https://www.postgresql.org/docs/17/catalog-pg-proc.html), [sql-createfunction](https://www.postgresql.org/docs/17/sql-createfunction.html), [ddl-priv](https://www.postgresql.org/docs/17/ddl-priv.html)

## PGSQL-ACL-010 — View Security Options

Review security_invoker and security_barrier flags on ordinary views.

```sql
SELECT
    'PGSQL-ACL-010' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName",
    c.relname AS "ViewName",
    c.oid AS "ViewOid",
    pg_catalog.pg_get_userbyid(c.relowner) AS "Owner",
    COALESCE((SELECT opt.option_value::boolean
              FROM pg_catalog.pg_options_to_table(c.reloptions) AS opt
              WHERE opt.option_name = 'security_invoker'), false) AS "SecurityInvoker",
    COALESCE((SELECT opt.option_value::boolean
              FROM pg_catalog.pg_options_to_table(c.reloptions) AS opt
              WHERE opt.option_name = 'security_barrier'), false) AS "SecurityBarrier"
FROM pg_catalog.pg_class AS c
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
WHERE c.relkind = 'v'
  AND n.nspname <> 'information_schema'
  AND pg_catalog.left(n.nspname::text, 3) <> 'pg_'
ORDER BY n.nspname, c.relname;
```

**Notes:** Database scope. Both options default to false; security_invoker is supported throughout the 15–18 baseline. Invoker views change underlying relation permission and RLS context; security_barrier concerns predicate evaluation and is not equivalent to invoker security. Functions used in views have their own security semantics. No view is executed or definition retrieved. Non-system namespace filter excludes information_schema and names beginning pg_ (including temporary schemas); this is a deliberate coverage limit, not a finding about excluded objects. Extension objects in other schemas remain included.

**References:** [sql-createview](https://www.postgresql.org/docs/17/sql-createview.html), [catalog-pg-class](https://www.postgresql.org/docs/17/catalog-pg-class.html), [functions-info](https://www.postgresql.org/docs/17/functions-info.html)

## PGSQL-ACL-011 — Explicit Column Privileges

Review explicitly stored column ACLs for one authorized relation. Replace the illustrative OID with its exact catalog OID.

```sql
SELECT
    'PGSQL-ACL-011' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName",
    c.relname AS "ObjectName",
    c.oid AS "ObjectOid",
    col.attname AS "ColumnName",
    a.grantee AS "GranteeOid",
    CASE WHEN a.grantee = 0 THEN 'PUBLIC'
         ELSE pg_catalog.pg_get_userbyid(a.grantee)::text END AS "Grantee",
    a.grantor AS "GrantorOid",
    pg_catalog.pg_get_userbyid(a.grantor) AS "Grantor",
    a.privilege_type AS "Privilege",
    a.is_grantable AS "Grantable"
FROM pg_catalog.pg_attribute AS col
JOIN pg_catalog.pg_class AS c ON c.oid = col.attrelid
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
CROSS JOIN LATERAL pg_catalog.aclexplode(col.attacl) AS a
WHERE c.oid = 0::oid
  AND c.relkind IN ('r', 'p', 'v', 'm', 'f')
  AND col.attnum > 0 AND NOT col.attisdropped
ORDER BY col.attnum, a.grantee, a.privilege_type, a.grantor;
```

**Notes:** Database scope. Manual only: replace 0 (non-object sentinel) with an approved relation OID in this database; confirm name and OID immediately beforehand. Does not include table-level privileges or effective rights. No column data is read. Targeted to avoid broad column catalog expansion.

**References:** [ddl-priv](https://www.postgresql.org/docs/17/ddl-priv.html), [functions-info](https://www.postgresql.org/docs/17/functions-info.html), [catalog-pg-attribute](https://www.postgresql.org/docs/17/catalog-pg-attribute.html)

## PGSQL-ACL-012 — Targeted Definer Search Path Review

Retrieve only the routine-local search_path value for an approved security-definer routine OID.

```sql
SELECT
    'PGSQL-ACL-012' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName",
    p.proname AS "RoutineName",
    p.oid AS "RoutineOid",
    pg_catalog.substr(cfg.entry, pg_catalog.length('search_path=') + 1) AS "RoutineSearchPath"
FROM pg_catalog.pg_proc AS p
JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
CROSS JOIN LATERAL pg_catalog.unnest(p.proconfig) AS cfg(entry)
WHERE p.oid = 0::oid AND p.prosecdef
  AND pg_catalog.split_part(cfg.entry, '=', 1) = 'search_path';
```

**Notes:** Database scope. Manual only: replace 0 with the approved OID; confirm identity first. Review schema writability, explicit trusted schema order and pg_temp placement. No setting means caller-dependent resolution may apply. Path text may disclose internal names; do not return full proconfig or routine source. No routine execution.

**References:** [catalog-pg-proc](https://www.postgresql.org/docs/17/catalog-pg-proc.html), [sql-createfunction](https://www.postgresql.org/docs/17/sql-createfunction.html), [ddl-priv](https://www.postgresql.org/docs/17/ddl-priv.html)

## PGSQL-ACL-013 — Targeted Current Role Relation Privileges

Evaluate current-role permission indicators for a specific authorized table-like object.

```sql
SELECT
    'PGSQL-ACL-013' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName",
    c.relname AS "ObjectName",
    c.oid AS "ObjectOid",
    CURRENT_USER AS "EffectiveRole",
    pg_catalog.has_schema_privilege(n.oid, 'USAGE') AS "SchemaUsage",
    pg_catalog.has_table_privilege(c.oid, 'SELECT') AS "TableSelect",
    pg_catalog.has_table_privilege(c.oid, 'INSERT') AS "TableInsert",
    pg_catalog.has_table_privilege(c.oid, 'UPDATE') AS "TableUpdate",
    pg_catalog.has_table_privilege(c.oid, 'DELETE') AS "TableDelete",
    pg_catalog.has_any_column_privilege(c.oid, 'SELECT') AS "AnyColumnSelect"
FROM pg_catalog.pg_class AS c
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
WHERE c.oid = 0::oid AND c.relkind IN ('r', 'p', 'v', 'm', 'f');
```

**Notes:** Database scope. Manual only: replace 0 with an approved relation OID. Functions evaluate catalog privileges without accessing business data. Results are not a guarantee of query success, row visibility or foreign-server access. No role changes, impersonation or object execution.

**References:** [ddl-priv](https://www.postgresql.org/docs/17/ddl-priv.html), [functions-info](https://www.postgresql.org/docs/17/functions-info.html), [ddl-rowsecurity](https://www.postgresql.org/docs/17/ddl-rowsecurity.html), [catalog-pg-policy](https://www.postgresql.org/docs/17/catalog-pg-policy.html), [catalog-pg-class](https://www.postgresql.org/docs/17/catalog-pg-class.html)

## PGSQL-ACL-014 — Row-Level Security Policy Effectiveness Review

Correlate table flags, policy assignments, role attributes, memberships and existing approved application authorization evidence.

**Notes:** Database scope. Manual only: use PGSQL-ACL-007/008 and PGSQL-PRV-001/002/005. Review intended tenant boundaries, permissive/restrictive composition, owner and BYPASSRLS exceptions, partition access, and policy logic using separately approved design or code evidence. Do not query business rows, retrieve raw policy expressions as part of this collection, change policies or impersonate roles. Record unverified behavior as such.

**References:** [ddl-rowsecurity](https://www.postgresql.org/docs/17/ddl-rowsecurity.html), [catalog-pg-policy](https://www.postgresql.org/docs/17/catalog-pg-policy.html), [catalog-pg-class](https://www.postgresql.org/docs/17/catalog-pg-class.html)

## PGSQL-ACL-015 — Stored Object Authorization and Excluded Namespace Review

Review definer ownership, execution rights, view semantics and excluded namespaces using approved metadata and existing design evidence.

**Notes:** Database scope. Manual only: correlate PGSQL-ACL-002/005/009/010/012 and PGSQL-CFG-003. Include system or extension namespaces only if explicitly in scope; use targeted catalog queries with named approved objects. Review trusted schema resolution, routine ownership, PUBLIC execute and unintended privilege delegation. No routine bodies, view definitions, arbitrary configuration values or execution are requested. Other object classes (types, languages, large objects and foreign servers) are not comprehensively covered here.

**References:** [catalog-pg-proc](https://www.postgresql.org/docs/17/catalog-pg-proc.html), [sql-createfunction](https://www.postgresql.org/docs/17/sql-createfunction.html), [ddl-priv](https://www.postgresql.org/docs/17/ddl-priv.html), [sql-createview](https://www.postgresql.org/docs/17/sql-createview.html), [ddl-schemas](https://www.postgresql.org/docs/17/ddl-schemas.html)
