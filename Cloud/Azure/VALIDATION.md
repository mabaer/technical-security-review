# Microsoft Azure Validation

## Status

Implemented, static review only. Intended baseline: commercial-cloud Azure, PowerShell 7 and a supported Az.Accounts version providing `Get-AzContext` and `Invoke-AzRestMethod` with `-DefaultProfile`. ARM subscription API `2022-12-01`, provider API `2021-04-01` and Resource Graph API `2024-04-01` are used. Exact module versions, resource-type property availability, KQL compilation, SDK context binding, permission filtering and service behavior remain native-validation items. No live Azure environment, native PowerShell executable or Az.Accounts module was available. No tenant API calls or native PowerShell tests were executed.

## Consolidation record

Date: 2026-12-14. Inputs: supplied repository export (`technical-security-review-master(5).zip`), the Microsoft 365 deltas and consolidation, and four Azure delta packages applied in delivery order. No independent verification of GitHub merge state.

| Offline validation | Result |
| --- | --- |
| 1,297 repository-wide unique check headings | Passed |
| 141 Azure check IDs sequential by domain, procedure fences and references | Passed |
| 54 automated IDs, titles, modes, scopes and documented invocations | Passed (static matching) |
| Collector metadata pattern against 16 domain scripts | Passed using equivalent Python regex; native parser pending |
| 16 existing domain files, 16 domain scripts and shared guard preserved | Passed |
| Relative links and full check-ID references in Azure documentation | Passed |
| Delta ZIP integrity and simulated repository merge | Passed |
| Native PowerShell syntax, synthetic test harness execution, real scope guard and Azure API behavior | Pending |

The collector reuses existing definitions and guard; no domain introductions require updates. Microsoft's [Resource Graph REST API](https://learn.microsoft.com/en-us/rest/api/azureresourcegraph/resourcegraph/resources/resources?view=rest-azureresourcegraph-resourcegraph-2024-04-01) documents explicit subscription scopes, continuation tokens and result counts. The [pagination guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) also notes limitations of paging over changing resources. The collector does not claim a consistent snapshot or complete visibility. [Invoke-AzRestMethod](https://learn.microsoft.com/en-us/powershell/module/az.accounts/invoke-azrestmethod) documents the `-DefaultProfile` binding. External references were not exhaustively rechecked.

## Reproducible offline validation (pending execution)

In a fresh trusted PowerShell 7 process without Az.Accounts loaded, from the repository root:

```powershell
.\Cloud\Azure\collect-all.ps1 -List
.\Cloud\Azure\test-collector.ps1
```

Inventory mode parses 16 domain scripts and the shared guard without running them. The test harness checks the real local inventory, then imports a temporary synthetic Az.Accounts module exposing local functions only. It invokes the actual collector and scope guard without network calls. Tests cover default and explicit opt-in selection, duplicate IDs, invalid IDs, empty GUIDs, wrong context and subscription identity, context change, two-page ARG results, empty results, out-of-scope rows, missing fields, duplicate resource IDs, missing/repeated continuation tokens, changed totals, exhausted page budget and failure propagation with earlier evidence preserved. The harness cleans up the temporary module and files. Synthetic tests do not establish native SDK behavior or real query validity.

## Compatibility and native validation plan

| Environment / feature | Intended coverage | Validation |
| --- | --- | --- |
| PowerShell 7 with supported Az.Accounts | Commercial Azure control plane | Pending |
| ARG API 2024-04-01 | Projected local subscription metadata | Pending |
| ARM subscription and provider GET APIs | Identity and provider metadata | Pending |
| Management group, tenant, cross-subscription and data-plane evidence | Separately approved manual review only | Pending |
| Sovereign clouds | Outside initial scope | Not claimed |

In a dedicated authorized test subscription, record the installed PowerShell and Az.Accounts versions, repository revision, role scope and applicable services. First run the offline tests. Establish an authorized existing AzureCloud context independently. Confirm `-List` works offline and check invalid GUID/selection rejection before any real collection. Use the README example for default checks, then explicitly select individual opt-ins under appropriate scope and operational limits. Confirm request routing, ARM tenant and subscription fields, actual returned property names/types, null and empty handling, projected resource IDs and pagination against existing owner evidence. Validate limited/denied access, unsupported types and throttling using approved evidence or synthetic fixtures; do not intentionally overload services, broaden roles or switch contexts during collection. Test each applicable service type before claiming runtime support. Record unavailable features as unverified, not compliant. No scans, resource modifications, data-plane reads, permission changes or restores are required for these checks.
