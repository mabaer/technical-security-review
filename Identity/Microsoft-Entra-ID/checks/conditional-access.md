# Conditional Access

[Domain script](../scripts/conditional-access.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft Entra ID commercial cloud, Microsoft Graph v1.0, PowerShell 7 and Microsoft.Graph.Authentication SDK v2. Use a dedicated trusted process with a caller-established, authorized process-scoped delegated or app-only Graph session. Verify the approved tenant GUID independently and replace the example GUID. The script checks the SDK tenant, environment and session identity before and after Graph reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, auto-connect, consent, activate roles or install modules during collection. Use the least privileged read permissions listed per check (delegated work/school or application unless noted); delegated roles, object visibility, licensing and consent are additional prerequisites. Review the referenced API's supported roles and permissions before execution. Default runs only default checks; explicit `-CheckId` opts into named automated checks. No intentional target changes, sign-in tests, token retrieval, secrets, raw log exports or cross-tenant follow-up. Normal network traffic and service logging occur. Graph collections follow same-resource v1.0 next links with a maximum of 25 pages per check (caller may approve `-MaxPages` up to 100); a failed or incomplete collection is not treated as an empty result. SDK handles throttling and Retry-After with at most three retries per request; the caller owns timeout configuration. Errors stop the module; record remaining checks as not run. Empty results, null values, denied access, licensing and errors are not evidence of security. Manual checks require existing sanitized owner evidence or read-only portal access in the approved tenant; do not edit or save changes. Keep evidence outside the repository; record revision, UTC, approved scope, collection status and limitations. Internal IDs and configuration may be sensitive. Never enable verbose/debug HTTP tracing or record raw Graph responses. The caller must establish the session with ContextScope Process, and use an approved finite SDK client timeout. The scripts do not set or persist request context. See [Graph authentication commands](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands) and [Graph throttling guidance](https://learn.microsoft.com/en-us/graph/throttling).

Run `.\Identity\Microsoft-Entra-ID\scripts\conditional-access.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001` for default checks. For an individual check use the invocation below.

## ENTRA-ACL-001 — Conditional Access Policy State Inventory

Review visible policy identifiers and enforcement states.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\conditional-access.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-ACL-001
```

**Notes:** Tenant scope. No conditions, exclusions, policy names or identities returned. Report-only and disabled policies are not enforcement. Correlate with ENTRA-AUTH-001; policy presence or count is not evidence of coverage. **Graph permissions:** Policy.Read.All. Licensing: Conditional Access generally requires Entra ID P1; risk-based features require P2.

**References:** [Microsoft Learn — conditionalaccessroot-list-policies](https://learn.microsoft.com/en-us/graph/api/conditionalaccessroot-list-policies?view=graph-rest-1.0)

## ENTRA-ACL-002 — Named Location Metadata

Review named location identifiers and names.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\conditional-access.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-ACL-002
```

**Notes:** Opt-in. Tenant scope. Location names may expose network design. No IP ranges, countries, user locations or trust flags requested; inspect actual definitions manually. If endpoint rejects field selection, stop rather than request a broad response. **Graph permissions:** Policy.Read.All. Licensing: Conditional Access generally requires Entra ID P1.

**References:** [Microsoft Learn — conditionalaccessroot-list-namedlocations](https://learn.microsoft.com/en-us/graph/api/conditionalaccessroot-list-namedlocations?view=graph-rest-1.0)

## ENTRA-ACL-003 — Authentication Strength Definitions

Review built-in and custom strength definitions and their allowed method combinations.

```text
In Entra ID > Conditional Access > Authentication strengths, inspect approved strength definitions, method combinations and applicable restrictions. Compare the selected strength in each reviewed policy with the authentication policy evidence in ENTRA-AUTH-006.
```

**Notes:** Manual-only. Tenant scope. Do not retrieve individual authentication method registrations or test sign-ins. Definition existence is not application to users. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Conditional Access generally requires Entra ID P1.

**References:** [Microsoft Learn — authenticationstrengthroot-list-policies](https://learn.microsoft.com/en-us/graph/api/authenticationstrengthroot-list-policies?view=graph-rest-1.0), [Microsoft Learn — policy-all-users-mfa-strength](https://learn.microsoft.com/en-us/entra/identity/conditional-access/policy-all-users-mfa-strength)

## ENTRA-ACL-004 — Conditional Access Targeting and Grant Controls

Review policy coverage and grant control logic.

```text
In Entra ID > Conditional Access > Policies, open approved policies without editing. Review included users, groups, roles, external identities, target resources, conditions and grant controls, including AND/OR logic. Compare baseline coverage with policy requirements and identify unresolved scope.
```

**Notes:** Manual-only. Tenant scope. Record only approved policy IDs and summarized coverage. Multiple policies can apply; do not infer effective enforcement from a single policy. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Conditional Access generally requires Entra ID P1.

**References:** [Microsoft Learn — plan-conditional-access](https://learn.microsoft.com/en-us/entra/identity/conditional-access/plan-conditional-access)

## ENTRA-ACL-005 — Conditional Access Exclusions and Emergency Access

Review policy exclusions and exceptional bypass governance.

```text
Inspect existing exclusions for approved Conditional Access policies, including groups, accounts and resources. Compare exclusion purpose, owner, expiry and compensating controls to authorized exception evidence; correlate emergency access governance with ENTRA-PRV-008.
```

**Notes:** Manual-only. Tenant scope. Do not export exclusion membership lists or attempt to bypass controls. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Conditional Access generally requires Entra ID P1.

**References:** [Microsoft Learn — plan-conditional-access](https://learn.microsoft.com/en-us/entra/identity/conditional-access/plan-conditional-access), [Microsoft Learn — security-emergency-access](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/security-emergency-access)

## ENTRA-ACL-006 — Legacy Authentication and Device Conditions

Review restrictions for legacy client applications and device-dependent access.

```text
Review approved policies for client app conditions, device platforms, device filters and compliant or joined device grant controls. Check relevant resource and population coverage against existing baseline evidence.
```

**Notes:** Manual-only. Tenant scope. Do not test legacy protocols or assess Intune configuration here. A device requirement is not proof of actual compliance. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Conditional Access generally requires Entra ID P1; device compliance may require additional entitlements.

**References:** [Microsoft Learn — plan-conditional-access](https://learn.microsoft.com/en-us/entra/identity/conditional-access/plan-conditional-access)

## ENTRA-ACL-007 — Named Location Trust and Network Conditions

Review the meaning of approved named locations and location-based policy conditions.

```text
Open selected named locations in Conditional Access and review their type, trusted status where applicable, definition ownership and change approval. Correlate the locations with existing network-owner evidence and approved policy targeting.
```

**Notes:** Manual-only. Tenant scope. Do not export raw IP ranges, geolocation lists or test network paths. Named location trust is not proof of a trusted endpoint. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Conditional Access generally requires Entra ID P1.

**References:** [Microsoft Learn — conditionalaccessroot-list-namedlocations](https://learn.microsoft.com/en-us/graph/api/conditionalaccessroot-list-namedlocations?view=graph-rest-1.0), [Microsoft Learn — plan-conditional-access](https://learn.microsoft.com/en-us/entra/identity/conditional-access/plan-conditional-access)

## ENTRA-ACL-008 — Conditional Access Session Controls

Review session persistence, reauthentication and related session safeguards.

```text
For approved policies, inspect Session controls, including sign-in frequency, persistent browser session and applicable continuous access evaluation or app-control settings. Correlate with resource capabilities and existing exceptions.
```

**Notes:** Manual-only. Tenant scope. Do not acquire or revoke tokens, change settings or force a session refresh. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Conditional Access P1 and additional workload-specific entitlements as applicable.

**References:** [Microsoft Learn — concept-conditional-access-session](https://learn.microsoft.com/en-us/entra/identity/conditional-access/concept-conditional-access-session)

## ENTRA-ACL-009 — Existing Conditional Access Evaluation Evidence

Review actual or report-only policy evaluation without initiating tests.

```text
Obtain existing sanitized sign-in or Conditional Access reporting evidence for approved scenarios and time range. Compare policy ID, evaluation result, enforcement state and applicable controls with the reviewed configuration. Record missing data and report-only versus enforced outcomes.
```

**Notes:** Manual-only. Tenant scope. No raw log export, What If execution or synthetic sign-in. Existing observations do not prove universal coverage. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Conditional Access P1; reporting dependencies and retention vary.

**References:** [Microsoft Learn — concept-conditional-access-report-only](https://learn.microsoft.com/en-us/entra/identity/conditional-access/concept-conditional-access-report-only), [Microsoft Learn — howto-conditional-access-insights-reporting](https://learn.microsoft.com/en-us/entra/identity/conditional-access/howto-conditional-access-insights-reporting)
