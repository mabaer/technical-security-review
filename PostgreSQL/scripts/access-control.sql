-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | Access Control
-- Draft targets PostgreSQL 15–18 (not runtime-tested).
-- Use an authorized existing connection and trusted search path.
-- Execute only authorized statements; no implicit database or role switching.
-- Independent SELECT statements; native errors remain visible.
-- Manual-only checks are documented in ../checks/access-control.md.

-- PGSQL-ACL-001 | Selected Database Access Privileges | Scope: Database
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

-- PGSQL-ACL-002 | Schema Access Privileges | Scope: Database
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

-- PGSQL-ACL-003 | Table and View Access Privileges | Scope: Database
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

-- PGSQL-ACL-004 | Sequence Access Privileges | Scope: Database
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

-- PGSQL-ACL-005 | Routine Execution Privileges | Scope: Database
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

-- PGSQL-ACL-006 | Configured Default Privilege Entries | Scope: Database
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

-- PGSQL-ACL-007 | Row-Level Security Table Configuration | Scope: Database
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

-- PGSQL-ACL-008 | Row-Level Security Policy Metadata | Scope: Database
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

-- PGSQL-ACL-009 | Security Definer Routine Inventory | Scope: Database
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

-- PGSQL-ACL-010 | View Security Options | Scope: Database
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
