# Resource Access Control

[Domain script](../scripts/resource-access-control.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below. Resource IDs and configuration metadata may be sensitive; authorize subscription-wide inventory explicitly. Missing ARG properties may be null or absent; verify service-specific defaults through approved owner evidence.

## AZURE-ACL-001 — Storage Shared Key Authorization Policy

Review account-level Shared Key allowance and portal authorization preference.

```powershell
.\Cloud\Azure\scripts\resource-access-control.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-ACL-001
```

**Notes:** Opt-in. Subscription scope. The portal default does not enforce OAuth. Null allowance requires service-specific interpretation; per-service exceptions and user delegation SAS require separate review. **Permissions:** `Microsoft.Storage/storageAccounts/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — storageaccounts](https://learn.microsoft.com/en-us/azure/templates/microsoft.storage/storageaccounts), [Microsoft Learn — shared-key-authorization-prevent](https://learn.microsoft.com/en-us/azure/storage/common/shared-key-authorization-prevent), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-ACL-002 — Key Vault Data Authorization Model

Review whether vault data authorization uses RBAC or access policies.

```powershell
.\Cloud\Azure\scripts\resource-access-control.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-ACL-002
```

**Notes:** Opt-in. Subscription scope. Does not retrieve policy entries, role principals or credentials. Verify the actual model and effective access; missing values are not proof of a model. **Permissions:** `Microsoft.KeyVault/vaults/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — vaults](https://learn.microsoft.com/en-us/azure/templates/microsoft.keyvault/vaults), [Microsoft Learn — rbac-access-policy](https://learn.microsoft.com/en-us/azure/key-vault/general/rbac-access-policy), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-ACL-003 — Storage Data Role and Scope Review

Review data access roles on approved storage resources.

```text
Review existing role assignment and role definition evidence for approved accounts or containers. Assess data actions, assignment scope, inheritance, conditions and group membership using PRV checks where applicable.
```

**Notes:** Manual-only. Data plane scope. Do not resolve directory groups or follow parent scopes without separate approval. No access keys or data requests. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — secure-storage](https://learn.microsoft.com/en-us/azure/storage/common/secure-storage), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/role-based-access-control/best-practices)

## AZURE-ACL-004 — Shared Access Signature Governance

Review delegated storage access lifecycle without handling tokens.

```text
Request sanitized owner evidence of approved SAS types, validity limits, permission scope, issuance authority, monitoring and revocation arrangements. Correlate with ACL-001.
```

**Notes:** Manual-only. Data plane scope. No SAS generation, token retrieval, URL inspection or verification requests. SAS usage and governance are not established solely by account configuration. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — storage-sas-overview](https://learn.microsoft.com/en-us/azure/storage/common/storage-sas-overview), [Microsoft Learn — shared-key-authorization-prevent](https://learn.microsoft.com/en-us/azure/storage/common/shared-key-authorization-prevent)

## AZURE-ACL-005 — Azure Files and Data Lake Authorization Evidence

Review workload-specific access control layers.

```text
Request existing evidence of Azure Files SMB identity integration, share-level permissions and file ACLs, or Data Lake hierarchical namespace ACL and RBAC interactions where applicable. Review exceptions and inheritance.
```

**Notes:** Manual-only. Data plane scope. No file or directory listing, mounting or data-plane access. NFS and SMB have different authorization models. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — storage-files-authorization-overview](https://learn.microsoft.com/en-us/azure/storage/files/storage-files-authorization-overview), [Microsoft Learn — secure-storage](https://learn.microsoft.com/en-us/azure/storage/common/secure-storage)

## AZURE-ACL-006 — Key Vault Effective Data Access Evidence

Review authorized key, secret and certificate operations and administrative separation.

```text
Use ACL-002 and existing sanitized role or access-policy evidence to assess operation scope, inheritance, privileged configuration changes and separation of administration and data access.
```

**Notes:** Manual-only. Data plane scope. Do not enumerate or retrieve vault objects, assign roles or change access policies. Review Managed HSM separately if applicable. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — rbac-access-policy](https://learn.microsoft.com/en-us/azure/key-vault/general/rbac-access-policy), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/key-vault/general/best-practices)

## AZURE-ACL-007 — Azure SQL Entra-Only Authentication

Review logical server or managed instance authentication enforcement.

```text
Inspect existing Microsoft Entra authentication configuration in the approved SQL resource. Review whether Entra-only authentication is enabled, administrator governance and any approved SQL authentication dependencies.
```

**Notes:** Manual-only. Resource scope. No administrator identity retrieval beyond approved evidence, database login or authentication tests. SQL engine grants belong to database collection. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — authentication-azure-ad-only-authentication](https://learn.microsoft.com/en-us/azure/azure-sql/database/authentication-azure-ad-only-authentication), [Microsoft Learn — security-overview](https://learn.microsoft.com/en-us/azure/azure-sql/database/security-overview?view=azuresql)

## AZURE-ACL-008 — Managed PostgreSQL Authentication Mode

Review cloud-side authentication configuration for approved flexible servers.

```text
Review existing Authentication configuration evidence for approved Azure Database for PostgreSQL flexible servers. Distinguish Entra-only, password-only and mixed authentication; review administrator governance and exceptions.
```

**Notes:** Manual-only. Resource scope. No login, user enumeration, credential or connection-string retrieval. Database-engine access remains separate. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — security-entra-configure](https://learn.microsoft.com/en-us/azure/postgresql/flexible-server/security-entra-configure)

## AZURE-ACL-009 — Resource-Specific Access and Effective Authorization

Review access pathways beyond direct ARM assignments.

```text
For approved resources, correlate PRV inventory with service-local authorization, inherited data actions, conditions, local authentication, administrative bypass and existing effective-access evidence. Record unresolved paths.
```

**Notes:** Manual-only. Resource scope. No permission simulation, impersonation, data-plane actions or automatic traversal. ARM Reader does not imply data access. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/role-based-access-control/best-practices), [Microsoft Learn — secure-storage](https://learn.microsoft.com/en-us/azure/storage/common/secure-storage), [Microsoft Learn — rbac-access-policy](https://learn.microsoft.com/en-us/azure/key-vault/general/rbac-access-policy)
