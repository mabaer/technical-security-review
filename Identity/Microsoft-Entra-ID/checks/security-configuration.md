# Security Configuration

[Domain script](../scripts/security-configuration.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft Entra ID commercial cloud, Microsoft Graph v1.0, PowerShell 7 and Microsoft.Graph.Authentication SDK v2. Use a dedicated trusted process with a caller-established, authorized process-scoped delegated or app-only Graph session. Verify the approved tenant GUID independently and replace the example GUID. The script checks the SDK tenant, environment and session identity before and after Graph reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, auto-connect, consent, activate roles or install modules during collection. Use the least privileged read permissions listed per check (delegated work/school or application unless noted); delegated roles, object visibility, licensing and consent are additional prerequisites. Review the referenced API's supported roles and permissions before execution. Default runs only default checks; explicit `-CheckId` opts into named automated checks. No intentional target changes, sign-in tests, token retrieval, secrets, raw log exports or cross-tenant follow-up. Normal network traffic and service logging occur. Graph collections follow same-resource v1.0 next links with a maximum of 25 pages per check (caller may approve `-MaxPages` up to 100); a failed or incomplete collection is not treated as an empty result. SDK handles throttling and Retry-After with at most three retries per request; the caller owns timeout configuration. Errors stop the module; record remaining checks as not run. Empty results, null values, denied access, licensing and errors are not evidence of security. Manual checks require existing sanitized owner evidence or read-only portal access in the approved tenant; do not edit or save changes. Keep evidence outside the repository; record revision, UTC, approved scope, collection status and limitations. Internal IDs and configuration may be sensitive. Never enable verbose/debug HTTP tracing or record raw Graph responses. The caller must establish the session with ContextScope Process, and use an approved finite SDK client timeout. The scripts do not set or persist request context. See [Graph authentication commands](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands) and [Graph throttling guidance](https://learn.microsoft.com/en-us/graph/throttling).

Run `.\Identity\Microsoft-Entra-ID\scripts\security-configuration.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001` for default checks. For an individual check use the invocation below.

## ENTRA-CFG-001 — Default Member Object Creation Permissions

Review the default member role settings for creating applications, security groups and additional tenants.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\security-configuration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-CFG-001
```

**Notes:** Tenant scope. These settings are not effective access for any particular user; explicit roles and ownership can confer additional rights. App consent and actual grants are distinct controls. **Graph permissions:** Policy.Read.All. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — authorizationpolicy-get](https://learn.microsoft.com/en-us/graph/api/authorizationpolicy-get?view=graph-rest-1.0), [Microsoft Learn — defaultuserrolepermissions](https://learn.microsoft.com/en-us/graph/api/resources/defaultuserrolepermissions?view=graph-rest-1.0)

## ENTRA-CFG-002 — Default Member Directory Read Permissions

Review the default role setting for reading other users.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\security-configuration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-CFG-002
```

**Notes:** Tenant scope. The property does not establish an API or directory isolation boundary; role, object type and permissions affect access. Avoid user enumeration. **Graph permissions:** Policy.Read.All. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — authorizationpolicy-get](https://learn.microsoft.com/en-us/graph/api/authorizationpolicy-get?view=graph-rest-1.0), [Microsoft Learn — defaultuserrolepermissions](https://learn.microsoft.com/en-us/graph/api/resources/defaultuserrolepermissions?view=graph-rest-1.0), [Microsoft Learn — users-default-permissions](https://learn.microsoft.com/en-us/entra/fundamentals/users-default-permissions)

## ENTRA-CFG-003 — Email-Based Self-Service Organization Admission

Review authorization policy flags for email-verified joining and email-based subscription signup.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\security-configuration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-CFG-003
```

**Notes:** Tenant scope. These flags concern distinct self-service flows, not all guest invitations or app consent. Verify applicability with the tenant owner. **Graph permissions:** Policy.Read.All. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — authorizationpolicy-get](https://learn.microsoft.com/en-us/graph/api/authorizationpolicy-get?view=graph-rest-1.0), [Microsoft Learn — authorizationpolicy](https://learn.microsoft.com/en-us/graph/api/resources/authorizationpolicy?view=graph-rest-1.0)

## ENTRA-CFG-004 — Administration Portal Access Restriction

Review the setting controlling non-administrator access to the Entra administration portal.

```text
Using existing read access, view Entra ID > Users > User settings (or owner-supplied equivalent). Record the Restrict access to Microsoft Entra administration portal setting and approved exceptions. Do not edit or save settings.
```

**Notes:** Manual-only. Tenant scope. Portal restriction is a UI restriction, not a directory authorization boundary and not a substitute for API permissions. Do not attempt to bypass it. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — users-default-permissions](https://learn.microsoft.com/en-us/entra/fundamentals/users-default-permissions)

## ENTRA-CFG-005 — Tenant Baseline and Configuration Change Governance

Review ownership and exception handling for tenant-wide settings.

```text
Request the existing tenant security baseline, policy owner inventory, change approval and exception review evidence. Compare approved settings with collected values; record timestamps and unresolved differences. Do not create policies or trigger assessments.
```

**Notes:** Manual-only. Tenant scope. Review approved baseline evidence, not a compliance verdict; distinguish configured policy from actual enforcement. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — zero-trust-protect-identities](https://learn.microsoft.com/en-us/entra/fundamentals/zero-trust-protect-identities)
