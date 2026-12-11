# PostgreSQL Validation

## Status

**Implemented, draft / static review only.** Intended baseline: core PostgreSQL 15, 16, 17 and 18. Optional extensions/modules and vendor forks are not guaranteed compatible. No PostgreSQL server, native SQL parser, psql client or PowerShell runtime was available in the consolidation environment. No claim of syntax-valid or runtime-tested SQL/PowerShell is made.

Validation is distinct from assessment findings and collection status. A successful query does not establish a security control's effectiveness. Missing rows, SQL NULL, unavailable parameters, permission limitations and native errors must remain distinct from a negative finding.

## Consolidation record

Date: 2026-12-10. Environment: Debian GNU/Linux 13 container, Python 3.13.5. Inputs: six delivered PostgreSQL module ZIPs and the previous MySQL/MariaDB consolidation README. No fresh GitHub repository export was used. No domain query or Markdown check was changed during consolidation. Reference documentation was reviewed for psql and connection-context behavior, search-path semantics and the optional Npgsql provider. The scope selection logic and guard statements have only been inspected structurally.

| Domain | Documented | Default | Manual |
| --- | ---: | ---: | ---: |
| System Information | 7 | 6 | 1 |
| Security Configuration | 9 | 6 | 3 |
| Authentication | 10 | 4 | 6 |
| Password Policy | 7 | 3 | 4 |
| Account Management | 7 | 5 | 2 |
| Privilege Management | 10 | 7 | 3 |
| Access Control | 15 | 10 | 5 |
| Logging and Auditing | 12 | 8 | 4 |
| Encryption | 9 | 6 | 3 |
| Network Security | 8 | 4 | 4 |
| Integration Security | 15 | 10 | 5 |
| Backup and Recovery | 10 | 6 | 4 |
| Total | 119 | 75 | 44 |

Scope totals: 35 Instance, 21 Database, 19 Connection. Instance mode includes 54 checks, Database mode 40, Both 75. No opt-in checks. Counts describe expected dispatch, not successful runtime execution.

### Executed offline tests

| Test | Result |
| --- | --- |
| All six packages present; twelve documentation files and twelve domain scripts | Passed |
| 119 unique documented IDs; 75 unique automated IDs | Passed |
| Automated query bodies and titles match the corresponding Markdown | Passed |
| 44 documented manual-only checks excluded | Passed |
| Query structure: single SELECT, terminal semicolon, output aliases, no psql backslash commands | Passed (structural only) |
| Selected restricted catalog/function and statement-token screening | Passed (not semantic safety proof) |
| Deterministic generated output, including byte-exact regeneration | Passed |
| Generated native collector contains all 75 exact original query bodies and begin/end markers | Passed |
| Native scope branches match annotations, all psql conditional blocks balanced | Passed (static only) |
| Offline generator rejects duplicate SQL IDs and duplicate documented IDs | Passed |
| Offline generator rejects malformed scope annotations and extra SQL statements | Passed |
| Offline generator rejects documentation mismatch and automated manual-only blocks | Passed |
| Offline generator rejects missing domain script (with remaining documentation) and linked script | Passed |
| Stale generated file detected by `--check` without modifying it | Passed |
| Relative links in PostgreSQL documentation and updated root README resolve in reconstructed checkout | Passed |
| Final ZIP integrity and merge test | Passed |
| PostgreSQL native query parsing/execution and psql control flow | Pending |
| PowerShell native parser, inventory and execution | Pending |

Reproduce generator verification from repository root:

```sh
python3 PostgreSQL/generate-collector.py --check
```

The generator tests used temporary copies and deliberate local mutations; no database was accessed. Tests of the Python generator do not establish that the independently implemented PowerShell parser behaves identically. Structural checks are not a SQL parser, runtime sandbox or protection against malicious source files. A domain missing both documentation and SQL may not be detected; compare against the expected inventory.

## Target matrix

| Server version | Intended | Native syntax / runtime | Particular coverage |
| --- | --- | --- | --- |
| 15 | Yes | Pending | Legacy role inheritance, HBA line numbers, missing newer settings |
| 16 | Yes | Pending | Membership INHERIT/SET options, ordered HBA include files |
| 17 | Yes | Pending | Version-specific predefined roles, timeout and WAL settings |
| 18 | Yes | Pending | Connection logging, TLS settings, passwordcheck minimum length and newer replication metadata |

Test both ordinary roles and specifically authorized metadata readers, with and without relevant optional modules. Include primary/standby, Unix socket/TCP/TLS/GSSAPI where available, varied ACLs/RLS, and different database encodings, collations, role names and schema paths. Use synthetic objects and isolated test databases; do not generate authentication failures or perform active tests against production systems. Test managed services separately; catalog visibility and unsupported settings may differ.

## Pending native validation procedure

Use the isolated authorized test environment and inspect [README.md](README.md) before execution. Establish an approved endpoint connection; never paste credentials into source or reports.

1. Run each automated SELECT independently on each intended server version. Record ID, version, role, database, relevant optional features, row count, native diagnostics and observed result schema. Successful syntax and successful execution are separate observations. Include ordinary/limited roles, empty result sets and unavailable optional parameters; do not broaden privileges just to clear errors.
2. Test `psql -X -f` on the intended client versions in fresh dedicated sessions with no active transaction. Verify valid scope counts 54/40/75, exact expected database checks, invalid/missing scope or expected database, unsupported server versions, and path refusal (pg_catalog not first / temporary schema present). Confirm `TSR_COMPLETE` only on full success and that out-of-scope queries do not run. Verify SQL error behavior, nonzero batch exit, native errors and incomplete markers. Include names containing spaces, quotes, backslashes and case differences to verify literal interpolation. Do not treat static branch checks as proof of runtime enforcement.
3. Test context loss and session changes in an isolated fixture or mocked provider. The collectors should stop rather than reconnect, change database or continue on unknown context. The native collector may already have printed a result before a failing post-query guard; discard it. Context guards are not atomic with the evidence statements and cannot independently prove endpoint identity, prevent unsafe pooling, or establish that all schemas are trusted.
4. Check PowerShell syntax independently (PowerShell 7):

```powershell
$tokens = $null
$errors = $null
$path = (Resolve-Path '.\PostgreSQL\collect-all.ps1').Path
[void][System.Management.Automation.Language.Parser]::ParseFile($path, [ref]$tokens, [ref]$errors)
if ($errors.Count -ne 0) { $errors; throw 'PowerShell syntax validation failed' }
```

5. Run `-ListChecks` and filtered inventory offline; test invalid IDs, manual IDs, duplicate IDs in source, malformed annotations, unknown modules and mixed selection parameters. On an authorized, already-open dedicated Npgsql connection test each scope, selection filtering, wrong expected database, NULL/empty/large result sets, provider value types and JSON serialization. Test ordinary SQL errors, SQLSTATE 42501, timeouts, partial result reading, provider cleanup errors and connection loss. Verify only context-confirmed results are emitted and no raw provider error message is returned by the wrapper; the provider itself may emit notices or logging. Confirm it does not close, reconnect or roll back caller transactions. Test only with no active/ambient transaction and no multiplexing or transaction pooling. An aborted or externally changed context should terminate the collection; do not automatically repair it.
6. Review manual procedures individually using approved existing evidence. HBA file views, role/parameter overrides, subscriptions, user mappings, key/storage and backup evidence are not automated. Confirm sensitive values remain excluded. Do not execute a role change, foreign query, authentication test, backup, restore or other security-changing operation to validate collection.

## Known limitations and decisions

- Native full collector uses psql client meta-commands, so it is not portable to arbitrary SQL editors. Stops on first native error; use the optional wrapper or individual checks for continued collection. Native command timeout is caller-managed.
- Both collectors require the exact expected database in every scope; PostgreSQL always has a connected database. Neither automatically selects databases or expands scope.
- Search-path and backend guards are detection safeguards, not a sandbox. The analyst must use a trusted connection and search path without untrusted writable schemas. No attempt is made to modify the path because that would change session evidence. Guard queries add metadata reads and may themselves appear in logs.
- PowerShell provider behavior and output types are untested; no provider is bundled or installed. No independent TLS or endpoint verification is performed by either collector. Native errors/notices may disclose details; structured diagnostics intentionally omit raw provider messages.
- Metadata visibility, optional features, version-specific fields and large object inventories affect results and cost. No global effective privilege calculator, active RLS test, TLS handshake test, credential retrieval, backup validation or SIEM event verification is performed.
- Source review and ZIP assembly used the previously delivered archives, not the live repository; compare root README changes against your current checkout before merging.

## Record future tests

Record date, repository commit, client/server versions, operating system, approved scope, role/visibility, optional features, check IDs, expected and actual collection statuses, native errors (sanitize separately), environment limitations and test outcome. Keep assessment output and credentials outside this repository. Update this document and relevant check notes only with verified observations.

See [platform README](README.md), [design principles](../docs/DESIGN_PRINCIPLES.md) and [security policy](../SECURITY.md).
