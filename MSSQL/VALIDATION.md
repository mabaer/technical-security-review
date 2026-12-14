# Microsoft SQL Server Validation

**Status: Draft.** The domain queries, source annotations, generated collector and optional PowerShell wrapper have been reviewed statically. Native T-SQL parsing, PowerShell parsing and runtime tests remain pending. A successful parse does not establish that catalog columns, permissions or results are correct on a particular version. This is a living test plan, not a per-check certification matrix.

## 1. Lab baseline

Use authorized disposable instances and synthetic databases, identities and configuration fixtures. Do not modify production systems to create test cases. Test least-privileged and more privileged accounts separately; do not grant rights simply to make the collector succeed. Record exact engine version/build, edition, OS, database compatibility level, enabled features, client/driver version, account permissions and repository revision.

| Environment | Purpose | Status |
| --- | --- | --- |
| SQL Server 2017 on Windows | Earliest intended engine baseline | Pending |
| SQL Server 2019 on Windows | Catalog and DMV compatibility | Pending |
| SQL Server 2022 and later on Windows | New DMV permissions, TLS configuration | Pending |
| SQL Server on Linux (supported versions) | Host and feature differences | Pending |
| Restricted metadata visibility vs authorized higher-visibility account | Missing rows, NULLs, permissions | Pending |
| SSMS / compatible native T-SQL client | Domain queries, native collector and results | Pending |
| Windows PowerShell 5.1 + System.Data.SqlClient | Optional online collector | Pending |
| PowerShell 7 (offline listing and generation) | Offline maintenance compatibility | Pending |

Azure SQL Database and Azure SQL Managed Instance are outside this baseline. Feature availability is not implied by the engine version alone.

## 2. Static and syntax checks

Review every new or changed query, including the manual procedures. Ensure a unique documented ID, correct scope, explicit output columns and no secrets or business rows. Review native system object and column availability against the oldest applicable server version. Inspect SQL statements for unintended writes, remote execution, dynamic SQL assembled from untrusted input or configuration changes. The collector's source header parser is a format check, not a SQL security parser.

### Native SQL syntax

In SSMS, open each `.sql` domain file and use **Parse** (Ctrl+F5), not Execute, in an authorized lab session. Parse `collect-all.sql` separately. Parsing the generated collector does not parse the queries inside its string literals: the original domain files must also be parsed. Client-side parse behavior varies; use a T-SQL parser suitable for the targeted version if available. A parse check is not a permission or binding check. Execute individual statements in the lab to validate referenced objects and columns.

### PowerShell syntax

From the repository root in Windows PowerShell 5.1:

```powershell
$tokens = $null
$errors = $null
$path = (Resolve-Path -LiteralPath '.\MSSQL\collect-all.ps1').Path
$null = [System.Management.Automation.Language.Parser]::ParseFile(
    $path, [ref]$tokens, [ref]$errors)
if ($errors.Count -gt 0) {
    $errors | Format-List
    throw 'PowerShell parse errors detected.'
}
'PowerShell syntax check passed.'
```

### Offline inventory and generated SQL consistency

These commands do not connect to SQL Server. They read the trusted source scripts and compare the generated SQL with the checked-in artifact (line endings and trailing whitespace normalized):

```powershell
$inventory = @( .\MSSQL\collect-all.ps1 -ListChecks )
$inventory | Group-Object Scope | Select-Object Name, Count
$duplicates = @($inventory | Group-Object CheckId | Where-Object Count -gt 1)
if ($duplicates.Count) { throw 'Duplicate check IDs.' }

$generated = .\MSSQL\collect-all.ps1 -GenerateSql
$committed = Get-Content -LiteralPath '.\MSSQL\collect-all.sql' -Raw
if ($generated.Replace("`r`n", "`n").TrimEnd() -cne
    $committed.Replace("`r`n", "`n").TrimEnd()) {
    throw 'Generated SQL is out of sync. Inspect and regenerate.'
}
'Native collector matches the current sources.'
```

Confirm that `-ListChecks` excludes manual-only checks and that scope annotations agree with the documented scope. Check count is deliberately not hard-coded here; it will grow as the collection evolves.

## 3. Collector validation

Only use a lab or a separate copy containing synthetic SELECT fixtures for negative/error tests. Never replace actual source queries in a distributed release with fixtures. Start with a new session and known authorization.

| Test | Expected behavior |
| --- | --- |
| Run the native collector with settings left empty | Abort before any assessment query. |
| Wrong expected database, invalid scope, unsupported engine, open/implicit transaction | Abort at preflight. |
| Instance scope | Instance and current-connection checks only; local msdb reads explicitly included. No database-context switching. |
| Database scope | Current-database and current-connection checks only; no instance inventory, msdb history or mixed containment check. |
| Both scope | All current annotated automated checks for the instance and selected database only. |
| Native query produces zero rows | Separate `collected` status row; absence of evidence not interpreted as secure. |
| Native permission/invalid-column error | SQL error number/message in an `error` status result; later checks continue for ordinary catchable errors. |
| Native client cancellation or disconnected session | May stop batch; missing final marker indicates incomplete execution. Do not assume unreported checks completed. |
| `-ListChecks` or `-GenerateSql` | Offline only; no SQL connection or implicit file write. |
| PowerShell `-CheckId` with multiple domains or repeated IDs | Exactly the selected unique IDs, in module order. |
| PowerShell `-Module` with mixed-scope domain | Only in-scope automated checks. |
| PowerShell unknown/manual-only ID, mismatched scope, both selection parameters, missing source module or duplicate source ID | Reject before connecting. |
| PowerShell certificate mismatch or untrusted certificate | Connection fails; no trust bypass. |
| PowerShell timeout or permission error | `error` or `partial` with diagnostic and any retained rows; remaining checks continue if connection is open. |
| PowerShell connection no longer open | Remaining checks reported as `not_run`; no automatic reconnect. |
| PowerShell empty, single-row and multi-row results | One result object per attempted check; result-set columns retained and correct row counts. |
| PowerShell JSON with NULL, binary and datetime values | NULL preserved, binary hexadecimal, UTC collection timestamp and local source timestamps not conflated. |
| Run PowerShell from a different working directory | Trusted source scripts resolve relative to collector. |

Inspect native status rows and all PowerShell result objects. A final native marker or successful process exit does not guarantee every check succeeded. Errors and empty results must remain distinguishable. Use the same authorized target and account when comparing collectors; the connection-specific observations may differ.

## 4. Domain validation

Compare with independent known lab configuration; test relevant optional features present and absent. Do not perform active tests against production controls as part of this collection.

| Domain | Representative validation |
| --- | --- |
| System Information | Compare version/edition, instance identity, selected database and visible database list; Windows vs Linux host metadata. |
| Security Configuration | Compare configured and running settings, database trust flags and current-database settings without changing configuration. |
| Authentication | Compare known Windows/mixed mode, the current connection scheme and contained authentication settings; no login attempts against other identities. |
| Password Policy | Verify SQL login flags and LOGINPROPERTY values with synthetic logins, policy-enabled/disabled cases and applicable host policy. Do not retrieve hashes. |
| Account Management | Confirm renamed built-in administrator SID, disabled login, contained user, guest CONNECT, database ownership and potential orphaned user interpretation. |
| Privilege Management | Compare fixed and custom server roles, explicit grants/denies and current effective permissions; no impersonation. |
| Access Control | Check known database roles, schema ownership, object/column permission exceptions and current effective permissions. |
| Logging & Auditing | Compare configured vs running audits, server/database specifications and Extended Events session metadata. No log or event payloads. |
| Encryption | Test TDE, absent and present keys/certificates, Always Encrypted metadata and version-dependent availability. No key material or encrypted data. |
| Network Security | Compare current TCP or local transport, listener metadata, aggregate encryption counts and HADR endpoints where available; no active scanning. |
| Integration Security | Compare configured local linked-server mappings, credential metadata and CLR/external source inventory; no remote connection or credential identity/secret retrieval. |
| Backup & Recovery | Compare visible local msdb records for known synthetic backup history; consider copy-only, time windows, missing history and large tables. No backup/restore/verification commands executed by the collector. |

## 5. Operational impact and evidence handling

- Compare configuration before and after a lab run. The scripts must not intentionally modify settings, identities, permissions, business records or external systems.
- Monitor resource use, blocking and query duration. Read-only queries can still be expensive. In particular inspect permission inventories and backup history aggregations before production use; use selected queries or a shorter history window if needed.
- Verify no connections to linked servers, external data sources or key stores are initiated by collection. SQL client authentication, name resolution and certificate validation can have their normal infrastructure side effects.
- Inspect evidence and error diagnostics for sensitive values; ensure no password hashes, secrets, private keys, provider strings, audit payloads or business data are collected by default. Names and configuration metadata may themselves be sensitive.
- Preserve the repository revision, target, client, scope, UTC collection time, result-set schema, errors and known visibility gaps. Store evidence outside the repository. Do not commit credentials or real assessment output.

## 6. Record results

For each test or relevant exception, record:

```text
Date (UTC):
Repository revision:
SQL Server version / edition / OS:
Database and compatibility level:
Client / PowerShell version / driver:
Authorized account and permission context:
Check IDs or collector scope:
Expected behavior:
Observed behavior and diagnostic:
Result: passed / failed / blocked / not applicable
Limitations and follow-up:
```

Validation status may advance to `tested` only with recorded environment and results. Do not claim support for versions or configurations that were not tested. Runtime validation is independent of the presence or effectiveness of a security control.

## References

- [TRY...CATCH](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/try-catch-transact-sql)
- [Metadata visibility](https://learn.microsoft.com/en-us/sql/relational-databases/security/metadata-visibility-configuration)
- [System.Data.SqlClient connection strings](https://learn.microsoft.com/en-us/dotnet/api/system.data.sqlclient.sqlconnection.connectionstring)
- [Security policy](../SECURITY.md)

## QA-FIX-02 — diagnostic privacy (2026-12-14)

Addresses SEC-001. PowerShell query failure `Diagnostic` and each `SqlErrors.Message` now use fixed text; Number, Severity and State remain available. Setup, connection, preflight and cleanup exceptions terminate with fixed explanations. The native SQL generator and committed `collect-all.sql` now return `ERROR_NUMBER()` and a fixed diagnostic instead of `ERROR_MESSAGE()` for each catch block. Successful status and result schemas and all 61 domain queries remain unchanged. The generator and generated native file receive the same diagnostic change; the native PowerShell generation equality test is provided but not executed here.

No raw-message switch is introduced. Native SQL clients can independently show server errors, informational messages or partial output; PowerShell error histories, provider traces and logs may also retain underlying exceptions. This change only limits the collector's explicit diagnostic output; it does not sanitize the client, host, or evidence values. Protect all assessment output. Existing README wording will be reconciled at release consolidation.

| Test | Result |
| --- | --- |
| 61 generated catch blocks preserve numeric error codes and use fixed messages | Passed static comparison |
| 61 original generated query bodies and source files unchanged | Passed static comparison |
| `test-collector.ps1` native syntax, inventory, exact SQL regeneration and diagnostic source checks | Included; pending PowerShell execution |
| Native SQL Server/provider errors with synthetic sensitive text, connection/preflight and cleanup failures | Pending |

Run `./MSSQL/test-collector.ps1` offline. In an authorized lab, provoke controlled permission/timeout/preflight errors with synthetic markers; verify structured diagnostic output excludes those markers, statuses remain accurate, and separate native-client streams are protected. Native SQL and PowerShell execution were unavailable during QA-FIX-02.
