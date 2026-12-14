# Microsoft SQL Server Technical Security Review

A modular collection of native T-SQL queries and manual procedures for authorized SQL Server configuration reviews. The focus is evidence collection, not automatic compliance verdicts or remediation.

**Status:** Implemented for v0.1.0 preview; static review only. Initial target: traditional SQL Server 2017 and later on Windows or Linux. Native SQL compilation, PowerShell collector syntax and runtime validation are pending; see [VALIDATION.md](VALIDATION.md). Azure SQL Database, Azure SQL Managed Instance and other engine variants are not covered by this baseline.

## Security domains

| Domain | Documentation | Native SQL script |
| --- | --- | --- |
| System Information | [Checks](checks/system-information.md) | [SQL](scripts/system-information.sql) |
| Security Configuration | [Checks](checks/security-configuration.md) | [SQL](scripts/security-configuration.sql) |
| Authentication | [Checks](checks/authentication.md) | [SQL](scripts/authentication.sql) |
| Password Policy | [Checks](checks/password-policy.md) | [SQL](scripts/password-policy.sql) |
| Account Management | [Checks](checks/account-management.md) | [SQL](scripts/account-management.sql) |
| Privilege Management | [Checks](checks/privilege-management.md) | [SQL](scripts/privilege-management.sql) |
| Access Control | [Checks](checks/access-control.md) | [SQL](scripts/access-control.sql) |
| Logging & Auditing | [Checks](checks/logging-and-auditing.md) | [SQL](scripts/logging-and-auditing.sql) |
| Encryption | [Checks](checks/encryption.md) | [SQL](scripts/encryption.sql) |
| Network Security | [Checks](checks/network-security.md) | [SQL](scripts/network-security.sql) |
| Integration Security | [Checks](checks/integration-security.md) | [SQL](scripts/integration-security.sql) |
| Backup & Recovery | [Checks](checks/backup-and-recovery.md) | [SQL](scripts/backup-and-recovery.sql) |

## Before execution

- Obtain explicit authorization for the instance, database(s), account, collection period and evidence handling. Instance-wide scope includes local `msdb` history when the backup checks are selected.
- Connect to the intended SQL Server using an approved client, an authenticated identity and a verified encrypted connection. Use only privileges already authorized for the assessment. Do not grant extra privileges simply to run these checks.
- Select the intended database explicitly. No collector switches databases, enumerates databases for subsequent execution or queries remote linked servers.
- Review check-level notes for version-specific catalog columns, permissions and limitations. SQL Server 2022 and later have different DMV permissions in several cases. The engine/edition preflight is a minimum compatibility guard, not a feature or permission test.
- Use a fresh session without active or implicit transactions. Metadata and history queries can generate audit events, consume resources, encounter blocking and return sensitive metadata. Large permission catalogs and `msdb` histories deserve particular care.
- See the [security policy](../SECURITY.md) and [design principles](../docs/DESIGN_PRINCIPLES.md). No credentials, password hashes, private keys, business rows, event payloads, remote execution, backups, restores or remediation are intended.

## Execution options

### Individual queries

Open the relevant check document and copy the query into SQL Server Management Studio (SSMS) or another compatible client. Check the scope in the notes. Manual-only procedures are never included in the automated collectors.

For example, retrieve instance configuration:

```sql
SELECT name, value AS ConfiguredValue, value_in_use AS RunningValue
FROM sys.configurations
ORDER BY name;
```

### Domain scripts

Open the corresponding file in `scripts/` and execute the intended SELECT statements. Run the entire domain script only if every scope represented in it is authorized. The files are ordinary T-SQL without SQLCMD directives; batch errors can prevent later statements from running. Re-run checks independently if necessary. Each automated query has a stable check ID and `CollectedAtUtc`.

### Native full collector (recommended for SQL clients)

Open [collect-all.sql](collect-all.sql) in SSMS or another compatible SQL client. Select the authorized instance and database, then edit the two empty settings at the top of the file, for example:

```sql
DECLARE @Scope nvarchar(16) = N'Instance';
DECLARE @ExpectedDatabase sysname = N'master';
```

For a database-only review, select the target database in the client and set `@Scope` to `Database` and `@ExpectedDatabase` to that database's name. Choose `Both` only when both the instance and selected database are in scope. Execute the entire file as one batch, not selected fragments. Confirm the preflight context result. Do not enable SQLCMD mode; no client-specific commands are needed.

| Collector scope | Included checks |
| --- | --- |
| `Instance` | Instance metadata (including backup history), plus current-connection checks |
| `Database` | Current-database metadata, plus current-connection checks |
| `Both` | All automated checks, including the mixed-scope containment check |

`Connection` scope denotes the current session/context. NET-001 uses a server DMV despite filtering to the current session, so it remains in `Instance` scope. AUTH-003 requires `Both`. No database context is changed; the documented backup history queries also read local `msdb`. `master` may be explicitly selected for TDE certificate review in a separate database collection. The preflight reads minimal server identity/version metadata in all scopes. Scope selection is not a security boundary or substitute for permissions.

The standalone SQL file is generated from the domain queries. Each selected query executes in a separate `sp_executesql` call with TRY/CATCH to preserve native result sets and isolate ordinary SQL errors. It emits a separate status result set after each attempted check; `error` includes a numeric SQL error number and a fixed diagnostic, not the raw provider message. A final `collection_end` marker indicates the batch reached the end, not that every query succeeded. Cancelled queries, connection failures and fatal errors can interrupt collection. Inspect all status rows, native messages and any partial result sets; do not rely on the client exit code alone. Out-of-scope checks are omitted. No result file is written automatically.

### Optional PowerShell collector

[collect-all.ps1](collect-all.ps1) is optional. Its initial online baseline is Windows PowerShell 5.1 with the .NET Framework `System.Data.SqlClient` provider and Windows integrated authentication. No SQL module installation is required. PowerShell 7 online collection and SQL authentication are not supported by this initial wrapper; use the native SQL collector with an approved client instead.

A trusted server certificate matching the supplied server name is required: `Encrypt=True`, `TrustServerCertificate=False`. No certificate-validation bypass, credential prompt, password argument or automatic reconnect is implemented. Connect timeout is 15 seconds; command timeout defaults to 60 seconds per command. Use an authorized server name, database and scope explicitly. The collector does not set execution policy or elevate privileges.

From the repository root:

```powershell
# Inventory only: no SQL connection
.\MSSQL\collect-all.ps1 -ListChecks

# Instance-wide collection
.\MSSQL\collect-all.ps1 -Server 'sql.example.com' -Database 'master' -Scope Instance

# Selected database only
.\MSSQL\collect-all.ps1 -Server 'sql.example.com' -Database 'ExampleDB' -Scope Database

# Selected modules: only checks permitted by the chosen scope
.\MSSQL\collect-all.ps1 -Server 'sql.example.com' -Database 'ExampleDB' `
    -Scope Database -Module access-control,encryption

# Specific checks, in their module order
.\MSSQL\collect-all.ps1 -Server 'sql.example.com' -Database 'master' `
    -Scope Instance -CheckId MSSQL-CFG-001,MSSQL-PWD-001
```

`-Module` and `-CheckId` are mutually exclusive. Unknown/manual-only IDs, scope mismatches, missing source modules and duplicate source IDs are rejected before opening a SQL connection. An explicitly requested module must have at least one check in scope. Repeated selections do not duplicate execution. The wrapper reads only the known domain files. Inspect them before execution: the format checks do not constitute a SQL parser or sandbox.

The wrapper emits one object per selected automated check. `Evidence` contains an array of result sets with `Columns` and `Rows`; `EvidenceCount` is the total number of rows. SQL NULL becomes JSON null, binary values become hexadecimal strings, and datetime values are serialized as ISO-style strings. Source timestamps without a time zone are not automatically treated as UTC; the query's `CollectedAtUtc` is explicitly UTC. Restricted diagnostic information is preserved in `Diagnostic` and `SqlErrors`; raw provider messages are excluded from collector-generated diagnostics. Native client messages, host error histories and provider tracing may still contain sensitive details. No implicit file export is performed. Evidence is buffered per check and can be large.

```powershell
$results = @( .\MSSQL\collect-all.ps1 -Server 'sql.example.com' `
    -Database 'ExampleDB' -Scope Database )
$results | Select-Object CheckId, CollectionStatus, EvidenceCount, Diagnostic
# Only write to an explicitly approved local evidence location:
$results | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath 'C:\Evidence\mssql.json' -Encoding UTF8
```

## Collection status and interpretation

| Status | Meaning |
| --- | --- |
| `collected` | The selected query completed; zero rows are possible. Visibility may still be incomplete. |
| `partial` | PowerShell obtained rows before a query or read error; evidence is incomplete. |
| `error` | Query/collection failed; inspect diagnostic and any native partial output. |
| `not_run` | PowerShell did not execute a selected check after the connection stopped being open. |

The native collector reports `collected` or `error` only; skipped scopes are not reported as failures. A preflight/connection failure terminates the collector before selected checks execute. An interrupted native batch may lack a final marker or status rows. Neither collector assigns compliance or vulnerability verdicts. Permission errors, missing rows, hidden metadata and NULL values do not prove a control is absent or secure. Fixed-role privileges, nested directory groups, off-instance backups and external telemetry require separate evidence. See [VALIDATION.md](VALIDATION.md) for test guidance.

## Maintenance

Documentation first, automation optional. Use the [lightweight template](../docs/CHECK_TEMPLATE.md) and assign a stable check ID. A manual-only addition requires only the relevant Markdown file.

For a new automated default check, add its standalone SELECT to the corresponding domain file and its documented equivalent to the Markdown file. The source format is a single header followed by one independent SELECT (including UNION where needed), terminated by a semicolon:

```sql
-- MSSQL-CFG-099 | Example Check | Scope: Database
SELECT 'MSSQL-CFG-099' AS CheckId,
       SYSUTCDATETIME() AS CollectedAtUtc,
       DB_NAME() AS DatabaseName;
```

This is an illustrative format, not a registered check. Set `Scope: Instance`, `Database`, `Connection` or `Both` to match the actual query's authorization requirements. No extra per-check index is required. For sensitive or expensive checks that should not run by default, keep them manual-only until an opt-in execution contract is defined. The current SQL collector includes every annotated automated check in scope.

After modifying an automated query, regenerate the native collector offline from the repository root and inspect the diff:

```powershell
.\MSSQL\collect-all.ps1 -GenerateSql |
    Set-Content -LiteralPath '.\MSSQL\collect-all.sql' -Encoding UTF8
```

The generator uses the known domain files; no SQL connection or output file write occurs unless you pipe its output to a file. Keep the two settings empty in the committed generated collector. Adding a new domain also requires updating the module allowlist, platform index and validation plan. Re-run syntax, scope and runtime validation as appropriate.

## Release packaging

Distribute a versioned archive via GitHub Releases rather than committing generated ZIP assets. A platform package should include the entire `MSSQL/` directory, the root license and security policy, and referenced methodology documents. For fully working offline cross-platform references (e.g. Windows password policy), use the full repository archive. Mark initial packages as pre-releases until runtime validation is performed, record the repository revision and publish the archive checksum if useful. No GitHub release is created by these scripts.

## Regression tests

Run the [offline harness](test-collector.ps1) from the repository root: `.\MSSQL\test-collector.ps1`. Harness supplied; native PowerShell execution remains pending for the release baseline. See [VALIDATION.md](VALIDATION.md) for the recorded scope and limitations.
