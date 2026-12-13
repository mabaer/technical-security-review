# Privilege Management and RBAC

[Domain script](../scripts/privilege-management.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below.

## AZURE-PRV-001 — Subscription-Level Role Assignment Inventory

List visible role assignments created directly at the approved subscription scope.

```powershell
.\Cloud\Azure\scripts\privilege-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-PRV-001
```

**Notes:** Opt-in. Subscription scope. Principal IDs and role IDs are sensitive. Does not resolve names or enumerate Entra groups. Excludes assignments inherited from ancestors and assignments at child scopes; condition presence is not condition effectiveness. **Permissions:** Microsoft.Authorization/roleAssignments/read at relevant scope. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — role-assignments](https://learn.microsoft.com/en-us/azure/role-based-access-control/role-assignments), [Microsoft Learn — samples-by-category](https://learn.microsoft.com/en-us/azure/governance/resource-graph/samples/samples-by-category)

## AZURE-PRV-002 — Child-Scope Role Assignment Inventory

List visible role assignments created within child scopes of the approved subscription.

```powershell
.\Cloud\Azure\scripts\privilege-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-PRV-002
```

**Notes:** Opt-in. Subscription scope. Broad inventory; excludes ancestor assignments, effective group membership and data-plane authorization mechanisms. No principal resolution or traversal. **Permissions:** Microsoft.Authorization/roleAssignments/read at relevant scopes. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — role-assignments](https://learn.microsoft.com/en-us/azure/role-based-access-control/role-assignments), [Microsoft Learn — scope-overview](https://learn.microsoft.com/en-us/azure/role-based-access-control/scope-overview), [Microsoft Learn — samples-by-category](https://learn.microsoft.com/en-us/azure/governance/resource-graph/samples/samples-by-category)

## AZURE-PRV-003 — Locally Defined Custom Role Inventory

Inventory custom role definitions visible with IDs in the approved subscription.

```powershell
.\Cloud\Azure\scripts\privilege-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-PRV-003
```

**Notes:** Opt-in. Subscription scope. Inventory is deliberately limited to subscription-prefixed definition IDs; inherited or externally defined roles may not appear. No actions, assignable-scope arrays or raw definitions returned. **Permissions:** Microsoft.Authorization/roleDefinitions/read. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — troubleshoot-limits](https://learn.microsoft.com/en-us/azure/role-based-access-control/troubleshoot-limits), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/role-based-access-control/best-practices)

## AZURE-PRV-004 — Inherited Privileged Assignments

Review privileged roles inherited from parent scopes.

```text
In the approved subscription IAM view, review existing inherited role assignment evidence relevant to Owner, User Access Administrator, Role Based Access Control Administrator and other high-impact roles. Obtain sanitized parent-scope evidence only if separately authorized.
```

**Notes:** Manual-only. Management group scope. Do not navigate to unrelated management groups or enumerate the tenant. Inheritance is not effective-access proof. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — scope-overview](https://learn.microsoft.com/en-us/azure/role-based-access-control/scope-overview), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/role-based-access-control/best-practices)

## AZURE-PRV-005 — Custom Role Permission Boundaries

Assess high-impact permissions and delegation in approved custom roles.

```text
In Access control (IAM), review approved custom role definitions: Actions, NotActions, DataActions, NotDataActions and assignable scopes. Compare wildcard and authorization-management permissions with role purpose; record minimized findings.
```

**Notes:** Manual-only. Subscription scope. NotActions and NotDataActions are exclusions from a role grant, not deny assignments. Do not export arbitrary role descriptions or edit definitions. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/role-based-access-control/best-practices), [Microsoft Learn — deny-assignments](https://learn.microsoft.com/en-us/azure/role-based-access-control/deny-assignments)

## AZURE-PRV-006 — Azure Resource PIM Assignment and Activation Policy

Review eligible and active Azure resource privilege and activation controls.

```text
Use existing PIM Azure resource evidence for approved scopes: eligible and active assignments, permanent versus time-bound access, activation MFA, approval, justification and duration. Correlate with role assignment inventory.
```

**Notes:** Manual-only. Subscription scope. Licensing and visibility vary. No activation, assignment, approval or directory PIM review. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — pim-resource-roles-assign-roles](https://learn.microsoft.com/en-us/entra/id-governance/privileged-identity-management/pim-resource-roles-assign-roles), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/role-based-access-control/best-practices)

## AZURE-PRV-007 — Conditional Role Assignment Restrictions

Review role assignment conditions and delegation boundaries.

```text
For approved assignments flagged by PRV-001 or PRV-002, inspect existing condition and condition version in IAM; compare restricted actions, resource and principal attributes with the intended authorization policy. Record a summary only.
```

**Notes:** Manual-only. Subscription scope. Condition presence does not establish correct enforcement. No effective-access simulation or test actions. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — conditions-overview](https://learn.microsoft.com/en-us/azure/role-based-access-control/conditions-overview), [Microsoft Learn — role-assignments](https://learn.microsoft.com/en-us/azure/role-based-access-control/role-assignments)

## AZURE-PRV-008 — Deny Assignments and Effective Access Evidence

Review restrictions and inherited or group-derived access.

```text
Use IAM Deny assignments and existing Check access or owner-provided effective-access evidence for approved resources and principals. Correlate applicable deny assignments, scope inheritance, group membership, conditions and active PIM.
```

**Notes:** Manual-only. Subscription scope. Do not resolve nested groups across tenants or attempt access. Effective access requires independently scoped identity and data-plane evidence. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — deny-assignments](https://learn.microsoft.com/en-us/azure/role-based-access-control/deny-assignments), [Microsoft Learn — scope-overview](https://learn.microsoft.com/en-us/azure/role-based-access-control/scope-overview)

## AZURE-PRV-009 — Privileged Administration and Emergency Access

Review resource administration governance and recovery access.

```text
Review approved administrative role ownership, separation of duties, periodic access reviews and emergency access procedures for this subscription. Cross-reference Entra directory emergency access evidence without duplicating it.
```

**Notes:** Manual-only. Subscription scope. No identity impersonation, role activation or test of emergency credentials. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/role-based-access-control/best-practices), [Microsoft Learn — pim-resource-roles-assign-roles](https://learn.microsoft.com/en-us/entra/id-governance/privileged-identity-management/pim-resource-roles-assign-roles)
