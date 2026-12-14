# Supply Chain and Component Integrity

[Domain script](../scripts/supply-chain-and-component-integrity.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

Review Azure-side artifact and deployment integrity controls. Repository content, pipeline execution, image pulls and active verification are outside automated scope. This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below. Resource IDs and configuration metadata may be sensitive; authorize subscription-wide inventory explicitly. Missing ARG properties may be null or absent; verify service-specific defaults through approved owner evidence.

## AZURE-SUP-001 — Container Registry Authentication Policy

Review local administrator and anonymous pull settings.

```powershell
.\Cloud\Azure\scripts\supply-chain-and-component-integrity.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-SUP-001
```

**Notes:** Opt-in. Subscription scope. Feature availability varies by SKU. Do not retrieve registry credentials or test anonymous access. Effective repository authorization is separate. **Permissions:** Microsoft.ContainerRegistry/registries/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — registries](https://learn.microsoft.com/en-us/azure/templates/microsoft.containerregistry/2025-04-01/registries), [Microsoft Learn — secure-container-registry](https://learn.microsoft.com/en-us/azure/container-registry/secure-container-registry), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-SUP-002 — Container Registry Network and Export Policy

Review public access and artifact export settings.

```powershell
.\Cloud\Azure\scripts\supply-chain-and-component-integrity.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-SUP-002
```

**Notes:** Opt-in. Subscription scope. Export policy is feature- and network-configuration-dependent; null is not a verdict. No registry endpoints or artifact references returned. **Permissions:** Microsoft.ContainerRegistry/registries/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — registries](https://learn.microsoft.com/en-us/azure/templates/microsoft.containerregistry/2025-04-01/registries), [Microsoft Learn — secure-container-registry](https://learn.microsoft.com/en-us/azure/container-registry/secure-container-registry), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-SUP-003 — Approved VM Image and Gallery Provenance

Assess approved image origin, versioning and ownership.

```text
Obtain sanitized image owner evidence for approved VM and scale set image sources, image gallery sharing boundaries, image build approval and immutable version selection. Compare deployed image versions with the approved baseline; record exceptions.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not retrieve image contents, access marketplace or external galleries, or follow referenced IDs beyond approved scope. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — virtual-machines-overview](https://learn.microsoft.com/en-us/azure/security/fundamentals/virtual-machines-overview), [Microsoft Learn — virtualmachines](https://learn.microsoft.com/en-us/azure/templates/microsoft.compute/virtualmachines)

## AZURE-SUP-004 — VM Extension Publisher and Integrity Governance

Assess whether installed extension types and versions are approved.

```text
Request an existing sanitized VM extension inventory with publisher, type, version and upgrade policy. Compare with approved publishers and extension allowlists; review exceptions and deployment authorization.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Never retrieve settings, protectedSettings, scripts, handler logs or instance-view messages; do not run extensions. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — virtualmachines](https://learn.microsoft.com/en-us/azure/templates/microsoft.compute/virtualmachines), [Microsoft Learn — virtual-machines-overview](https://learn.microsoft.com/en-us/azure/security/fundamentals/virtual-machines-overview)

## AZURE-SUP-005 — Container Artifact Provenance and Signature Policy

Review whether artifact authenticity is checked before deployment.

```text
Request existing CI/CD and admission policy evidence showing trusted publishers, digest binding, signature verification policy, verification failures and approved exceptions. Distinguish signing at build time from enforcement at deployment.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not pull images, read registry contents, sign artifacts or perform verification test deployments. Review supported signing mechanisms rather than assuming legacy Docker Content Trust. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — overview-sign-verify-artifacts](https://learn.microsoft.com/en-us/azure/container-registry/overview-sign-verify-artifacts), [Microsoft Learn — concepts-security](https://learn.microsoft.com/en-us/azure/aks/concepts-security)

## AZURE-SUP-006 — Container Vulnerability and Component Inventory Evidence

Review existing image scanning and dependency inventory coverage.

```text
Request sanitized reports showing approved registry and deployed image coverage, scan freshness, severity thresholds, SBOM availability and exception ownership. Correlate deployed digests with existing scan results through the owner.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No scanning, image downloads, SBOM contents or vulnerability exploit testing; a registry-level setting is not workload coverage. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — secure-container-registry](https://learn.microsoft.com/en-us/azure/container-registry/secure-container-registry), [Microsoft Learn — concepts-security](https://learn.microsoft.com/en-us/azure/aks/concepts-security)

## AZURE-SUP-007 — Deployment Pipeline Identity and Approval Controls

Assess deployment authorization and pipeline change boundaries.

```text
Review existing approved pipeline security evidence for scoped deployment identities, protected branches, independent approvals, artifact promotion and separation of production environments. Compare role scope with AZURE-PRV-005.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not connect to CI/CD services, list pipeline secrets or trigger a build. External system reviews need separate authorization. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — security-recommendations](https://learn.microsoft.com/en-us/azure/app-service/security-recommendations), [Microsoft Learn — overview-security](https://learn.microsoft.com/en-us/azure/app-service/overview-security)

## AZURE-SUP-008 — App Service Deployment Authentication Evidence

Review restrictions on deployment endpoints and publishing authentication.

```text
Request existing evidence of SCM and FTP basic publishing authentication settings, approved deployment identity, deployment endpoint network restrictions and slot-specific exceptions. Distinguish deployment authorization from application authentication.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not retrieve publishing profiles, deployment credentials or access SCM/FTP endpoints. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — overview-security](https://learn.microsoft.com/en-us/azure/app-service/overview-security), [Microsoft Learn — app-service-web-apps](https://learn.microsoft.com/en-us/azure/well-architected/service-guides/app-service-web-apps)

## AZURE-SUP-009 — Infrastructure as Code and Change Provenance Evidence

Review governance of Azure resource definitions and deployment changes.

```text
Request sanitized evidence of template review, source version tracking, policy checks, production approval and drift handling. Correlate approved changes with existing resource policy evidence under AZURE-GOV-006 and AZURE-GOV-009.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not read deployment parameters, outputs, templates containing customer data or deployment logs; no deployment validation or what-if operations. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — built-in-policies](https://learn.microsoft.com/en-us/azure/governance/policy/samples/built-in-policies), [Microsoft Learn — security-paas-deployments](https://learn.microsoft.com/en-us/azure/security/security-paas-deployments)
