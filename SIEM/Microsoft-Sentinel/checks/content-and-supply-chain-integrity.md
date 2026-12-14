# Content and Supply Chain Integrity

[Domain script](../scripts/content-and-supply-chain-integrity.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft commercial cloud; supported PowerShell 7 and Az.Accounts loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant, subscription and Sentinel Log Analytics workspace. Independently verify the GUIDs and full ARM workspace resource ID. The shared helper checks AzureCloud, commercial ARM endpoint, active tenant/subscription/account context and returned resource identities; this is SDK context validation, not independent token validation. No login, context switching, role activation, module installation, concurrent context changes or HTTP/debug tracing. Automated collection is opt-in only: explicitly select the approved check ID. Fixed workspace-bound ARM GETs require workspace read and the named collection read permission. The API can return full configuration objects in process, including sensitive definitions; approve that access separately, never export raw objects, and use manual owner evidence instead if access is not approved. Only selected metadata is emitted. Pagination is bounded; unsupported continuation shapes and mismatched resource identities fail closed. No extra TSR retries; the caller owns SDK timeout/retry behavior and should stop on throttling or errors. No linked resource traversal, raw logs, operational KQL, rule or playbook execution, modifications or credential retrieval. Manual evidence must be sanitized and limited to the approved workspace; higher, cross-workspace, tenant-wide or external scopes require separate approval. Prefer the Defender portal for Sentinel configuration. Record repository revision, UTC, scope, status and limitations; protect evidence outside the repository. Empty output, null metadata, access denial and unsupported features are not proof of security. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence) and [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles).

There are no default checks in this domain. Use the explicit invocation below for the approved automated check.

## SENTINEL-SUP-001 — Installed Content Package Inventory

Read selected metadata for installed workspace content packages.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\content-and-supply-chain-integrity.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-SUP-001
```

**Notes:** Workspace scope. Opt-in. Returns resource names, content kind and reported package version where supplied. The in-process response may contain additional metadata including publisher/contact details and dependencies; only selected fields are emitted. Installed package metadata does not establish provenance, currency, integrity or activation of individual content items. **Permissions:** Microsoft.OperationalInsights/workspaces/read and Microsoft.SecurityInsights/contentPackages/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — list](https://learn.microsoft.com/en-us/rest/api/securityinsights/content-packages/list?view=rest-securityinsights-2025-09-01), [Microsoft Learn — sentinel-solutions-deploy](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-deploy)

## SENTINEL-SUP-002 — Content Publisher and Provenance Review

Review trust and approval of installed solutions and standalone content.

```text
Compare approved content inventory with existing publisher, support tier, source and review evidence. Record exceptions for community or internally maintained content.
```

**Notes:** Manual-only. Workspace scope. A publisher label is not a cryptographic integrity guarantee. Do not install, update or download content. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — sentinel-solutions](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions), [Microsoft Learn — sentinel-solutions-deploy](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-deploy)

## SENTINEL-SUP-003 — Content Version and Update Governance

Review update tracking and change authorization.

```text
Compare installed package version metadata or sanitized owner inventory with approved version baselines, release review, compatibility evidence and planned updates.
```

**Notes:** Manual-only. Workspace scope. Reported package version is not proof of latest catalog version or of deployed child item versions. No catalog-wide access or updates. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — list](https://learn.microsoft.com/en-us/rest/api/securityinsights/content-packages/list?view=rest-securityinsights-2025-09-01), [Microsoft Learn — sentinel-solutions-deploy](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-deploy), [Microsoft Learn — detection-lifecycle-management-recommendations](https://learn.microsoft.com/en-us/azure/sentinel/detection-lifecycle-management-recommendations)

## SENTINEL-SUP-004 — Content Component Activation and Dependencies

Review selected solution components and their approved dependencies.

```text
Request owner evidence of required and enabled rules, connectors, parsers, playbooks and other components; compare with the approved solution manifest summary and dependent controls.
```

**Notes:** Manual-only. Workspace scope. Installation alone does not establish component activation or operational coverage. Do not deploy components or retrieve templates. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — sentinel-solutions](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions), [Microsoft Learn — sentinel-solutions-deploy](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-deploy)

## SENTINEL-SUP-005 — Repository Connection and Deployment Scope

Review external source control connections used for Sentinel content.

```text
Request sanitized connection evidence for approved repository/branch, permitted content types, target workspace and ownership. Verify deployment boundaries and change authorization.
```

**Notes:** Manual-only. Workspace scope. No repository traversal, credential retrieval, webhook creation or sync. External repository access requires separate approval. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — ci-cd](https://learn.microsoft.com/en-us/azure/sentinel/ci-cd), [Microsoft Learn — ci-cd-custom-deploy](https://learn.microsoft.com/en-us/azure/sentinel/ci-cd-custom-deploy)

## SENTINEL-SUP-006 — Repository and Pipeline Access Governance

Review protection of content deployment identities and workflows.

```text
Request existing evidence of branch protection, code review, pipeline identity privileges, secret custody, runner governance and environment approvals in the authorized source-control scope.
```

**Notes:** Manual-only. Workspace scope. No access to pipeline secrets, tokens, build artifacts or external systems without separate approval. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — ci-cd](https://learn.microsoft.com/en-us/azure/sentinel/ci-cd), [Microsoft Learn — ci-cd-custom-deploy](https://learn.microsoft.com/en-us/azure/sentinel/ci-cd-custom-deploy), [Microsoft Learn — detection-lifecycle-management-recommendations](https://learn.microsoft.com/en-us/azure/sentinel/detection-lifecycle-management-recommendations)

## SENTINEL-SUP-007 — Custom Content Security Review

Review approval and security assurance of custom or third-party content.

```text
Review sanitized review records covering query logic, data scope, template dependencies, playbook actions, outbound destinations and approved exceptions before deployment.
```

**Notes:** Manual-only. Workspace scope. Do not fetch or execute code, KQL, deployment templates or playbooks. Actual code review requires separate approved evidence. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — sentinel-solutions](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions), [Microsoft Learn — detection-lifecycle-management-recommendations](https://learn.microsoft.com/en-us/azure/sentinel/detection-lifecycle-management-recommendations)

## SENTINEL-SUP-008 — Deployment Integrity and Rollback Evidence

Review traceability of deployments and restoration of known-good configuration.

```text
Compare existing approval and deployment summaries with approved commits, content versions, target scope and rollback procedures. Review documented drift and reconciliation ownership.
```

**Notes:** Manual-only. Workspace scope. Do not trigger deployments, compare live external repositories, restore or edit content. Use existing sanitized deployment evidence. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — ci-cd](https://learn.microsoft.com/en-us/azure/sentinel/ci-cd), [Microsoft Learn — ci-cd-custom-deploy](https://learn.microsoft.com/en-us/azure/sentinel/ci-cd-custom-deploy), [Microsoft Learn — detection-lifecycle-management-recommendations](https://learn.microsoft.com/en-us/azure/sentinel/detection-lifecycle-management-recommendations)

## SENTINEL-SUP-009 — Content Retirement and Ownership

Review removal and maintenance governance for obsolete content.

```text
Review owner inventory for deprecated, unsupported or duplicated content, associated dependencies, retention of change evidence, exception expiry and approved retirement criteria.
```

**Notes:** Manual-only. Workspace scope. Do not uninstall or delete content or dependencies. Retirement decisions require independent impact review. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — sentinel-solutions](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions), [Microsoft Learn — sentinel-solutions-deploy](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-deploy), [Microsoft Learn — detection-lifecycle-management-recommendations](https://learn.microsoft.com/en-us/azure/sentinel/detection-lifecycle-management-recommendations)
