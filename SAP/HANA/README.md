# SAP HANA Security Review

Configuration and observational evidence for authorized SAP HANA 2.0 SPS 07–08 reviews (on-premises or equivalently privately managed). SAP HANA 1.0, SAP HANA Cloud and dedicated XS application security reviews are outside this baseline. **Implemented; static review and offline collector tests only. Native SQL, client and live runtime validation pending.** See [VALIDATION.md](VALIDATION.md).

## Security domains

| Domain | Documentation | ID prefix | Default | Opt-in | Manual |
| --- | --- | --- | ---: | ---: | ---: |
| System Information | [Checks](checks/system-information.md) | `SAPHANA-SYS` | 4 | 2 | 1 |
| Security Configuration | [Checks](checks/security-configuration.md) | `SAPHANA-CFG` | 1 | 5 | 1 |
| Authentication | [Checks](checks/authentication.md) | `SAPHANA-AUTH` | 2 | 3 | 4 |
| Password Policy | [Checks](checks/password-policy.md) | `SAPHANA-PWD` | 6 | 2 | 3 |
| Account Management | [Checks](checks/account-management.md) | `SAPHANA-ACC` | 3 | 3 | 2 |
| Privilege Management | [Checks](checks/privilege-management.md) | `SAPHANA-PRV` | 2 | 4 | 3 |
| Access Control | [Checks](checks/access-control.md) | `SAPHANA-ACL` | 2 | 3 | 4 |
| Data Protection and Tenant Isolation | [Checks](checks/data-protection-and-tenant-isolation.md) | `SAPHANA-DAT` | 0 | 3 | 7 |
| Logging and Auditing | [Checks](checks/logging-and-auditing.md) | `SAPHANA-LOG` | 1 | 3 | 5 |
| Encryption | [Checks](checks/encryption.md) | `SAPHANA-ENC` | 2 | 2 | 5 |
| Network Security | [Checks](checks/network-security.md) | `SAPHANA-NET` | 0 | 3 | 5 |
| Integration Security | [Checks](checks/integration-security.md) | `SAPHANA-INT` | 2 | 3 | 4 |
| Backup and Recovery | [Checks](checks/backup-and-recovery.md) | `SAPHANA-BAK` | 2 | 3 | 7 |
| Patch Management | [Checks](checks/patch-management.md) | `SAPHANA-PAT` | 0 | 0 | 8 |
| **Total** | **125 documented** | **66 automated** | **27** | **39** | **59** |

## Scope and prerequisites

| Scope | Meaning |
| --- | --- |
| Database | Exactly the connected, approved SYSTEMDB or individual tenant. |
| SystemDB | SYSTEMDB specifically, not a tenant; confirm identity before collection. |
| Tenant | A separately approved tenant; no automatic traversal or connection from SYSTEMDB. |
| System | System-wide metadata or visible configuration layers; separate explicit approval required. |
| Connection | The current dedicated SQL session only. |
| Host | Approved hosts and their metadata; use filtered owner evidence for narrower scope. |
| Landscape | Separately approved replication/integration context; no partner connections. |

- Use a trusted repository revision and dedicated authorized connection, outside any application transaction. Confirm the endpoint/site independently (SID and database name are not globally unique), then compare `SAPHANA-SYS-001` with the approved SID and database. Stop on mismatch, missing evidence or uncertainty. Check installed revision and feature applicability before broader collection.
- Catalog visibility depends on the principal, privileges and release. Do not grant `CATALOG READ`, `DATABASE ADMIN`, `INIFILE ADMIN` or other broad privileges to fill gaps. Request existing scoped owner evidence when needed.
- No database switching, application data retrieval, cross-database queries against application data, remote source execution, credential export, configuration change, authentication testing, backup or recovery operations. Internal view processing, connection authentication, resource use and logging are normal operational effects.
- Stored `DEFAULT`, `SYSTEM`, `DATABASE` and `HOST` configuration layers do not establish effective service values. Some queries expose metadata across visible layers even from a tenant. Read every check's Notes before selection; if approval does not cover all visible rows/layers/hosts, use filtered owner evidence instead.

## Standalone collection

Use the fenced SQL in the documentation in an existing authorized SQL client (for example `hdbsql` or an approved cockpit SQL console). SQL statements are independently usable, schema-qualified and mirrored in `scripts/<domain>.sql` (default) or `scripts/<domain>.opt-in.sql` (explicit opt-in). Review the full selected SQL; execute identity first and stop if it does not match. Run opt-in statements individually only after approval. No Python dependency is required for this workflow. Manual checks use existing owner evidence or explicitly documented display procedures; never execute them as a batch.

## Optional full collector

[`collect-all.py`](collect-all.py) discovers the exact reviewed SQL in the domain scripts, checks it against documentation and executes selected statements with the SAP HANA Client Python DB API (`hdbcli`). It is not a scanner. The optional driver is the only external Python dependency; use an approved SAP client/driver version compatible with the installed database and Python (3.10+ for the wrapper). Install separately from an approved source, not automatically. No generated all-in-one SQL is provided: the wrapper can enforce target identity in the same session and handle native execution failures without depending on client-specific SQL scripting or reconnect behavior.

Offline inventory (no driver or database connection):

```sh
python SAP/HANA/collect-all.py --list
```

Example from the repository root (replace all example values):

```sh
python SAP/HANA/collect-all.py --key TSR_TENANT1 --expected-sid ABC --expected-database TENANT1 --revision YOUR_COMMIT --output /secure/evidence/hana-default.jsonl
```

Add a specific opt-in check only after reviewing its Notes and obtaining explicit approval for its full result scope:

```sh
python SAP/HANA/collect-all.py --key TSR_TENANT1 --expected-sid ABC --expected-database TENANT1 --revision YOUR_COMMIT --output /secure/evidence/hana-accounts.jsonl --opt-in SAPHANA-ACC-002
```

For approved system-wide inventory in SYSTEMDB:

```sh
python SAP/HANA/collect-all.py --key TSR_SYSTEMDB --expected-sid ABC --expected-database SYSTEMDB --revision YOUR_COMMIT --output /secure/evidence/hana-system.jsonl --opt-in SAPHANA-SYS-005 --approve-extended-scope
```

- Supply an existing caller-managed `hdbuserstore` key configured for one explicitly approved endpoint/database; verify its endpoint/site, trust and any client routing/failover configuration before use. The tool does not create, list or modify keys. It opens one dedicated connection (initial authentication is unavoidable), requests TLS and certificate validation, disables reconnection/SELECT retries and statement distribution, and closes the connection afterward. `--ssl-trust-store` optionally selects an approved CA store; no insecure fallback. Driver handling of these settings and initial endpoint routing still requires live validation. If not compatible, use the existing-session workflow instead.
- Default selection is all 27 default checks; run only when all are approved. Repeated `--opt-in CHECK_ID` adds explicitly approved checks, never all automatically. Any opt-in outside Database/Connection scope requires `--approve-extended-scope`, acknowledging all visible hosts, layers, identifiers and applicable system/landscape metadata for the named checks. SYSTEMDB-only checks (including DAT-001–003 and SYS-006) are rejected when the expected database is a tenant. This flag does not authorize or filter data by itself. Narrower reviews must use individual procedures and owner evidence.
- Identity query is first on the same connection. No later check runs on mismatch, missing identity, connection failure or first execution error. No retry or privilege adjustment. Remaining selected checks are marked `not_run` on handled failures. Empty results and row-cap truncation are `partial`; the tool continues after those (except identity). Exit 0 means nonempty, uncapped results for all selected checks, not complete catalog visibility or a security verdict; exit 2 indicates a detected failure or partial result. An interrupted process or I/O error may leave incomplete evidence; compare the run header's selected IDs against emitted records.
- Output is newline-delimited JSON (run header followed by per-check records with columns and rows, restricted structured diagnostics where available, UTC and collection status). The collector validates column names, row widths and mandatory metadata before emitting evidence; malformed results fail closed. Raw provider messages are not retained to reduce exposure of confidential information. Non-JSON-native values are represented as strings. `--max-rows` defaults to 10,000 rows per check and limits client-retained rows, not server work or query duration. Backup catalog and broad grant queries remain opt-in; agree resource limits with the owner. Stop manually if unexpected impact occurs.
- Output must be a new file outside the repository in a pre-existing, access-restricted directory. Exclusive file creation requests owner-only POSIX permissions; on Windows verify ACLs separately. No uploads, telemetry or overwrite. Native client and provider diagnostic channels may still include confidential identifiers; protect them too. Do not publish assessment output. Record actual client version, endpoint/site alias, effective privileges and any missing visibility separately. Current connection checks describe the collector's own TLS-enabled session, not all other connections or global enforcement.

## Collection overview and interpretation

Start with SYS/CFG (context and configuration); correlate AUTH/PWD/ACC/PRV/ACL (assigned versus effective access), DAT (tenant boundaries), LOG (configured versus observed logging), ENC/NET/INT (transport and trust) and BAK/PAT (recovery and maintenance). Avoid duplicate collection if evidence remains applicable to the same scope and time. Distinguish policy, assignment, actual runtime state and historical evidence. A successful backup record is not a restore test; a version is not evidence that every applicable security correction is implemented.

Record check ID, repository revision, UTC, approved SID/database and scope, source/client, observation time and collection status (`collected`, `partial`, `not_applicable`, `not_supported`, `access_denied`, `not_run`, `error`). The collector uses conservative `error` for unclassified native failures; analysts can classify them after inspection. Empty or privilege-filtered data, unsupported metadata and errors cannot establish absence or compliance. No risk or compliance scores are generated.

## References

- [SAP HANA Client Python programming](https://help.sap.com/docs/SAP_HANA_CLIENT/f1b440ded6144a54ada97ff95dac7adf/f3b8fabf34324302b123297cdbe710f0.html)
- [SAP HANA User Store](https://help.sap.com/docs/SAP_HANA_CLIENT/f1b440ded6144a54ada97ff95dac7adf/708e5fe0e44a4764a1b6b5ea549b88f4.html)
- [Reconnecting to the Server](https://help.sap.com/docs/SAP_HANA_CLIENT/f1b440ded6144a54ada97ff95dac7adf/197dc47daa1d43efa5a77d3148717842.html)
- [Distribution modes](https://help.sap.com/docs/SAP_HANA_CLIENT/f1b440ded6144a54ada97ff95dac7adf/a8f56567cdb0413f8eb677044cdfa9ba.html)
- Individual domain references are included with each check.

## Regression tests

Run the [offline harness](test-collector.py) from the repository root: `python3 SAP/HANA/test-collector.py`. Offline synthetic tests passed; native target testing is still required. See [VALIDATION.md](VALIDATION.md) for the recorded scope and limitations.
