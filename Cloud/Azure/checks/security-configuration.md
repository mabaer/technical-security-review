# Security Configuration

[Domain script](../scripts/security-configuration.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

Run `.\Cloud\Azure\scripts\security-configuration.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001 -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002` for default checks. For an individual check use the invocation below.

## AZURE-CFG-001 — Subscription Placement and Offer Metadata

Review subscription policy metadata for environmental applicability.

```powershell
.\Cloud\Azure\scripts\security-configuration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-CFG-001
```

**Notes:** Subscription scope. These fields describe offer/placement and spending settings, not an enforced security region allowlist or budget control. Correlate with GOV-004. **Permissions:** Microsoft.Resources/subscriptions/read. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/resources/subscriptions/get?view=rest-resources-2022-12-01)

## AZURE-CFG-002 — Resource Provider Registration Inventory

Review provider namespaces and registration states.

```powershell
.\Cloud\Azure\scripts\security-configuration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-CFG-002
```

**Notes:** Opt-in. Subscription scope. Registration is not evidence of actual resource deployment. Provider API returns additional metadata internally; output only namespace/state. If service returns a continuation or more than 1000 rows, stop and request owner evidence rather than following the link. **Permissions:** Microsoft.Resources/subscriptions/providers/read. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — list](https://learn.microsoft.com/en-us/rest/api/resources/providers/list?view=rest-resources-2021-04-01), [Microsoft Learn — resource-providers-and-types](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/resource-providers-and-types)

## AZURE-CFG-003 — Resource Provider Registration Governance

Assess whether registered providers have an approved business purpose.

```text
Review existing provider inventory and approved service catalog. Compare registered or registering namespaces against permitted services; inspect existing policy or change approvals for deviations.
```

**Notes:** Manual-only. Subscription scope. Do not register/unregister providers or assume an unused provider is safe to remove. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — resource-providers-and-types](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/resource-providers-and-types), [Microsoft Learn — governance](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-area/governance)

## AZURE-CFG-004 — Landing Zone Baseline

Review security baseline applicability and deviations.

```text
Using owner evidence, identify the approved landing zone baseline, applicable version, deployment responsibility and accepted deviations for this subscription. Compare with existing policy assignments and documented exceptions.
```

**Notes:** Manual-only. Subscription scope. No deployment, policy assignment or remediation. Baseline adoption is not proof of enforcement. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — governance](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-area/governance), [Microsoft Learn — overview](https://learn.microsoft.com/en-us/azure/governance/policy/overview)

## AZURE-CFG-005 — Resource Ownership and Tag Governance

Review ownership and classification requirements.

```text
Review existing policy definitions and sanitized tag coverage reports for ownership, environment and criticality requirements. Inspect missing or inconsistent classifications with the owner.
```

**Notes:** Manual-only. Subscription scope. Do not export arbitrary tag values; tags can contain personal or sensitive information. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — governance](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-area/governance), [Microsoft Learn — overview](https://learn.microsoft.com/en-us/azure/governance/policy/overview)

## AZURE-CFG-006 — Subscription Transfer and Administrative Change Governance

Review control of subscription lifecycle changes.

```text
Request existing approved procedures and recent sanitized evidence for subscription transfers, tenant changes, management group moves and emergency ownership changes. Confirm approval and monitoring responsibilities.
```

**Notes:** Manual-only. Subscription scope. No billing-account enumeration, subscription transfer, directory change or management group move. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — overview](https://learn.microsoft.com/en-us/azure/governance/management-groups/overview), [Microsoft Learn — secure-resource-management](https://learn.microsoft.com/en-us/entra/architecture/secure-resource-management)

## AZURE-CFG-007 — Service and Feature Exception Governance

Review authorization of nonstandard services and features.

```text
Compare approved exceptions for preview services, provider features, shared service dependencies and resource configuration deviations against the baseline. Record approval, owner, expiration and monitoring status.
```

**Notes:** Manual-only. Subscription scope. Use existing evidence; do not enable preview features or invoke feature registration. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — governance](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-area/governance), [Microsoft Learn — resource-providers-and-types](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/resource-providers-and-types)
