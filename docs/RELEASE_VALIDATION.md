# v0.1.0 Preview — Release Validation

Baseline: maintainer-supplied `technical-security-review-master(8).zip` with the original QA-FIX-02 HANA test harness restored. The consolidation is documentation-only. The remote branch and future release commit are not independently verified here.

## Scope

The structural review, three technical QA packages and security/privacy desk review addressed defined paths and selected query semantics, not an exhaustive audit. All nine identified items have implementation corrections; two corrections have direct offline regression evidence and seven require further native regression evidence (HANA diagnostic coverage is partially tested). Full target-environment testing is still outstanding. No claim of production readiness or independent security certification.

| Item | Correction | Evidence / remaining work |
| --- | --- | --- |
| QA01-001 | Linux result envelopes | Offline regression passed; host/distribution tests pending |
| QA01-002 | Windows expected-result inventory | Native PowerShell regression pending |
| QA01-003 | MySQL/MariaDB context verification | Native provider tests pending |
| QA01-004 | MySQL/MariaDB result-set checks | Native provider tests pending |
| QA02-001 | HANA row-shape verification | Offline regression passed; native client/engine pending |
| QA02-002 | Entra pagination identity checks | Native PowerShell/Graph regression pending |
| QA03-001 | Sentinel full-UPN input guard | Native KQL tests pending |
| QA03-002 | Defender expected-inventory guard | Native KQL tests pending |
| SEC-001 | Restricted database diagnostics | HANA synthetic tests passed; remaining native provider/client verification pending |

## Offline regression and integrity results (2026-12-14)

| Test | Result |
| --- | --- |
| Linux synthetic orchestration | 11/11 passed |
| SAP HANA synthetic collector | 14/14 passed |
| AWS mocked CLI/collector | 44/44 passed |
| Python AST syntax | 27/27 passed |
| Bash syntax | 15/15 passed |
| MySQL/MariaDB SQL generators | Exact generated-file comparison; 59 MySQL, 52 MariaDB blocks |
| PostgreSQL SQL generator | Exact generated-file comparison; 75 automated queries |
| Check IDs | 1,542 unique |
| Operational query IDs and indexed metadata | 117 unique; all index rows match source headers and paths |
| Platform query validation register coverage | 117/117 |
| Collector and query implementations | Unchanged by consolidation |

Executed offline test commands (from the repository root):

```sh
python3 Linux/test-collector.py
python3 SAP/HANA/test-collector.py
python3 -m unittest discover -s Cloud/AWS/tests
python3 MySQL/generate-collectors.py --check
python3 PostgreSQL/generate-collector.py --check
```

The 69 tests passed on the corrected local baseline. MSSQL generated query bodies and diagnostic blocks were checked statically during the preceding regression review, not by executing its generator. PowerShell was unavailable. Markdown relative file paths were checked; external links and all anchors were not exhaustively revalidated.

## Validation records

- [Windows](../Windows/VALIDATION.md)
- [Linux](../Linux/VALIDATION.md)
- [MSSQL](../MSSQL/VALIDATION.md)
- [MySQL](../MySQL/VALIDATION.md)
- [PostgreSQL](../PostgreSQL/VALIDATION.md)
- [SAP/ABAP](../SAP/ABAP/VALIDATION.md)
- [SAP/HANA](../SAP/HANA/VALIDATION.md)
- [Identity/Active-Directory](../Identity/Active-Directory/VALIDATION.md)
- [Identity/Microsoft-Entra-ID](../Identity/Microsoft-Entra-ID/VALIDATION.md)
- [Cloud/Microsoft-365](../Cloud/Microsoft-365/VALIDATION.md)
- [Cloud/Azure](../Cloud/Azure/VALIDATION.md)
- [Cloud/AWS](../Cloud/AWS/VALIDATION.md)
- [SIEM/Microsoft-Sentinel](../SIEM/Microsoft-Sentinel/VALIDATION.md)
- [SIEM/Microsoft-Sentinel/queries](../SIEM/Microsoft-Sentinel/queries/VALIDATION.md)
- [SIEM/Microsoft-Defender-XDR/queries](../SIEM/Microsoft-Defender-XDR/queries/VALIDATION.md)

## Outstanding validation

Native PowerShell syntax and synthetic harnesses for the latest changed scripts, full Linux host and older Bash compatibility, SQL dialect parsing and provider behavior, live SAP procedures, authenticated cloud/directory scope and service behavior, native KQL parser and representative positive/negative execution, performance and external schema/reference revalidation. Static source review and local synthetic tests do not substitute for any of these. Follow the platform validation records and preserve the release commit, environment and test date with results (not customer evidence in Git).
