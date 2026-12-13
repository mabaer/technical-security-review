# Governance and Azure Policy

[Domain script](../scripts/governance-and-azure-policy.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below.

## AZURE-GOV-001 — Local Policy Assignment Inventory

Review visible policy assignments created within the approved subscription boundary.

```powershell
.\Cloud\Azure\scripts\governance-and-azure-policy.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-GOV-001
```

**Notes:** Opt-in. Subscription scope. Only locally identified assignments are included. Empty or absent enforcementMode/exclusion count requires interpretation against the service definition. Does not retrieve parameters, raw policy rules or ancestor assignments. **Permissions:** Microsoft.Authorization/policyAssignments/read at applicable scopes. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — assignment-structure](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/assignment-structure), [Microsoft Learn — resource-graph-samples](https://learn.microsoft.com/en-us/azure/governance/policy/samples/resource-graph-samples)

## AZURE-GOV-002 — Local Policy Exemption Inventory

Review visible policy exemption category and expiration metadata.

```powershell
.\Cloud\Azure\scripts\governance-and-azure-policy.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-GOV-002
```

**Notes:** Opt-in. Subscription scope. No exemption justification, selectors or arbitrary metadata returned. Empty expiration may indicate no expiry or missing metadata; check the actual exemption. References to parent policy IDs are not followed. **Permissions:** Microsoft.Authorization/policyExemptions/read. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — exemption-structure](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/exemption-structure), [Microsoft Learn — resource-graph-samples](https://learn.microsoft.com/en-us/azure/governance/policy/samples/resource-graph-samples)

## AZURE-GOV-003 — Inherited Policy Assignment Coverage

Review inherited policies applying to this subscription.

```text
Review existing effective policy assignment evidence for the approved subscription. Identify inherited assignment sources, initiative membership and whether overrides or exclusions apply. Higher-level inspection requires separate authorization.
```

**Notes:** Manual-only. Management group scope. Local GOV-001 results do not include all inherited assignments. Do not follow parent resource IDs automatically. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — overview](https://learn.microsoft.com/en-us/azure/governance/management-groups/overview), [Microsoft Learn — assignment-structure](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/assignment-structure)

## AZURE-GOV-004 — Policy Definition and Initiative Effect Review

Review guardrails and their configured effects.

```text
Inspect existing definitions and initiatives for approved assignments. Compare effective parameters and effects for allowed locations/types, required security settings and public exposure with the baseline. Review enforcement mode, overrides and selectors.
```

**Notes:** Manual-only. Subscription scope. An audit effect is not deny; DoNotEnforce is not proof of prevention. Do not export arbitrary parameters or deploy changes. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — definition-structure](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/definition-structure), [Microsoft Learn — assignment-structure](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/assignment-structure), [Microsoft Learn — overview](https://learn.microsoft.com/en-us/azure/governance/policy/overview)

## AZURE-GOV-005 — Policy Exclusions and Exemption Governance

Review authorized exclusions and waivers.

```text
Use GOV-001 and GOV-002 plus approved owner evidence to assess notScopes, exemptions, category, expiration, selectors, scope and approval. Record whether each exception has an owner and review date.
```

**Notes:** Manual-only. Subscription scope. An exemption is not the same as noncompliance or actual compliance. Do not modify or create exemptions. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — exemption-structure](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/exemption-structure), [Microsoft Learn — assignment-structure](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/assignment-structure)

## AZURE-GOV-006 — Existing Policy Compliance Evaluation Evidence

Review existing evaluation state and coverage.

```text
Inspect Policy compliance for the approved subscription or existing sanitized reports; record evaluation timestamps, applicable resource coverage, noncompliant, exempt, unknown and conflicting states. Correlate with policy effect and enforcement mode.
```

**Notes:** Manual-only. Subscription scope. Do not trigger scans, remediation or evaluation. Compliance states are service evidence, not a TSR verdict. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — compliance-states](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/compliance-states), [Microsoft Learn — overview](https://learn.microsoft.com/en-us/azure/governance/policy/overview)

## AZURE-GOV-007 — Policy Remediation Identity and Permissions

Review remediation identity scope and change governance.

```text
Inspect existing DeployIfNotExists or Modify assignments with managed identities. Review approved identity, role grants and task history via existing evidence, limiting assessment to relevant resource scopes.
```

**Notes:** Manual-only. Subscription scope. No remediation task creation or execution; no managed identity authentication or cross-subscription follow-up. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — assignment-structure](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/assignment-structure), [Microsoft Learn — overview](https://learn.microsoft.com/en-us/azure/governance/policy/overview), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/role-based-access-control/best-practices)

## AZURE-GOV-008 — Resource Locks and Inheritance

Review management locks on approved critical resources.

```text
In subscription or resource Locks views, review existing ReadOnly and CanNotDelete locks and inherited scope. Confirm authorized removal procedures and critical-resource coverage. Record lock types and scope only.
```

**Notes:** Manual-only. Subscription scope. Locks protect management-plane operations, not data-plane operations or all forms of deletion. No lock removal or testing. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — lock-resources](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/lock-resources)

## AZURE-GOV-009 — Policy Change and Exception Lifecycle

Review lifecycle governance for security policies.

```text
Request existing policy change records, version control references, exception approvals and ownership reviews for the approved subscription. Check that baseline changes and remediation have accountable review and monitoring.
```

**Notes:** Manual-only. Subscription scope. No access to deployment repository or external automation unless separately authorized. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — governance](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-area/governance), [Microsoft Learn — overview](https://learn.microsoft.com/en-us/azure/governance/policy/overview)
