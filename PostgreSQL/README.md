# PostgreSQL Security Review

Configuration and observational evidence for authorized PostgreSQL assessments. This collection targets core PostgreSQL 15–18 and optional modules where noted. **Implemented for v0.1.0 preview; static review only; native SQL, psql, PowerShell and runtime validation remain pending.** See [VALIDATION.md](VALIDATION.md).

Use individual Markdown queries first. Automation is optional. This is not a scanner, exploit toolkit, remediation tool, compliance verdict or a guarantee of effective security.

## Security domains

| Domain | Documentation | SQL | Default | Manual |
| --- | --- | --- | ---: | ---: |
| System Information | [Checks](checks/system-information.md) | [Script](scripts/system-information.sql) | 6 | 1 |
| Security Configuration | [Checks](checks/security-configuration.md) | [Script](scripts/security-configuration.sql) | 6 | 3 |
| Authentication | [Checks](checks/authentication.md) | [Script](scripts/authentication.sql) | 4 | 6 |
| Password Policy | [Checks](checks/password-policy.md) | [Script](scripts/password-policy.sql) | 3 | 4 |
| Account Management | [Checks](checks/account-management.md) | [Script](scripts/account-management.sql) | 5 | 2 |
| Privilege Management | [Checks](checks/privilege-management.md) | [Script](scripts/privilege-management.sql) | 7 | 3 |
| Access Control | [Checks](checks/access-control.md) | [Script](scripts/access-control.sql) | 10 | 5 |
| Logging and Auditing | [Checks](checks/logging-and-auditing.md) | [Script](scripts/logging-and-auditing.sql) | 8 | 4 |
| Encryption | [Checks](checks/encryption.md) | [Script](scripts/encryption.sql) | 6 | 3 |
| Network Security | [Checks](checks/network-security.md) | [Script](scripts/network-security.sql) | 4 | 4 |
| Integration Security | [Checks](checks/integration-security.md) | [Script](scripts/integration-security.sql) | 10 | 5 |
| Backup and Recovery | [Checks](checks/backup-and-recovery.md) | [Script](scripts/backup-and-recovery.sql) | 6 | 4 |
| **Total** | **119 documented** | **75 automated** | **75** | **44** |

Default means eligible for the explicitly authorized collection scope, not unrestricted collection. There are no automated opt-in checks at present. Manual checks are excluded from both collectors.

## Common prerequisites and safeguards

- Use an approved target, role and connected database; do not grant additional privileges solely to run this collection. The analyst establishes and verifies endpoint identity, TLS, authentication and authorization using an approved workflow. The collectors do not validate certificate trust or server identity independently.
- Use a dedicated, stable session, with no pre-existing transaction, no ambient transaction, no auto-reconnect, no multiplexing, no transaction/statement pooling, and no concurrent use of the same connection. Never use `psql --single-transaction`. PostgreSQL connections always select a database, even for an instance assessment.
- Use a trusted search path: `pg_catalog` must resolve first, no existing temporary schema, and no schema writable by an untrusted role. The collectors check the first two conditions and monitor the configured and resolved path, but do **not** prove that every schema is trusted. The guard is not a sandbox. Review the path independently before connecting or executing any query; avoid untrusted client startup options and libraries. Collectors do not change `search_path`, role, session authorization or other server settings, preserving the current-session evidence. If a trusted assessment session differs from an application's session, do not treat it as application configuration evidence.
- Domain scripts are independent SELECT statements, may mix scopes, and have **no automatic scope guard**. Run individual queries unless every statement in the domain file is authorized. Manual checks may have broader privileges or output; review their notes first.
- No deliberate business data reads, password verifiers, raw connection strings, authentication options, foreign table queries, remote connections, changes to privileges or security settings, or backup/restore operations. Native error and notice output may still disclose sensitive data; server logs, locks, statistics and resource consumption may be affected by ordinary reads. Large metadata inventories can consume substantial time and memory. Use separately approved scope and time limits.
- Review a trusted local checkout and record the revision. The generator and wrapper perform structural checks, not SQL parsing or security enforcement. Do not execute unreviewed scripts. Protect outputs, which include sensitive role names, object names, grants and infrastructure metadata; never upload assessment evidence to the repository.

## Scope

`Instance` means PostgreSQL cluster-wide metadata (a database cluster here is a collection of databases under one server, not necessarily an HA cluster). `Database` means metadata of the already connected, explicitly named database. `Connection` refers to the current session, not all applications.

| Requested scope | Instance | Database | Connection | Eligible queries |
| --- | ---: | ---: | ---: | ---: |
| Instance | 35 | 0 | 19 | 54 |
| Database | 0 | 21 | 19 | 40 |
| Both | 35 | 21 | 19 | 75 |

Connection checks are included in each mode. `ExpectedDatabase` / `tsr_expected_database` is required in **every** mode and must exactly match `current_database()`. Neither collector switches databases, assumes roles or iterates databases. Repeat separately on another approved connection only if explicitly in scope. Instance scope may disclose names of databases and roles outside the connected database; authorize it separately.

## Native collector (psql)

[collect-all.sql](collect-all.sql) is a generated **psql script**, not a generic SQL batch. Use psql 15–18 in a fresh dedicated process with `-X -f`; do not paste it into a generic SQL editor. The following examples assume you have already configured a libpq service named `tsr-review` for the approved endpoint, database, identity and transport verification. Do not put credentials in the command line or repository. The native client explicitly connects to that one target; TSR itself does not connect to other databases or endpoints.

```sh
# Instance-wide metadata plus current connection
psql -X --dbname='service=tsr-review' -v tsr_scope=Instance -v tsr_expected_database=ExampleDB -f PostgreSQL/collect-all.sql

# Connected database plus current connection
psql -X --dbname='service=tsr-review' -v tsr_scope=Database -v tsr_expected_database=ExampleDB -f PostgreSQL/collect-all.sql

# Both, only when separately authorized
psql -X --dbname='service=tsr-review' -v tsr_scope=Both -v tsr_expected_database=ExampleDB -f PostgreSQL/collect-all.sql
```

Run from the repository root. Replace the example database with the exact connected database name. Shell quoting must follow the local shell's rules. The two psql variables are interpolated as SQL literals, not identifiers or raw SQL. Missing/invalid scope, wrong database, out-of-baseline reported server version, missing context or failed path guard prevent dispatch. The collector stores a baseline in client-local psql variables and compares database, role identities, backend PID/start, server start, reported version and search paths before and after each selected check. These checks detect many accidental context changes; they are not endpoint authentication or proof of isolation and cannot prevent a proxy switching between the guard and the query. A dedicated stable connection is mandatory.

The script enables psql autocommit and stop-on-error, disables automatic savepoints and pager, and labels NULL output. It does not open a SQL transaction or run a `SET` server command. The deliberate invalid integer cast in the abort branch produces a SQL error so a refused batch does not report successful completion. Missing rows or other failures in a guard also stop the batch. Do not use any client option that changes transaction or output behavior. Use approved server/session timeout configuration if needed; the native collector does not set a timeout, to avoid altering observed settings.

### Native evidence and failures

- `TSR_PREFLIGHT` and `TSR_BEGIN` delimit validation and collection.
- `TSR_CHECK_BEGIN <ID>` precedes the original SELECT. `TSR_CHECK_END <ID> collected` follows a successful query and post-query guard. `not_run scope_excluded` marks checks deliberately excluded by scope.
- `TSR_COMPLETE` means every selected SQL statement and guard completed, **not** that all controls are compliant or all metadata was visible. Zero rows may be valid. A result without a matching successful end marker must not be trusted as complete evidence. If a guard fails after output, discard the affected result. Native errors remain visible; psql stops at the first SQL or context error (normally exit code 3 with `ON_ERROR_STOP`). Inspect both stdout and stderr plus exit status and completion marker. Use individual authorized queries or the optional wrapper to recover remaining checks. Do not blindly retry after a context failure.
- Native output is human-readable result sets and markers, not CSV/JSON; no automatic persistence or upload. To store evidence, use approved local redirection and restricted file permissions. Native errors/notices may include raw sensitive details.

## Optional structured collector (PowerShell)

[collect-all.ps1](collect-all.ps1) is intended for PowerShell 7 and an appropriate PostgreSQL ADO.NET provider (e.g. [Npgsql](https://www.npgsql.org/doc/basic-usage.html)). It takes an already-open caller-owned `System.Data.Common.DbConnection`. No dependency installation, credential handling, connection opening, reconnecting, closing the supplied connection or automatic database selection is implemented. Use an exclusive physical backend, disable multiplexing and transaction pooling, and avoid explicit or ambient transactions. The wrapper cannot prove these provider prerequisites and does not inspect the connection string.

Offline inventory (no provider or database needed):

```powershell
.\PostgreSQL\collect-all.ps1 -ListChecks
.\PostgreSQL\collect-all.ps1 -ListChecks -Module access-control
```

After establishing `$connection` through your approved provider workflow:

```powershell
.\PostgreSQL\collect-all.ps1 -Connection $connection -Scope Instance -ExpectedDatabase 'ExampleDB'
.\PostgreSQL\collect-all.ps1 -Connection $connection -Scope Database -ExpectedDatabase 'ExampleDB'
.\PostgreSQL\collect-all.ps1 -Connection $connection -Scope Both -ExpectedDatabase 'ExampleDB' -Module encryption,network-security
.\PostgreSQL\collect-all.ps1 -Connection $connection -Scope Instance -ExpectedDatabase 'ExampleDB' -CheckId PGSQL-SYS-001,PGSQL-PWD-001
```

Module names are script stems; check IDs and module names are case-sensitive. Select one or more modules **or** check IDs, not both. Repeated selections are deduplicated. Unknown/manual IDs and explicit out-of-scope IDs are rejected before evidence collection. Module selections include only applicable scopes; a module with no applicable checks is rejected. Without either filter all scope-eligible checks are selected. Inventory is derived from local domain scripts, not a separate registry. Compare the inventory to the documentation to detect missing module files.

```powershell
$results = @(.\PostgreSQL\collect-all.ps1 -Connection $connection -Scope Database -ExpectedDatabase 'ExampleDB' -CommandTimeoutSeconds 60 -Verbose)
$results | ConvertTo-Json -Depth 20
```

The output is one PowerShell object per attempted check whose post-query context can be verified. It includes check ID, scope, context, UTC start/end times, status, result-set column names, ordered row value arrays (SQL NULL is `$null`), row counts, completion flags and a limited diagnostic (exception type and SQLSTATE where available). Provider types and timestamp serialization depend on the provider; preserve native types or validate JSON conversion if precise representation matters. `CollectedAtUtc` is a UTC timestamp without time-zone metadata in the domain SQL; other timestamp columns retain native semantics. The default 60-second command timeout applies to each command, including guard commands, not the entire collection. Result sets are buffered in memory. An empty successful result set is still `collected`, not a security verdict.

Ordinary query failures produce `error`, `access_denied` (SQLSTATE 42501), or `partial` if a result set was started, and continue only if the connection-context check still succeeds. The wrapper deliberately omits free-text provider error messages; provider notices/logging outside this wrapper may still disclose details. A broken connection, failed guard, failed provider cleanup or aborted transaction stops the run, without reconnecting or rolling back caller work. If context cannot be verified after an attempted query, its result is not emitted. Use `-Verbose` and retain preceding objects to identify the interruption. Compare requested IDs with returned IDs; missing IDs were not confirmed. No automatic report write. Handle terminating PowerShell errors separately from per-check statuses.

## Maintenance

The primary source of truth is the documented query and its matching domain script. The Python 3 standard-library-only [generator](generate-collector.py) reads local files, validates ID uniqueness, annotations, query/documentation correspondence and manual-only exclusion, then emits the native collector in deterministic check-ID order. It does not contact a database. The PowerShell wrapper discovers scripts dynamically and validates their structure, but does not parse the Markdown. The generator is deliberately conservative; its structural rules are not a SQL parser and do not authorize unknown content.

```sh
python3 PostgreSQL/generate-collector.py
python3 PostgreSQL/generate-collector.py --check
```

Update both the Markdown and the SQL when changing an automated query, regenerate and run `--check`. Keep IDs stable. Never edit generated output directly. Changes to domain scripts should be reviewed before running any collector; generator validation does not detect every dangerous SELECT function or SQL construction. New checks requiring elevated privileges, broad or expensive reads or sensitive evidence should remain manual until explicitly reviewed for automation.

## Compatibility notes

PostgreSQL 15–18 are intended targets only. Optional settings may be absent and statistics/catalog visibility may be restricted. Examples: PostgreSQL 16 role membership flags and HBA include files; PostgreSQL 18 connection logging, TLS settings and passwordcheck changes; pgAudit is optional. Core PostgreSQL does not supply general TDE or universal completed backup history. Use the per-check notes and matching version documentation, not a missing value as a verdict. See [VALIDATION.md](VALIDATION.md) for the pending test matrix.

## References and project guidance

- [PostgreSQL 15 psql](https://www.postgresql.org/docs/15/app-psql.html), [PostgreSQL 18 psql](https://www.postgresql.org/docs/18/app-psql.html)
- [Schema search path](https://www.postgresql.org/docs/18/ddl-schemas.html), [System information functions](https://www.postgresql.org/docs/18/functions-info.html)
- [Npgsql connection parameters](https://www.npgsql.org/doc/connection-string-parameters.html)
- [Project design principles](../docs/DESIGN_PRINCIPLES.md), [check template](../docs/CHECK_TEMPLATE.md), [security policy](../SECURITY.md), [license](../LICENSE)
