# Privilege Management and PIM

[Domain script](../scripts/privilege-management-and-pim.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft Entra ID commercial cloud, Microsoft Graph v1.0, PowerShell 7 and Microsoft.Graph.Authentication SDK v2. Use a dedicated trusted process with a caller-established, authorized process-scoped delegated or app-only Graph session. Verify the approved tenant GUID independently and replace the example GUID. The script checks the SDK tenant, environment and session identity before and after Graph reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, auto-connect, consent, activate roles or install modules during collection. Use the least privileged read permissions listed per check (delegated work/school or application unless noted); delegated roles, object visibility, licensing and consent are additional prerequisites. Review the referenced API's supported roles and permissions before execution. Default runs only default checks; explicit `-CheckId` opts into named automated checks. No intentional target changes, sign-in tests, token retrieval, secrets, raw log exports or cross-tenant follow-up. Normal network traffic and service logging occur. Graph collections follow same-resource v1.0 next links with a maximum of 25 pages per check (caller may approve `-MaxPages` up to 100); a failed or incomplete collection is not treated as an empty result. SDK handles throttling and Retry-After with at most three retries per request; the caller owns timeout configuration. Errors stop the module; record remaining checks as not run. Empty results, null values, denied access, licensing and errors are not evidence of security. Manual checks require existing sanitized owner evidence or read-only portal access in the approved tenant; do not edit or save changes. Keep evidence outside the repository; record revision, UTC, approved scope, collection status and limitations. Internal IDs and configuration may be sensitive. Never enable verbose/debug HTTP tracing or record raw Graph responses. The caller must establish the session with ContextScope Process, and use an approved finite SDK client timeout. The scripts do not set or persist request context. See [Graph authentication commands](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands) and [Graph throttling guidance](https://learn.microsoft.com/en-us/graph/throttling).

This domain has no default automated checks. Select a specifically approved check ID using the invocation below.

## ENTRA-PRV-001 — Directory Role Definition Inventory

Review built-in and custom directory role metadata.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\privilege-management-and-pim.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-PRV-001
```

**Notes:** Opt-in. Tenant scope. Role metadata only; does not retrieve permission actions or infer privileges from names. Azure resource roles excluded. **Graph permissions:** RoleManagement.Read.Directory. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — rbacapplication-list-roledefinitions](https://learn.microsoft.com/en-us/graph/api/rbacapplication-list-roledefinitions?view=graph-rest-1.0)

## ENTRA-PRV-002 — Directory Role Assignment Inventory

Review principal, role and scope identifiers for directory role assignments.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\privilege-management-and-pim.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-PRV-002
```

**Notes:** Opt-in. Tenant scope. Sensitive authorization metadata; no principal expansion. Tenant scope and resource scopes differ. Direct assignment records alone do not establish effective access; correlate PIM and groups. **Graph permissions:** RoleManagement.Read.Directory. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — rbacapplication-list-roleassignments](https://learn.microsoft.com/en-us/graph/api/rbacapplication-list-roleassignments?view=graph-rest-1.0)

## ENTRA-PRV-003 — PIM Eligible Role Schedule Instances

Review eligible directory role schedule metadata.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\privilege-management-and-pim.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-PRV-003
```

**Notes:** Opt-in. Tenant scope. Eligibility is not active privilege. Null end dates require interpretation; group-derived membership and scope need separate review. **Graph permissions:** RoleEligibilitySchedule.Read.Directory. Licensing: Entra ID P2 or applicable ID Governance entitlement for PIM.

**References:** [Microsoft Learn — rbacapplication-list-roleeligibilityscheduleinstances](https://learn.microsoft.com/en-us/graph/api/rbacapplication-list-roleeligibilityscheduleinstances?view=graph-rest-1.0)

## ENTRA-PRV-004 — PIM Active Role Schedule Instances

Review active directory role schedules and assignment types.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\privilege-management-and-pim.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-PRV-004
```

**Notes:** Opt-in. Tenant scope. Includes active direct assignments and activations; correlate overlapping records rather than summing with PRV-002. Time and assignment type do not prove actual resource access. **Graph permissions:** RoleAssignmentSchedule.Read.Directory. Licensing: Entra ID P2 or applicable ID Governance entitlement for PIM.

**References:** [Microsoft Learn — rbacapplication-list-roleassignmentscheduleinstances](https://learn.microsoft.com/en-us/graph/api/rbacapplication-list-roleassignmentscheduleinstances?view=graph-rest-1.0)

## ENTRA-PRV-005 — Custom Directory Role Permission Review

Review whether custom role actions and scopes match responsibilities.

```text
In Entra ID > Roles & admins, select an approved custom role and inspect Permissions and Assignments. Compare allowed actions and resource scope against an approved duty matrix. Review changes and ownership using existing evidence.
```

**Notes:** Manual-only. Tenant scope. Do not export all role actions or attempt privileged operations. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Custom role assignment licensing applies.

**References:** [Microsoft Learn — view-assignments](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/view-assignments), [Microsoft Learn — rbacapplication-list-roledefinitions](https://learn.microsoft.com/en-us/graph/api/rbacapplication-list-roledefinitions?view=graph-rest-1.0)

## ENTRA-PRV-006 — Privileged Group Membership and Effective Roles

Review group-derived directory role access.

```text
For approved role-assignable groups and assigned roles, compare direct membership, PIM for Groups active and eligible membership, ownership, and scope with existing authorization evidence. Document how each reviewed identity obtains access and whether the grant is current.
```

**Notes:** Manual-only. Tenant scope. Do not expand all memberships, activate PIM or assume an eligible member has an active role. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Role-assignable groups require applicable P1; PIM requires P2 or Governance.

**References:** [Microsoft Learn — view-assignments](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/view-assignments), [Microsoft Learn — pim-configure](https://learn.microsoft.com/en-us/entra/id-governance/privileged-identity-management/pim-configure)

## ENTRA-PRV-007 — PIM Activation and Assignment Settings

Review per-role activation and assignment policy.

```text
In ID Governance > Privileged Identity Management > Microsoft Entra roles > Settings, inspect approved role settings. Record activation duration, authentication requirement or context, approval, justification, assignment expiration and notification settings. Compare permanent assignment exceptions to policy.
```

**Notes:** Manual-only. Tenant scope. Do not change settings or submit activation requests. Settings do not prove an activation complied. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Entra ID P2 or applicable ID Governance entitlement.

**References:** [Microsoft Learn — pim-how-to-change-default-settings](https://learn.microsoft.com/en-us/entra/id-governance/privileged-identity-management/pim-how-to-change-default-settings)

## ENTRA-PRV-008 — Emergency Access Account Governance

Review emergency access preparedness and exception oversight.

```text
Review sanitized emergency access inventory and existing recovery exercise evidence. Confirm independent authentication dependencies, appropriate permanent role assignment, restricted custody, monitored use and documented Conditional Access exception rationale. Cross-check approved exceptions with ENTRA-ACL-005.
```

**Notes:** Manual-only. Tenant scope. Do not retrieve account credentials, disclose identities or perform emergency sign-ins. Permanent assignment can be intentional for emergency access. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — security-emergency-access](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/security-emergency-access)

## ENTRA-PRV-009 — Privileged Access Separation and Review Evidence

Review administrative privilege approval and ongoing necessity.

```text
Compare approved role assignments and existing access review decisions with separation-of-duties requirements, administrative account separation and documented exceptions. Confirm scope and review evidence for human and workload administrators.
```

**Notes:** Manual-only. Tenant scope. Do not initiate access reviews, revoke roles or claim effective access based solely on assigned roles. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — view-assignments](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/view-assignments), [Microsoft Learn — pim-configure](https://learn.microsoft.com/en-us/entra/id-governance/privileged-identity-management/pim-configure)
