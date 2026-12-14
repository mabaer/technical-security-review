# Microsoft Entra ID Security Review

Configuration evidence collection for authorized workforce tenant reviews. This collection covers Microsoft Entra ID in the commercial cloud using Microsoft Graph v1.0, PowerShell 7 and Microsoft.Graph.Authentication SDK v2, plus read-only portal or existing owner evidence. Native validation is pending; see [VALIDATION.md](VALIDATION.md).

## Check inventory

| Domain | ID prefix | Default | Opt-in | Manual-only | Total |
| --- | --- | ---: | ---: | ---: | ---: |
| [System Information](checks/system-information.md) | SYS | 3 | 2 | 1 | 6 |
| [Security Configuration](checks/security-configuration.md) | CFG | 3 | 0 | 2 | 5 |
| [Authentication](checks/authentication.md) | AUTH | 3 | 1 | 5 | 9 |
| [Password Policy](checks/password-policy.md) | PWD | 0 | 1 | 7 | 8 |
| [Account and Group Management](checks/account-and-group-management.md) | ACC | 0 | 2 | 7 | 9 |
| [Privilege Management and PIM](checks/privilege-management-and-pim.md) | PRV | 0 | 4 | 5 | 9 |
| [Conditional Access](checks/conditional-access.md) | ACL | 1 | 1 | 7 | 9 |
| [Applications and Workload Identities](checks/applications-and-workload-identities.md) | APP | 1 | 2 | 6 | 9 |
| [External Identities & Hybrid Integration](checks/external-identities-and-hybrid-integration.md) | INT | 2 | 1 | 6 | 9 |
| [Logging & Auditing](checks/logging-and-auditing.md) | LOG | 0 | 0 | 8 | 8 |
| [Identity Protection](checks/identity-protection.md) | PRO | 0 | 0 | 8 | 8 |
| [Identity Governance](checks/identity-governance.md) | GOV | 0 | 3 | 6 | 9 |
| **Total** | | **13** | **17** | **68** | **98** |

## Scope and prerequisites

- **Tenant:** One independently approved workforce tenant GUID. No switching directories, external-tenant queries, Azure subscription traversal or workload administration. Partner tenant IDs are local configuration metadata, not permission to contact those tenants.
- **Connection:** Existing Graph SDK session metadata. A matching context is not verification of token claims or effective privileges. Use a dedicated, trusted PowerShell process with no concurrent changes to the session.
- **Directory object:** Manual review of specifically approved users, groups, apps and assignments; do not broaden to related resources without approval.
- **Hybrid/workload boundaries:** AD DS, synchronization hosts, Azure resource RBAC, Intune, Microsoft 365 workload configuration and external identity providers need separate scope and evidence. See [Active Directory](../Active-Directory/README.md).
- Load exactly one Microsoft.Graph.Authentication v2 module and establish an authorized delegated work/school or app-only session with `ContextScope Process` in the Global environment before running automated checks. The scripts do not install modules, authenticate explicitly, grant consent, activate roles or change request context. SDK token refresh and supporting service traffic may occur.
- Review per-check permissions, supported roles, consent and licensing. Default is a selection classification, not a promise of universal access or negligible cost. Do not grant broader permissions merely to run the collector. Split collections according to approved permissions; manual review is appropriate when least-privilege automation is unavailable.
- Verify a finite, approved SDK client timeout and `MaxRetry` between 0 and 3 using `Get-MgRequestContext`. The SDK owns retries; TSR does not add retries or alter the context. See [authentication commands](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands), [request context](https://learn.microsoft.com/en-us/powershell/module/microsoft.graph.authentication/get-mgrequestcontext) and [throttling](https://learn.microsoft.com/en-us/graph/throttling).

## Collection

Run from the repository root in an approved local PowerShell 7 process. Review the scripts before use. Replace the illustrative GUID with the independently verified tenant ID. Do not run example commands against a real tenant without authorization.

```powershell
# Local inventory only; no Graph module or session required
.\Identity\Microsoft-Entra-ID\collect-all.ps1 -List

# Default checks (requires an existing authorized Graph session)
.\Identity\Microsoft-Entra-ID\collect-all.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001

# Explicit selection replaces the default set; opt-ins require approval
.\Identity\Microsoft-Entra-ID\collect-all.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId ENTRA-SYS-002,ENTRA-SYS-003 -MaxPages 10
```

Individual domain scripts remain independently usable as documented in the check files. Domains without default automation require explicit automated IDs; logging and identity protection are entirely manual. The collector reads fixed local script metadata, parses local PowerShell files and validates the whole requested selection before dispatch. It invokes existing scripts once per selected check, in inventory order; duplicate IDs are deduplicated. It pins the session context across the run and each domain script performs its own context checks. No extra Graph requests are made for discovery. Do not modify local scripts during execution.

Graph requests are GET-only, use explicit evidence fields and follow same-resource v1.0 continuation URLs. The page cap is 25 per paged check by default (1–100 configurable). A page cap, repeated link, duplicate or missing resource identity, or failure discards that check's incomplete inventory. Identity validation uses the appropriate resource key across all pages; it does not guarantee an atomic snapshot. See [Graph paging](https://learn.microsoft.com/en-us/graph/paging). SDK retries and server-side behavior remain runtime-validation items. Broad reads and high page limits require separate approval and consideration of service limits.

### Evidence output

The collector emits PowerShell objects with `CheckId`, `Title`, `Mode`, `Scope`, `CollectionStatus`, `CollectedAtUtc`, `ExpectedTenantId`, `Environment`, `EvidenceCount`, `Evidence` and `Diagnostic`. No automatic file writes. Capture output securely if required; do not use console transcripts or HTTP debug tracing to collect raw responses. A terminating error follows an aborted run; preserve already emitted rows if using a streaming pipeline.

| Status | Meaning |
| --- | --- |
| collected | Selected metadata returned and passed structural checks; not proof of effectiveness or complete visibility |
| partial | Empty visible collection or top-level null evidence values; interpret per check |
| error | Request, context or result validation failed; current evidence discarded |
| not_run | A preceding selected check aborted; no request attempted |

Invalid selection or initial session failure terminates before dispatch, without evidence rows. A failed dispatched check stops all later checks; previously emitted evidence remains available. Errors are intentionally sanitized; permission, licensing, throttling and unsupported features require separate interpretation. The helper does not infer a compliance verdict or distinguish every root cause.

## Suggested review order and interpretation

Start with tenant identity and license applicability; establish security defaults and authentication/password policy. Correlate accounts/groups, active and eligible directory roles, Conditional Access policy state and app consent separately. Finish with external identity boundaries, log coverage, risk policy and lifecycle governance. Treat registration as distinct from enforcement, report-only as distinct from enabled policy, role schedules as distinct from actual effective access, and requested permissions as distinct from granted permissions. Correlate policies with existing sanitized operational evidence, not fresh sign-in tests. Do not export credentials, tokens, private keys, individual risk records, raw logs, review decisions or customer content.

Record repository revision, UTC, tenant scope, selected IDs, SDK version, authorized permission model and limitations. Keep evidence and local diagnostics outside the repository. Empty, denied, incomplete, unlicensed or unsupported results do not prove absence, security or compliance. See [design principles](../../docs/DESIGN_PRINCIPLES.md).

## Regression tests

Run the [offline harness](test-collector.ps1) from the repository root: `.\Identity\Microsoft-Entra-ID\test-collector.ps1`. Harness supplied; native PowerShell execution remains pending for the release baseline. See [VALIDATION.md](VALIDATION.md) for the recorded scope and limitations.
