# Security Configuration

[Domain script](../scripts/security-configuration.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft commercial cloud; supported PowerShell 7 and Az.Accounts loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant, subscription and Sentinel Log Analytics workspace. Independently verify the GUIDs and full ARM workspace resource ID (replace the examples). The helper requires AzureCloud and the commercial ARM endpoint, verifies active tenant/subscription/account context before and after each read, and checks the returned resource ID and type against the approved workspace. This is SDK context and resource identity validation, not independent token validation. Do not switch context, auto-login, consent, activate roles, install modules or use HTTP/debug tracing; do not change context concurrently. Automated checks use fixed ARM GET endpoints and emit selected metadata only. The workspace response is retrieved in process; never export the raw object. All remote automated checks require `Microsoft.OperationalInsights/workspaces/read` at the named workspace plus any additional read actions below. No log-query or data-plane permissions are required. No listing or following linked IDs; singleton requests reject continuation metadata. No extra TSR retries; the caller owns SDK timeout/retry behavior and should stop on throttling or errors. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views filtered to the approved scope; higher, cross-workspace, tenant-wide or external scopes require separate approval. Prefer the Defender portal for Sentinel configuration and Azure resource views for Azure-native settings where applicable. Never edit, save, activate, test, execute queries or playbooks, retrieve keys, customer data or publish assessment output. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence) and [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles).

Run `.\SIEM\Microsoft-Sentinel\scripts\security-configuration.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001 -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel` for default checks. For an individual check use the invocation below.

## SENTINEL-CFG-001 — Workspace Local Authentication Configuration

Read the workspace feature flag for non-Entra authentication.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\security-configuration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-CFG-001
```

**Notes:** Workspace scope. A missing flag is unknown, not false. Review applicable ingestion methods before interpreting the setting; never retrieve shared keys or attempt authentication. **Permissions:** Microsoft.OperationalInsights/workspaces/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/loganalytics/workspaces/get?view=rest-loganalytics-2023-09-01)

## SENTINEL-CFG-002 — Workspace Daily Ingestion Cap

Read the configured daily ingestion quota.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\security-configuration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-CFG-002
```

**Notes:** Workspace scope. The cap is a volume/cost safeguard, not a security filter; reaching it can interrupt collection. The configured quota does not establish actual ingestion completeness. **Permissions:** Microsoft.OperationalInsights/workspaces/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/loganalytics/workspaces/get?view=rest-loganalytics-2023-09-01), [Microsoft Learn — daily-cap](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/daily-cap)

## SENTINEL-CFG-003 — Workspace Security Baseline and Exceptions

Review the approved security configuration baseline.

```text
Compare the workspace’s approved baseline with SYS-002, CFG-001, CFG-002 and ACL-001/002. Review existing exception records for rationale, owner, expiry and compensating controls. Record gaps without modifying settings.
```

**Notes:** Manual-only. Workspace scope. No compliance verdict from a single setting. Policy inheritance belongs to Azure; see AZURE-GOV-001 and the Azure governance domain. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — workspace-design](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/workspace-design)

## SENTINEL-CFG-004 — Workspace Lifecycle and Deletion Protection

Review controls against unauthorized workspace deletion or reconfiguration.

```text
Request existing evidence of resource locks, applicable policy restrictions and change authorization for the selected workspace. Record whether deletion protection and emergency removal procedures are governed.
```

**Notes:** Manual-only. Workspace scope. Locks may be inherited; use separately approved parent-scope evidence. Locks protect management operations, not all data-plane operations. No lock changes. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — workspace-design](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/workspace-design), [Microsoft Learn — lock-resources](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/lock-resources)

## SENTINEL-CFG-005 — Ingestion Capacity and Interruption Governance

Review safeguards against capacity-related loss of security visibility.

```text
Review the approved quota rationale, capacity planning and existing alert configuration for ingestion limits. Compare with CFG-002 and record the alert owner and escalation procedure.
```

**Notes:** Manual-only. Workspace scope. Do not query ingestion data or generate test alerts. Actual volume and gaps belong to operational queries. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — daily-cap](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/daily-cap)

## SENTINEL-CFG-006 — Administrative Configuration Change Governance

Determine whether sensitive workspace changes are controlled.

```text
Review existing change approval and separation-of-duties evidence for workspace settings, data-tier changes, onboarding, retention and deletion. Record authorized administrative roles and review cadence.
```

**Notes:** Manual-only. Workspace scope. Review historical approval metadata, not raw audit records or incident details. Do not perform configuration changes. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles), [Microsoft Learn — workspaces-defender-portal](https://learn.microsoft.com/en-us/azure/sentinel/workspaces-defender-portal)

## SENTINEL-CFG-007 — Unified Portal Transition and Feature Governance

Review the approved transition and feature lifecycle plan.

```text
Review the owner’s documented Defender portal transition state, feature availability, administrative access mapping and known compatibility exceptions for the selected workspace. Record unresolved dependencies.
```

**Notes:** Manual-only. Workspace scope. Do not activate features or switch the primary workspace. Portal capabilities and lifecycle dates may change; verify against current Microsoft guidance. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — microsoft-sentinel-defender-portal](https://learn.microsoft.com/en-us/azure/sentinel/microsoft-sentinel-defender-portal), [Microsoft Learn — workspaces-defender-portal](https://learn.microsoft.com/en-us/azure/sentinel/workspaces-defender-portal)
