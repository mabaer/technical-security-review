# System Information

[Domain script](../scripts/system-information.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft Entra ID commercial cloud, Microsoft Graph v1.0, PowerShell 7 and Microsoft.Graph.Authentication SDK v2. Use a dedicated trusted process with a caller-established, authorized process-scoped delegated or app-only Graph session. Verify the approved tenant GUID independently and replace the example GUID. The script checks the SDK tenant, environment and session identity before and after Graph reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, auto-connect, consent, activate roles or install modules during collection. Use the least privileged read permissions listed per check (delegated work/school or application unless noted); delegated roles, object visibility, licensing and consent are additional prerequisites. Review the referenced API's supported roles and permissions before execution. Default runs only default checks; explicit `-CheckId` opts into named automated checks. No intentional target changes, sign-in tests, token retrieval, secrets, raw log exports or cross-tenant follow-up. Normal network traffic and service logging occur. Graph collections follow same-resource v1.0 next links with a maximum of 25 pages per check (caller may approve `-MaxPages` up to 100); a failed or incomplete collection is not treated as an empty result. SDK handles throttling and Retry-After with at most three retries per request; the caller owns timeout configuration. Errors stop the module; record remaining checks as not run. Empty results, null values, denied access, licensing and errors are not evidence of security. Manual checks require existing sanitized owner evidence or read-only portal access in the approved tenant; do not edit or save changes. Keep evidence outside the repository; record revision, UTC, approved scope, collection status and limitations. Internal IDs and configuration may be sensitive. Never enable verbose/debug HTTP tracing or record raw Graph responses. The caller must establish the session with ContextScope Process, and use an approved finite SDK client timeout. The scripts do not set or persist request context. See [Graph authentication commands](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands) and [Graph throttling guidance](https://learn.microsoft.com/en-us/graph/throttling).

Run `.\Identity\Microsoft-Entra-ID\scripts\system-information.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001` for default checks. For an individual check use the invocation below.

## ENTRA-SYS-001 — Current Graph Session Context

Identify the current Graph tenant, cloud and authentication type without making a Graph resource request.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-SYS-001
```

**Notes:** Connection scope. Local session metadata only. Does not verify token claims or effective roles. Client ID identifies the calling application, not the assessed tenant. Do not export account names, certificate metadata or scopes. **Graph permissions:** None beyond the existing Graph context.. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — get-mgcontext](https://learn.microsoft.com/en-us/powershell/module/microsoft.graph.authentication/get-mgcontext)

## ENTRA-SYS-002 — Organization Identity

Retrieve the organization identifier and display name for the expected tenant.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-SYS-002
```

**Notes:** Tenant scope. The returned ID must match the expected tenant; display name is not an identity boundary. Do not follow organization relationships. **Graph permissions:** Delegated User.Read (basic organization properties only); application Organization.Read.All. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — organization-get](https://learn.microsoft.com/en-us/graph/api/organization-get?view=graph-rest-1.0)

## ENTRA-SYS-003 — Domain Inventory and Authentication Type

Review registered domains and their verification, initial/default and authentication flags.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-SYS-003
```

**Notes:** Opt-in. Tenant scope. Domain names can expose internal naming or federation boundaries. Authentication type is not proof of actual sign-in routing or federation trust. No DNS lookups or federation metadata requests. **Graph permissions:** Domain.Read.All. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — domain-list](https://learn.microsoft.com/en-us/graph/api/domain-list?view=graph-rest-1.0), [Microsoft Learn — domain](https://learn.microsoft.com/en-us/graph/api/resources/domain?view=graph-rest-1.0)

## ENTRA-SYS-004 — Subscribed Product and Service Plan Availability

Review tenant SKU metadata for feature applicability.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-SYS-004
```

**Notes:** Opt-in. Tenant scope. SKU status and consumption do not prove an individual has a required license or that a feature is configured. Do not enumerate user license assignments. The service plan list is used only for entitlement correlation; do not infer feature coverage from SKU names alone. **Graph permissions:** LicenseAssignment.Read.All. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — subscribedsku-list](https://learn.microsoft.com/en-us/graph/api/subscribedsku-list?view=graph-rest-1.0)

## ENTRA-SYS-005 — Directory Synchronization Indicator

Review the organization-level on-premises synchronization indicator.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-SYS-005
```

**Notes:** Tenant scope. True indicates synchronization; false or null require interpretation against lifecycle and owner evidence. Last sync timestamp is not proof of health, full coverage or per-user source of authority; no inference of sync engine or authentication mode. **Graph permissions:** Organization.Read.All. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — organization-get](https://learn.microsoft.com/en-us/graph/api/organization-get?view=graph-rest-1.0), [Microsoft Learn — organization](https://learn.microsoft.com/en-us/graph/api/resources/organization?view=graph-rest-1.0)

## ENTRA-SYS-006 — Tenant Purpose and Authorized Boundaries

Establish the tenant deployment purpose, ownership and assessment exclusions.

```text
Review the approved tenant inventory with its owner; confirm the tenant GUID, cloud, production/test purpose, identity populations, relevant licensing and excluded resources. Compare with Entra ID > Overview in the existing authorized portal session. Record discrepancies without switching directories.
```

**Notes:** Manual-only. Tenant scope. Commercial cloud only for scripts. Guest home tenants, Azure subscriptions, Microsoft 365 workload resources, and synchronized AD forests require separate approval. Tenant context is not a license assessment. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — get-mgcontext](https://learn.microsoft.com/en-us/powershell/module/microsoft.graph.authentication/get-mgcontext), [Microsoft Learn — whatis](https://learn.microsoft.com/en-us/entra/fundamentals/whatis)
