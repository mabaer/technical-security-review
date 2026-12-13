# Security Configuration

[Domain script](../scripts/security-configuration.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft 365 commercial cloud; automated checks in this domain use Exchange Online REST PowerShell (ExchangeOnlineManagement v3, PowerShell 7 version supported by the installed module). Use a dedicated trusted process with exactly one caller-established, authorized, unprefixed Exchange Online connection to the approved tenant; no delegated partner, Security & Compliance, remote PowerShell or other Exchange sessions. Verify the approved tenant GUID independently and replace the example GUID. The script checks connection tenant, endpoint, state and identity and binds imported commands to the session module before reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, connect, consent, activate roles or install modules during collection. Use least-privileged Exchange RBAC entries for each named cmdlet; View-Only Configuration / View-Only Organization Management are candidates, not a guarantee of cmdlet availability. Confirm roles, scopes and licensing with the owner using Microsoft's feature permissions and cmdlet permission guidance. Default runs only default checks; explicit `-CheckId` selects named automated checks, including approved opt-in checks. No intended target changes, message access, recipient enumeration, secrets, active tests or external follow-up. Exchange SDK handles service pagination and retries; no custom retries or completeness guarantee. Where supported, ResultSize is capped at 1000; a returned count of 1000 or more or a service warning aborts the check without releasing its rows. Policy inventories may require multiple management requests; use only approved scope, review protected local diagnostics and stop if collection exceeds the agreed time/resource budget. Commands retrieve configuration objects in process and emit selected metadata only; do not enable HTTP/debug tracing or record raw objects. Empty output, null values, denied access, warnings and unsupported features are not evidence of security. Manual checks require existing sanitized owner evidence or authorized read-only portal inspection; do not edit or save. Record UTC, repo revision, tenant, workload, scope, status and limitations; protect evidence outside the repository. See [connection metadata](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-connectioninformation), [Exchange feature permissions](https://learn.microsoft.com/en-us/exchange/permissions-exo/feature-permissions) and [cmdlet permission guidance](https://learn.microsoft.com/en-us/powershell/exchange/find-exchange-cmdlet-permissions).

Run `.\Cloud\Microsoft-365\scripts\security-configuration.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001` for default checks. For an individual check use the invocation below.

## M365-CFG-001 — Exchange Modern Authentication Setting

Inspect the organization setting governing modern authentication for supported Outlook clients.

```powershell
.\Cloud\Microsoft-365\scripts\security-configuration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-CFG-001
```

**Notes:** Tenant scope. This flag does not describe all clients, MFA, Conditional Access or service-side retirement of Basic authentication. Correlate with Entra authentication evidence. **Permissions:** Exchange read RBAC entry for `Get-OrganizationConfig`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — enable-or-disable-modern-authentication-in-exchange-online](https://learn.microsoft.com/en-us/exchange/clients-and-mobile-in-exchange-online/enable-or-disable-modern-authentication-in-exchange-online)

## M365-CFG-002 — Default Exchange Authentication Policy Assignment

Identify the organization-level default authentication policy reference.

```powershell
.\Cloud\Microsoft-365\scripts\security-configuration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-CFG-002
```

**Notes:** Tenant scope. Null can mean no default assignment; confirm with existing owner evidence and review per-user overrides. The reference does not establish effective authentication or availability of retired protocols. **Permissions:** Exchange read RBAC entry for `Get-OrganizationConfig`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — set-organizationconfig](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/set-organizationconfig), [Microsoft Learn — disable-basic-authentication-in-exchange-online](https://learn.microsoft.com/en-us/exchange/clients-and-mobile-in-exchange-online/disable-basic-authentication-in-exchange-online)

## M365-CFG-003 — Exchange Authentication Policy and Exception Evidence

Review configured client protocol restrictions and approved policy exceptions.

```text
1. Request existing Exchange authentication policy configuration and approved user exception summaries.
2. Review the default assignment and relevant AllowBasicAuth settings with current service-side protocol support.
3. Correlate with Entra Conditional Access and approved client authentication evidence.
```

**Notes:** Manual-only. Tenant scope. Use an Exchange read role with Get-AuthenticationPolicy and relevant recipient read permissions, or owner evidence. Do not run authentication attempts; historical policy flags are not proof that Basic authentication remains available.

**References:** [Microsoft Learn — disable-basic-authentication-in-exchange-online](https://learn.microsoft.com/en-us/exchange/clients-and-mobile-in-exchange-online/disable-basic-authentication-in-exchange-online), [Microsoft Learn — deprecation-of-basic-authentication-exchange-online](https://learn.microsoft.com/en-us/exchange/clients-and-mobile-in-exchange-online/deprecation-of-basic-authentication-exchange-online)

## M365-CFG-004 — Integrated App Deployment Governance

Review tenant-level Office add-in and integrated app deployment controls.

```text
1. In the approved Microsoft 365 admin center, view Settings > Integrated apps where available.
2. Review existing deployment approval, assigned population and owner evidence for approved add-ins.
3. Compare application consent and identity controls with the Entra APP domain.
```

**Notes:** Manual-only. Tenant scope. Use existing sanitized owner evidence if the view requires write-capable administration. No add-in installation, deployment, consent or opening third-party application links.

**References:** [Microsoft Learn — test-and-deploy-microsoft-365-apps](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/test-and-deploy-microsoft-365-apps)

## M365-CFG-005 — Workload Configuration Baseline and Exceptions

Review the configuration baseline and ownership process for each included workload.

```text
1. Obtain existing approved baselines and exception records for Exchange, Defender, SharePoint, Teams and Purview.
2. Compare the approved baseline revision, affected workload and exception review dates with collected configuration.
3. Record missing or stale evidence without assigning a compliance verdict.
```

**Notes:** Manual-only. Tenant scope. Owner evidence only. Microsoft recommendations are contextual; do not activate preset policies or export entire tenant settings.

**References:** [Microsoft Learn — recommended-settings-for-eop-and-office365](https://learn.microsoft.com/en-us/defender-office-365/recommended-settings-for-eop-and-office365), [Microsoft Learn — admin-center-overview](https://learn.microsoft.com/en-us/microsoft-365/admin/admin-overview/admin-center-overview)
