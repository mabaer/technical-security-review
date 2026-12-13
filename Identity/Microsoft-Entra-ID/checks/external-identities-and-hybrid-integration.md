# External Identities & Hybrid Integration

[Domain script](../scripts/external-identities-and-hybrid-integration.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft Entra ID commercial cloud, Microsoft Graph v1.0, PowerShell 7 and Microsoft.Graph.Authentication SDK v2. Use a dedicated trusted process with a caller-established, authorized process-scoped delegated or app-only Graph session. Verify the approved tenant GUID independently and replace the example GUID. The script checks the SDK tenant, environment and session identity before and after Graph reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, auto-connect, consent, activate roles or install modules during collection. Use the least privileged read permissions listed per check (delegated work/school or application unless noted); delegated roles, object visibility, licensing and consent are additional prerequisites. Review the referenced API's supported roles and permissions before execution. Default runs only default checks; explicit `-CheckId` opts into named automated checks. No intentional target changes, sign-in tests, token retrieval, secrets, raw log exports or cross-tenant follow-up. Normal network traffic and service logging occur. Graph collections follow same-resource v1.0 next links with a maximum of 25 pages per check (caller may approve `-MaxPages` up to 100); a failed or incomplete collection is not treated as an empty result. SDK handles throttling and Retry-After with at most three retries per request; the caller owns timeout configuration. Errors stop the module; record remaining checks as not run. Empty results, null values, denied access, licensing and errors are not evidence of security. Manual checks require existing sanitized owner evidence or read-only portal access in the approved tenant; do not edit or save changes. Keep evidence outside the repository; record revision, UTC, approved scope, collection status and limitations. Internal IDs and configuration may be sensitive. Never enable verbose/debug HTTP tracing or record raw Graph responses. The caller must establish the session with ContextScope Process, and use an approved finite SDK client timeout. The scripts do not set or persist request context. See [Graph authentication commands](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands) and [Graph throttling guidance](https://learn.microsoft.com/en-us/graph/throttling).

Run `.\Identity\Microsoft-Entra-ID\scripts\external-identities-and-hybrid-integration.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001` for default checks. For an individual check use the invocation below.

## ENTRA-INT-001 — Guest Invitation Permission Policy

Review who is permitted to invite external identities.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\external-identities-and-hybrid-integration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-INT-001
```

**Notes:** Tenant scope. This is a tenant-level invitation setting; domain restrictions and cross-tenant policy can further constrain invitations. It does not describe existing guest access. **Graph permissions:** Policy.Read.All. Licensing: Base workforce tenant policy; verify entitlement for related external identity features.

**References:** [Microsoft Learn — authorizationpolicy-get](https://learn.microsoft.com/en-us/graph/api/authorizationpolicy-get?view=graph-rest-1.0), [Microsoft Learn — external-collaboration-settings-configure](https://learn.microsoft.com/en-us/entra/external-id/external-collaboration-settings-configure)

## ENTRA-INT-002 — Guest Directory Access Policy

Review the role template used for guest directory permissions.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\external-identities-and-hybrid-integration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-INT-002
```

**Notes:** Tenant scope. Interpret the returned template ID against the documented authorizationPolicy role definitions. This does not inventory guest accounts or resource-specific grants. **Graph permissions:** Policy.Read.All. Licensing: Base workforce tenant policy; verify entitlement for related external identity features.

**References:** [Microsoft Learn — authorizationpolicy-get](https://learn.microsoft.com/en-us/graph/api/authorizationpolicy-get?view=graph-rest-1.0), [Microsoft Learn — authorizationpolicy](https://learn.microsoft.com/en-us/graph/api/resources/authorizationpolicy?view=graph-rest-1.0), [Microsoft Learn — external-collaboration-settings-configure](https://learn.microsoft.com/en-us/entra/external-id/external-collaboration-settings-configure)

## ENTRA-INT-003 — Cross-Tenant Partner Configuration Inventory

Identify explicit partner configuration records in the local tenant.

```powershell
.\Identity\Microsoft-Entra-ID\scripts\external-identities-and-hybrid-integration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-INT-003
```

**Notes:** Opt-in. Tenant scope. Tenant IDs are sensitive relationship metadata. No partner policy details, identities or foreign-tenant requests. Absence of a partner record does not imply blocking; defaults may apply. **Graph permissions:** Policy.Read.All. Licensing: Verify licensing for the applicable cross-tenant features.

**References:** [Microsoft Learn — crosstenantaccesspolicy-list-partners](https://learn.microsoft.com/en-us/graph/api/crosstenantaccesspolicy-list-partners?view=graph-rest-1.0), [Microsoft Learn — cross-tenant-access-overview](https://learn.microsoft.com/en-us/entra/external-id/cross-tenant-access-overview)

## ENTRA-INT-004 — External Collaboration Domain Restrictions

Review invitation domain restrictions and their governance.

```text
In Entra ID > External Identities > External collaboration settings, inspect Collaboration restrictions. Record allow-all, allow-list or deny-list mode and compare the approved domain scope and exception ownership with existing policy evidence.
```

**Notes:** Manual-only. Tenant scope. Do not export domain lists or send invitations. Domain restrictions do not replace resource authorization. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — external-collaboration-settings-configure](https://learn.microsoft.com/en-us/entra/external-id/external-collaboration-settings-configure), [Microsoft Learn — allow-deny-list](https://learn.microsoft.com/en-us/entra/external-id/allow-deny-list)

## ENTRA-INT-005 — Default Cross-Tenant Access Settings

Review the baseline inbound and outbound collaboration settings.

```text
In Entra ID > External Identities > Cross-tenant access settings > Default settings, inspect B2B collaboration and B2B direct connect in both directions. Compare user/group and application coverage with the approved baseline; record summarized policy modes and unresolved scope.
```

**Notes:** Manual-only. Tenant scope. Defaults apply where organization-specific settings do not override them. No external tenant access or sign-in tests. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — cross-tenant-access-overview](https://learn.microsoft.com/en-us/entra/external-id/cross-tenant-access-overview), [Microsoft Learn — cross-tenant-access-settings-b2b-collaboration](https://learn.microsoft.com/en-us/entra/external-id/cross-tenant-access-settings-b2b-collaboration)

## ENTRA-INT-006 — Partner Overrides and External Claim Trust

Review approved organization-specific policies and trust settings.

```text
In Cross-tenant access settings > Organizational settings, open only approved partner configurations. Review inherited versus explicit inbound/outbound settings, MFA trust, compliant device trust, hybrid joined device trust and automatic redemption where applicable. Compare against ENTRA-ACL-004 and the default settings.
```

**Notes:** Manual-only. Tenant scope. Record summarized approved exceptions, not external identities or detailed group lists. Trust settings do not establish that a specific sign-in satisfied a policy. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — cross-tenant-access-overview](https://learn.microsoft.com/en-us/entra/external-id/cross-tenant-access-overview), [Microsoft Learn — cross-tenant-access-settings-b2b-collaboration](https://learn.microsoft.com/en-us/entra/external-id/cross-tenant-access-settings-b2b-collaboration)

## ENTRA-INT-007 — Cross-Tenant Synchronization Governance

Review local configuration and approval of cross-tenant provisioning.

```text
Use existing owner evidence for each approved synchronization relationship: direction, source and target tenant boundaries, scoped populations, mapping and deprovisioning policy, automatic redemption, accidental-deletion protection where applicable and recent job health. Compare the local organization settings with the approved relationship.
```

**Notes:** Manual-only. Tenant scope. Do not enter the partner tenant, launch provisioning, restart jobs or retrieve attribute mappings containing personal data. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — cross-tenant-synchronization-overview](https://learn.microsoft.com/en-us/entra/identity/multi-tenant-organizations/cross-tenant-synchronization-overview), [Microsoft Learn — cross-tenant-synchronization-configure](https://learn.microsoft.com/en-us/entra/identity/multi-tenant-organizations/cross-tenant-synchronization-configure)

## ENTRA-INT-008 — Hybrid Directory Synchronization Security

Review the cloud-side and owner-reported security of Connect Sync or Cloud Sync.

```text
Correlate ENTRA-SYS-005 with approved hybrid owner evidence for sync technology, connector or agent version, privileged service identities, synchronization scope, staging/failover, matching and deletion safeguards, and service health. Compare current hardening and update requirements with owner evidence.
```

**Notes:** Manual-only. Tenant scope. No connector host access, credential extraction, sync execution or modification. Cross-reference the Active Directory platform for on-premises controls. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — harden-update-ad-fs-pingfederate](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/harden-update-ad-fs-pingfederate), [Microsoft Learn — security-updates-pks](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/security-updates-pks)

## ENTRA-INT-009 — Federation and External Identity Provider Trust

Review trust governance for federated domains and external providers.

```text
Correlate ENTRA-SYS-003 with approved federation/provider evidence: issuer and audience boundaries, signing certificate lifecycle, authentication and MFA claim handling, administrative ownership and emergency fallback. Review local External Identities provider configuration only in read-only mode.
```

**Notes:** Manual-only. Tenant scope. Do not retrieve signing keys, tokens, full federation metadata, or contact provider endpoints. Separate configuration from existing authentication outcomes. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — external-collaboration-settings-configure](https://learn.microsoft.com/en-us/entra/external-id/external-collaboration-settings-configure), [Microsoft Learn — harden-update-ad-fs-pingfederate](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/harden-update-ad-fs-pingfederate), [Microsoft Learn — cross-tenant-access-overview](https://learn.microsoft.com/en-us/entra/external-id/cross-tenant-access-overview)
