# System Information

[Domain script](../scripts/system-information.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft 365 commercial cloud; automated checks in this domain use Exchange Online REST PowerShell (ExchangeOnlineManagement v3, PowerShell 7 version supported by the installed module). Use a dedicated trusted process with exactly one caller-established, authorized, unprefixed Exchange Online connection to the approved tenant; no delegated partner, Security & Compliance, remote PowerShell or other Exchange sessions. Verify the approved tenant GUID independently and replace the example GUID. The script checks connection tenant, endpoint, state and identity and binds imported commands to the session module before reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, connect, consent, activate roles or install modules during collection. Use least-privileged Exchange RBAC entries for each named cmdlet; View-Only Configuration / View-Only Organization Management are candidates, not a guarantee of cmdlet availability. Confirm roles, scopes and licensing with the owner using Microsoft's feature permissions and cmdlet permission guidance. Default runs only default checks; explicit `-CheckId` selects named automated checks, including approved opt-in checks. No intended target changes, message access, recipient enumeration, secrets, active tests or external follow-up. Exchange SDK handles service pagination and retries; no custom retries or completeness guarantee. Where supported, ResultSize is capped at 1000; a returned count of 1000 or more or a service warning aborts the check without releasing its rows. Policy inventories may require multiple management requests; use only approved scope, review protected local diagnostics and stop if collection exceeds the agreed time/resource budget. Commands retrieve configuration objects in process and emit selected metadata only; do not enable HTTP/debug tracing or record raw objects. Empty output, null values, denied access, warnings and unsupported features are not evidence of security. Manual checks require existing sanitized owner evidence or authorized read-only portal inspection; do not edit or save. Record UTC, repo revision, tenant, workload, scope, status and limitations; protect evidence outside the repository. See [connection metadata](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-connectioninformation), [Exchange feature permissions](https://learn.microsoft.com/en-us/exchange/permissions-exo/feature-permissions) and [cmdlet permission guidance](https://learn.microsoft.com/en-us/powershell/exchange/find-exchange-cmdlet-permissions).

Run `.\Cloud\Microsoft-365\scripts\system-information.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001` for default checks. For an individual check use the invocation below.

## M365-SYS-001 — Current Exchange Online Session Context

Identify the current Exchange Online administrative connection and tenant.

```powershell
.\Cloud\Microsoft-365\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-SYS-001
```

**Notes:** Connection scope. Connection scope; the context is SDK-reported metadata, not independent token validation. No UPN, application ID, token expiry or credential material is emitted. A separate verified tenant GUID is required. **Permissions:** Existing authorized Exchange session; no additional resource cmdlet. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — get-connectioninformation](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-connectioninformation)

## M365-SYS-002 — Accepted Mail Domain Inventory

Identify the mail namespaces configured in Exchange Online.

```powershell
.\Cloud\Microsoft-365\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-SYS-002
```

**Notes:** Opt-in. Tenant scope. Domain names and routing types can be sensitive. This is not a DNS verification or Entra domain inventory; internal relay domains require approved routing evidence. **Permissions:** Exchange read RBAC entry for `Get-AcceptedDomain`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — get-accepteddomain](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-accepteddomain)

## M365-SYS-003 — Tenant and Workload Identity Correlation

Confirm that the approved Microsoft 365 tenant and each assessed workload belong to the same organizational boundary.

```text
1. In the approved Microsoft 365 admin center, view the organization identity and subscribed workloads.
2. Compare the independently approved tenant GUID with existing Entra organization evidence (ENTRA-SYS-002).
3. Record the approved Exchange, SharePoint/OneDrive, Teams and Purview tenant boundaries and excluded workloads.
```

**Notes:** Manual-only. Tenant scope. Use a tenant-scoped read-only admin role or existing owner evidence. Do not follow partner or other tenant links. Display names and domain names alone do not prove tenant identity.

**References:** [Microsoft Learn — admin-center-overview](https://learn.microsoft.com/en-us/microsoft-365/admin/admin-overview/admin-center-overview), [Microsoft Learn — organization-get](https://learn.microsoft.com/en-us/graph/api/organization-get?view=graph-rest-1.0)

## M365-SYS-004 — License and Workload Applicability

Establish which security features are available in the approved tenant.

```text
1. Use existing billing/licensing evidence or the read-only Billing > Your products view in the Microsoft 365 admin center.
2. Record applicable service plans for Exchange Online, Defender for Office 365, SharePoint, Teams and Purview.
3. Correlate with existing ENTRA-SYS-004 evidence; request aggregate entitlement evidence for relevant user populations.
```

**Notes:** Manual-only. Tenant scope. Billing Reader or authorized owner evidence. SKU ownership is not evidence that every user is licensed or a control is enabled. No individual license inventory.

**References:** [Microsoft Learn — subscriptions-and-licenses](https://learn.microsoft.com/en-us/microsoft-365/commerce/licenses/subscriptions-and-licenses), [Microsoft Learn — mdo-deployment-guide](https://learn.microsoft.com/en-us/defender-office-365/mdo-deployment-guide)

## M365-SYS-005 — Deployment and Service Health Context

Identify hybrid routing, third-party gateways and known service limitations that affect interpretation.

```text
1. Obtain the approved workload and mail-flow architecture diagram and existing service health summary.
2. Record hybrid dependencies, authorized external gateways and relevant service incidents.
3. Identify owner and scope for each dependency without connecting to it.
```

**Notes:** Manual-only. Tenant scope. Use existing owner evidence or read-only Service health access. No external service queries, troubleshooting tests or new tenant connections.

**References:** [Microsoft Learn — view-service-health](https://learn.microsoft.com/en-us/microsoft-365/enterprise/view-service-health), [Microsoft Learn — use-connectors-to-configure-mail-flow](https://learn.microsoft.com/en-us/exchange/mail-flow-best-practices/use-connectors-to-configure-mail-flow)
