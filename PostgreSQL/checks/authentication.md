# Authentication

[Domain SQL script](../scripts/authentication.sql)

**Scope and prerequisites:** Draft targets PostgreSQL 15–18; native syntax and runtime validation pending. Use an authorized, already established connection in a dedicated trusted client session with a trusted search path (pg_catalog first and no untrusted writable schemas). System catalog objects and built-in functions are schema-qualified where practical. Do not change roles, session authorization, search path, or database as part of these scripts. Connect to the approved database explicitly. Instance checks may disclose cluster-wide metadata; for database-only assessments execute only authorized Database and Connection checks. Do not grant privileges solely to run these checks. Missing rows, NULLs and errors are not evidence of secure settings. Protect output outside the repository. No business data, credentials, configuration changes, external connections or security verdicts are intended. Ordinary query logging and resource consumption may occur. Run standalone statements outside an existing transaction; retain native errors.

## PGSQL-AUTH-001 — Authentication Timeout

Retrieve the configured time limit for completing client authentication.

```sql
SELECT
    'PGSQL-AUTH-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN ('authentication_timeout')
ORDER BY name;
```

**Notes:** Instance scope. This limits time spent completing authentication, not failed login count, account lockout or statement execution. Preserve the reported unit.

**References:** [Connections and authentication](https://www.postgresql.org/docs/17/runtime-config-connection.html), [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html)

## PGSQL-AUTH-002 — GSSAPI Authentication Configuration Indicators

Retrieve selected non-secret GSSAPI-related configuration settings.

```sql
SELECT
    'PGSQL-AUTH-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN ('krb_caseins_users', 'gss_accept_delegation')
ORDER BY name;
```

**Notes:** Instance scope. Some settings are version- or build-dependent. Missing rows are not proof that GSSAPI is disabled. Case matching and credential delegation settings do not establish which HBA rules permit GSSAPI or that delegation occurred. Keytab paths and principal names are excluded.

**References:** [Connections and authentication](https://www.postgresql.org/docs/17/runtime-config-connection.html), [GSSAPI authentication](https://www.postgresql.org/docs/17/gssapi-auth.html), [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html)

## PGSQL-AUTH-003 — Current Session GSSAPI Status

Retrieve GSSAPI authentication and encryption indicators for the current backend only.

```sql
SELECT
    'PGSQL-AUTH-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    gss_authenticated AS "GssAuthenticated",
    encrypted AS "GssEncrypted"
FROM pg_catalog.pg_stat_gssapi
WHERE pid = pg_catalog.pg_backend_pid();
```

**Notes:** Connection scope. No principal names are returned. Authentication and transport encryption are independent. False does not identify the alternative authentication method or rule used. Missing rows or NULLs are not interpreted as false. No new connection is made.

**References:** [Statistics views](https://www.postgresql.org/docs/17/monitoring-stats.html), [GSSAPI authentication](https://www.postgresql.org/docs/17/gssapi-auth.html)

## PGSQL-AUTH-004 — Authentication Failure Delay Configuration

Retrieve the optional auth_delay module setting if visible.

```sql
SELECT
    'PGSQL-AUTH-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN ('auth_delay.milliseconds')
ORDER BY name;
```

**Notes:** Instance scope. Requires the optional auth_delay module to be loaded for actual behavior. A missing row is not a verdict; a configured custom parameter alone does not establish module loading. This is a delay per failure, not a lockout, and it may increase connection-slot pressure. No failed login attempts are performed.

**References:** [auth_delay](https://www.postgresql.org/docs/17/auth-delay.html), [pg_settings](https://www.postgresql.org/docs/17/view-pg-settings.html)

## PGSQL-AUTH-005 — Host-Based Authentication Method Summary

Summarize parseable HBA entries by connection type and authentication method without returning identities or addresses.

```sql
SELECT
    'PGSQL-AUTH-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    type AS "ConnectionType",
    auth_method AS "AuthenticationMethod",
    COUNT(*) AS "RuleCount"
FROM pg_catalog.pg_hba_file_rules
WHERE error IS NULL
GROUP BY type, auth_method
ORDER BY type, auth_method;
```

**Notes:** Instance scope. Manual only. File-backed view, normally restricted to superusers unless explicitly granted. It reflects current file contents, not necessarily loaded rules. Counts are not connection counts and exclude parse-error entries. Rules with trust, password, md5 or other methods require contextual review; no automatic verdict. Do not query options or raw errors.

**References:** [pg_hba.conf](https://www.postgresql.org/docs/17/auth-pg-hba-conf.html), [pg_hba_file_rules (15)](https://www.postgresql.org/docs/15/view-pg-hba-file-rules.html), [pg_hba_file_rules (17)](https://www.postgresql.org/docs/17/view-pg-hba-file-rules.html)

## PGSQL-AUTH-006 — Ordered Host-Based Authentication Rules

Review parsed HBA entries in rule order, including connection type, database and role selectors, source restrictions and authentication method. Use the query for your version.

```sql
SELECT
    'PGSQL-AUTH-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    line_number AS "LineNumber",
    type AS "ConnectionType",
    database AS "DatabaseSelectors",
    user_name AS "RoleSelectors",
    address AS "AddressSelector",
    netmask AS "Netmask",
    auth_method AS "AuthenticationMethod",
    (error IS NOT NULL) AS "HasError"
FROM pg_catalog.pg_hba_file_rules
ORDER BY line_number;
```

**PostgreSQL 16–18 alternative (same check ID):**

```sql
SELECT
    'PGSQL-AUTH-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    rule_number AS "RuleNumber",
    file_name AS "FileName",
    line_number AS "LineNumber",
    type AS "ConnectionType",
    database AS "DatabaseSelectors",
    user_name AS "RoleSelectors",
    address AS "AddressSelector",
    netmask AS "Netmask",
    auth_method AS "AuthenticationMethod",
    (error IS NOT NULL) AS "HasError"
FROM pg_catalog.pg_hba_file_rules
ORDER BY rule_number NULLS LAST, file_name, line_number;
```

**Notes:** Instance scope. Manual only. The first query targets PostgreSQL 15. Use the second query for 16–18, where valid rule_number is the evaluation order across included files. Invalid entries have no rule number and are not part of valid ordering. File names, role selectors and addresses are sensitive. Both queries omit raw options and errors. The first matching record is used; authentication failure does not fall through. Arrays can obscure quoting and selectors can depend on groups or regexes; evaluate against approved current configuration evidence, not just this projection. Do not resolve host names, initiate connections or reload the server. Current file contents are not necessarily the loaded policy.

**References:** [pg_hba.conf](https://www.postgresql.org/docs/17/auth-pg-hba-conf.html), [pg_hba_file_rules (15)](https://www.postgresql.org/docs/15/view-pg-hba-file-rules.html), [pg_hba_file_rules (16)](https://www.postgresql.org/docs/16/view-pg-hba-file-rules.html), [pg_hba_file_rules (17)](https://www.postgresql.org/docs/17/view-pg-hba-file-rules.html)

## PGSQL-AUTH-007 — Authentication Configuration Parse Indicators

Count entries with reported parse errors in HBA and identity mapping files.

```sql
SELECT
    'PGSQL-AUTH-007' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    'HBA' AS "ConfigurationType",
    COUNT(*) AS "Entries",
    COUNT(*) FILTER (WHERE error IS NOT NULL) AS "EntriesWithErrors"
FROM pg_catalog.pg_hba_file_rules
UNION ALL
SELECT
    'PGSQL-AUTH-007',
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()),
    'IDENT',
    COUNT(*),
    COUNT(*) FILTER (WHERE error IS NOT NULL)
FROM pg_catalog.pg_ident_file_mappings;
```

**Notes:** Instance scope. Manual only. Both views are normally restricted to superusers unless explicitly granted. Counts refer to entries, not distinct causes. No raw error messages are returned, because they may contain sensitive configuration. Zero errors does not establish policy correctness, loaded state or completeness. If one view is unavailable the statement can fail; retain native errors securely.

**References:** [pg_hba_file_rules (15)](https://www.postgresql.org/docs/15/view-pg-hba-file-rules.html), [pg_hba_file_rules (17)](https://www.postgresql.org/docs/17/view-pg-hba-file-rules.html), [pg_ident_file_mappings (15)](https://www.postgresql.org/docs/15/view-pg-ident-file-mappings.html), [pg_ident_file_mappings (17)](https://www.postgresql.org/docs/17/view-pg-ident-file-mappings.html)

## PGSQL-AUTH-008 — User Name Mapping Inventory

Inspect parsed operating-system or external-identity mappings without raw error messages.

```sql
SELECT
    'PGSQL-AUTH-008' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    map_name AS "MapName",
    sys_name AS "SystemIdentitySelector",
    pg_username AS "DatabaseRoleSelector",
    (error IS NOT NULL) AS "HasError"
FROM pg_catalog.pg_ident_file_mappings
ORDER BY map_name, sys_name, pg_username;
```

**Notes:** Instance scope. Manual only. Normally superuser-only unless explicitly granted. This is a name-sorted inventory, not evaluation order. Review mapping patterns and their use in HBA rules in the approved configuration; on PostgreSQL 16+ use the documented map order/file metadata if required. Current file contents are not necessarily loaded. Identity names and regular expressions may be sensitive. No external identity provider lookup is performed.

**References:** [pg_ident_file_mappings (15)](https://www.postgresql.org/docs/15/view-pg-ident-file-mappings.html), [pg_ident_file_mappings (17)](https://www.postgresql.org/docs/17/view-pg-ident-file-mappings.html), [User name maps](https://www.postgresql.org/docs/17/auth-username-maps.html)

## PGSQL-AUTH-009 — Authentication Option Indicators

Identify selected non-secret HBA option categories without returning option values or complete option arrays.

```sql
SELECT
    'PGSQL-AUTH-009' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    type AS "ConnectionType",
    auth_method AS "AuthenticationMethod",
    EXISTS (
        SELECT 1 FROM pg_catalog.unnest(options) AS o(option_value)
        WHERE pg_catalog.split_part(o.option_value, '=', 1) = 'map'
    ) AS "IdentityMapOptionPresent",
    EXISTS (
        SELECT 1 FROM pg_catalog.unnest(options) AS o(option_value)
        WHERE o.option_value = 'clientcert=verify-full'
    ) AS "ClientCertVerifyFullSpecified",
    EXISTS (
        SELECT 1 FROM pg_catalog.unnest(options) AS o(option_value)
        WHERE o.option_value = 'clientcert=verify-ca'
    ) AS "ClientCertVerifyCaSpecified"
FROM pg_catalog.pg_hba_file_rules
WHERE error IS NULL
ORDER BY type, auth_method;
```

**Notes:** Instance scope. Manual only. Normally requires superuser or explicit access. The output is a set of indicators, not a rule-by-rule identifier or complete option parser. Match exact parsed tokens only; absent indicators do not exclude implicit requirements (e.g. cert authentication) or other controls. No option values are returned. LDAP bind passwords, RADIUS secrets and arbitrary options must not be copied. Review exact applicable options in a secure approved configuration workflow.

**References:** [pg_hba.conf](https://www.postgresql.org/docs/17/auth-pg-hba-conf.html), [pg_hba_file_rules (17)](https://www.postgresql.org/docs/17/view-pg-hba-file-rules.html), [User name maps](https://www.postgresql.org/docs/17/auth-username-maps.html)

## PGSQL-AUTH-010 — External Authentication Trust Review

Review existing approved evidence for external or operating-system authentication and identity mapping.

**Notes:** Instance scope. Manual only. Use AUTH-005, AUTH-006, AUTH-008 and AUTH-009 as appropriate. For configured peer, ident, GSSAPI, SSPI, LDAP, PAM, RADIUS, certificate or other version-specific methods, review trust roots, identity mapping, group restrictions, transport security, credential handling and external policy ownership from approved redacted documentation. Do not invoke authentication, contact identity providers, retrieve bind secrets, dump keytabs or export certificate private keys. An HBA method label does not prove MFA or external policy effectiveness. Record unavailable evidence explicitly.

**References:** [Authentication methods](https://www.postgresql.org/docs/17/auth-methods.html), [pg_hba.conf](https://www.postgresql.org/docs/17/auth-pg-hba-conf.html), [User name maps](https://www.postgresql.org/docs/17/auth-username-maps.html), [GSSAPI authentication](https://www.postgresql.org/docs/17/gssapi-auth.html)
