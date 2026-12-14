# Encryption & Key Management

[Domain script](../scripts/encryption-and-key-management.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below. Resource IDs and configuration metadata may be sensitive; authorize subscription-wide inventory explicitly. Missing ARG properties may be null or absent; verify service-specific defaults through approved owner evidence.

## AZURE-ENC-001 — Storage Secure Transfer and Minimum TLS

Review required secure transfer and configured minimum TLS.

```powershell
.\Cloud\Azure\scripts\encryption-and-key-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-ENC-001
```

**Notes:** Opt-in. Subscription scope. Configured minimum TLS is not observed client negotiation; absent values require service-specific confirmation. **Permissions:** `Microsoft.Storage/storageAccounts/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — storageaccounts](https://learn.microsoft.com/en-us/azure/templates/microsoft.storage/storageaccounts), [Microsoft Learn — secure-storage](https://learn.microsoft.com/en-us/azure/storage/common/secure-storage), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-ENC-002 — Storage Encryption Key Source

Review storage encryption key source and infrastructure encryption metadata.

```powershell
.\Cloud\Azure\scripts\encryption-and-key-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-ENC-002
```

**Notes:** Opt-in. Subscription scope. Storage encryption at rest is service-provided; customer-managed keys and infrastructure encryption are additional controls, not prerequisites for encryption. No key identifiers returned. **Permissions:** `Microsoft.Storage/storageAccounts/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — storageaccounts](https://learn.microsoft.com/en-us/azure/templates/microsoft.storage/storageaccounts), [Microsoft Learn — secure-storage](https://learn.microsoft.com/en-us/azure/storage/common/secure-storage), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-ENC-003 — Managed Disk Encryption Type

Review managed disk encryption-at-rest type.

```powershell
.\Cloud\Azure\scripts\encryption-and-key-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-ENC-003
```

**Notes:** Opt-in. Subscription scope. Does not establish guest-volume encryption, encryption at host or confidential VM coverage. Missing type requires direct evidence. **Permissions:** `Microsoft.Compute/disks/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — disks](https://learn.microsoft.com/en-us/azure/templates/microsoft.compute/disks), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-ENC-004 — Key Vault Deletion Protection

Review vault soft-delete and purge-protection configuration.

```powershell
.\Cloud\Azure\scripts\encryption-and-key-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-ENC-004
```

**Notes:** Opt-in. Subscription scope. Some service defaults may not be represented in ARG. Key recovery and dependent-service continuity require separate evidence. **Permissions:** `Microsoft.KeyVault/vaults/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — vaults](https://learn.microsoft.com/en-us/azure/templates/microsoft.keyvault/vaults), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/key-vault/general/best-practices), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-ENC-005 — Azure SQL Minimum TLS Configuration

Review logical server minimum TLS settings.

```powershell
.\Cloud\Azure\scripts\encryption-and-key-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-ENC-005
```

**Notes:** Opt-in. Subscription scope. Does not establish client certificate validation or negotiated TLS; no connection attempts. **Permissions:** `Microsoft.Sql/servers/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — servers](https://learn.microsoft.com/en-us/azure/templates/microsoft.sql/servers), [Microsoft Learn — security-overview](https://learn.microsoft.com/en-us/azure/azure-sql/database/security-overview?view=azuresql), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-ENC-006 — Key Rotation and Expiration Governance

Review cryptographic asset lifecycle and ownership.

```text
Request existing sanitized key, secret and certificate lifecycle reports for approved vaults or HSMs. Review rotation policy, expiry, ownership, monitored failures and documented exceptions.
```

**Notes:** Manual-only. Data plane scope. No key, secret or certificate retrieval, cryptographic operations or rotation. Data-plane metadata requires separate authorization. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/key-vault/general/best-practices)

## AZURE-ENC-007 — Customer-Managed Key Dependency Protection

Review key custody and service continuity for approved CMK-backed resources.

```text
Review owner evidence of key store isolation, least-privilege service identities, key availability, rotation and recovery dependencies. Confirm key deletion protection and separation of duties.
```

**Notes:** Manual-only. Resource scope. Do not follow vault or key references automatically; no key unwrap, export or access testing. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/key-vault/general/best-practices), [Microsoft Learn — transparent-data-encryption-byok-overview](https://learn.microsoft.com/en-us/azure/azure-sql/database/transparent-data-encryption-byok-overview?view=azuresql), [Microsoft Learn — secure-storage](https://learn.microsoft.com/en-us/azure/storage/common/secure-storage)

## AZURE-ENC-008 — Azure SQL Transparent Data Encryption

Review TDE state and protector model for approved databases.

```text
Inspect existing Azure SQL Transparent data encryption configuration and sanitized evidence of database-level encryption and service-managed or customer-managed protector selection. Include exceptions and recovery dependencies.
```

**Notes:** Manual-only. Resource scope. No database connection, protector change or key retrieval. Server-level protector configuration alone is not proof of every database state. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — transparent-data-encryption-tde-overview](https://learn.microsoft.com/en-us/azure/azure-sql/database/transparent-data-encryption-tde-overview?view=azuresql), [Microsoft Learn — transparent-data-encryption-byok-overview](https://learn.microsoft.com/en-us/azure/azure-sql/database/transparent-data-encryption-byok-overview?view=azuresql)

## AZURE-ENC-009 — Compute Host and Guest Encryption Evidence

Review encryption layers for approved compute workloads.

```text
Review existing VM security and disk configuration for encryption at host, guest-managed encryption where applicable and confidential disk protection. Correlate with ENC-003 and host-platform evidence.
```

**Notes:** Manual-only. Resource scope. No guest access or extension invocation. Disk encryption at rest does not establish host cache or guest protection. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — disks](https://learn.microsoft.com/en-us/azure/templates/microsoft.compute/disks), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/key-vault/general/best-practices)
