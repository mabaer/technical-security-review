# Microsoft 365 Security Review

Configuration evidence collection for authorized commercial-cloud Microsoft 365 reviews. Automated collection covers Exchange Online and supported email protection and audit settings using PowerShell 7 and ExchangeOnlineManagement v3. Other workloads use manual display procedures and existing owner evidence. Native validation is pending; see [VALIDATION.md](VALIDATION.md).

## Check inventory

| Domain | ID prefix | Default | Opt-in | Manual-only | Total |
| --- | --- | ---: | ---: | ---: | ---: |
| [System Information](checks/system-information.md) | SYS | 1 | 1 | 3 | 5 |
| [Security Configuration](checks/security-configuration.md) | CFG | 2 | 0 | 3 | 5 |
| [Exchange Online](checks/exchange-online.md) | EXO | 2 | 2 | 6 | 10 |
| [Email and Threat Protection](checks/email-and-threat-protection.md) | PRO | 0 | 6 | 6 | 12 |
| [SharePoint Online](checks/sharepoint-online.md) | SPO | 0 | 0 | 9 | 9 |
| [OneDrive for Business](checks/onedrive-for-business.md) | ODB | 0 | 0 | 8 | 8 |
| [Microsoft Teams](checks/microsoft-teams.md) | TMS | 0 | 0 | 10 | 10 |
| [Privilege Management](checks/privilege-management.md) | PRV | 0 | 2 | 7 | 9 |
| [Data Protection and DLP](checks/data-protection-and-dlp.md) | DAT | 0 | 0 | 9 | 9 |
| [Logging and Auditing](checks/logging-and-auditing.md) | LOG | 1 | 0 | 7 | 8 |
| [Encryption and Information Protection](checks/encryption-and-information-protection.md) | ENC | 0 | 0 | 9 | 9 |
| [Data Lifecycle and Governance](checks/data-lifecycle-and-governance.md) | GOV | 0 | 0 | 9 | 9 |
| **Total** | | **6** | **11** | **86** | **103** |

## Scope and prerequisites

- **Tenant:** One independently approved tenant GUID. **Connection:** Existing Exchange Online REST session. **Workload/resource:** Explicitly authorized workload and selected resource for manual reviews; no implicit expansion to other tenants, sites, mailboxes or users.
- Use a dedicated, trusted PowerShell 7 process supported by the installed ExchangeOnlineManagement v3 version. Load exactly one v3 module and establish exactly one authorized, unprefixed commercial Exchange Online REST session before automated collection. No Security & Compliance, remote PowerShell or delegated partner sessions. Do not change sessions concurrently. The guard validates SDK-reported tenant, connection identity, endpoint, state and command-module association; it is not independent token validation. See [connection information](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-connectioninformation) and [module guidance](https://learn.microsoft.com/en-us/powershell/exchange/exchange-online-powershell-v2).
- Confirm cmdlet availability, least-privilege Exchange RBAC entries, scopes and feature-specific licenses with the owner. See [feature permissions](https://learn.microsoft.com/en-us/exchange/permissions-exo/feature-permissions). Do not grant roles, broaden scope or activate privileges merely to run a check. Default describes selection, not universal availability.
- SharePoint, OneDrive, Teams and Purview-specific checks remain manual-only because reliable automated session binding for those workloads has not been established. Independently confirm workload tenant and resource identity before read-only portal inspection. Use existing sanitized owner evidence when safe display access is unavailable.
- Identity policy, Conditional Access and PIM belong to [Microsoft Entra ID](../../Identity/Microsoft-Entra-ID/README.md); on-premises identity belongs to [Active Directory](../../Identity/Active-Directory/README.md). Azure resource administration and Intune are outside this collection.

## Collection

Run from the repository root in an approved local PowerShell 7 process. Inspect scripts first and replace the illustrative GUID with the independently approved tenant ID.

```powershell
# Offline automated inventory; no Exchange module or session required
.\Cloud\Microsoft-365\collect-all.ps1 -List

# Default checks in the existing authorized Exchange session
.\Cloud\Microsoft-365\collect-all.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001

# Explicit selection replaces the default set; opt-ins require approval
.\Cloud\Microsoft-365\collect-all.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-SYS-001,M365-PRO-001
```

Individual domain scripts remain independently usable. The collector parses six fixed local domain scripts and the shared guard, discovers automated metadata without running scripts, validates the complete selection before dispatch and invokes one check at a time in inventory order. Duplicate IDs are deduplicated. It pins the Exchange session across the run and each module revalidates its own context. No automatic login, module installation, consent, additional workload connection or privilege activation. SDK token refresh and supporting service traffic may occur. Do not edit local files during execution.

The Exchange SDK owns pagination and retries. Where supported, ResultSize is capped at 1000; a count of 1000 or more or service warnings abort the check. This is not a universal request or time bound, nor a completeness guarantee. Review operational limits and permissions before collection. No raw objects, recipient inventories, messages, files, chats or secrets are emitted. Never enable HTTP/debug tracing or record raw objects. Use manual scoped evidence where automated visibility is insufficient.

### Evidence output

PowerShell objects contain `CheckId`, `Title`, `Mode`, `Scope`, `Workload`, `CollectionStatus`, `CollectedAtUtc`, `ExpectedTenantId`, `EvidenceCount`, `Evidence` and `Diagnostic`. No automatic file writes. Capture output securely; preserve already emitted rows using a streaming pipeline if a terminating error occurs.

| Status | Meaning |
| --- | --- |
| collected | Selected metadata returned and passed structural checks; not proof of effective policy or complete visibility |
| partial | Empty visible collection or top-level null evidence values; interpret per check |
| error | Request, context or result validation failed; current evidence discarded |
| not_run | An earlier selected check aborted; no request attempted |

Invalid selection or initial session failure terminates before dispatch. A failed dispatched check stops all later checks and reports remaining selected IDs as not run. Errors are sanitized; review protected local diagnostics for the actual cause.

## Suggested review order and interpretation

Establish tenant/workload identity and licensing first. Review Exchange configuration and threat policies, then sharing and collaboration, workload privileges, DLP, auditing, encryption and retention. Distinguish tenant defaults, resource overrides, effective assignments, and policy precedence. Simulation, reporting and active enforcement are different states. A container label is not proof of content encryption; retention and holds are not backups. Correlate with existing operational evidence rather than sending test messages, opening files, generating events or modifying policies.

Record UTC, repository revision, tenant and workload scope, selected IDs, module version, permissions, licensing and limitations. Protect evidence outside the repository. Empty, denied, incomplete, unlicensed or unsupported results do not prove absence, security or compliance. See [design principles](../../docs/DESIGN_PRINCIPLES.md).
