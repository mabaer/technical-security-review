-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | Privilege Management
-- Draft targets PostgreSQL 15–18 (not runtime-tested).
-- Use an authorized existing connection and trusted search path.
-- Includes instance-wide checks; execute only authorized statements.
-- Independent SELECT statements; no implicit database or role switching.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/privilege-management.md.

-- PGSQL-PRV-001 | Privileged Role Attributes | Scope: Instance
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

-- PGSQL-PRV-002 | Direct Role Memberships and Grant Options | Scope: Instance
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

-- PGSQL-PRV-003 | Reserved PostgreSQL Role Inventory | Scope: Instance
SELECT
    'PGSQL-PRV-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    rolname AS "RoleName",
    rolcanlogin AS "CanLogin",
    rolsuper AS "IsSuperuser"
FROM pg_catalog.pg_roles
WHERE pg_catalog.left(rolname::text, 3) = 'pg_'
ORDER BY rolname;

-- PGSQL-PRV-004 | Direct Reserved Role Memberships | Scope: Instance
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

-- PGSQL-PRV-005 | Current Effective Role Attributes | Scope: Connection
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

-- PGSQL-PRV-006 | Current Effective Role Predefined Privilege Indicators | Scope: Connection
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

-- PGSQL-PRV-007 | Explicit Configuration Parameter Privileges | Scope: Instance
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
