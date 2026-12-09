# Password Policy

[Domain SQL script](../scripts/password-policy.sql)

**Scope and prerequisites:** Draft collection for traditional SQL Server 2017+ on Windows or Linux (runtime validation pending). Select the authorized instance and intended database first. For database-only authorization, run only the relevant database-scoped queries. Metadata visibility is permission-dependent; empty results, NULL values and SQL errors are not evidence of security or absence. Do not grant additional rights simply to run these checks. Treat output as sensitive. No automatic database switching, login attempts or configuration changes.

## MSSQL-PWD-001 — SQL Login Password Policy Enforcement

Retrieve password policy and expiration enforcement flags for visible SQL-authenticated server logins.

```sql
SELECT
    'MSSQL-PWD-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS LoginName,
    is_disabled,
    is_policy_checked,
    is_expiration_checked
FROM sys.sql_logins
ORDER BY name;
```

**Notes:** Instance scope. Output contains login identifiers. Flags indicate configured enforcement, not actual password length, complexity, history or compliance. Does not cover Windows/AD identities or contained database users. Platform and version affect policy behavior. Never use SELECT * on this view.

**References:** [sys.sql_logins](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-sql-logins-transact-sql), [Password policy](https://learn.microsoft.com/en-us/sql/relational-databases/security/password-policy), [SQL Server on Linux security](https://learn.microsoft.com/en-us/sql/linux/security/overview)

## MSSQL-PWD-002 — SQL Login Password Last Set Time

Retrieve the last password change timestamp reported for each visible SQL login.

```sql
SELECT
    'MSSQL-PWD-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS LoginName,
    LOGINPROPERTY(name, 'PasswordLastSetTime') AS PasswordLastSetTime
FROM sys.sql_logins
ORDER BY name;
```

**Notes:** Instance scope. LOGINPROPERTY requires VIEW permission on the login. Preserve NULL and the native timestamp; do not assume UTC or treat NULL as an unchanged password. Password age alone does not establish password strength.

**References:** [sys.sql_logins](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-sql-logins-transact-sql), [LOGINPROPERTY](https://learn.microsoft.com/en-us/sql/t-sql/functions/loginproperty-transact-sql)

## MSSQL-PWD-003 — Password Expiration & Account Lockout Status

Retrieve reported expiration, lockout and password-change requirements for visible SQL logins.

```sql
SELECT
    'MSSQL-PWD-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS LoginName,
    is_disabled,
    is_policy_checked,
    is_expiration_checked,
    LOGINPROPERTY(name, 'IsExpired') AS IsExpired,
    LOGINPROPERTY(name, 'IsLocked') AS IsLocked,
    LOGINPROPERTY(name, 'IsMustChange') AS IsMustChange,
    LOGINPROPERTY(name, 'DaysUntilExpiration') AS DaysUntilExpiration
FROM sys.sql_logins
ORDER BY name;
```

**Notes:** Instance scope. Requires VIEW permission on the login. Some LOGINPROPERTY values depend on operating system support and enabled policy flags; NULL is unavailable/unknown, not false. DaysUntilExpiration can be 0 (expires today or already expired) or -1 (Windows policy does not expire the password). Disabled and locked are separate states.

**References:** [LOGINPROPERTY](https://learn.microsoft.com/en-us/sql/t-sql/functions/loginproperty-transact-sql), [Password policy](https://learn.microsoft.com/en-us/sql/relational-databases/security/password-policy), [SQL Server on Linux security](https://learn.microsoft.com/en-us/sql/linux/security/overview)

## MSSQL-PWD-004 — Password History & Failed Login Indicators

Retrieve reported password history length, consecutive failed-password count and lockout timestamps for visible SQL logins.

```sql
SELECT
    'MSSQL-PWD-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS LoginName,
    LOGINPROPERTY(name, 'HistoryLength') AS HistoryLength,
    LOGINPROPERTY(name, 'BadPasswordCount') AS BadPasswordCount,
    LOGINPROPERTY(name, 'BadPasswordTime') AS BadPasswordTime,
    LOGINPROPERTY(name, 'LockoutTime') AS LockoutTime
FROM sys.sql_logins
ORDER BY name;
```

**Notes:** Manual only. Sensitive authentication metadata; requires VIEW permission on the login. Availability varies with host and policy settings. HistoryLength is the number tracked, not the configured minimum history requirement. Failed-password count is not an audit history or configured lockout threshold. Do not generate failed logins to test the query.

**References:** [LOGINPROPERTY](https://learn.microsoft.com/en-us/sql/t-sql/functions/loginproperty-transact-sql)

## MSSQL-PWD-005 — Underlying Password Policy Configuration

Review the password policy governing SQL-authenticated logins at the authorized host or identity-policy layer.

1. On Windows, review the applicable host password and account lockout policy using the [Windows Password Policy checks](../../Windows/checks/password-policy.md). Review the merged policy where applicable, not just local settings.
2. On Linux, identify the SQL Server major version. For SQL Server 2025 and later, use an authorized host-side review of the `[passwordpolicy]` section of `/var/opt/mssql/mssql.conf`, collecting only documented password-policy settings. Do not dump the full file or invoke policy update commands. For earlier versions, compare the documented engine defaults and supported policy behavior.
3. Record the source, scope and effective-policy limitations separately from the SQL login flags.

**Notes:** Manual only. Host access requires separate authorization. SQL login flags do not expose the full underlying complexity or lockout policy. Contained users and externally authenticated identities require separate policy review.

**References:** [Password policy](https://learn.microsoft.com/en-us/sql/relational-databases/security/password-policy), [SQL Server on Linux security](https://learn.microsoft.com/en-us/sql/linux/security/overview), [Custom password policy on Linux](https://learn.microsoft.com/en-us/sql/linux/sql-server-linux-custom-password-policy)
