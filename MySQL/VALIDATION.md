# MySQL / MariaDB Validation

**Status: draft; static consolidation review completed.** Native syntax, runtime, permissions and PowerShell/provider behavior remain unverified. Do not treat static format checks as engine parser validation or a security verdict.

## Compatibility targets

| Engine | Version family | Native syntax | Runtime | Notes |
| --- | --- | --- | --- | --- |
| MySQL | 8.0 | Pending | Pending | Minor-release, edition and plugin differences |
| MySQL | 8.4 | Pending | Pending | Removed legacy variables, component differences |
| MariaDB | 10.11 | Pending | Pending | Optional plugins and Performance Schema |
| MariaDB | 11.4 | Pending | Pending | Replication status and encryption interface differences |

Managed services, forks, older and newer releases, cluster configurations and restricted accounts have not been tested. The native collectors' version checks are conservative reported-version guards, not compatibility or server-identity attestations. No client, database server or PowerShell executable was available in the consolidation environment.

## Static consolidation review — 2026-12-10

Source baseline: the six previously delivered MySQL module ZIPs; root README from the Linux consolidation package. This is not a fresh export of the current GitHub branch. All domain files were inspected for structural consistency; a targeted correction to MYSQL-SYS-005 changes schema comparison to exact binary matching in the documentation and domain SQL, in line with later database-scoped checks. This may omit records when name normalization differs. All other standalone automated queries are unchanged.

| Domain | Documented | Automated | Manual only |
| --- | ---: | ---: | ---: |
| System Information | 7 | 6 | 1 |
| Security Configuration | 9 | 6 | 3 |
| Authentication | 7 | 3 | 4 |
| Password Policy | 9 | 5 | 4 |
| Account Management | 8 | 2 | 6 |
| Privilege Management | 12 | 6 | 6 |
| Access Control | 11 | 8 | 3 |
| Logging & Auditing | 13 | 10 | 3 |
| Encryption | 10 | 7 | 3 |
| Network Security | 11 | 8 | 3 |
| Integration Security | 13 | 10 | 3 |
| Backup & Recovery | 9 | 4 | 5 |
| **Total** | **119** | **75** | **44** |

Automated applicability: 36 shared, 23 MySQL-specific, 16 MariaDB-specific. Scope annotations across the source inventory: 59 instance, 8 database, 8 connection. Eligible counts (before version/edition/interface/permission effects):

| Engine | Instance | Database | Both |
| --- | ---: | ---: | ---: |
| MySQL | 51 | 13 | 59 |
| MariaDB | 45 | 13 | 52 |

| Validation activity | Result |
| --- | --- |
| Unique documentation and automated IDs | Passed (119 / 75) |
| Exact titles and query text in Markdown / SQL | Passed (75) |
| Manual-only checks excluded | Passed (44) |
| Automated source format and file engine annotations | Passed |
| Static screening for common write/administration keywords and direct `mysql.*` table reads | Passed; not a full SQL parser/security proof |
| Native collector generated content, decoded query equality and scope guard presence | Passed (59 / 52 blocks) |
| Generator execution and `--check` | Passed |
| Generator rejection fixtures (stale output, duplicate ID, engine mismatch, extra statement, malformed scope) | Passed |
| Native collector engine/scope guard behavior on server | Pending |
| Native SQL parsing/execution | Pending |
| PowerShell parser, discovery, filtering and result serialization | Pending |
| Provider timeout, diagnostics and connection-loss handling | Pending |
| Manual check execution | Pending |

## Suggested validation procedure

Use isolated, approved non-production systems with synthetic accounts, schemas, views, roles and optional plugins. Do not add credentials or actual business data to fixtures. Keep test output private.

1. Run `python3 MySQL/generate-collectors.py --check` from the repository root. Compare the source blocks with the Markdown and inspect any changes. Python is only a maintainer dependency.
2. Validate PowerShell syntax without executing the wrapper:

   ```powershell
   $tokens = $null; $errors = $null
   $null = [System.Management.Automation.Language.Parser]::ParseFile(
       (Resolve-Path './MySQL/collect-all.ps1').Path,
       [ref]$tokens, [ref]$errors)
   $errors
   if ($errors.Count -ne 0) { throw 'Syntax errors' }
   ```

3. Run offline `-ListChecks` (expect 75) and verify module/ID selection, duplicate handling, malformed source and invalid/manual ID rejection. Validate that no connection is opened during discovery.
4. On each engine/version, execute individual applicable SELECTs with an authorized account. Record returned columns, missing optional variables, empty results and errors. Test both a restricted account and a separately authorized metadata-review account. Do not elevate just to remove an error. Test version-specific and optional components where available.
5. Run both native collectors in their intended engines with all three scopes. Verify that default unconfigured scope, wrong engine/version, missing database, and wrong database produce no selected evidence queries. Use case-distinct schema names where supported to test the scope correction. Validate that database-only mode does not dispatch instance checks. Check preflight and dispatch markers, empty results, server errors and client stop-on-error behavior. Never use a production system for these negative tests.
6. Test the PowerShell wrapper with an approved already-open connection and verified TLS. Check engine and database mismatch rejection, exact selection, nullable/empty results, numeric and textual error diagnostics, JSON output, provider timeouts, context changes and disconnect handling. Compare output to standalone queries. Check that the connection remains caller-owned and that no reconnect or database change occurs.
7. Verify documented manual procedures separately with the applicable engine, edition, privileges and scope. Inspect credential-bearing projections, avoid full account or log dumps, and record any exceptions or unintended side effects.
8. Record server version, edition, provider/client version, platform, privileges, selected scope, date, check IDs and results. Distinguish unsupported, insufficiently visible, error and empty evidence from verified configuration. Mark specific tested configurations only after execution evidence exists.

## Known limitations

- Both SQL collectors require SQL prepared statements and reserve session-local variables and a prepared statement name. Use a fresh dedicated connection; run from the start and close it afterward. The native files do not implement per-query exception handlers or timeouts; stop on errors and retain the client diagnostics.
- The optional wrapper assumes the supplied provider and connection are configured safely; it does not enforce TLS, authentication or reconnect policy itself. It buffers results in memory and has not been tested under PowerShell or against a live provider.
- Metadata visibility, disabled instrumentation, missing plugins, and edition or release differences may produce empty results or errors. No automated compliance assessment or automatic privilege escalation is implemented.
- Source parsers accept only the existing narrowly formatted SELECT blocks. They do not prove that future SQL is safe. Trust and inspect the repository content.
- Manual procedures, backup availability, actual event delivery, negotiated replication encryption and external configuration are not established by default metadata collection.

## QA-FIX-02 — result integrity and diagnostic privacy (2026-12-14)

Addresses QA01-003, QA01-004 and SEC-001 in the optional PowerShell wrapper. Check IDs, applicability, standalone queries and generated native collectors are unchanged. The wrapper compares the original version, version comment, current database, session ID and matched account before and after each query, including ordinary query errors, after disposing the reader and command. A failed/mismatched context or cleanup is terminating and withholds the current check's entire result; earlier results remain available. This is a point-in-time comparison, not proof against transient context changes; keep a dedicated, non-reconnecting, non-multiplexed caller-owned connection. No connection is opened, closed or changed by the wrapper.

A successful result requires at least one result-set schema with unique nonblank column names, `CheckId` and `CollectedAtUtc`. Rows must match the selected ID and have a non-null collection timestamp. A schema with zero rows remains `collected`; absent schema is `error` (`MissingResultSet`). A malformed or interrupted set is discarded; prior completed sets can be retained as `partial` only if post-context verification succeeds. Native type and timestamp semantics remain to be tested.

The `Diagnostic` object retains Type, Message (fixed explanation), Number (integer when available) and SqlState (five uppercase alphanumeric characters when available). No raw provider message is deliberately copied. Setup/context and cleanup failures return generic terminating errors. Native clients and PowerShell/provider error histories or tracing can independently contain raw diagnostics. Restrict access to all output, and do not commit evidence. The README's pre-QA wording will be reconciled in release consolidation.

| Test | Result |
| --- | --- |
| Native MySQL/MariaDB generator `--check` (59 / 52 blocks) | Passed offline; generated SQL unchanged |
| Source inventory and domain SQL preserved | Passed by archive comparison |
| `test-collector.ps1` syntax, inventory and fake ADO.NET scenarios (both engines) | Included; pending native PowerShell execution |
| Native providers, context failure timing, cleanup, permission errors, valid empty/no schema, malformed result, partial result and disconnect | Pending |

Run `./MySQL/test-collector.ps1` under Windows PowerShell 5.1 (then separately PowerShell 7). The harness exercises valid/empty/missing/bad schema, wrong ID, provider exception with mock secret, and post-context change/failure. Verify partial multi-result sets and cleanup failure with an approved test provider separately. No native database tests or native PowerShell parsing were performed in the QA environment.
