# Integration and Trust Boundaries

[Domain script](../scripts/integration-and-trust-boundaries.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

Review local integration configuration and externally owned trust evidence. Referenced tenants, subscriptions and endpoints are not contacted; do not enumerate message or workflow contents. This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below. Resource IDs and configuration metadata may be sensitive; authorize subscription-wide inventory explicitly. Missing ARG properties may be null or absent; verify service-specific defaults through approved owner evidence.

## AZURE-INT-001 — Azure Lighthouse Local Registration Assignment Inventory

Review visible local delegated resource-management assignments.

```powershell
.\Cloud\Azure\scripts\integration-and-trust-boundaries.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-INT-001
```

**Notes:** Opt-in. Subscription scope. Only local registration assignment resource IDs and referenced registration definition IDs; no provider tenant connections or role/principal resolution. Review definitions, roles and approved scope separately under AZURE-INT-004. **Permissions:** Microsoft.ManagedServices/registrationAssignments/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — architecture](https://learn.microsoft.com/en-us/azure/lighthouse/concepts/architecture), [Microsoft Learn — registrationassignments](https://learn.microsoft.com/en-us/azure/templates/microsoft.managedservices/registrationassignments), [Microsoft Learn — view-manage-service-providers](https://learn.microsoft.com/en-us/azure/lighthouse/how-to/view-manage-service-providers), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-INT-002 — Service Bus Namespace Local Authentication Configuration

Review whether shared-key authentication is disabled for Service Bus namespaces.

```powershell
.\Cloud\Azure\scripts\integration-and-trust-boundaries.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-INT-002
```

**Notes:** Opt-in. Subscription scope. This flag is namespace configuration, not effective access or proof all consumers use Entra authentication. Do not read authorization rules, keys, SAS tokens or messages. Confirm service tier and compatibility. **Permissions:** Microsoft.ServiceBus/namespaces/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — disable-local-authentication](https://learn.microsoft.com/en-us/azure/service-bus-messaging/disable-local-authentication), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-INT-003 — Event Hubs Namespace Local Authentication Configuration

Review whether local authentication is disabled for Event Hubs namespaces.

```powershell
.\Cloud\Azure\scripts\integration-and-trust-boundaries.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-INT-003
```

**Notes:** Opt-in. Subscription scope. Review producer/consumer authorization and service integrations separately. Configuration is not proof of authorized data-plane access. No key, SAS, connection string or event retrieval. **Permissions:** Microsoft.EventHub/namespaces/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — authenticate-shared-access-signature](https://learn.microsoft.com/en-us/azure/event-hubs/authenticate-shared-access-signature), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-INT-004 — Lighthouse Delegation Authorization and Lifecycle

Review approved external administrative access through Azure Lighthouse.

```text
From the customer-side Service providers > Delegations view or existing owner evidence, compare local assignments with provider identity, delegated scope, built-in roles, eligible authorizations where applicable, expiry/review policy and removal ownership.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not follow provider tenant links, assume external roles, remove delegations or export principal lists. Cross-reference AZURE-INT-001 and AZURE-PRV-004; external owner evidence must be separately authorized. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — architecture](https://learn.microsoft.com/en-us/azure/lighthouse/concepts/architecture), [Microsoft Learn — view-manage-service-providers](https://learn.microsoft.com/en-us/azure/lighthouse/how-to/view-manage-service-providers)

## AZURE-INT-005 — Cross-Subscription Network Trust Evidence

Review trust boundaries created by cross-subscription or external network integration.

```text
Use existing approved topology and local configuration summaries for VNet peerings, gateway transit and forwarded traffic permissions, VPN/ExpressRoute connectivity and routing ownership. Compare approved peer boundaries and segmentation requirements.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No network tests, remote gateway access, route changes or shared secret retrieval. Cross-reference AZURE-NET-008; review remote side only via separately authorized owner evidence. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — virtual-network-peering](https://learn.microsoft.com/en-us/azure/architecture/reference-architectures/hybrid-networking/virtual-network-peering), [Microsoft Learn — virtual-networks-faq](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-faq)

## AZURE-INT-006 — Cross-Tenant Private Link Approval Governance

Review external private endpoint relationships and approval constraints.

```text
Use local private endpoint or Private Link service approval metadata and sanitized owner evidence to compare approved consumers, autoapproval scope where applicable, pending/rejected connections and lifecycle ownership. Review local side against AZURE-NET-003 and AZURE-NET-009.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not approve or reject requests, resolve DNS externally or follow target IDs to another scope. Approved connection does not establish effective authorization. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — private-link-faq](https://learn.microsoft.com/en-us/azure/private-link/private-link-faq), [Microsoft Learn — cross-tenant-secure-access-private-endpoints](https://learn.microsoft.com/en-us/azure/architecture/networking/guide/cross-tenant-secure-access-private-endpoints)

## AZURE-INT-007 — Messaging Authorization and Integration Evidence

Review least-privilege messaging access and trust exceptions.

```text
Obtain existing sanitized Service Bus/Event Hubs identity and role-scope summaries for producers, consumers and administrators. Review namespace network boundaries, shared-key exception governance and third-party integrations; correlate with AZURE-INT-002 and AZURE-INT-003.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No data-plane enumeration, message reads, key listing, SAS generation or event publication. Separate effective data access review from local authentication settings. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — disable-local-authentication](https://learn.microsoft.com/en-us/azure/service-bus-messaging/disable-local-authentication), [Microsoft Learn — authenticate-shared-access-signature](https://learn.microsoft.com/en-us/azure/event-hubs/authenticate-shared-access-signature)

## AZURE-INT-008 — Event Routing and External Destination Trust

Review approved event delivery identities and destinations.

```text
Use existing Event Grid subscription and integration configuration summaries: event source scope, delivery authentication, destination class, network constraints, dead-letter protection and ownership. Confirm external destination approval and credential custody.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not open webhook URLs, query event contents, follow remote destinations or send test events. Review local managed identity assignments under AZURE-APP-007. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — deliver-events-using-managed-identity](https://learn.microsoft.com/en-us/azure/event-grid/deliver-events-using-managed-identity)

## AZURE-INT-009 — Automation and Cross-Service Trust Governance

Review trust and execution boundaries for approved automation and integrations.

```text
Request existing sanitized Azure Automation and other integration/workflow inventory with identity type, role scope, external endpoint approval, credential custody, execution boundaries and change ownership. Compare against approved resource and data access scope.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No runbook execution, webhook invocation, connector login, connection payloads or secret retrieval. Separate tenant identity configuration (Entra ID) and resource assignments (AZURE-APP-007). **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — create-run-as-account](https://learn.microsoft.com/en-us/azure/automation/create-run-as-account), [Microsoft Learn — deliver-events-using-managed-identity](https://learn.microsoft.com/en-us/azure/event-grid/deliver-events-using-managed-identity)
