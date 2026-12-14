# Microsoft Sentinel Validation

## Status

Implemented, static review only. Intended baseline: commercial Azure cloud, PowerShell 7 and a supported Az.Accounts module providing `Get-AzContext` and `Invoke-AzRestMethod` with `-DefaultProfile`. Pinned ARM versions: workspace `2023-09-01`, workspace tables `2025-07-01`, Sentinel onboarding, analytics rules, automation rules and content packages `2025-09-01`. Exact SDK versions, response shapes, RBAC behavior, API availability, pagination and operational behavior remain native-validation items. No native PowerShell executable, Az.Accounts module or authenticated Azure environment was available; no live calls or native tests were executed.

## Consolidation record

Date: 2026-12-14. Inputs: supplied repository export (`technical-security-review-master(1)(1).zip`) containing Sentinel packages 1 and 2, followed by `TSR_Microsoft_Sentinel_Package_3.zip`. No independent verification of GitHub merge state.

| Offline validation | Result |
| --- | --- |
| 1,542 repository-wide unique check headings | Passed |
| 104 Sentinel IDs sequential within 12 domains | Passed |
| 14 automated IDs, titles, modes, scopes and documented invocations | Passed (static matching) |
| Collector metadata pattern matches all nine domain scripts | Passed (equivalent Python regex) |
| 12 existing check files, nine domain scripts and shared guard preserved | Passed |
| Relative Markdown link targets in Sentinel and changed overview files | Passed |
| Consolidation ZIP integrity and simulated repository merge | Passed |
| Native PowerShell syntax, synthetic test harness execution, real scope guard and ARM API behavior | Pending |

The central collector reuses existing check definitions and shared guard without modifying them. No new API endpoints or permissions are introduced. A central dispatch failure stops subsequent requests and produces explicit `error` and `not_run` results. SDK context and returned resource identity checks are not independent token validation. External references and service schemas were not exhaustively rechecked during consolidation.

## Reproducible offline validation (pending execution)

In a fresh trusted PowerShell 7 process without Az.Accounts loaded, from the repository root:

```powershell
.\SIEM\Microsoft-Sentinel\collect-all.ps1 -List
.\SIEM\Microsoft-Sentinel\test-collector.ps1
```

The first command parses the nine automated domain scripts and shared guard without executing them. Expect 14 automated IDs: nine default and five opt-in. The test harness imports a temporary synthetic Az.Accounts module containing only local fixture functions; it exercises the actual collector and guard with no network calls. It checks default and explicit selection, deduplication, manual and unknown IDs, invalid scope, request counts, context and resource identity mismatch, two-page inventories, exclusion of fixture-sensitive fields, null/empty evidence, repeated continuations, foreign continuation hosts, duplicate IDs and abort propagation. It cleans up the temporary module and files. These tests are supplied but have not been executed; synthetic results cannot establish real SDK or service behavior.

## Native validation plan

| Environment / feature | Intended coverage | Validation |
| --- | --- | --- |
| PowerShell 7 and Az.Accounts | Commercial Azure context and ARM reads | Pending |
| Workspace and onboarding singleton APIs | Workspace identity and configuration metadata | Pending |
| Workspace table list | Opt-in projected table metadata | Pending |
| Sentinel alertRules, automationRules, contentPackages lists | Opt-in projected configuration inventory | Pending |
| Defender portal and Azure resource views | Manual sanitized configuration evidence | Pending |
| Sovereign clouds, cross-workspace automation, operational log queries | Outside automated scope | Not claimed |

In an authorized non-production Sentinel workspace, record the repository revision, PowerShell and Az.Accounts versions, independently verified tenant/subscription/workspace scope and RBAC. Run offline tests before real collection. Establish the caller-owned AzureCloud context independently. First validate default checks, then approve and execute each applicable opt-in individually. Verify API paths, returned resource identities, projected field names and types, null/empty handling and visible inventory against approved owner evidence. Validate supported continuation shapes, limits, denied access and unsupported features using appropriate fixtures or existing evidence; do not intentionally overload services or broaden privileges. Confirm that rule queries, action conditions, table schemas, raw bodies and linked resource IDs are not exported. Record limitations and unavailable features as unverified, not compliant. No query execution, raw customer log retrieval, playbook runs, changes or permission escalation are necessary.
