# Compute and Container Security

[Domain script](../scripts/compute-and-container-security.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

Review Azure-side configuration of VMs, scale sets, AKS and managed container services. Guest OS and Kubernetes data-plane controls require separately authorized owner evidence. This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below. Resource IDs and configuration metadata may be sensitive; authorize subscription-wide inventory explicitly. Missing ARG properties may be null or absent; verify service-specific defaults through approved owner evidence.

## AZURE-SVC-001 — Virtual Machine Boot Security Configuration

Review configured boot protections of visible standalone VMs.

```powershell
.\Cloud\Azure\scripts\compute-and-container-security.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-SVC-001
```

**Notes:** Opt-in. Subscription scope. Verify VM generation and SKU support. A configured security type is not attestation evidence; null is not disabled. Scale sets are not included. **Permissions:** Microsoft.Compute/virtualMachines/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — virtualmachines](https://learn.microsoft.com/en-us/azure/templates/microsoft.compute/virtualmachines), [Microsoft Learn — trusted-launch](https://learn.microsoft.com/en-us/azure/virtual-machines/trusted-launch), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-SVC-002 — Virtual Machine Provisioning and Extension Settings

Review VM-agent and extension-operation configuration.

```powershell
.\Cloud\Azure\scripts\compute-and-container-security.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-SVC-002
```

**Notes:** Opt-in. Subscription scope. OS-specific fields may be null by design. Agent settings do not prove guest agent health or extension trust. Do not query extension settings or invoke guest commands. **Permissions:** Microsoft.Compute/virtualMachines/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — virtualmachines](https://learn.microsoft.com/en-us/azure/templates/microsoft.compute/virtualmachines), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-SVC-003 — AKS API Server Access Configuration

Review configured private-cluster and API access restrictions.

```powershell
.\Cloud\Azure\scripts\compute-and-container-security.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-SVC-003
```

**Notes:** Opt-in. Subscription scope. Only counts are returned, not ranges. Verify applicable API access model and actual network paths separately; null counts are not zero. **Permissions:** Microsoft.ContainerService/managedClusters/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — managedclusters](https://learn.microsoft.com/en-us/azure/templates/microsoft.containerservice/2025-08-01/managedclusters), [Microsoft Learn — security-baseline](https://learn.microsoft.com/en-us/azure/aks/security-baseline), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-SVC-004 — AKS Authorization Configuration

Review cluster authorization mode and local-account policy.

```powershell
.\Cloud\Azure\scripts\compute-and-container-security.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-SVC-004
```

**Notes:** Opt-in. Subscription scope. Azure RBAC for Kubernetes and Kubernetes RBAC are distinct. These settings do not establish effective authorization. Never retrieve cluster credentials. **Permissions:** Microsoft.ContainerService/managedClusters/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — managedclusters](https://learn.microsoft.com/en-us/azure/templates/microsoft.containerservice/2025-08-01/managedclusters), [Microsoft Learn — security-baseline](https://learn.microsoft.com/en-us/azure/aks/security-baseline), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-SVC-005 — AKS Network Policy Configuration

Review configured cluster network policy and plugin metadata.

```powershell
.\Cloud\Azure\scripts\compute-and-container-security.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-SVC-005
```

**Notes:** Opt-in. Subscription scope. Plugin choice does not prove that workload policies exist or are enforced. Validate compatibility with cluster and node OS versions. **Permissions:** Microsoft.ContainerService/managedClusters/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — managedclusters](https://learn.microsoft.com/en-us/azure/templates/microsoft.containerservice/2025-08-01/managedclusters), [Microsoft Learn — use-network-policies](https://learn.microsoft.com/en-us/azure/aks/use-network-policies), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-SVC-006 — Virtual Machine Scale Set Security Evidence

Review scale set model and actual instance coverage.

```text
In the approved scale set Overview and Properties views, compare orchestration mode, security type, boot protections and upgrade policy. Obtain existing sanitized instance compliance evidence; record model-versus-instance drift and exceptions.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not traverse instances in other subscriptions, retrieve guest data or initiate model upgrades. Correlate with AZURE-SVC-001 and AZURE-PAT-001. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — trusted-launch](https://learn.microsoft.com/en-us/azure/virtual-machines/trusted-launch), [Microsoft Learn — virtualmachinescalesets](https://learn.microsoft.com/en-us/azure/templates/microsoft.compute/virtualmachinescalesets)

## AZURE-SVC-007 — Guest Operating System and Administrative Access Evidence

Establish whether Azure-hosted guests are subject to approved host controls.

```text
Obtain existing Windows or Linux review evidence for approved VMs, including host hardening, administrative entry paths, agent health and local authentication policy. Compare coverage with the authorized VM inventory; record missing or stale evidence.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Use existing Windows/Linux collections for guest configuration. Do not start Run Command, SSH, RDP or serial-console sessions from this check. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — virtual-machines-overview](https://learn.microsoft.com/en-us/azure/security/fundamentals/virtual-machines-overview)

## AZURE-SVC-008 — AKS Workload Isolation and Admission Evidence

Assess existing pod security, namespace boundaries and admission enforcement.

```text
Request an existing sanitized cluster-owner report for namespace isolation, Pod Security Admission or equivalent policies, privileged workload exceptions and effective network policy coverage. Compare enforcement versus audit modes and document exceptions.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No kubeconfig retrieval, kubectl queries, admission test or workload deployment. Azure control-plane metadata alone does not demonstrate pod isolation. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — secure-aks](https://learn.microsoft.com/en-us/azure/aks/secure-aks), [Microsoft Learn — developer-best-practices-pod-security](https://learn.microsoft.com/en-us/azure/aks/developer-best-practices-pod-security)

## AZURE-SVC-009 — Container Apps Environment Isolation Evidence

Review managed container workload ingress and environment boundaries.

```text
In approved Container Apps and environment Overview/Networking views, review internal versus external ingress, environment type and private networking. Obtain existing evidence for workload isolation and access restrictions; correlate with AZURE-NET-008.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not open application URLs, revisions containing sensitive settings, logs or console sessions. Environment visibility is not proof of effective reachability. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — containerapps](https://learn.microsoft.com/en-us/azure/templates/microsoft.app/containerapps), [Microsoft Learn — ingress-how-to](https://learn.microsoft.com/en-us/azure/container-apps/ingress-how-to)
