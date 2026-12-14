# Microsoft Azure Security Review

Configuration evidence collection for authorized commercial-cloud Azure subscriptions. Uses PowerShell 7, Az.Accounts, Azure Resource Manager (ARM) and Azure Resource Graph (ARG). Manual procedures cover controls that require wider scope, sensitive evidence or data-plane access. Native validation is pending; see [VALIDATION.md](VALIDATION.md).

## Check inventory

| Domain | ID prefix | Default | Opt-in | Manual-only | Total |
| --- | --- | ---: | ---: | ---: | ---: |
| [System Information](checks/system-information.md) | SYS | 2 | 2 | 3 | 7 |
| [Security Configuration](checks/security-configuration.md) | CFG | 1 | 1 | 5 | 7 |
| [Privilege Management and RBAC](checks/privilege-management.md) | PRV | 0 | 3 | 6 | 9 |
| [Governance and Azure Policy](checks/governance-and-azure-policy.md) | GOV | 0 | 2 | 7 | 9 |
| [Network Security](checks/network-security.md) | NET | 0 | 6 | 4 | 10 |
| [Encryption & Key Management](checks/encryption-and-key-management.md) | ENC | 0 | 5 | 4 | 9 |
| [Data Protection & Storage](checks/data-protection-and-storage.md) | DAT | 0 | 3 | 6 | 9 |
| [Resource Access Control](checks/resource-access-control.md) | ACL | 0 | 2 | 7 | 9 |
| [Compute and Container Security](checks/compute-and-container-security.md) | SVC | 0 | 5 | 4 | 9 |
| [Applications and Workload Identities](checks/applications-and-workload-identities.md) | APP | 0 | 5 | 4 | 9 |
| [Supply Chain and Component Integrity](checks/supply-chain-and-component-integrity.md) | SUP | 0 | 2 | 7 | 9 |
| [Patch and Update Management](checks/patch-and-update-management.md) | PAT | 0 | 5 | 4 | 9 |
| [Logging and Auditing](checks/logging-and-auditing.md) | LOG | 0 | 3 | 6 | 9 |
| [Security Protection](checks/security-protection.md) | PRO | 0 | 1 | 8 | 9 |
| [Backup and Recovery](checks/backup-and-recovery.md) | BAK | 0 | 3 | 6 | 9 |
| [Integration and Trust Boundaries](checks/integration-and-trust-boundaries.md) | INT | 0 | 3 | 6 | 9 |
| **Total** | | **3** | **51** | **87** | **141** |

## Scope and prerequisites

- **Connection:** Existing local Az context. **Subscription:** One independently approved tenant and subscription GUID; resource groups and resources within that boundary. Manual reviews of management groups, tenant-level controls, other subscriptions, external tenants and data planes require separate approval. No automatic discovery or traversal of such scopes.
- Use a dedicated, trusted PowerShell 7 process with exactly one supported Az.Accounts module loaded and a caller-established AzureCloud context. Confirm ARM endpoint, account, tenant and subscription independently. Do not change context concurrently, install modules or use debug/HTTP tracing during collection. The guard checks SDK context and ARM subscription identity before remote checks; it is not independent token validation. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence).
- Confirm per-check RBAC read actions, visibility, feature support, licenses and operational limits. All remote automated checks also require `Microsoft.Resources/subscriptions/read`. Reader covers many control-plane reads but not necessarily all required permissions; do not grant roles, activate PIM or broaden scopes merely to collect evidence. No data-plane permissions are required for automation.
- Directory identities, Conditional Access and directory PIM belong to [Entra ID](../../Identity/Microsoft-Entra-ID/README.md); workload security for Microsoft 365 belongs to [Microsoft 365](../Microsoft-365/README.md). Guest OS and database-engine security belong to their respective platforms; Azure resource settings are reviewed here. Sentinel-specific reviews are outside this collection.

## Collection

Inspect the scripts first. Run from the repository root in an approved PowerShell 7 process. Replace illustrative GUIDs with independently approved values.

```powershell
# Offline automated inventory; no Az.Accounts or Azure context needed
.\Cloud\Azure\collect-all.ps1 -List

# Default checks in the existing authorized context
.\Cloud\Azure\collect-all.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002

# Explicit selection replaces the default set; opt-ins require approval
.\Cloud\Azure\collect-all.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-SYS-002,AZURE-NET-001 -MaxPages 20
```

Individual domain scripts remain independently usable. The collector parses 16 fixed local scripts and the shared guard, discovers automated metadata without executing scripts, validates selection before dispatch, deduplicates IDs and runs one check at a time in inventory order. It pins the initial context for the entire run; each domain invocation independently revalidates it. No automatic sign-in, context switch, provider registration or privilege activation. SDK token refresh and supporting service traffic may occur. Do not edit trusted local files during execution.

ARG uses the [read-only query POST](https://learn.microsoft.com/en-us/rest/api/azureresourcegraph/resourcegraph/resources/resources?view=rest-azureresourcegraph-resourcegraph-2024-04-01) with one explicit subscription, projected fields and local resource-ID filters. ARM reads use GET. The helper uses a maximum of 500 rows per ARG page, 20 pages per check by default (`-MaxPages` 1–100), verifies totals, tokens, IDs and required fields, and discards results on incomplete pagination. Provider inventory does not follow continuation URLs and rejects more than 1000 entries. See [pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests). Page limits do not bound SDK retries or total elapsed time. No additional TSR retries. ARG results may be stale, permission-filtered or omit unsupported resource types even when all visible pages are returned. Do not follow referenced external resources automatically.

### Evidence output

PowerShell objects contain `CheckId`, `Title`, `Mode`, `Scope`, `CollectionStatus`, `CollectedAtUtc`, `ExpectedTenantId`, `ExpectedSubscriptionId`, `EvidenceCount`, `Evidence` and `Diagnostic`. No automatic file writes. Capture output securely; use a streaming pipeline to preserve already emitted rows if a terminating error occurs.

| Status | Meaning |
| --- | --- |
| collected | Selected visible metadata returned and passed structural checks; not proof of completeness or effective security |
| partial | Empty visible collection or top-level null evidence values; interpret per check |
| error | Dispatched check failed or result/context validation failed; evidence not confirmed |
| not_run | An earlier selected check aborted; no request attempted |

Invalid selection or initial context failure stops before dispatch. A dispatched failure stops subsequent checks and emits not_run rows for remaining selected IDs. Inspect protected local diagnostics for the actual cause. Never publish assessment output.

## Suggested review order and interpretation

Establish scope, service inventory and governance first. Review RBAC and policy inheritance, then network boundaries, key management, storage and data authorization. Continue with compute, workload identity, supply chain and patch evidence, then logging, protection, backup and trust boundaries. Distinguish configuration from effective access, policy assignments from enforcement, encryption settings from actual protection, and backup metadata from demonstrated recoverability. Use existing owner evidence for runtime checks; do not trigger scans, tests, restores or changes. Record UTC, repository revision, approved tenant/subscription, selected IDs, module version, permissions, collection status and limitations. Protect evidence outside the repository. See [design principles](../../docs/DESIGN_PRINCIPLES.md).
