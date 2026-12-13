# Password Policy

[Domain script](../scripts/password-policy.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft Entra ID commercial cloud, Microsoft Graph v1.0, PowerShell 7 and Microsoft.Graph.Authentication SDK v2. Use a dedicated trusted process with a caller-established, authorized process-scoped delegated or app-only Graph session. Verify the approved tenant GUID independently and replace the example GUID. The script checks the SDK tenant, environment and session identity before and after Graph reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, auto-connect, consent, activate roles or install modules during collection. Use the least privileged read permissions listed per check (delegated work/school or application unless noted); delegated roles, object visibility, licensing and consent are additional prerequisites. Review the referenced API's supported roles and permissions before execution. Default runs only default checks; explicit `-CheckId` opts into named automated checks. No intentional target changes, sign-in tests, token retrieval, secrets, raw log exports or cross-tenant follow-up. Normal network traffic and service logging occur. Graph collections follow same-resource v1.0 next links with a maximum of 25 pages per check (caller may approve `-MaxPages` up to 100); a failed or incomplete collection is not treated as an empty result. SDK handles throttling and Retry-After with at most three retries per request; the caller owns timeout configuration. Errors stop the module; record remaining checks as not run. Empty results, null values, denied access, licensing and errors are not evidence of security. Manual checks require existing sanitized owner evidence or read-only portal access in the approved tenant; do not edit or save changes. Keep evidence outside the repository; record revision, UTC, approved scope, collection status and limitations. Internal IDs and configuration may be sensitive. Never enable verbose/debug HTTP tracing or record raw Graph responses. The caller must establish the session with ContextScope Process, and use an approved finite SDK client timeout. The scripts do not set or persist request context. See [Graph authentication commands](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands) and [Graph throttling guidance](https://learn.microsoft.com/en-us/graph/throttling).

This domain has no default automated checks; select an explicitly approved check ID.

## ENTRA-PWD-001 — Domain Password Expiration and Notification

Review password validity and notification periods for registered domains.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\password-policy.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-PWD-001
```

**Notes:** Opt-in. Tenant scope. Domain defaults are not effective per-user expiration; interpret managed vs federated domains, synchronized accounts and DisablePasswordExpiration exceptions. Preserve null and sentinel values for owner interpretation. **Graph permissions:** Domain.Read.All. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — domain-list](https://learn.microsoft.com/en-us/graph/api/domain-list?view=graph-rest-1.0), [Microsoft Learn — domain](https://learn.microsoft.com/en-us/graph/api/resources/domain?view=graph-rest-1.0), [Microsoft Learn — tutorial-password-policy-overview-frequently-asked-questions](https://learn.microsoft.com/en-us/entra/identity/authentication/tutorial-password-policy-overview-frequently-asked-questions)

## ENTRA-PWD-002 — Cloud Password Rules and Applicability

Review Microsoft-managed cloud password requirements and applicability to identity populations.

```text
Compare the current Microsoft cloud password policy documentation with the tenant owner’s identity-source inventory. Record service-defined requirements, configurable expiration behavior, hybrid exceptions and policy gaps. Do not collect sample passwords or change policies.
```

**Notes:** Manual-only. Tenant scope. Cloud password length/complexity rules are largely service-defined; do not assume AD DS GPO settings apply. No password submission or testing. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — tutorial-password-policy-overview-frequently-asked-questions](https://learn.microsoft.com/en-us/entra/identity/authentication/tutorial-password-policy-overview-frequently-asked-questions), [Microsoft Learn — concept-sspr-policy](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-sspr-policy)

## ENTRA-PWD-003 — Smart Lockout Policy

Review tenant smart lockout threshold and duration.

```text
View Entra ID > Authentication methods > Password protection, or request existing owner evidence. Record lockout threshold and duration only, and applicable hybrid policy correlation. Do not export the full page if it contains banned terms.
```

**Notes:** Manual-only. Tenant scope. Do not generate failed sign-ins, unlock accounts or test lockout behavior. Hybrid environments require separate correlation with AD DS lockout settings. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Customization of smart lockout requires P1 or higher; confirm tenant entitlement.

**References:** [Microsoft Learn — howto-password-smart-lockout](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-password-smart-lockout)

## ENTRA-PWD-004 — Custom Banned Password Protection

Review whether custom banned password protection is enabled and governed.

```text
Request sanitized owner confirmation of custom-list enablement, review cadence, applicable populations and coverage of relevant organization-specific terms. Record only status and governance evidence, not list contents.
```

**Notes:** Manual-only. Tenant scope. The global service list is Microsoft-managed. Custom terms may be sensitive; do not retrieve, record, screenshot or test them. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Custom list capability requires applicable premium licensing; confirm entitlement for cloud and hybrid protection.

**References:** [Microsoft Learn — concept-password-ban-bad](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-password-ban-bad), [Microsoft Learn — tutorial-configure-custom-password-protection](https://learn.microsoft.com/en-us/entra/identity/authentication/tutorial-configure-custom-password-protection)

## ENTRA-PWD-005 — Synchronized User Cloud Password Policy

Review whether cloud password policy applies to password-hash-synchronized users.

```text
Request existing sanitized synchronization configuration evidence for cloudPasswordPolicyForPasswordSyncedUsersEnabled and the applicable authentication model. Correlate with domain expiration, user exceptions and on-premises password policy. If no synchronization exists, record not applicable with evidence.
```

**Notes:** Manual-only. Tenant scope. The synchronization feature flag does not by itself prove a particular user’s effective expiration behavior. No connector access, sync initiation or hash retrieval. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — onpremisesdirectorysynchronization-get](https://learn.microsoft.com/en-us/graph/api/onpremisesdirectorysynchronization-get?view=graph-rest-1.0), [Microsoft Learn — onpremisesdirectorysynchronizationfeature](https://learn.microsoft.com/en-us/graph/api/resources/onpremisesdirectorysynchronizationfeature?view=graph-rest-1.0), [Microsoft Learn — how-to-connect-password-hash-synchronization](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-password-hash-synchronization)

## ENTRA-PWD-006 — Individual Password Policy Exceptions

Review approved account-level exceptions to cloud password policy.

```text
Request existing selected-account evidence from the owner showing only passwordPolicies and identity-source indicators for approved accounts (for example DisablePasswordExpiration or DisableStrongPassword where reported). Record exception justification and review date; use pseudonymous IDs where possible. If owner uses Graph, the documented user GET permissions apply (User.Read.All for these properties of other users); no new consent or broad enumeration.
```

**Notes:** Manual-only. Tenant scope. Password policy flags are not password values. Do not read passwordProfile, retrieve passwords or enumerate all users. A flag is not proof of effective policy for federated or synchronized accounts. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Confirm API and feature availability; a successful metadata read does not prove licensing or entitlement.

**References:** [Microsoft Learn — user](https://learn.microsoft.com/en-us/graph/api/resources/user?view=graph-rest-1.0), [Microsoft Learn — user-get](https://learn.microsoft.com/en-us/graph/api/user-get?view=graph-rest-1.0), [Microsoft Learn — tutorial-password-policy-overview-frequently-asked-questions](https://learn.microsoft.com/en-us/entra/identity/authentication/tutorial-password-policy-overview-frequently-asked-questions)

## ENTRA-PWD-007 — Self-Service Password Reset Policy

Review SSPR enablement, targeting, verification requirements and notifications.

```text
View Entra ID > Password reset > Properties, Registration and Notifications (where available), and existing authentication-method policy evidence. Record approved target populations, required methods and notification behavior. Do not access personal contact details or alter settings.
```

**Notes:** Manual-only. Tenant scope. SSPR policy is distinct from MFA enforcement and method registration. Do not initiate reset, registration or account recovery. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: SSPR capabilities vary by license and identity type; confirm entitlement, especially for hybrid password writeback.

**References:** [Microsoft Learn — concept-sspr-howitworks](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-sspr-howitworks), [Microsoft Learn — howto-sspr-customization](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-sspr-customization)

## ENTRA-PWD-008 — Hybrid Password Protection and Writeback Evidence

Review approved hybrid password protection and reset writeback coverage.

```text
Request existing sanitized owner evidence of password protection mode and coverage on applicable DCs, writeback enablement, reset ownership, documented failure monitoring and dependencies. Record exceptions and gaps. Do not perform password resets, synchronization or agent tests.
```

**Notes:** Manual-only. Tenant scope. Cloud policy does not prove protection on domain controllers or successful writeback. No connection to AD DS or connector servers; review those separately. No API call by TSR; use an already authorized read-only portal role or existing owner evidence. Licensing: Confirm applicable hybrid password protection and writeback licensing.

**References:** [Microsoft Learn — concept-password-ban-bad](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-password-ban-bad), [Microsoft Learn — concept-sspr-howitworks](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-sspr-howitworks), [Microsoft Learn — how-to-connect-password-hash-synchronization](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-password-hash-synchronization)
