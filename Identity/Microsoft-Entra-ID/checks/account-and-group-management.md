# Account and Group Management

[Domain script](../scripts/account-and-group-management.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft Entra ID commercial cloud, Microsoft Graph v1.0, PowerShell 7 and Microsoft.Graph.Authentication SDK v2. Use a dedicated trusted process with a caller-established, authorized process-scoped delegated or app-only Graph session. Verify the approved tenant GUID independently and replace the example GUID. The script checks the SDK tenant, environment and session identity before and after Graph reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, auto-connect, consent, activate roles or install modules during collection. Use the least privileged read permissions listed per check (delegated work/school or application unless noted); delegated roles, object visibility, licensing and consent are additional prerequisites. Review the referenced API's supported roles and permissions before execution. Default runs only default checks; explicit `-CheckId` opts into named automated checks. No intentional target changes, sign-in tests, token retrieval, secrets, raw log exports or cross-tenant follow-up. Normal network traffic and service logging occur. Graph collections follow same-resource v1.0 next links with a maximum of 25 pages per check (caller may approve `-MaxPages` up to 100); a failed or incomplete collection is not treated as an empty result. SDK handles throttling and Retry-After with at most three retries per request; the caller owns timeout configuration. Errors stop the module; record remaining checks as not run. Empty results, null values, denied access, licensing and errors are not evidence of security. Manual checks require existing sanitized owner evidence or read-only portal access in the approved tenant; do not edit or save changes. Keep evidence outside the repository; record revision, UTC, approved scope, collection status and limitations. Internal IDs and configuration may be sensitive. Never enable verbose/debug HTTP tracing or record raw Graph responses. The caller must establish the session with ContextScope Process, and use an approved finite SDK client timeout. The scripts do not set or persist request context. See [Graph authentication commands](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands) and [Graph throttling guidance](https://learn.microsoft.com/en-us/graph/throttling).

This domain has no default automated checks. Select a specifically approved check ID using the invocation below.

## ENTRA-ACC-001 — User Account State Inventory

Review visible user account state and source-of-authority indicators.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\account-and-group-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-ACC-001
```

**Notes:** Opt-in. Tenant scope. Tenant-wide identity metadata; no names, UPNs, contact fields or authentication methods. UserType is not a definitive external identity classification; null synchronization flag is not proof of cloud management. Replication delays and visibility apply. **Graph permissions:** User.Read.All. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — user-list](https://learn.microsoft.com/en-us/graph/api/user-list?view=graph-rest-1.0)

## ENTRA-ACC-002 — Group Type and Management Inventory

Review group types and management characteristics.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\account-and-group-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-ACC-002
```

**Notes:** Opt-in. Tenant scope. Does not enumerate members, rules, owners or addresses. Role-assignable group properties may require additional visibility; do not broaden permissions automatically. Dynamic distribution groups are outside this API. **Graph permissions:** Group.Read.All (read-only permission for selected group properties). Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — group-list](https://learn.microsoft.com/en-us/graph/api/group-list?view=graph-rest-1.0)

## ENTRA-ACC-003 — Account Lifecycle and Ownership

Review the joiner, mover and leaver process.

```text
In Entra ID > Users > All users, inspect an approved sample of accounts against existing HR or identity-owner evidence. Compare creation, enabled state, source of authority, owner and documented termination or transfer handling. Record sample coverage and unresolved exceptions.
```

**Notes:** Manual-only. Tenant scope. Do not export HR records, names or personnel details. A disabled account is not proof all sessions and downstream access were revoked. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — user-list](https://learn.microsoft.com/en-us/graph/api/user-list?view=graph-rest-1.0)

## ENTRA-ACC-004 — Inactive Account Candidates

Review stale accounts using existing activity evidence.

```text
Obtain an approved, time-bounded user activity report from the identity owner. Compare last successful sign-in evidence, account creation and account purpose against the inactivity policy. Include separate handling of service, guest and emergency identities. Record report time range and missing telemetry.
```

**Notes:** Manual-only. Tenant scope. Do not fetch sign-in logs or use unsuccessful sign-in attempts as proof of recent legitimate activity. No automatic disablement. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Sign-in activity reporting can require Entra ID P1/P2 and additional permissions.

**References:** [Microsoft Learn — user-list](https://learn.microsoft.com/en-us/graph/api/user-list?view=graph-rest-1.0), [Microsoft Learn — howto-manage-inactive-user-accounts](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/howto-manage-inactive-user-accounts)

## ENTRA-ACC-005 — Direct and Transitive Group Membership

Review approved group access paths without expanding scope.

```text
In Entra ID > Groups > All groups, inspect the Members view of an approved group. Compare direct membership with existing owner-provided transitive membership evidence where supported, including nested groups and relevant resource-specific membership semantics.
```

**Notes:** Manual-only. Tenant scope. Do not recursively enumerate groups or follow foreign identities. Direct membership does not establish effective application access. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — group-list](https://learn.microsoft.com/en-us/graph/api/group-list?view=graph-rest-1.0)

## ENTRA-ACC-006 — Group Ownership and Membership Governance

Review accountability for security-sensitive groups.

```text
For approved groups, inspect Owners, membership type and existing membership approval evidence. Compare owner eligibility, owner redundancy and membership review cadence to policy; identify ownerless groups and unauthorized self-management candidates.
```

**Notes:** Manual-only. Tenant scope. Record pseudonymized IDs and control findings; no owner or membership changes. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — group-list](https://learn.microsoft.com/en-us/graph/api/group-list?view=graph-rest-1.0)

## ENTRA-ACC-007 — Dynamic Membership Rule Governance

Review who can influence dynamic group membership.

```text
For approved dynamic groups, inspect the existing rule and processing status in the group properties. Compare referenced attributes with their authoritative writers and approval controls. Correlate with existing membership processing evidence; do not evaluate rules against users.
```

**Notes:** Manual-only. Tenant scope. Do not copy raw rule values or personal attributes. A configured rule does not prove current processing is healthy. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Entra ID P1 or applicable entitlement for dynamic groups.

**References:** [Microsoft Learn — groups-dynamic-membership](https://learn.microsoft.com/en-us/entra/identity/users/groups-dynamic-membership)

## ENTRA-ACC-008 — Administrative Unit Boundaries

Review administrative unit scope and restricted management controls.

```text
In Entra ID > Roles & admins > Admin units, review approved units, member types and assigned administrative roles. For restricted management units, inspect the existing restriction status and documented exceptions. Compare group membership semantics and object scope to the intended boundary.
```

**Notes:** Manual-only. Tenant scope. Administrative units are management scopes, not tenant isolation; adding a group does not automatically add its members. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Feature-specific licensing applies, including P1 for scoped administration.

**References:** [Microsoft Learn — admin-units-restricted-management](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/admin-units-restricted-management), [Microsoft Learn — administrative-units](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/administrative-units)

## ENTRA-ACC-009 — Nonhuman User Account Governance

Review user-shaped technical identities separately from workload identities.

```text
Obtain existing technical account inventory and sample approved accounts in Entra ID > Users. Review purpose, owner, interactive sign-in requirement, credential custody evidence, lifecycle and approved exceptions. Correlate with application identities where relevant.
```

**Notes:** Manual-only. Tenant scope. Do not retrieve authentication methods or credentials; do not attempt a sign-in. Service principals and managed identities are reviewed separately. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — authorize-applications-resources-workloads](https://learn.microsoft.com/en-us/entra/architecture/authorize-applications-resources-workloads)
