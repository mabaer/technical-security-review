# Applications and Workload Identities

[Domain script](../scripts/applications-and-workload-identities.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft Entra ID commercial cloud, Microsoft Graph v1.0, PowerShell 7 and Microsoft.Graph.Authentication SDK v2. Use a dedicated trusted process with a caller-established, authorized process-scoped delegated or app-only Graph session. Verify the approved tenant GUID independently and replace the example GUID. The script checks the SDK tenant, environment and session identity before and after Graph reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, auto-connect, consent, activate roles or install modules during collection. Use the least privileged read permissions listed per check (delegated work/school or application unless noted); delegated roles, object visibility, licensing and consent are additional prerequisites. Review the referenced API's supported roles and permissions before execution. Default runs only default checks; explicit `-CheckId` opts into named automated checks. No intentional target changes, sign-in tests, token retrieval, secrets, raw log exports or cross-tenant follow-up. Normal network traffic and service logging occur. Graph collections follow same-resource v1.0 next links with a maximum of 25 pages per check (caller may approve `-MaxPages` up to 100); a failed or incomplete collection is not treated as an empty result. SDK handles throttling and Retry-After with at most three retries per request; the caller owns timeout configuration. Errors stop the module; record remaining checks as not run. Empty results, null values, denied access, licensing and errors are not evidence of security. Manual checks require existing sanitized owner evidence or read-only portal access in the approved tenant; do not edit or save changes. Keep evidence outside the repository; record revision, UTC, approved scope, collection status and limitations. Internal IDs and configuration may be sensitive. Never enable verbose/debug HTTP tracing or record raw Graph responses. The caller must establish the session with ContextScope Process, and use an approved finite SDK client timeout. The scripts do not set or persist request context. See [Graph authentication commands](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands) and [Graph throttling guidance](https://learn.microsoft.com/en-us/graph/throttling).

Run `.\Identity\Microsoft-Entra-ID\scripts\applications-and-workload-identities.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001` for default checks. For an individual check use the invocation below.

## ENTRA-APP-001 — Application Registration Inventory

Review registration identity and supported account audience.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\applications-and-workload-identities.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-APP-001
```

**Notes:** Opt-in. Tenant scope. No credentials, redirect URIs, requested permissions or owners. Multitenant audience is not proof of external consent. Derived agent object types may not expose all selected properties; stop on missing fields rather than broaden the query. **Graph permissions:** Application.Read.All. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — application-list](https://learn.microsoft.com/en-us/graph/api/application-list?view=graph-rest-1.0)

## ENTRA-APP-002 — Service Principal Inventory

Review enterprise application and workload identity metadata.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\applications-and-workload-identities.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-APP-002
```

**Notes:** Opt-in. Tenant scope. Service principal and application IDs are distinct. Managed identities are identified by type where reported; no Azure resource follow-up. App role assignment required is not proof of universal access enforcement. **Graph permissions:** Application.Read.All. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — serviceprincipal-list](https://learn.microsoft.com/en-us/graph/api/serviceprincipal-list?view=graph-rest-1.0)

## ENTRA-APP-003 — Admin Consent Request Workflow Status

Review whether admin consent requests are enabled and their configured lifetime.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\applications-and-workload-identities.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-APP-003
```

**Notes:** Tenant scope. Does not retrieve reviewer identities or requests, or establish that consent is restricted. Disabled workflow does not establish whether user consent is permitted. **Graph permissions:** Policy.Read.All. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — adminconsentrequestpolicy-get](https://learn.microsoft.com/en-us/graph/api/adminconsentrequestpolicy-get?view=graph-rest-1.0)

## ENTRA-APP-004 — Application Ownership and Lifecycle Governance

Review accountability and lifecycle controls for approved applications and service principals.

```text
In Entra ID > App registrations or Enterprise applications, inspect approved object Owners and existing lifecycle evidence. Compare registration and service principal separately, including owner redundancy, business purpose and decommissioning records.
```

**Notes:** Manual-only. Tenant scope. No tenant-wide ownership expansion, contact exports or changes. Object ownership does not imply all effective permissions. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — manage-application-permissions](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/manage-application-permissions), [Microsoft Learn — authorize-applications-resources-workloads](https://learn.microsoft.com/en-us/entra/architecture/authorize-applications-resources-workloads)

## ENTRA-APP-005 — Requested Versus Granted Application Permissions

Review requested API permissions and actual app-only grants separately.

```text
For an approved registration, review API permissions. In the corresponding approved enterprise application, inspect granted application permissions and compare resource, permission and approval evidence with the application requirement. Use existing resource-owner evidence for ambiguous scopes.
```

**Notes:** Manual-only. Tenant scope. Requested permission is not consent. Do not query or invoke the resource API, grant consent or export a tenant-wide permission map. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — manage-application-permissions](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/manage-application-permissions), [Microsoft Learn — serviceprincipal-list-approleassignments](https://learn.microsoft.com/en-us/graph/api/serviceprincipal-list-approleassignments?view=graph-rest-1.0)

## ENTRA-APP-006 — Delegated Consent Grant Governance

Review actual delegated grants and the consent scope.

```text
For an approved enterprise application, inspect Permissions and existing consent evidence. Distinguish organization-wide consent from individual consent, delegated permission scope and the resource involved. Compare publisher, business purpose and review evidence.
```

**Notes:** Manual-only. Tenant scope. Do not retrieve tokens, principal lists or perform consent or revocation; delegated grants are not app-only permissions. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — manage-application-permissions](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/manage-application-permissions), [Microsoft Learn — serviceprincipal-list-oauth2permissiongrants](https://learn.microsoft.com/en-us/graph/api/serviceprincipal-list-oauth2permissiongrants?view=graph-rest-1.0)

## ENTRA-APP-007 — User Consent and Admin Consent Approval Governance

Review the effective consent policy and approval responsibilities.

```text
In Entra ID > Enterprise applications > Consent and permissions, inspect existing user consent settings, permission classifications and admin consent request settings. Compare allowed publishers, permission categories, reviewer coverage and escalation to policy. Correlate ENTRA-APP-003.
```

**Notes:** Manual-only. Tenant scope. Do not submit consent requests, modify classifications or disclose reviewer identities. Workflow enablement is not equivalent to consent enforcement. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — manage-consent-requests](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/manage-consent-requests)

## ENTRA-APP-008 — Application Authentication and Credential Governance

Review approved workload credential types and lifecycle without retrieving credential material.

```text
For approved app registrations and service principals, inspect existing sanitized owner evidence of credential type, expiry, rotation, custody and approved exceptions. Review whether managed identity or federation is appropriate; check existing redirect URI and public-client settings for interactive apps against approved application design.
```

**Notes:** Manual-only. Tenant scope. No secret or certificate values, key identifiers, raw redirect URLs, credential export, token acquisition or endpoint tests. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — authorize-applications-resources-workloads](https://learn.microsoft.com/en-us/entra/architecture/authorize-applications-resources-workloads)

## ENTRA-APP-009 — Workload Identity Federation and Managed Identity Boundaries

Review trust constraints and resource ownership for approved workload identities.

```text
Review existing sanitized configuration evidence for approved federated credentials: issuer ownership, subject restriction, audience restriction and lifecycle. For managed identities, compare expected system-assigned or user-assigned lifecycle and ownership using existing resource-owner evidence. Confirm granted Entra API permissions separately.
```

**Notes:** Manual-only. Tenant scope. Do not retrieve tokens, contact issuers, access Azure resources or test subject claims. Azure resource RBAC requires separately authorized Azure review. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Confirm feature availability and entitlement.

**References:** [Microsoft Learn — workload-identity-federation](https://learn.microsoft.com/en-us/entra/workload-id/workload-identity-federation), [Microsoft Learn — authorize-applications-resources-workloads](https://learn.microsoft.com/en-us/entra/architecture/authorize-applications-resources-workloads)
