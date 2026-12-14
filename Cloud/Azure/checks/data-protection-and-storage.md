# Data Protection & Storage

[Domain script](../scripts/data-protection-and-storage.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below. Resource IDs and configuration metadata may be sensitive; authorize subscription-wide inventory explicitly. Missing ARG properties may be null or absent; verify service-specific defaults through approved owner evidence.

## AZURE-DAT-001 — Storage Anonymous Blob Access Policy

Review the storage account-level allowance for public blob access.

```powershell
.\Cloud\Azure\scripts\data-protection-and-storage.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-DAT-001
```

**Notes:** Opt-in. Subscription scope. Account allowance is not actual container exposure. Null does not imply false; review container-level evidence under DAT-004. **Permissions:** `Microsoft.Storage/storageAccounts/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — storageaccounts](https://learn.microsoft.com/en-us/azure/templates/microsoft.storage/storageaccounts), [Microsoft Learn — secure-storage](https://learn.microsoft.com/en-us/azure/storage/common/secure-storage), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-DAT-002 — Storage Account Resilience Configuration

Review storage kind and configured redundancy SKU.

```powershell
.\Cloud\Azure\scripts\data-protection-and-storage.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-DAT-002
```

**Notes:** Opt-in. Subscription scope. Redundancy is not backup, immutability or independent recoverability. Verify region and service applicability. **Permissions:** `Microsoft.Storage/storageAccounts/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — storageaccounts](https://learn.microsoft.com/en-us/azure/templates/microsoft.storage/storageaccounts), [Microsoft Learn — data-protection-overview](https://learn.microsoft.com/en-us/azure/storage/blobs/data-protection-overview), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-DAT-003 — Managed Disk Network Export Configuration

Review network access controls on managed disks.

```powershell
.\Cloud\Azure\scripts\data-protection-and-storage.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-DAT-003
```

**Notes:** Opt-in. Subscription scope. These settings restrict disk transfer paths and authorization; no SAS generation or export. Missing properties require direct review. **Permissions:** `Microsoft.Compute/disks/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — disks](https://learn.microsoft.com/en-us/azure/templates/microsoft.compute/disks), [Microsoft Learn — disks-restrict-import-export-overview](https://learn.microsoft.com/en-us/azure/virtual-machines/disks-restrict-import-export-overview), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-DAT-004 — Container Anonymous Access Evidence

Review actual public access settings for approved containers.

```text
Use existing sanitized storage owner configuration evidence to review container public access level and exceptions. Correlate with DAT-001 and NET-004.
```

**Notes:** Manual-only. Data plane scope. No container enumeration, blob listing or anonymous access test. Account configuration is not container-level evidence. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — secure-storage](https://learn.microsoft.com/en-us/azure/storage/common/secure-storage)

## AZURE-DAT-005 — Blob and Container Deletion Protection

Review configured data and container soft-delete and versioning controls.

```text
Inspect existing Data protection settings for approved accounts. Review blob and container soft-delete, retention windows, versioning and feature compatibility (including hierarchical namespace).
```

**Notes:** Manual-only. Resource scope. Do not restore or enumerate deleted objects. Retention and versioning do not protect all deletion scenarios. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — data-protection-overview](https://learn.microsoft.com/en-us/azure/storage/blobs/data-protection-overview)

## AZURE-DAT-006 — Immutable Storage and Legal Hold Evidence

Review retention and immutability controls for critical data.

```text
Request existing sanitized policy evidence for approved containers or accounts. Review time-based retention, lock state, legal hold coverage and authorized change governance.
```

**Notes:** Manual-only. Resource scope. No lock, unlock, hold change or access to object contents. An unlocked policy is not equivalent to a locked policy. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — immutable-storage-overview](https://learn.microsoft.com/en-us/azure/storage/blobs/immutable-storage-overview), [Microsoft Learn — data-protection-overview](https://learn.microsoft.com/en-us/azure/storage/blobs/data-protection-overview)

## AZURE-DAT-007 — Data Classification and Residency Evidence

Review data protection requirements against actual approved services.

```text
Review existing data classification and residency records, storage region and replication arrangements, data handling restrictions and approved exceptions. Correlate with SYS resource inventory and DAT-002.
```

**Notes:** Manual-only. Subscription scope. No content inspection, discovery scans or cross-region data access. Region metadata does not establish every data processing location. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — secure-storage](https://learn.microsoft.com/en-us/azure/storage/common/secure-storage), [Microsoft Learn — data-protection-overview](https://learn.microsoft.com/en-us/azure/storage/blobs/data-protection-overview)

## AZURE-DAT-008 — Managed Database Data Protection Configuration

Review service-side data protection controls for approved managed databases.

```text
Review existing Azure SQL or other managed database configuration evidence for data classification, masking where applicable and encryption dependencies. Correlate with ENC-008 and the applicable database engine review.
```

**Notes:** Manual-only. Resource scope. No SQL query, row access or creation of classification labels. Masking is not an authorization boundary. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — security-overview](https://learn.microsoft.com/en-us/azure/azure-sql/database/security-overview?view=azuresql)

## AZURE-DAT-009 — Storage Lifecycle and Recovery Dependencies

Review deletion lifecycle rules and data protection interactions.

```text
Inspect approved lifecycle management policy summaries and recovery objectives. Review automatic deletion, version retention, archival dependencies and exceptions for protected data.
```

**Notes:** Manual-only. Resource scope. No lifecycle changes or restore operations; avoid raw rule dumps or object names. Backup and restore evidence belongs to BAK. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — data-protection-overview](https://learn.microsoft.com/en-us/azure/storage/blobs/data-protection-overview), [Microsoft Learn — immutable-storage-overview](https://learn.microsoft.com/en-us/azure/storage/blobs/immutable-storage-overview)
