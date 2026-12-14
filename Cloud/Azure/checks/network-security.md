# Network Security

[Domain script](../scripts/network-security.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below. Resource IDs and configuration metadata may be sensitive; authorize subscription-wide inventory explicitly. Missing ARG properties may be null or absent; verify service-specific defaults through approved owner evidence.

## AZURE-NET-001 — Public IP Resource Inventory

Identify public IP allocations requiring exposure review.

```powershell
.\Cloud\Azure\scripts\network-security.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-NET-001
```

**Notes:** Opt-in. Subscription scope. No actual IP addresses or DNS labels returned. An allocated address does not establish reachability; review associations and effective controls. **Permissions:** `Microsoft.Network/publicIPAddresses/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — publicipaddresses](https://learn.microsoft.com/en-us/azure/templates/microsoft.network/publicipaddresses), [Microsoft Learn — network-best-practices](https://learn.microsoft.com/en-us/azure/security/fundamentals/network-best-practices), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-NET-002 — Network Security Group Association Summary

Identify visible NSGs and their configured association counts.

```powershell
.\Cloud\Azure\scripts\network-security.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-NET-002
```

**Notes:** Opt-in. Subscription scope. Counts are inventory hints, not rule evaluation. Null arrays are not zero; verify direct resource evidence. **Permissions:** `Microsoft.Network/networkSecurityGroups/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — networksecuritygroups](https://learn.microsoft.com/en-us/azure/templates/microsoft.network/networksecuritygroups), [Microsoft Learn — network-best-practices](https://learn.microsoft.com/en-us/azure/security/fundamentals/network-best-practices), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-NET-003 — Private Endpoint Inventory

Review visible private endpoint provisioning metadata.

```powershell
.\Cloud\Azure\scripts\network-security.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-NET-003
```

**Notes:** Opt-in. Subscription scope. Provisioned does not mean approved, routable or exclusively private. Target IDs and connection messages are excluded. **Permissions:** `Microsoft.Network/privateEndpoints/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — privateendpoints](https://learn.microsoft.com/en-us/azure/templates/microsoft.network/privateendpoints), [Microsoft Learn — network-best-practices](https://learn.microsoft.com/en-us/azure/security/fundamentals/network-best-practices), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-NET-004 — Storage Network Access Configuration

Review storage account public endpoint and firewall default configuration.

```powershell
.\Cloud\Azure\scripts\network-security.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-NET-004
```

**Notes:** Opt-in. Subscription scope. Assess network bypass and rule exceptions separately. Do not equate public endpoint enablement with anonymous access. **Permissions:** `Microsoft.Storage/storageAccounts/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — storageaccounts](https://learn.microsoft.com/en-us/azure/templates/microsoft.storage/storageaccounts), [Microsoft Learn — secure-storage](https://learn.microsoft.com/en-us/azure/storage/common/secure-storage), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-NET-005 — Key Vault Network Access Configuration

Review vault public endpoint and network ACL defaults.

```powershell
.\Cloud\Azure\scripts\network-security.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-NET-005
```

**Notes:** Opt-in. Subscription scope. Private endpoint connectivity and trusted service exceptions require separate review. Managed HSM is not included. **Permissions:** `Microsoft.KeyVault/vaults/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — vaults](https://learn.microsoft.com/en-us/azure/templates/microsoft.keyvault/vaults), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/key-vault/general/best-practices), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-NET-006 — Azure SQL Logical Server Network Configuration

Review public network access settings on logical SQL servers.

```powershell
.\Cloud\Azure\scripts\network-security.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-NET-006
```

**Notes:** Opt-in. Subscription scope. Does not include managed instances, firewall rule details or database connectivity. **Permissions:** `Microsoft.Sql/servers/read` at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — servers](https://learn.microsoft.com/en-us/azure/templates/microsoft.sql/servers), [Microsoft Learn — security-overview](https://learn.microsoft.com/en-us/azure/azure-sql/database/security-overview?view=azuresql), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-NET-007 — NSG Rule and Effective Network Policy Review

Assess configured and effective network restrictions.

```text
For approved NICs and subnets, inspect existing NSG inbound/outbound rules and existing effective security rule evidence. Review priorities, service tags, address and port scope, application security groups, defaults and documented exceptions. Record only relevant findings.
```

**Notes:** Manual-only. Resource scope. No packet tests, effective-rule API actions or reachability probes. Distinguish NIC and subnet policy combinations. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — securityrules](https://learn.microsoft.com/en-us/azure/templates/microsoft.network/networksecuritygroups/securityrules), [Microsoft Learn — network-best-practices](https://learn.microsoft.com/en-us/azure/security/fundamentals/network-best-practices)

## AZURE-NET-008 — Network Segmentation and Perimeter Protection

Review network trust zones and traffic boundaries.

```text
Review approved architecture and existing VNet, subnet, routing, firewall, WAF and Bastion configuration evidence. Compare ingress, egress, east-west paths and management access with the approved trust model.
```

**Notes:** Manual-only. Subscription scope. No network topology discovery outside the subscription; cross-subscription hubs require separate approval. No rule payload dumps. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — network-best-practices](https://learn.microsoft.com/en-us/azure/security/fundamentals/network-best-practices), [Microsoft Learn — networking](https://learn.microsoft.com/en-us/azure/well-architected/security/networking)

## AZURE-NET-009 — Private Link Approval and DNS Evidence

Review whether private endpoints are approved and correctly resolved.

```text
For an approved endpoint, inspect its connection approval state and existing private DNS zone linkage, resolver and client-resolution evidence. Correlate with the service public endpoint settings.
```

**Notes:** Manual-only. Resource scope. Do not perform DNS queries or follow linked resources outside scope. Private Link does not inherently disable public access. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — privateendpoints](https://learn.microsoft.com/en-us/azure/templates/microsoft.network/privateendpoints), [Microsoft Learn — dns-security](https://learn.microsoft.com/en-us/azure/networking/design-guide/dns-security), [Microsoft Learn — network-best-practices](https://learn.microsoft.com/en-us/azure/security/fundamentals/network-best-practices)

## AZURE-NET-010 — Service Firewall and Public Access Exceptions

Review actual service-level firewall and endpoint exceptions.

```text
Inspect existing firewall and networking settings for approved storage, vault and managed database resources. Review allow rules, trusted-service bypass, service endpoints, resource-instance exceptions and any broad Azure-service access options.
```

**Notes:** Manual-only. Resource scope. No connectivity attempts or external lookups; record only approved exception summaries. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — secure-storage](https://learn.microsoft.com/en-us/azure/storage/common/secure-storage), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/key-vault/general/best-practices), [Microsoft Learn — security-overview](https://learn.microsoft.com/en-us/azure/azure-sql/database/security-overview?view=azuresql)
