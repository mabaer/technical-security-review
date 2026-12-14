# Backup and Recovery

[Domain script](../scripts/backup-and-recovery.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

Review backup configuration, protection metadata and independently supplied recovery evidence. No backup jobs, recovery points, restore operations or data-plane requests are initiated. This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below. Resource IDs and configuration metadata may be sensitive; authorize subscription-wide inventory explicitly. Missing ARG properties may be null or absent; verify service-specific defaults through approved owner evidence.

## AZURE-BAK-001 — Recovery Services Vault Deletion and Immutability Configuration

Review deletion protection and immutability for Recovery Services vaults.

```powershell
.\Cloud\Azure\scripts\backup-and-recovery.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-BAK-001
```

**Notes:** Opt-in. Subscription scope. Recovery Services vault-specific field names and state values apply. Missing metadata requires owner evidence; newer service defaults may differ. Enabled soft delete and unlocked immutability differ from permanently enforced protection. **Permissions:** Microsoft.RecoveryServices/vaults/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — vaults](https://learn.microsoft.com/en-us/azure/templates/microsoft.recoveryservices/2024-01-01/vaults), [Microsoft Learn — azure-backup-data-protection-best-practices](https://learn.microsoft.com/en-us/azure/backup/azure-backup-data-protection-best-practices), [Microsoft Learn — backup-azure-immutable-vault-how-to-manage](https://learn.microsoft.com/en-us/azure/backup/backup-azure-immutable-vault-how-to-manage), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-BAK-002 — Backup Vault Deletion and Immutability Configuration

Review deletion protection and immutability for Azure Data Protection Backup vaults.

```powershell
.\Cloud\Azure\scripts\backup-and-recovery.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-BAK-002
```

**Notes:** Opt-in. Subscription scope. Backup vault state values differ from Recovery Services vaults. Confirm workload and regional applicability, including operational versus vaulted backup limitations; nulls are not disabled settings. **Permissions:** Microsoft.DataProtection/backupVaults/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — backupvaults](https://learn.microsoft.com/en-us/azure/templates/microsoft.dataprotection/2024-04-01/backupvaults), [Microsoft Learn — azure-backup-data-protection-best-practices](https://learn.microsoft.com/en-us/azure/backup/azure-backup-data-protection-best-practices), [Microsoft Learn — backup-azure-immutable-vault-how-to-manage](https://learn.microsoft.com/en-us/azure/backup/backup-azure-immutable-vault-how-to-manage), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-BAK-003 — Azure VM Backup Protection and Recovery Point Metadata

Review existing Recovery Services protected-item state and most recent reported recovery point for Azure IaaS VMs.

```powershell
.\Cloud\Azure\scripts\backup-and-recovery.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-BAK-003
```

**Notes:** Opt-in. Subscription scope. Only Azure IaaS VM protected items indexed in this subscription; IDs can contain workload identifiers. Vault and protected workload subscription can differ; this is local vault metadata only, not a query to the source workload. No backup point contents or job error details. Compare against separately approved workload coverage and RPO; a successful status is not a restore test. **Permissions:** Microsoft.RecoveryServices/vaults/backupFabrics/protectionContainers/protectedItems/read at approved vault scope at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — query-backups-using-azure-resource-graph](https://learn.microsoft.com/en-us/azure/backup/query-backups-using-azure-resource-graph), [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/backup/protected-items/get?view=rest-backup-2026-01-01), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-BAK-004 — Backup Coverage and Policy Alignment

Review backup coverage for approved resource inventory.

```text
Compare existing Resiliency/Backup Center or vault-scoped inventory summaries with approved VMs, managed databases, storage and other critical workloads. Review policy schedule, retention, unsupported resources and exceptions; identify operational versus vaulted copies.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No backup discovery across subscriptions, new protection or backup jobs. Local vault metadata in AZURE-BAK-003 does not enumerate every protected workload type. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — query-backups-using-azure-resource-graph](https://learn.microsoft.com/en-us/azure/backup/query-backups-using-azure-resource-graph), [Microsoft Learn — azure-backup-data-protection-best-practices](https://learn.microsoft.com/en-us/azure/backup/azure-backup-data-protection-best-practices)

## AZURE-BAK-005 — Multi-User Authorization and Resource Guard Evidence

Review administrative separation for protected backup operations.

```text
Review existing vault MUA association, protected critical operations and exemptions. Obtain sanitized Resource Guard ownership and effective administrative role evidence from the approved owner; review independence from backup administrators and approval procedures.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not follow a Resource Guard into a different tenant/subscription without separate authorization; no access requests, role activation, security PINs or changes. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — multi-user-authorization-concept](https://learn.microsoft.com/en-us/azure/backup/multi-user-authorization-concept), [Microsoft Learn — azure-backup-data-protection-best-practices](https://learn.microsoft.com/en-us/azure/backup/azure-backup-data-protection-best-practices)

## AZURE-BAK-006 — Backup Redundancy and Restore Boundary Configuration

Review recovery isolation and allowed restore destinations.

```text
In approved vault properties, inspect configured storage redundancy and cross-region/cross-subscription restore settings where supported. Compare with recovery strategy and approved destination boundaries.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not open remote subscriptions, enable or disable restore settings or initiate recovery. Redundancy and enabled restore options do not establish recoverability. Cross-reference AZURE-DAT-002. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — vaults](https://learn.microsoft.com/en-us/azure/templates/microsoft.recoveryservices/2024-01-01/vaults), [Microsoft Learn — backupvaults](https://learn.microsoft.com/en-us/azure/templates/microsoft.dataprotection/2024-04-01/backupvaults), [Microsoft Learn — azure-backup-data-protection-best-practices](https://learn.microsoft.com/en-us/azure/backup/azure-backup-data-protection-best-practices)

## AZURE-BAK-007 — Backup Network Encryption and Key Dependency Evidence

Review protection of backup access and encryption dependencies.

```text
Review existing vault network access, private connectivity and encryption configuration summaries. Obtain sanitized key lifecycle, managed identity permission and recovery dependency evidence where customer-managed keys apply.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not retrieve keys, key material, secrets or recovery passphrases; do not contact Key Vault or private endpoints. Cross-reference AZURE-ENC-007 and AZURE-NET-009. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — azure-backup-data-protection-best-practices](https://learn.microsoft.com/en-us/azure/backup/azure-backup-data-protection-best-practices), [Microsoft Learn — vaults](https://learn.microsoft.com/en-us/azure/templates/microsoft.recoveryservices/2024-01-01/vaults), [Microsoft Learn — backupvaults](https://learn.microsoft.com/en-us/azure/templates/microsoft.dataprotection/2024-04-01/backupvaults)

## AZURE-BAK-008 — Backup Health and Recovery Objective Evidence

Review existing backup outcomes against recovery objectives.

```text
Obtain sanitized recent backup health, failure counts, reported recovery point age, protected resource coverage and overdue exception summaries. Compare to RPO/RTO and owner-approved backup schedules.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No raw backup job error payloads, recovery point browsing, backup execution or restore jobs. AZURE-BAK-003 supplies only a limited VM metadata view. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — query-backups-using-azure-resource-graph](https://learn.microsoft.com/en-us/azure/backup/query-backups-using-azure-resource-graph), [Microsoft Learn — azure-backup-data-protection-best-practices](https://learn.microsoft.com/en-us/azure/backup/azure-backup-data-protection-best-practices)

## AZURE-BAK-009 — Existing Recovery Exercise and Disaster Recovery Evidence

Review existing proof of restore capability and isolated recovery.

```text
Request sanitized records of completed authorized restore/failover exercises, recovery time, data integrity acceptance, recovery dependencies, clean recovery environment and unresolved issues. Include separately approved disaster recovery plans and replicated workload evidence when applicable.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not trigger restore, failover, replication or recovery tests. Backup success, redundancy and replication health do not prove usable recovery. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — azure-backup-data-protection-best-practices](https://learn.microsoft.com/en-us/azure/backup/azure-backup-data-protection-best-practices), [Microsoft Learn — query-backups-using-azure-resource-graph](https://learn.microsoft.com/en-us/azure/backup/query-backups-using-azure-resource-graph)
