# Microsoft 365 Validation

## Status

Implemented, static review only. Intended baseline: commercial-cloud Microsoft 365, ExchangeOnlineManagement v3 and a PowerShell 7 release supported by the installed module. Other workloads are manual. No native PowerShell executable, Exchange module or live tenant was available here. No tenant API requests or native PowerShell tests were executed. Runtime compatibility, session fields, module binding, cmdlet properties, permissions, licensing and operational behavior remain unverified.

## Consolidation record

Date: 2026-12-13. Inputs: supplied repository export (`technical-security-review-master(5).zip`) and three Microsoft 365 delta packages applied in delivery order. No independent verification of the GitHub merge.

| Offline validation | Result |
| --- | --- |
| 1,156 repository-wide unique check headings | Passed |
| 103 Microsoft 365 check IDs sequential by domain, fenced procedures and references | Passed |
| 17 automated IDs, titles, modes, scopes and documented invocations | Passed (static matching) |
| Collector metadata pattern against all six domain scripts | Passed using equivalent Python regex; native parser pending |
| Existing 12 domain files, six scripts and shared guard preserved | Passed |
| Relative links and full check-ID references in Microsoft 365 documentation | Passed |
| Delta ZIP integrity and simulated repository merge | Passed |
| Native PowerShell syntax, synthetic test harness execution, real scope guard and workload behavior | Pending |

The collector reuses existing definitions and guard; no routine domain updates. Microsoft documents [connection information](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-connectioninformation), including connection ID and tenant ID. Exact returned types and temporary command-module layout remain native-validation items. External references were not exhaustively rechecked.

## Reproducible offline validation (pending execution)

In a fresh trusted PowerShell 7 process without ExchangeOnlineManagement loaded, from the repository root:

```powershell
.\Cloud\Microsoft-365\collect-all.ps1 -List
.\Cloud\Microsoft-365\test-collector.ps1
```

Inventory mode parses the six domain scripts and shared guard without running them. The harness checks the real local inventory, then uses temporary synthetic scripts and a synthetic local module with version metadata only. It tests default selection, explicit opt-in selection, duplicate IDs, unknown/manual IDs, empty tenant, context failure before dispatch, error and result mismatch handling, preservation of earlier results, and missing module files. It does not test the actual Exchange helper or SDK. No live tenant is required. Temporary local files are removed in the harness's finally block.

## Applicability and pending native validation

| Environment | Status |
| --- | --- |
| Commercial cloud, Exchange Online REST | Pending |
| Supported PowerShell 7 and ExchangeOnlineManagement v3 combinations | Pending |
| Delegated and supported app-only sessions | Pending separately |
| Defender for Office 365 and Purview feature licenses | Pending per check |
| SharePoint, OneDrive, Teams and Purview manual navigation | Pending |
| Sovereign clouds, partner delegated sessions and remote PowerShell | Outside initial runtime claim |

Before live use, parse all platform PS1 files using the native parser and execute the offline harness. Test the real guard with synthetic session and imported-command metadata for tenant mismatch, multiple or changed sessions, unsupported endpoints, Security & Compliance sessions, prefixes, remote sessions and missing or ambiguous command-module binding. Test singleton, null, warning, cap and error handling with synthetic responses. In a separately authorized non-production tenant verify real session properties and command-module paths, supported cmdlet properties, license/permission visibility and SDK retry and paging behavior. Observe approved lab network telemetry and validate manual portal navigation. Do not change tenant settings, generate test messages, grant permissions or connect to additional workloads merely to validate TSR.

Record tested versions, UTC, approved tenant/workload, selected IDs, permission model, observed behavior and limitations before upgrading validation status. Preserve sanitized evidence outside the repository. No successful read or empty result establishes compliance.
