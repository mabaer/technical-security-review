# MySQL / MariaDB Security Review

Read-only-by-design configuration and observational evidence for authorized technical security reviews. See the [shared design principles](../docs/DESIGN_PRINCIPLES.md) and [validation record](VALIDATION.md). These are implemented preview checks with native validation pending, not a compliance scanner or a supported compatibility guarantee.

## Applicability and prerequisites

Initial targets: Oracle MySQL 8.0 and 8.4; MariaDB 10.11 and 11.4. Other versions, forks, managed services and clustered deployments may differ. Native parser, permissions and runtime validation are pending for all four targets. Optional plugins, components, editions and Performance Schema instrumentation affect availability and visibility.

Use a dedicated, explicitly authorized connection to the intended server, with the intended account and database selected in the client. Independently confirm the server identity, engine and version. Use TLS with certificate and hostname verification for network connections (or a separately approved local socket), disable client automatic reconnect and local file loading, and avoid active transactions. Do not grant additional rights merely to run a check. Review scope and resource impact first. SQL collection may generate logs, metadata locks, status counter changes and load.

## Security domains

| Domain | Documentation | Shared SQL | MySQL only | MariaDB only |
| --- | --- | --- | --- | --- |
| System Information | [Checks](checks/system-information.md) | [SQL](scripts/system-information.sql) | — | — |
| Security Configuration | [Checks](checks/security-configuration.md) | [SQL](scripts/security-configuration.sql) | — | — |
| Authentication | [Checks](checks/authentication.md) | [SQL](scripts/authentication.sql) | [SQL](scripts/authentication.mysql.sql) | [SQL](scripts/authentication.mariadb.sql) |
| Password Policy | [Checks](checks/password-policy.md) | [SQL](scripts/password-policy.sql) | [SQL](scripts/password-policy.mysql.sql) | [SQL](scripts/password-policy.mariadb.sql) |
| Account Management | [Checks](checks/account-management.md) | [SQL](scripts/account-management.sql) | — | — |
| Privilege Management | [Checks](checks/privilege-management.md) | [SQL](scripts/privilege-management.sql) | [SQL](scripts/privilege-management.mysql.sql) | [SQL](scripts/privilege-management.mariadb.sql) |
| Access Control | [Checks](checks/access-control.md) | [SQL](scripts/access-control.sql) | [SQL](scripts/access-control.mysql.sql) | — |
| Logging & Auditing | [Checks](checks/logging-and-auditing.md) | [SQL](scripts/logging-and-auditing.sql) | [SQL](scripts/logging-and-auditing.mysql.sql) | [SQL](scripts/logging-and-auditing.mariadb.sql) |
| Encryption | [Checks](checks/encryption.md) | [SQL](scripts/encryption.sql) | [SQL](scripts/encryption.mysql.sql) | [SQL](scripts/encryption.mariadb.sql) |
| Network Security | [Checks](checks/network-security.md) | [SQL](scripts/network-security.sql) | [SQL](scripts/network-security.mysql.sql) | [SQL](scripts/network-security.mariadb.sql) |
| Integration Security | [Checks](checks/integration-security.md) | [SQL](scripts/integration-security.sql) | [SQL](scripts/integration-security.mysql.sql) | [SQL](scripts/integration-security.mariadb.sql) |
| Backup & Recovery | [Checks](checks/backup-and-recovery.md) | [SQL](scripts/backup-and-recovery.sql) | [SQL](scripts/backup-and-recovery.mysql.sql) | [SQL](scripts/backup-and-recovery.mariadb.sql) |

## Standalone and domain execution

Copy individual SQL blocks from the documentation or run the relevant domain SQL file in a compatible SQL client. Shared files have no engine suffix. Run the shared file and only the applicable `.mysql.sql` or `.mariadb.sql` file. Domain scripts may mix instance and database scope; review each annotation before running an entire file. They contain independent SELECT statements, not automated scope enforcement. Manual checks do not enter the collectors. Some manual checks access credential-bearing tables with explicit non-secret projections; never broaden those projections.

## Scope selection

| Scope | Included checks | Required selected database |
| --- | --- | --- |
| `Instance` | Instance and current connection | Optional; must match expected context |
| `Database` | Selected database and current connection | Explicit, nonempty database |
| `Both` | Instance, selected database and current connection | Explicit, nonempty database |

Current-connection checks include identity, session role and negotiated TLS evidence; the context preflight also reads the reported version and selected database. Instance checks may include schema grant patterns, global variables and metadata outside the selected database. Do not use `Instance` or `Both` for database-only authorization. Neither collector selects databases or iterates through all schemas. Exact binary/ordinal database-name comparisons can cause missing evidence under different name normalization; they deliberately avoid widening scope.

## Native SQL collectors

- [collect-all.mysql.sql](collect-all.mysql.sql)
- [collect-all.mariadb.sql](collect-all.mariadb.sql)

Use only the file matching your independently confirmed engine. Open the complete script in an authorized dedicated SQL client session. Review and edit the two settings at the top; for example, for an instance assessment with no selected database:

```sql
SET @tsr_scope = 'Instance';
SET @tsr_expected_database = NULL;
```

For database-only collection with `ExampleDB` already selected:

```sql
SET @tsr_scope = 'Database';
SET @tsr_expected_database = 'ExampleDB';
```

For instance and one database, use `Both` and the exact database name. Use `NULL` only when no database is selected and scope is `Instance`. Escape string literals according to your SQL client/session; these are trusted analyst inputs. Default `NULL` scope intentionally dispatches no assessment checks. Execute from the start in one session, not a selected fragment. The preflight checks reported engine/version, scope and exact database context. Version-string detection does not prove engine identity or support for a fork. Confirm the preflight is `ready` and keep the original connection; disconnect on completion or error.

The collectors use session-local user variables and SQL PREPARE/EXECUTE/DEALLOCATE to select either the original SELECT or a `not_run` result. No stored routines or persistent objects are created. Session variables and the named prepared statement may overwrite same-named session state; use a dedicated session. Prepared statements must be enabled. Each check has a dispatch marker before execution to identify empty result sets and errors. A `selected` marker is not evidence that the subsequent query completed. Keep native errors and result sets together. Stop on first error (do not use a client force/continue option); remaining checks are not attempted. Re-run applicable standalone queries separately or use the optional wrapper to continue past ordinary per-query failures. The SQL files impose no timeout; use approved client timeout/cancellation controls. There is no automatic retry.

The two SQL files are generated from the domain scripts. No Python or PowerShell is needed to run them. References: [MySQL PREPARE](https://dev.mysql.com/doc/refman/8.0/en/prepare.html), [MariaDB PREPARE](https://mariadb.com/docs/server/reference/sql-statements/prepared-statements/prepare-statement).

## Optional PowerShell collector

[collect-all.ps1](collect-all.ps1) discovers annotated domain queries, filters them by explicitly selected engine/scope, and returns structured result objects. Draft target: PowerShell 7 with an appropriate ADO.NET provider such as [MySqlConnector](https://mysqlconnector.net/). No provider is bundled or installed automatically. Supply an **already-open** `System.Data.Common.DbConnection` as `$connection`, established using your own approved authentication and connection configuration. The script does not read credentials, open, close or reconnect the supplied connection, set TLS options, select a database, or change roles. The caller must enforce verified TLS (e.g. MySqlConnector `SslMode=VerifyFull` for TCP), disable local infile and automatic reconnection and use a dedicated connection without an active transaction. The wrapper does not certify these settings. See [provider connection options](https://mysqlconnector.net/connection-options/). Do not paste credentials into scripts, evidence or command history.

Offline discovery (no provider or live connection needed):

```powershell
.\MySQL\collect-all.ps1 -ListChecks
.\MySQL\collect-all.ps1 -ListChecks -Module encryption
```

After establishing `$connection` through your approved workflow:

```powershell
.\MySQL\collect-all.ps1 -Connection $connection `
    -Engine MySQL -Scope Instance -ExpectedDatabase ''
```

For a connection to `ExampleDB`:

```powershell
.\MySQL\collect-all.ps1 -Connection $connection `
    -Engine MariaDB -Scope Database -ExpectedDatabase 'ExampleDB' `
    -Module access-control
```

For explicit check selection:

```powershell
.\MySQL\collect-all.ps1 -Connection $connection `
    -Engine MySQL -Scope Instance -ExpectedDatabase '' `
    -CheckId MYSQL-CFG-001,MYSQL-PWD-001
```

Module names are file basenames without engine/SQL suffixes. Use either `-Module` or `-CheckId`, not both. Duplicate selections execute once. Unknown or manual-only IDs and explicitly selected IDs outside the engine/scope are rejected before evidence collection. Module selections automatically filter inapplicable queries; a selected module must have at least one applicable query. With no filters, all applicable automated checks are selected. All currently automated checks are default within their scope and engine.

The wrapper verifies the connection context before and after each attempted query; it withholds the current result and stops if post-query context cannot be verified or changes. Each query has a provider command timeout (default 60 seconds, configurable via `-CommandTimeoutSeconds`); provider cancellation behavior can vary. Ordinary SQL errors are returned with a structured diagnostic and collection continues if the connection and context remain usable. A fatal preflight/context or provider disposal failure terminates the script; unattempted checks do not have result objects. Inspect the error stream and returned objects. There is no aggregate process exit code contract for this PowerShell script.

Each result object contains check ID, title, engine, scope, server version, database, session ID, matched account, UTC timestamps, status, result sets and diagnostics. Result sets preserve ordered column labels and row arrays, including SQL NULL as null. A valid result set with zero rows may be `collected`; it does not prove absence. Missing result-set schema, duplicate columns, missing mandatory `CheckId` / `CollectedAtUtc` columns or invalid result metadata are errors. `partial` indicates at least one complete result set before an error; incomplete current sets are not retained. `error` includes restricted diagnostics (generic explanation and structured provider codes where available), not raw provider messages. Optional/unsupported interfaces can produce errors or empty results rather than being classified automatically. Native client output and host/provider diagnostic channels may still contain sensitive text; review and protect them. The collector buffers each result set in memory; use targeted selection for large metadata inventories. No evidence is written to disk automatically.

For JSON export, use an approved private directory outside the repository and restrict file access first:

```powershell
$results = @(.\MySQL\collect-all.ps1 -Connection $connection `
    -Engine MySQL -Scope Database -ExpectedDatabase 'ExampleDB')
$results | ConvertTo-Json -Depth 20
```

## Maintenance

Document manual checks in the relevant Markdown file. For an automated check, also add the identical standalone SELECT to the applicable domain script, with a unique ID and the existing scope/engine annotation:

```sql
-- MYSQL-SYS-001 | Database Engine Version & Distribution | Scope: Instance | Engine: Shared
```

The optional wrapper discovers new source blocks automatically. To regenerate or compare the native collectors, use Python 3 (standard library only, maintainer dependency):

```sh
python3 MySQL/generate-collectors.py
python3 MySQL/generate-collectors.py --check
```

The current generator accepts the established ASCII, single-SELECT block format without backslash escapes. If future queries need other SQL syntax, review and extend both parsers deliberately. These format checks are not SQL parsers or security sandboxes. Only reviewed, trusted files belong in `scripts/`.

## Evidence and validation

Protect collected configuration, account names, privileges, internal identifiers, and native errors. Keep evidence outside the repository. No password hashes, authentication strings, private keys or actual log/business-data payloads are intentionally collected. Do not broaden source projections or run manual checks outside their authorization. See [VALIDATION.md](VALIDATION.md) for what has and has not been tested. Collection outcomes are not security verdicts.

## Regression tests

Run the [offline harness](test-collector.ps1) from the repository root: `.\MySQL\test-collector.ps1`. Harness supplied; native PowerShell execution remains pending for the release baseline. See [VALIDATION.md](VALIDATION.md) for the recorded scope and limitations.
