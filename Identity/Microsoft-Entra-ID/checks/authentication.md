# Authentication

[Domain script](../scripts/authentication.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft Entra ID commercial cloud, Microsoft Graph v1.0, PowerShell 7 and Microsoft.Graph.Authentication SDK v2. Use a dedicated trusted process with a caller-established, authorized process-scoped delegated or app-only Graph session. Verify the approved tenant GUID independently and replace the example GUID. The script checks the SDK tenant, environment and session identity before and after Graph reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, auto-connect, consent, activate roles or install modules during collection. Use the least privileged read permissions listed per check (delegated work/school or application unless noted); delegated roles, object visibility, licensing and consent are additional prerequisites. Review the referenced API's supported roles and permissions before execution. Default runs only default checks; explicit `-CheckId` opts into named automated checks. No intentional target changes, sign-in tests, token retrieval, secrets, raw log exports or cross-tenant follow-up. Normal network traffic and service logging occur. Graph collections follow same-resource v1.0 next links with a maximum of 25 pages per check (caller may approve `-MaxPages` up to 100); a failed or incomplete collection is not treated as an empty result. SDK handles throttling and Retry-After with at most three retries per request; the caller owns timeout configuration. Errors stop the module; record remaining checks as not run. Empty results, null values, denied access, licensing and errors are not evidence of security. Manual checks require existing sanitized owner evidence or read-only portal access in the approved tenant; do not edit or save changes. Keep evidence outside the repository; record revision, UTC, approved scope, collection status and limitations. Internal IDs and configuration may be sensitive. Never enable verbose/debug HTTP tracing or record raw Graph responses. The caller must establish the session with ContextScope Process, and use an approved finite SDK client timeout. The scripts do not set or persist request context. See [Graph authentication commands](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands) and [Graph throttling guidance](https://learn.microsoft.com/en-us/graph/throttling).

Run `.\Identity\Microsoft-Entra-ID\scripts\authentication.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001` for default checks. For an individual check use the invocation below.

## ENTRA-AUTH-001 — Security Defaults Status

Retrieve the tenant security defaults enablement flag.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\authentication.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-AUTH-001
```

**Notes:** Tenant scope. Enabled does not prove MFA on every sign-in; exemptions and rollout timing exist. Disabled does not prove absence of protection; correlate with Conditional Access and other enforcement evidence. **Graph permissions:** Policy.Read.All. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — identitysecuritydefaultsenforcementpolicy-get](https://learn.microsoft.com/en-us/graph/api/identitysecuritydefaultsenforcementpolicy-get?view=graph-rest-1.0), [Microsoft Learn — security-defaults](https://learn.microsoft.com/en-us/entra/fundamentals/security-defaults)

## ENTRA-AUTH-002 — Authentication Methods Policy Migration State

Review the unified authentication methods policy migration indicator.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\authentication.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-AUTH-002
```

**Notes:** Tenant scope. Legacy MFA/SSPR method management was retired from September 30, 2025; a reported migration state is metadata and does not prove effective method targeting. Do not run migration or modify policies. **Graph permissions:** Policy.Read.AuthenticationMethod. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — authenticationmethodspolicy-get](https://learn.microsoft.com/en-us/graph/api/authenticationmethodspolicy-get?view=graph-rest-1.0), [Microsoft Learn — authenticationmethodspolicy](https://learn.microsoft.com/en-us/graph/api/resources/authenticationmethodspolicy?view=graph-rest-1.0), [Microsoft Learn — concept-authentication-methods-manage](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-authentication-methods-manage)

## ENTRA-AUTH-003 — Authentication Method Configuration Inventory

Review the configured authentication method IDs and enablement states.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\authentication.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-AUTH-003
```

**Notes:** Opt-in. Tenant scope. Policy-level inventory only. Enabled methods may target selected groups or have exclusions; no target membership resolution or individual authentication data. Review targeting separately. Unknown method IDs or states require interpretation. **Graph permissions:** Policy.Read.AuthenticationMethod. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — get-mgpolicyauthenticationmethodpolicyauthenticationmethodconfiguration](https://learn.microsoft.com/en-us/powershell/module/microsoft.graph.identity.signins/get-mgpolicyauthenticationmethodpolicyauthenticationmethodconfiguration), [Microsoft Learn — authenticationmethodconfiguration](https://learn.microsoft.com/en-us/graph/api/resources/authenticationmethodconfiguration?view=graph-rest-1.0), [Microsoft Learn — authenticationmethodspolicy-get](https://learn.microsoft.com/en-us/graph/api/authenticationmethodspolicy-get?view=graph-rest-1.0)

## ENTRA-AUTH-004 — Authentication Registration Campaign

Review the registration campaign state reported in the authentication methods policy.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\authentication.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-AUTH-004
```

**Notes:** Tenant scope. Registration encouragement is not MFA enforcement. Does not enumerate target groups or members. Feature availability and campaign behavior depend on tenant configuration. **Graph permissions:** Policy.Read.AuthenticationMethod. Licensing: Confirm feature availability and licensing for the campaign and targeted users.

**References:** [Microsoft Learn — authenticationmethodspolicy-get](https://learn.microsoft.com/en-us/graph/api/authenticationmethodspolicy-get?view=graph-rest-1.0), [Microsoft Learn — howto-mfa-registration-campaign](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-mfa-registration-campaign)

## ENTRA-AUTH-005 — MFA and Passwordless Registration Coverage

Review existing aggregate registration and capability evidence for approved identity populations.

```text
View the existing Entra ID > Authentication methods > Activity registration dashboard or request sanitized aggregate reports. Record enabled population, report date, MFA registered/capable and passwordless capable counts, exclusions and unknown coverage. Do not enumerate user authentication methods.
```

**Notes:** Manual-only. Tenant scope. Registration and capability are not enforcement. Reports can be delayed; disabled users are not covered by the registration details API. Avoid exporting individual user records. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: P1 or P2 for Usage and insights; confirm applicable reporting entitlement.

**References:** [Microsoft Learn — howto-authentication-methods-activity](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-authentication-methods-activity), [Microsoft Learn — authenticationmethodsroot-list-userregistrationdetails](https://learn.microsoft.com/en-us/graph/api/authenticationmethodsroot-list-userregistrationdetails?view=graph-rest-1.0)

## ENTRA-AUTH-006 — Phishing-Resistant Method Targeting

Review method targeting and restrictions for approved high-assurance populations.

```text
In Entra ID > Authentication methods > Policies, view applicable passkey/FIDO2, certificate-based and other phishing-resistant method settings. Review approved inclusion/exclusion groups, method-specific restrictions and documented Windows Hello for Business dependencies. Record only policy summaries, not keys or individual registrations.
```

**Notes:** Manual-only. Tenant scope. Method availability is not enforcement; authentication strengths and Conditional Access are reviewed separately. Do not enroll or test a method. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Method and enforcement licensing varies; confirm P1 or applicable license for Conditional Access enforcement.

**References:** [Microsoft Learn — how-to-deploy-phishing-resistant-passwordless-authentication](https://learn.microsoft.com/en-us/entra/identity/authentication/how-to-deploy-phishing-resistant-passwordless-authentication), [Microsoft Learn — overview-authentication](https://learn.microsoft.com/en-us/entra/identity/authentication/overview-authentication)

## ENTRA-AUTH-007 — Temporary Access Pass Policy

Review Temporary Access Pass (TAP) policy and approved bootstrap controls.

```text
View Entra ID > Authentication methods > Policies > Temporary Access Pass in read mode or obtain existing sanitized policy evidence. Record enablement, targeted population, lifetime bounds, one-time use settings and issuance approval; no individual TAP data.
```

**Notes:** Manual-only. Tenant scope. Do not create a TAP, inspect existing TAP values, or test sign-ins. Distinguish eligibility to use TAP from actual issuance. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Confirm TAP availability and licensing for intended users.

**References:** [Microsoft Learn — howto-authentication-temporary-access-pass](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-authentication-temporary-access-pass)

## ENTRA-AUTH-008 — Legacy Per-User MFA State Evidence

Identify remaining legacy per-user MFA dependencies from existing owner evidence.

```text
Request existing aggregate per-user MFA state evidence or view the existing Per-user MFA page for approved populations. Correlate with the tenant enforcement design and documented migration exceptions, without changing user state.
```

**Notes:** Manual-only. Tenant scope. A disabled per-user state can coexist with enforced Conditional Access or security defaults. Do not toggle MFA or retrieve personal authentication methods. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Legacy per-user MFA is distinct from premium Conditional Access features.

**References:** [Microsoft Learn — howto-mfa-userstates](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-mfa-userstates)

## ENTRA-AUTH-009 — Existing Sign-In Authentication Evidence

Review whether existing sign-in evidence supports the expected authentication assurance.

```text
Ask the log owner for sanitized, already recorded sign-in summaries for approved populations, including authentication requirement, method/result and policy outcome. Record window, coverage and known gaps. Do not generate sign-ins, export raw logs or inspect tokens.
```

**Notes:** Manual-only. Tenant scope. Authentication requirement, method used and prior token claims are not interchangeable. This is a retrospective evidence review, not an authentication test. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Reporting availability and retention depend on tenant licensing and log configuration.

**References:** [Microsoft Learn — overview-authentication](https://learn.microsoft.com/en-us/entra/identity/authentication/overview-authentication), [Microsoft Learn — howto-authentication-methods-activity](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-authentication-methods-activity)
