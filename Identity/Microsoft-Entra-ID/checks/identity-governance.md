# Identity Governance

[Domain script](../scripts/identity-governance.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft Entra ID commercial cloud, Microsoft Graph v1.0, PowerShell 7 and Microsoft.Graph.Authentication SDK v2. Use a dedicated trusted process with a caller-established, authorized process-scoped delegated or app-only Graph session. Verify the approved tenant GUID independently and replace the example GUID. The script checks the SDK tenant, environment and session identity before and after Graph reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, auto-connect, consent, activate roles or install modules during collection. Use the least privileged read permissions listed per check (delegated work/school or application unless noted); delegated roles, object visibility, licensing and consent are additional prerequisites. Review the referenced API's supported roles and permissions before execution. Default runs only default checks; explicit `-CheckId` opts into named automated checks. No intentional target changes, sign-in tests, token retrieval, secrets, raw log exports or cross-tenant follow-up. Normal network traffic and service logging occur. Graph collections follow same-resource v1.0 next links with a maximum of 25 pages per check (caller may approve `-MaxPages` up to 100); a failed or incomplete collection is not treated as an empty result. SDK handles throttling and Retry-After with at most three retries per request; the caller owns timeout configuration. Errors stop the module; record remaining checks as not run. Empty results, null values, denied access, licensing and errors are not evidence of security. Manual checks require existing sanitized owner evidence or read-only portal access in the approved tenant; do not edit or save changes. Keep evidence outside the repository; record revision, UTC, approved scope, collection status and limitations. Internal IDs and configuration may be sensitive. Never enable verbose/debug HTTP tracing or record raw Graph responses. The caller must establish the session with ContextScope Process, and use an approved finite SDK client timeout. The scripts do not set or persist request context. See [Graph authentication commands](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands) and [Graph throttling guidance](https://learn.microsoft.com/en-us/graph/throttling).

This module has no default automated checks. Explicitly select an approved opt-in check ID using the invocation below.

## ENTRA-GOV-001 — Access Review Definition Inventory

Review visible access review schedule identifiers and status.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\identity-governance.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-GOV-001
```

**Notes:** Opt-in. Tenant scope. This endpoint inventories visible review definitions, not review instances, decisions, effective removals or unified review coverage. No reviewer identities or scopes requested. **Graph permissions:** AccessReview.Read.All. Licensing: Access reviews require the appropriate P2/Governance entitlement for the reviewed feature.

**References:** [Microsoft Learn — accessreviewset-list-definitions](https://learn.microsoft.com/en-us/graph/api/accessreviewset-list-definitions?view=graph-rest-1.0), [Microsoft Learn — licensing-fundamentals](https://learn.microsoft.com/en-us/entra/id-governance/licensing-fundamentals)

## ENTRA-GOV-002 — Entitlement Management Catalog Inventory

Review visible catalog metadata and external availability.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\identity-governance.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-GOV-002
```

**Notes:** Opt-in. Tenant scope. Catalog-scoped reader roles can provide narrower access; follow documented role alternatives rather than expanding consent. No package details, resource assignments or identities. External visibility is not an entitlement grant. **Graph permissions:** EntitlementManagement.Read.All. Licensing: Verify P2 or Governance entitlement for the catalog and relevant access package features.

**References:** [Microsoft Learn — entitlementmanagement-list-catalogs](https://learn.microsoft.com/en-us/graph/api/entitlementmanagement-list-catalogs?view=graph-rest-1.0), [Microsoft Learn — licensing-fundamentals](https://learn.microsoft.com/en-us/entra/id-governance/licensing-fundamentals)

## ENTRA-GOV-003 — Lifecycle Workflow State Inventory

Review visible lifecycle workflow category and scheduling state.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\identity-governance.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-GOV-003
```

**Notes:** Opt-in. Tenant scope. No execution conditions, tasks, extensions, subjects or run history requested. If the selected properties are unavailable under the approved permission, stop; use existing manual evidence instead of requesting broader access. **Graph permissions:** LifecycleWorkflows-Workflow.ReadBasic.All. Licensing: Lifecycle Workflows requires applicable Entra ID Governance or equivalent entitlement.

**References:** [Microsoft Learn — identitygovernance-lifecycleworkflowscontainer-list-workflows](https://learn.microsoft.com/en-us/graph/api/identitygovernance-lifecycleworkflowscontainer-list-workflows?view=graph-rest-1.0), [Microsoft Learn — licensing-fundamentals](https://learn.microsoft.com/en-us/entra/id-governance/licensing-fundamentals)

## ENTRA-GOV-004 — Access Review Coverage and Recurrence

Review whether critical access is included in recurring reviews.

```text
In ID Governance > Access reviews, inspect approved definitions for scope, recurrence, reviewer selection, fallback reviewer and decision settings. Correlate group and role coverage with ENTRA-ACC-006 and ENTRA-PRV-009, including separate PIM and entitlement review paths.
```

**Notes:** Manual-only. Tenant scope. No review creation, reviewer changes or decision exports. A definition is not a completed review. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify P2/Governance entitlement per review type.

**References:** [Microsoft Learn — id-governance](https://learn.microsoft.com/en-us/entra/id-governance/), [Microsoft Learn — governance-deployment-employee-access](https://learn.microsoft.com/en-us/entra/architecture/governance-deployment-employee-access), [Microsoft Learn — licensing-fundamentals](https://learn.microsoft.com/en-us/entra/id-governance/licensing-fundamentals)

## ENTRA-GOV-005 — Access Review Completion and Removal Evidence

Review existing evidence that review decisions are applied.

```text
Request a sanitized summary for approved completed review instances, including coverage, completion, unresolved decisions, automatic/manual application policy and evidence of actual access removal or exception. Compare with the review definition.
```

**Notes:** Manual-only. Tenant scope. Do not apply decisions or remove access. Record aggregate evidence only; a completed decision is not proof of revocation. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — id-governance](https://learn.microsoft.com/en-us/entra/id-governance/), [Microsoft Learn — governance-deployment-employee-access](https://learn.microsoft.com/en-us/entra/architecture/governance-deployment-employee-access), [Microsoft Learn — licensing-fundamentals](https://learn.microsoft.com/en-us/entra/id-governance/licensing-fundamentals)

## ENTRA-GOV-006 — Access Package Assignment Policy

Review governance of approved access packages.

```text
In ID Governance > Entitlement management, open approved catalogs and packages. Review resource-role purpose, requestor scope, approval stages, assignment expiration, extension/renewal and review requirements. Compare with authorized access criteria.
```

**Notes:** Manual-only. Tenant scope. Do not request access, approve requests or enumerate individual assignments. Catalog visibility is distinct from assignment and effective resource access. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — entitlement-management-overview](https://learn.microsoft.com/en-us/entra/id-governance/entitlement-management-overview), [Microsoft Learn — licensing-fundamentals](https://learn.microsoft.com/en-us/entra/id-governance/licensing-fundamentals)

## ENTRA-GOV-007 — External Entitlement and Guest Lifecycle

Review connected organization and external identity lifecycle governance.

```text
Inspect approved entitlement connected-organization and external-user lifecycle settings or existing owner evidence. Compare sponsor ownership, eligible requestors, approval, assignment expiration and post-expiration guest handling with ENTRA-INT-005 and ENTRA-INT-006.
```

**Notes:** Manual-only. Tenant scope. No foreign-tenant connections, guest invitations, guest deletion or individual decision records. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — entitlement-management-overview](https://learn.microsoft.com/en-us/entra/id-governance/entitlement-management-overview), [Microsoft Learn — cross-tenant-access-overview](https://learn.microsoft.com/en-us/entra/external-id/cross-tenant-access-overview), [Microsoft Learn — licensing-fundamentals](https://learn.microsoft.com/en-us/entra/id-governance/licensing-fundamentals)

## ENTRA-GOV-008 — Lifecycle Workflow Definition and Execution Governance

Review approved joiner, mover and leaver workflows and their operational evidence.

```text
In ID Governance > Lifecycle workflows, inspect approved workflow definitions without editing. Review enabled and scheduled state, scope criteria, task purpose, extension trust boundaries, change approval and existing aggregate run/failure evidence. Compare leaver timing and exceptions against lifecycle objectives.
```

**Notes:** Manual-only. Tenant scope. No on-demand workflow execution, task changes or inspection of personal trigger attributes, callback URLs or credentials. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — id-governance](https://learn.microsoft.com/en-us/entra/id-governance/), [Microsoft Learn — governance-deployment-employee-access](https://learn.microsoft.com/en-us/entra/architecture/governance-deployment-employee-access), [Microsoft Learn — licensing-fundamentals](https://learn.microsoft.com/en-us/entra/id-governance/licensing-fundamentals)

## ENTRA-GOV-009 — Governance Delegation and Exception Ownership

Review authorization to administer access governance.

```text
Request existing evidence of catalog owner/reader, access package manager, reviewer and lifecycle workflow administration assignments, separation of approval and administration, exception expiry and periodic ownership review. Correlate with ENTRA-PRV-006 and ENTRA-PRV-009.
```

**Notes:** Manual-only. Tenant scope. No role activation or grant changes. Direct governance assignments may differ from directory role inventories; review effective access separately. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — entitlement-management-overview](https://learn.microsoft.com/en-us/entra/id-governance/entitlement-management-overview), [Microsoft Learn — licensing-fundamentals](https://learn.microsoft.com/en-us/entra/id-governance/licensing-fundamentals), [Microsoft Learn — least-privileged](https://learn.microsoft.com/en-us/entra/id-governance/scenarios/least-privileged)
