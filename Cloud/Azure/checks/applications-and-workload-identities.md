# Applications and Workload Identities

[Domain script](../scripts/applications-and-workload-identities.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

Review Azure resource-side identity configuration and application hosting controls. Directory app registrations, consent and enterprise application governance belong to Microsoft Entra ID. This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below. Resource IDs and configuration metadata may be sensitive; authorize subscription-wide inventory explicitly. Missing ARG properties may be null or absent; verify service-specific defaults through approved owner evidence.

## AZURE-APP-001 — App Service and Functions HTTPS Configuration

Review HTTPS-only and client certificate settings for visible top-level sites.

```powershell
.\Cloud\Azure\scripts\applications-and-workload-identities.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-APP-001
```

**Notes:** Opt-in. Subscription scope. Includes web and function apps, not deployment slots. Client certificates are scenario-dependent; HTTPS-only does not prove backend protection or authentication. **Permissions:** Microsoft.Web/sites/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — sites](https://learn.microsoft.com/en-us/azure/templates/microsoft.web/sites), [Microsoft Learn — overview-security](https://learn.microsoft.com/en-us/azure/app-service/overview-security), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-APP-002 — App Service and Functions Managed Identity Configuration

Review resource-level identity assignment mode.

```powershell
.\Cloud\Azure\scripts\applications-and-workload-identities.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-APP-002
```

**Notes:** Opt-in. Subscription scope. Identity type is not a permission inventory. No principal identifiers, token requests or app settings returned. Slots require separate review. **Permissions:** Microsoft.Web/sites/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — sites](https://learn.microsoft.com/en-us/azure/templates/microsoft.web/sites), [Microsoft Learn — managed-identity-best-practice-recommendations](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/managed-identity-best-practice-recommendations), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-APP-003 — Virtual Machine Managed Identity Configuration

Review VM resource-level managed identity assignment mode.

```powershell
.\Cloud\Azure\scripts\applications-and-workload-identities.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-APP-003
```

**Notes:** Opt-in. Subscription scope. Does not distinguish the privilege of each attached identity; obtain approved role evidence using the privilege management module. No token requests or identity expansion. **Permissions:** Microsoft.Compute/virtualMachines/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — virtualmachines](https://learn.microsoft.com/en-us/azure/templates/microsoft.compute/virtualmachines), [Microsoft Learn — managed-identity-best-practice-recommendations](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/managed-identity-best-practice-recommendations), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-APP-004 — AKS Workload Identity Configuration

Review whether cluster workload identity and OIDC issuer features are configured.

```powershell
.\Cloud\Azure\scripts\applications-and-workload-identities.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-APP-004
```

**Notes:** Opt-in. Subscription scope. Feature enablement does not prove any service account is properly bound. No issuer URLs, federated subjects or tokens returned. **Permissions:** Microsoft.ContainerService/managedClusters/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — managedclusters](https://learn.microsoft.com/en-us/azure/templates/microsoft.containerservice/2025-08-01/managedclusters), [Microsoft Learn — workload-identity-overview](https://learn.microsoft.com/en-us/azure/aks/workload-identity-overview), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-APP-005 — User-Assigned Managed Identity Inventory

Identify visible standalone user-assigned managed identity resources.

```powershell
.\Cloud\Azure\scripts\applications-and-workload-identities.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-APP-005
```

**Notes:** Opt-in. Subscription scope. No client/principal IDs or federated credential details returned. Resource inventory does not establish assignment, use or effective permissions. **Permissions:** Microsoft.ManagedIdentity/userAssignedIdentities/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — managed-identity-best-practice-recommendations](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/managed-identity-best-practice-recommendations), [Microsoft Learn — userassignedidentities](https://learn.microsoft.com/en-us/azure/templates/microsoft.managedidentity/userassignedidentities), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-APP-006 — Application Authentication and Authorization Evidence

Assess authentication requirements and application-specific authorization boundaries.

```text
For approved App Service/Functions resources and slots, use the Authentication view or sanitized owner evidence to compare enabled providers, anonymous-access behavior, exclusions and application-side authorization. Review approved exception purposes.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not reveal client secrets, function keys or tokens; do not invoke application endpoints. Authentication enabled is not authorization proof. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — overview-authentication-authorization](https://learn.microsoft.com/en-us/azure/app-service/overview-authentication-authorization)

## AZURE-APP-007 — Managed Identity Assignment and Effective Privileges

Review whether workload identity permissions match the workload purpose.

```text
Request existing resource-to-identity and role assignment summaries for approved workloads, including shared user-assigned identities and inherited permissions. Correlate with AZURE-PRV-001, AZURE-PRV-002 and AZURE-PRV-008; assess lifecycle and cross-environment sharing.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not request access tokens or follow referenced identities outside the approved scope. Directory-level grants require separate Entra review. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — managed-identity-best-practice-recommendations](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/managed-identity-best-practice-recommendations), [Microsoft Learn — identity-management-best-practices](https://learn.microsoft.com/en-us/azure/security/fundamentals/identity-management-best-practices)

## AZURE-APP-008 — Workload Federation Trust Evidence

Review approved federated workload identity bindings and trust restrictions.

```text
Request sanitized owner evidence of issuer, audience and subject matching rules for approved federated credentials, including environment boundaries, ownership and stale bindings. Compare with intended deployment and service-account identities.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No token exchanges, discovery URL calls or cluster queries. Keep exact subject strings and issuer details out of shared output unless expressly approved. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — workload-identity-overview](https://learn.microsoft.com/en-us/azure/aks/workload-identity-overview), [Microsoft Learn — managed-identity-best-practice-recommendations](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/managed-identity-best-practice-recommendations)

## AZURE-APP-009 — Application Secret Custody and Configuration Separation

Review references to protected secrets and isolation of deployment environments.

```text
Obtain sanitized application-owner evidence of Key Vault reference use, reference identity permissions, environment-specific configuration, slot separation and secret rotation processes. Record only coverage and exceptions.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not open application settings or connection-string values, retrieve function keys, resolve Key Vault references or inspect deployment payloads. Cross-reference AZURE-ENC-006 and AZURE-ACL-006. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — overview-security](https://learn.microsoft.com/en-us/azure/app-service/overview-security), [Microsoft Learn — security-recommendations](https://learn.microsoft.com/en-us/azure/app-service/security-recommendations)
