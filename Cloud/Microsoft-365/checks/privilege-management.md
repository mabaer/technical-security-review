# Privilege Management

[Domain script](../scripts/privilege-management.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Automated scope and prerequisites:** Microsoft 365 commercial cloud; automated checks in this domain use Exchange Online REST PowerShell (ExchangeOnlineManagement v3, PowerShell 7 version supported by the installed module). Use a dedicated trusted process with exactly one caller-established, authorized, unprefixed Exchange Online connection to the approved tenant; no delegated partner, Security & Compliance, remote PowerShell or other Exchange sessions. Verify the approved tenant GUID independently and replace the example GUID. The script checks connection tenant, endpoint, state and identity and binds imported commands to the session module before reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, connect, consent, activate roles or install modules during collection. Use least-privileged Exchange RBAC entries for each named cmdlet; View-Only Configuration / View-Only Organization Management are candidates, not a guarantee of cmdlet availability. Confirm roles, scopes and licensing with the owner using Microsoft's feature permissions and cmdlet permission guidance. This module has opt-in checks only; explicitly select an approved `-CheckId`. Role/policy commands return configuration inventories and do not enumerate recipients. No intended target changes, message access, recipient enumeration, secrets, active tests or external follow-up. Exchange SDK handles service pagination and retries; no custom retries or completeness guarantee. Where supported, ResultSize is capped at 1000; a returned count of 1000 or more or a service warning aborts the check without releasing its rows. Policy inventories may require multiple management requests; use only approved scope, review protected local diagnostics and stop if collection exceeds the agreed time/resource budget. Commands retrieve configuration objects in process and emit selected metadata only; do not enable HTTP/debug tracing or record raw objects. Empty output, null values, denied access, warnings and unsupported features are not evidence of security. Manual checks require existing sanitized owner evidence or authorized read-only portal inspection; do not edit or save. Record UTC, repo revision, tenant, workload, scope, status and limitations; protect evidence outside the repository. See [connection metadata](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-connectioninformation), [Exchange feature permissions](https://learn.microsoft.com/en-us/exchange/permissions-exo/feature-permissions) and [cmdlet permission guidance](https://learn.microsoft.com/en-us/powershell/exchange/find-exchange-cmdlet-permissions).

**Scope and prerequisites:** Microsoft 365 commercial cloud. Manual checks use existing sanitized owner evidence or read-only inspection in the explicitly authorized workload administration center. Independently confirm the expected tenant GUID, workload, approved region (including Multi-Geo where relevant) and resource scope before viewing settings; stop on ambiguity. Do not switch tenants or regions, establish new connections, request elevated roles, change/save settings or launch diagnostics. Use the least-privileged authorized viewer; where the product requires a write-capable role or the view is unavailable, obtain existing owner evidence rather than elevating access. Verify licensing and feature availability with the owner. Never collect actual documents, mailbox contents, chats, meeting links, recordings, credentials, access tokens or live sharing links. Use sanitized identifiers or aggregate counts, not full membership/permission exports. Record UTC, repo revision, tenant, workload, authorized scope, collection status, source and limitations; store evidence outside the repository. A missing setting, inaccessible view or empty result is not proof of security. Do not infer enforcement from configuration alone. UI navigation varies by release and tenant; do not substitute a write action for an unavailable display.

## M365-PRV-001 — Exchange Management Role Inventory

Collect visible Exchange role names and role types.

```powershell
.\Cloud\Microsoft-365\scripts\privilege-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-PRV-001
```

**Notes:** Opt-in. Tenant scope. Role definitions do not identify assignees, role entries, delegation or effective access. Review M365-PRV-003 and M365-PRV-004 for those boundaries. **Permissions:** Exchange read RBAC entry for `Get-ManagementRole`; confirm actual cmdlet authorization and scope with owner. Exchange Online entitlement required. The output is limited to Name, RoleType; names may contain internal identifiers. The service may return more than the local row limit before the guard rejects results.

**References:** [Microsoft Learn — Get-ManagementRole](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-managementrole), [Microsoft Learn — Exchange Online permissions](https://learn.microsoft.com/en-us/exchange/permissions-exo/permissions-exo)

## M365-PRV-002 — Exchange End-User Role Assignment Policy Inventory

Collect visible role assignment policy names and default flags.

```powershell
.\Cloud\Microsoft-365\scripts\privilege-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-PRV-002
```

**Notes:** Opt-in. Tenant scope. A default flag does not establish which policy is assigned to existing mailboxes or what its roles permit. Review M365-PRV-005. **Permissions:** Exchange read RBAC entry for `Get-RoleAssignmentPolicy`; confirm actual cmdlet authorization and scope with owner. Exchange Online entitlement required. The output is limited to Name, IsDefault; names may contain internal identifiers. The service may return more than the local row limit before the guard rejects results.

**References:** [Microsoft Learn — Get-RoleAssignmentPolicy](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-roleassignmentpolicy), [Microsoft Learn — Exchange role assignment policies](https://learn.microsoft.com/en-us/exchange/permissions-exo/role-assignment-policies)

## M365-PRV-003 — Exchange Administrative Role Groups and Membership

Review approved Exchange administrative role group assignments.

```text
1. Obtain existing sanitized role group and membership evidence, including built-in and custom groups.
2. Review assigned roles, direct/nested membership evidence and separately approved delegated assignments.
3. Compare high-impact administrative roles, owner approval and access review dates with Entra privileged role evidence.
```

**Notes:** Manual-only. Tenant scope. No mass recipient enumeration, recursive expansion or new role grants. Entra roles may confer permissions outside the visible role groups.

**References:** [Microsoft Learn — Exchange Online permissions](https://learn.microsoft.com/en-us/exchange/permissions-exo/permissions-exo)

## M365-PRV-004 — Exchange Role Entries and Management Scopes

Review the capabilities and scope of selected administrative assignments.

```text
1. Request existing evidence of relevant management role entries, assignments and recipient/configuration scope definitions for approved roles.
2. Distinguish regular and delegating assignments; compare allowed commands/parameters and scope with approved duties.
3. Review owner evidence of inherited access and exclusive scopes where applicable.
```

**Notes:** Manual-only. Tenant scope. No effective-access tests, impersonation or recipient filter evaluation. A role name alone does not establish its capabilities.

**References:** [Microsoft Learn — Exchange Online permissions](https://learn.microsoft.com/en-us/exchange/permissions-exo/permissions-exo)

## M365-PRV-005 — Exchange End-User Role Policy Effective Assignment

Review end-user self-service permissions and assignment evidence.

```text
1. Use M365-PRV-002 or owner evidence to identify policy definitions and default status.
2. Obtain a sanitized summary of role contents and policy assignments for approved mailbox categories.
3. Compare self-service group, profile and mailbox management privileges against the approved user baseline.
```

**Notes:** Manual-only. Tenant scope. Resource samples must be separately approved. No mailbox contents or inventory; default policy changes do not retroactively establish existing assignments.

**References:** [Microsoft Learn — Exchange role assignment policies](https://learn.microsoft.com/en-us/exchange/permissions-exo/role-assignment-policies)

## M365-PRV-006 — Exchange Application RBAC and Resource Boundaries

Review application permissions to Exchange resources.

```text
1. Obtain existing sanitized application RBAC assignment and scope evidence for approved service principals.
2. Distinguish Exchange application RBAC grants, any legacy application access policy and independent Entra application grants.
3. Review approved resource scope and existing effective-access evidence; record additive or overlapping permission paths.
```

**Notes:** Manual-only. Tenant scope. No Test-ServicePrincipalAuthorization, mailbox access, token acquisition or role changes. Entra application grants may independently permit broader access.

**References:** [Microsoft Learn — Exchange application RBAC](https://learn.microsoft.com/en-us/exchange/permissions-exo/application-rbac)

## M365-PRV-007 — SharePoint and Teams Administrative Delegation

Review workload-local administration and ownership.

```text
1. Obtain existing approved role/ownership evidence for SharePoint and Teams administration, including delegated site or team roles.
2. Distinguish tenant administration from resource ownership, site collection administrator and channel owner authority.
3. Compare temporary access, separation of duties and resource scope with Entra role/PIM evidence and M365-SPO-009.
```

**Notes:** Manual-only. Tenant scope. No site takeover, owner changes, membership expansion or content access. Resource samples require explicit approval.

**References:** [Microsoft Learn — Restricted site access](https://learn.microsoft.com/en-us/sharepoint/restricted-access-control), [Microsoft Learn — Teams shared channels](https://learn.microsoft.com/en-us/microsoftteams/shared-channels), [Microsoft Learn — Manage user profiles](https://learn.microsoft.com/en-us/sharepoint/manage-user-profiles)

## M365-PRV-008 — Defender Email and Collaboration RBAC Model

Review the active Defender permission model and administrative scope.

```text
1. In approved existing Defender owner evidence, identify whether unified RBAC or legacy Email & collaboration permissions are active for the workload.
2. Review selected role definitions, assignments and data source scope; distinguish portal rights from Exchange or compliance PowerShell permissions.
3. Compare with approved segregation of investigation, remediation and role administration.
```

**Notes:** Manual-only. Tenant scope. Model availability varies by licensing and tenant history; do not activate or migrate RBAC. No incident or email content.

**References:** [Microsoft Learn — Defender and Purview role groups](https://learn.microsoft.com/en-us/defender-office-365/scc-permissions), [Microsoft Learn — Defender unified RBAC](https://learn.microsoft.com/en-us/defender-xdr/manage-rbac), [Microsoft Learn — Defender for Office 365 unified RBAC permissions](https://learn.microsoft.com/en-us/defender-office-365/defender-office-365-unified-rbac-permissions)

## M365-PRV-009 — Purview Role Groups and Sensitive Review Authority

Review role assignment boundaries for sensitive compliance operations.

```text
1. Obtain existing sanitized Purview role-group and scope evidence for selected administrative duties.
2. Review segregation of policy management, audit, eDiscovery/content search, export and sensitive investigation permissions.
3. Correlate with Entra privileged access and documented approvals; review administrative unit scoping where supported.
```

**Notes:** Manual-only. Tenant scope. No content search, export, case access, audit record retrieval or privilege activation. Role availability and scoping vary by feature and license.

**References:** [Microsoft Learn — Purview portal permissions](https://learn.microsoft.com/en-us/purview/microsoft-365-compliance-center-permissions), [Microsoft Learn — Defender and Purview role groups](https://learn.microsoft.com/en-us/defender-office-365/scc-permissions)

