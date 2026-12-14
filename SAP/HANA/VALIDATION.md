# SAP HANA Validation

## Status

Implemented, static review and offline collector tests only. Intended baseline: HANA 2.0 SPS 07–08; on-premises or equivalently privately managed. No HANA server, native HANA parser, `hdbsql` or `hdbcli` driver was available. No live queries, actual connection, or runtime TLS/reconnection tests were performed. Results from fake connections are not SAP evidence.

## Consolidation record

Date: 2026-12-12. Environment: Debian GNU/Linux 13, Python 3.13.5. Inputs: supplied repository ZIP, subsequent AS ABAP delta packages and all five HANA delta packages. No independently verified GitHub merge. See [README.md](README.md) for the domain inventory (125 documented, 27 default, 39 opt-in, 59 manual-only). There are 24 domain SQL scripts. The original SQL and individual check bodies are unchanged; each domain introduction replaces the outdated no-collector statement with the platform README link.

| Offline validation | Result |
| --- | --- |
| Documentation inventory, unique/sequential check IDs and automated classification | Passed |
| 66 exact SQL bodies mirrored between domain Markdown and scripts | Passed |
| 27 default checks have only Database or Connection scope | Passed |
| 39 opt-in checks separately classified; 59 manual checks excluded | Passed |
| Single SELECT structural screening and expected result aliases | Passed (not a native SQL parse or semantic proof) |
| Full and abbreviated HANA check-ID cross-references; relative links | Passed |
| Official reference URLs inspected structurally | Passed; availability and revision-specific applicability not comprehensively verified |
| Python compilation and offline inventory | Passed |
| Offline collector tests (10) with fake driver results and modified local copies | Passed |
| Delta ZIP integrity and unchanged domain SQL/check bodies | Passed |
| Native SQL parsing, catalog columns, driver configuration and runtime behavior | Pending |

Reproduce from repository root (no database or SAP driver required):

```sh
python -m py_compile SAP/HANA/collect-all.py SAP/HANA/test-collector.py
python SAP/HANA/collect-all.py --list
python SAP/HANA/test-collector.py
```

The fake-connection tests cover default and explicit opt-in dispatch, invalid selection rejection, extended-scope and SYSTEMDB guards, identity mismatch or unavailable identity, normal results, native-style SQL failure and subsequent `not_run` records, empty/capped rows, altered SQL and missing scripts. The offline checks do not prove driver connection properties, effective query semantics, server behavior, actual authorization or SQL safety for arbitrary modified inputs. Review trusted source files and use least-privilege accounts.

## Applicability and pending native validation

| Environment | Status |
| --- | --- |
| SPS 07 SYSTEMDB | Pending |
| SPS 07 tenant | Pending |
| SPS 08 SYSTEMDB | Pending |
| SPS 08 tenant | Pending |
| Scale-out, replication and restricted-feature deployments | Pending; separately scoped |
| Python driver and hdbsql execution on supported client OS | Pending |

Use a separately authorized non-production environment, dedicated accounts and synthetic or sanitized evidence. Verify installed revisions and client version. Confirm view/column availability, native data types, configured/effective semantics, privilege filtering and resource use check by check. Execute identity first; validate Database/Connection scope independently for each SYSTEMDB and tenant. Run opt-ins only with full scope approval. Validate that the selected userstore key, trusted certificate configuration and disabled routing/reconnect options behave as intended, and that mismatched or unavailable identity prevents subsequent queries. Connection interruption behavior must be validated in an approved test environment, not by disrupting production. Confirm output protection and exit statuses. Compare manual paths with release-specific SAP documentation and owner evidence. Record tested version, scope, result coverage, actual errors and known incompatibilities before changing validation status.

No empty result, unsupported view, denied access, stale evidence or test success proves a security control's absence or effectiveness. Keep native diagnostics in protected assessment storage; do not commit evidence.

## QA-FIX-02 — result integrity and diagnostic privacy (2026-12-14)

Addresses QA02-001 and SEC-001. Validate nonempty, nonblank and case-insensitively unique column labels; exact width of each fetched row; mandatory `CheckId` and `CollectedAtUtc` columns; matching check ID and non-null collection timestamp for retained rows before publishing results or checking initial identity. Malformed results are not published, the current check is `error`, remaining checks are `not_run`, and exit code is 2. Existing valid empty and capped-result behavior remains `partial`, and identity failure remains terminating. No SQL or scope changes.

Replace raw exception strings with fixed diagnostic text, exception type and a numeric first exception argument when available. Connection and cleanup errors use structured records, and setup/collection failure stderr is generic. These fields are diagnostic hints, not verified SAP error-code semantics. No raw-message mode. Native client/driver logs and actual evidence may independently contain sensitive data; protect them. Existing README wording will be reconciled during release consolidation.

| Test | Result |
| --- | --- |
| `python SAP/HANA/test-collector.py` | 14/14 passed (including 8 malformed-result subcases, malformed identity, cleanup error and synthetic secret redaction) |
| 125 documented / 66 automated checks, SQL and mode inventory | Passed offline |
| Native HANA / hdbcli behavior, metadata types and error-code mapping | Pending |

The existing tests use fake drivers only. Native testing should additionally verify setup, connection and close failure handling, code representation and protected client logging. No runtime validation status upgrade.
