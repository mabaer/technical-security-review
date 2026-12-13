# System Information

[Domain script](../scripts/system-information.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

Run `.\Cloud\Azure\scripts\system-information.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001 -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002` for default checks. For an individual check use the invocation below.

## AZURE-SYS-001 — Current Azure Context

Identify the existing Azure context without issuing a resource request.

```powershell
.\Cloud\Azure\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-SYS-001
```

**Notes:** Connection scope. Local context metadata only; not token validation. Account identifiers are intentionally excluded. **Permissions:** None beyond existing local context. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — context-persistence](https://learn.microsoft.com/en-us/powershell/azure/context-persistence)

## AZURE-SYS-002 — Subscription Identity and State

Confirm the authorized subscription identity and lifecycle state from ARM.

```powershell
.\Cloud\Azure\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-SYS-002
```

**Notes:** Subscription scope. Display name is not an identity boundary. State is not evidence that all resources are accessible. **Permissions:** Microsoft.Resources/subscriptions/read. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/resources/subscriptions/get?view=rest-resources-2022-12-01)

## AZURE-SYS-003 — Resource Group Inventory

Inventory visible resource groups and their locations.

```powershell
.\Cloud\Azure\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-SYS-003
```

**Notes:** Opt-in. Subscription scope. Group names and regions may expose architecture. Resource group location is metadata location, not the location of every resource. **Permissions:** Microsoft.Resources/subscriptions/resourceGroups/read. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — overview](https://learn.microsoft.com/en-us/azure/governance/resource-graph/overview), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-SYS-004 — Resource Inventory

Inventory visible control-plane resources by ID, type, resource group and location.

```powershell
.\Cloud\Azure\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-SYS-004
```

**Notes:** Opt-in. Subscription scope. Broad inventory; excludes tags, arbitrary properties, hidden resource types and data-plane objects. Compare against approved inventory; ARG may be stale. **Permissions:** Read access to the applicable resource types (Reader at subscription scope covers many). Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — overview](https://learn.microsoft.com/en-us/azure/governance/resource-graph/overview), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-SYS-005 — Subscription Purpose and Ownership

Establish approved assessment boundaries.

```text
Review the owner-maintained subscription register for environment classification, business owner, support contacts, allowed resource groups and explicit exclusions. Match the subscription and tenant GUIDs to SYS-002. Record only the approved scope and ownership status.
```

**Notes:** Manual-only. Subscription scope. Do not discover or enumerate other subscriptions. Ownership metadata does not establish Azure RBAC permissions. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — secure-resource-management](https://learn.microsoft.com/en-us/entra/architecture/secure-resource-management)

## AZURE-SYS-006 — Management Group Placement

Establish the approved hierarchy affecting the subscription.

```text
Request an existing sanitized management group path for the approved subscription. Record parent placement, intended landing zone, and whether inherited controls have been assessed. Inspect higher scopes only with separate written authorization.
```

**Notes:** Manual-only. Management group scope. Hierarchy can change or be cached. No management group listing or subscription traversal. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — overview](https://learn.microsoft.com/en-us/azure/governance/management-groups/overview)

## AZURE-SYS-007 — Resource and Service Applicability

Determine which workload domains apply.

```text
Compare the approved resource inventory with the service owner’s architecture and scope statement. Identify managed services, regions, shared dependencies and excluded data planes. Record service types and gaps without customer data.
```

**Notes:** Manual-only. Subscription scope. Missing inventory rows or permissions do not establish non-applicability. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — overview](https://learn.microsoft.com/en-us/azure/governance/resource-graph/overview), [Microsoft Learn — secure-resource-management](https://learn.microsoft.com/en-us/entra/architecture/secure-resource-management)
