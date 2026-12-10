# Password Policy

[Domain SQL script](../scripts/password-policy.sql)

**Scope and prerequisites:** Draft targets PostgreSQL 15–18; native syntax and runtime validation pending. Use an authorized, already established connection in a dedicated trusted client session with a trusted search path (pg_catalog first and no untrusted writable schemas). System catalog objects and built-in functions are schema-qualified where practical. Do not change roles, session authorization, search path, or database as part of these scripts. Connect to the approved database explicitly. Instance checks may disclose cluster-wide metadata; for database-only assessments execute only authorized Database and Connection checks. Do not grant privileges solely to run these checks. Missing rows, NULLs and errors are not evidence of secure settings. Protect output outside the repository. No business data, credentials, configuration changes, external connections or security verdicts are intended. Ordinary query logging and resource consumption may occur. Run standalone statements outside an existing transaction; retain native errors.

## PGSQL-PWD-001 — Effective Password Verifier Defaults

Retrieve password verifier generation defaults and the SCRAM iteration setting where available.

```sql
SELECT
    'PGSQL-PWD-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN ('password_encryption', 'scram_iterations')
ORDER BY name;
```

**Notes:** Connection scope. Values apply when generating new verifiers in the relevant session, not to existing stored verifiers. Pre-encoded verifiers may be stored as supplied. scram_iterations is available from PostgreSQL 16; existing SCRAM verifiers retain their original iteration count. HBA md5 can negotiate SCRAM when the role already has a SCRAM verifier. MD5 password support is deprecated in PostgreSQL 18. No stored verifier is read.

**References:** [Connections and authentication](https://www.postgresql.org/docs/17/runtime-config-connection.html), [Password authentication (17)](https://www.postgresql.org/docs/17/auth-password.html), [Password authentication (18)](https://www.postgresql.org/docs/18/auth-password.html), [CREATE ROLE](https://www.postgresql.org/docs/17/sql-createrole.html), [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html)

## PGSQL-PWD-002 — Login Role Password Expiration Metadata

Review password expiration timestamps for roles that have the LOGIN attribute, without accessing password-bearing catalogs.

```sql
SELECT
    'PGSQL-PWD-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    rolname AS "RoleName",
    rolvaliduntil AS "PasswordValidUntil",
    CASE
        WHEN rolvaliduntil IS NULL THEN 'no_expiry_timestamp'
        WHEN rolvaliduntil = 'infinity'::timestamptz THEN 'no_finite_expiry'
        WHEN rolvaliduntil <= pg_catalog.statement_timestamp() THEN 'expiry_reached'
        ELSE 'future_expiry'
    END AS "ExpiryTimestampState"
FROM pg_catalog.pg_roles
WHERE rolcanlogin
ORDER BY rolname;
```

**Notes:** Instance scope. pg_roles is a publicly readable view, but identities remain sensitive. The timestamp is returned as timestamptz (client presentation may use session time zone); preserve NULL and infinity. VALID UNTIL applies to password authentication, not the role itself or non-password authentication. This does not establish whether a password exists, its age, verifier format, or whether the role can actually authenticate. The state is timestamp evidence only, not a security verdict.

**References:** [pg_roles](https://www.postgresql.org/docs/17/view-pg-roles.html), [CREATE ROLE](https://www.postgresql.org/docs/17/sql-createrole.html)

## PGSQL-PWD-003 — Optional Passwordcheck Minimum Length Setting

Retrieve the visible optional passwordcheck minimum length setting when provided by the installed version.

```sql
SELECT
    'PGSQL-PWD-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN ('passwordcheck.min_password_length')
ORDER BY name;
```

**Notes:** Connection scope. The standard parameter was introduced in PostgreSQL 18 and measures bytes, not characters. Missing rows on older versions or without the module are expected; configured custom parameters do not prove a module is loaded. Pre-encoded verifiers are not subject to the same minimum-length check. No password is set or tested.

**References:** [passwordcheck (17)](https://www.postgresql.org/docs/17/passwordcheck.html), [passwordcheck (18)](https://www.postgresql.org/docs/18/passwordcheck.html), [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html)

## PGSQL-PWD-004 — Password Policy Configuration Overrides

Review selected password-policy-related database and role startup defaults, including cluster-wide role defaults.

```sql
SELECT
    'PGSQL-PWD-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    CASE WHEN s.setdatabase = 0 THEN '[all databases]'
        ELSE d.datname::text END AS "DatabaseName",
    CASE WHEN s.setrole = 0 THEN '[all roles]'
        ELSE r.rolname::text END AS "RoleName",
    pg_catalog.split_part(v.entry, '=', 1) AS "SettingName",
    pg_catalog.substr(v.entry, pg_catalog.strpos(v.entry, '=') + 1) AS "ConfiguredValue"
FROM pg_catalog.pg_db_role_setting AS s
LEFT JOIN pg_catalog.pg_database AS d ON d.oid = s.setdatabase
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = s.setrole
CROSS JOIN LATERAL pg_catalog.unnest(s.setconfig) AS v(entry)
WHERE pg_catalog.split_part(v.entry, '=', 1) IN (
    'password_encryption', 'scram_iterations', 'passwordcheck.min_password_length'
)
ORDER BY "DatabaseName", "RoleName", "SettingName";
```

**Notes:** Instance scope. Manual only; includes all database and role combinations visible to the current identity. Not for database-only assessments. Startup defaults are not necessarily effective in a particular session. Some parameters cannot be set by ordinary roles or on older versions; entries alone do not prove enforcement. Do not return complete setconfig arrays. Treat output as sensitive.

**References:** [pg_db_role_setting](https://www.postgresql.org/docs/17/catalog-pg-db-role-setting.html), [Setting parameters](https://www.postgresql.org/docs/17/config-setting.html), [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html)

## PGSQL-PWD-005 — Password Strength Module Review

Review whether the optional passwordcheck module or a vendor-specific password policy mechanism is actually deployed.

**Notes:** Instance scope. Manual only. Use PGSQL-CFG-009 in its approved scope to review preload configuration; correlate with approved deployment/build evidence. The supplied passwordcheck module is a preload library, not necessarily a pg_extension row. The stock PostgreSQL 15–17 module has simple built-in checks; PostgreSQL 18 adds a configurable minimum length. Customized builds and pre-encoded verifier handling can differ. Do not load modules, restart the server, create test users, set passwords or retrieve verifier values.

**References:** [passwordcheck (17)](https://www.postgresql.org/docs/17/passwordcheck.html), [passwordcheck (18)](https://www.postgresql.org/docs/18/passwordcheck.html), [Client connection defaults](https://www.postgresql.org/docs/17/runtime-config-client.html)

## PGSQL-PWD-006 — Password Lifecycle and Reuse Policy Review

Review existing evidence for password age, rotation, history and reuse controls.

**Notes:** Instance scope. Manual only. Core PostgreSQL does not provide a general native password history/reuse policy, automatic maximum-age policy or password-last-set timestamp equivalent to the account lifecycle metadata in some other database engines. Review external identity policies, approved management workflows or vendor-specific controls; use PWD-002 for configured password expiry metadata. Do not infer password age from catalog transaction metadata. Do not inspect pg_authid, role dumps, password history stores or credentials. Record gaps and applicability rather than assigning automatic verdicts.

**References:** [CREATE ROLE](https://www.postgresql.org/docs/17/sql-createrole.html), [pg_roles](https://www.postgresql.org/docs/17/view-pg-roles.html), [Password authentication (17)](https://www.postgresql.org/docs/17/auth-password.html), [passwordcheck (18)](https://www.postgresql.org/docs/18/passwordcheck.html)

## PGSQL-PWD-007 — Failed Login and Lockout Policy Review

Review existing evidence for failed-login monitoring, rate limiting, lockout and external authentication policy.

**Notes:** Instance scope. Manual only. Core PostgreSQL does not expose a general native per-role failed-login lockout threshold or counter comparable to MSSQL. The LOGIN attribute and password expiry are different from failure-triggered locking. auth_delay is an optional failure delay rather than a lockout. Review approved external identity, proxy, vendor or monitoring evidence and applicable HBA methods; use AUTH-004 for the delay setting. Do not generate failed logins, attempt passwords, activate accounts or export authentication logs.

**References:** [CREATE ROLE](https://www.postgresql.org/docs/17/sql-createrole.html), [auth_delay](https://www.postgresql.org/docs/17/auth-delay.html), [Authentication methods](https://www.postgresql.org/docs/17/auth-methods.html)
