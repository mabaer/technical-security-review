# Patch and Update Management

[Domain script](../scripts/patch-and-update-management.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

Review configured update settings and previously collected patch summaries. Guest package inventories, active assessments and patch deployment are not part of this module. This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below. Resource IDs and configuration metadata may be sensitive; authorize subscription-wide inventory explicitly. Missing ARG properties may be null or absent; verify service-specific defaults through approved owner evidence.

## AZURE-PAT-001 — Windows VM Patch and Assessment Configuration

Review Azure-side Windows guest update modes.

```powershell
.\Cloud\Azure\scripts\patch-and-update-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-PAT-001
```

**Notes:** Opt-in. Subscription scope. Windows OS disk metadata selects applicable standalone VMs. Configured assessment or patch mode does not establish patch success; verify image support and maintenance coverage. **Permissions:** Microsoft.Compute/virtualMachines/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — virtualmachines](https://learn.microsoft.com/en-us/azure/templates/microsoft.compute/virtualmachines), [Microsoft Learn — assessment-options](https://learn.microsoft.com/en-us/azure/update-manager/assessment-options), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-PAT-002 — Linux VM Patch and Assessment Configuration

Review Azure-side Linux guest update modes.

```powershell
.\Cloud\Azure\scripts\patch-and-update-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-PAT-002
```

**Notes:** Opt-in. Subscription scope. Linux OS disk metadata selects applicable standalone VMs. Null values require applicability review; no package inventories or active assessment. **Permissions:** Microsoft.Compute/virtualMachines/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — virtualmachines](https://learn.microsoft.com/en-us/azure/templates/microsoft.compute/virtualmachines), [Microsoft Learn — assessment-options](https://learn.microsoft.com/en-us/azure/update-manager/assessment-options), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-PAT-003 — AKS Cluster and Node OS Upgrade Configuration

Review cluster version and configured automatic upgrade channels.

```powershell
.\Cloud\Azure\scripts\patch-and-update-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-PAT-003
```

**Notes:** Opt-in. Subscription scope. Cluster version is configured metadata, not necessarily every running node version. Verify supported releases, maintenance windows and node pool evidence. **Permissions:** Microsoft.ContainerService/managedClusters/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — managedclusters](https://learn.microsoft.com/en-us/azure/templates/microsoft.containerservice/2025-08-01/managedclusters), [Microsoft Learn — auto-upgrade-node-os-image](https://learn.microsoft.com/en-us/azure/aks/auto-upgrade-node-os-image), [Microsoft Learn — auto-upgrade-cluster](https://learn.microsoft.com/en-us/azure/aks/auto-upgrade-cluster), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-PAT-004 — Existing Azure VM Patch Assessment Summaries

Review already recorded assessment freshness and aggregate pending security updates.

```powershell
.\Cloud\Azure\scripts\patch-and-update-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-PAT-004
```

**Notes:** Opt-in. Subscription scope. Only native Azure VM summary records; excludes Arc and per-patch rows. Limited to service-retained records; absence is not zero missing patches. Counts are vendor classifications, not exhaustive vulnerability status. No assessment is triggered. **Permissions:** Microsoft.Compute/virtualMachines/read and Microsoft.Compute/virtualMachines/patchAssessmentResults/read (where exposed); verify Update Manager read access at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — sample-query-logs](https://learn.microsoft.com/en-us/azure/update-manager/sample-query-logs), [Microsoft Learn — query-logs](https://learn.microsoft.com/en-us/azure/update-manager/query-logs), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-PAT-005 — Recent Azure VM Patch Installation Summaries

Review existing installation result counts within the last seven days.

```powershell
.\Cloud\Azure\scripts\patch-and-update-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-PAT-005
```

**Notes:** Opt-in. Subscription scope. Only native Azure VM summary records; no package names, error messages or Arc resources. Seven-day window uses service-side UTC time. Missing or older records are not success evidence; compare with expected schedule. No installations are initiated. **Permissions:** Microsoft.Compute/virtualMachines/read and Microsoft.Compute/virtualMachines/patchInstallationResults/read (where exposed); verify Update Manager read access at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — sample-query-logs](https://learn.microsoft.com/en-us/azure/update-manager/sample-query-logs), [Microsoft Learn — query-logs](https://learn.microsoft.com/en-us/azure/update-manager/query-logs), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-PAT-006 — Update Manager Scope and Maintenance Schedule Evidence

Assess whether supported machines have approved maintenance coverage.

```text
In Update Manager existing Machines and Maintenance configurations views, compare authorized VM inventory, update mode, maintenance schedules, classification selection and approved exclusions. Obtain sanitized coverage evidence for scale sets or Arc only if separately authorized.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not select Check for updates, One-time update, Schedule updates, or register an extension. Cross-reference AZURE-PAT-001 and AZURE-PAT-002. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — assessment-options](https://learn.microsoft.com/en-us/azure/update-manager/assessment-options), [Microsoft Learn — query-logs](https://learn.microsoft.com/en-us/azure/update-manager/query-logs)

## AZURE-PAT-007 — Patch Compliance and Reboot Exception Evidence

Review unresolved update failures, stale assessments and reboot deferrals.

```text
Use existing Update Manager history and owner-supplied summaries for approved machines; compare assessment time, security update backlog, failed installations and pending reboot status with policy deadlines. Record coverage gaps and exception expiry.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No refresh assessment, patching or reboot. Existing summary records are not proof that all OS/application fixes are installed. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — sample-query-logs](https://learn.microsoft.com/en-us/azure/update-manager/sample-query-logs), [Microsoft Learn — query-logs](https://learn.microsoft.com/en-us/azure/update-manager/query-logs)

## AZURE-PAT-008 — AKS Node Pool Version and Maintenance Evidence

Review actual node pool lifecycle and upgrade coverage.

```text
Request existing sanitized node pool version and image-age summaries, supported-version assessment, cluster and node OS maintenance windows and failed upgrade evidence. Compare with AZURE-PAT-003; document unsupported versions and exceptions.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not initiate an upgrade or query Kubernetes nodes directly. Supported versions vary by region and date. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — auto-upgrade-node-os-image](https://learn.microsoft.com/en-us/azure/aks/auto-upgrade-node-os-image), [Microsoft Learn — planned-maintenance](https://learn.microsoft.com/en-us/azure/aks/planned-maintenance)

## AZURE-PAT-009 — Managed Application Runtime and Component Lifecycle

Review supported runtimes and responsibility for managed-service updates.

```text
Obtain existing inventory of App Service/Functions runtimes, custom container base images and applicable managed-service versions, plus vendor lifecycle and patch ownership evidence. Review unsupported versions and time-bound exceptions.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not open application settings or runtime consoles; do not fetch current advisory data from the target environment. Guest OS and database engine patch details belong to the relevant platform collections. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — overview-security](https://learn.microsoft.com/en-us/azure/app-service/overview-security), [Microsoft Learn — security-paas-deployments](https://learn.microsoft.com/en-us/azure/security/security-paas-deployments)
