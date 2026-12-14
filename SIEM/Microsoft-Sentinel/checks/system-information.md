# System Information

[Domain script](../scripts/system-information.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft commercial cloud; supported PowerShell 7 and Az.Accounts loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant, subscription and Sentinel Log Analytics workspace. Independently verify the GUIDs and full ARM workspace resource ID (replace the examples). The helper requires AzureCloud and the commercial ARM endpoint, verifies active tenant/subscription/account context before and after each read, and checks the returned resource ID and type against the approved workspace. This is SDK context and resource identity validation, not independent token validation. Do not switch context, auto-login, consent, activate roles, install modules or use HTTP/debug tracing; do not change context concurrently. Automated checks use fixed ARM GET endpoints and emit selected metadata only. The workspace response is retrieved in process; never export the raw object. All remote automated checks require `Microsoft.OperationalInsights/workspaces/read` at the named workspace plus any additional read actions below. No log-query or data-plane permissions are required. No listing or following linked IDs; singleton requests reject continuation metadata. No extra TSR retries; the caller owns SDK timeout/retry behavior and should stop on throttling or errors. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views filtered to the approved scope; higher, cross-workspace, tenant-wide or external scopes require separate approval. Prefer the Defender portal for Sentinel configuration and Azure resource views for Azure-native settings where applicable. Never edit, save, activate, test, execute queries or playbooks, retrieve keys, customer data or publish assessment output. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence) and [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles).

Run `.\SIEM\Microsoft-Sentinel\scripts\system-information.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001 -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel` for default checks. For an individual check use the invocation below.

## SENTINEL-SYS-001 — Current Azure Context

Identify the existing Azure management context.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-SYS-001
```

**Notes:** Connection scope. Local metadata only; no resource request or token validation. Account identifiers are excluded. **Permissions:** Existing local Azure context; no additional resource request. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — context-persistence](https://learn.microsoft.com/en-us/powershell/azure/context-persistence)

## SENTINEL-SYS-002 — Workspace Identity and Provisioning State

Verify the selected Log Analytics workspace identity, location and provisioning state.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-SYS-002
```

**Notes:** Workspace scope. The ARM resource ID is distinct from the workspace/customer GUID. Provisioning state is not Sentinel readiness or log availability. **Permissions:** Microsoft.OperationalInsights/workspaces/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/loganalytics/workspaces/get?view=rest-loganalytics-2023-09-01)

## SENTINEL-SYS-003 — Sentinel ARM Onboarding State

Check whether the documented workspace onboarding resource is retrievable.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\system-information.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-SYS-003
```

**Notes:** Workspace scope. Requires additionally Microsoft.SecurityInsights/onboardingStates/read. Successful retrieval does not prove Defender portal connection, data lake onboarding or operational readiness. A 404 or denied access is an error, not proof of offboarding. **Permissions:** Microsoft.OperationalInsights/workspaces/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/securityinsights/sentinel-onboarding-states/get?view=rest-securityinsights-2025-09-01), [Microsoft Learn — quickstart-onboard](https://learn.microsoft.com/en-us/azure/sentinel/quickstart-onboard)

## SENTINEL-SYS-004 — Defender Portal Workspace Connection

Determine the connection and workspace role in the unified portal.

```text
In the Defender portal, open System > Settings > Microsoft Sentinel > Workspaces (navigation may vary). Use existing sanitized evidence filtered to the authorized workspace. Record connected status, primary/secondary role and the observation time. Do not select Connect, Disconnect or change the primary workspace.
```

**Notes:** Manual-only. Workspace scope. Tenant-wide view may expose other workspaces; obtain owner evidence rather than open an unapproved inventory. Primary designation does not prove all Defender telemetry is streamed. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — workspaces-defender-portal](https://learn.microsoft.com/en-us/azure/sentinel/workspaces-defender-portal), [Microsoft Learn — microsoft-sentinel-defender-portal](https://learn.microsoft.com/en-us/azure/sentinel/microsoft-sentinel-defender-portal)

## SENTINEL-SYS-005 — Workspace Purpose and Ownership

Establish intended SOC coverage and accountable ownership.

```text
Review the owner-maintained inventory for the authorized workspace. Match the ARM ID to SYS-002 and record environment, business purpose, service owner, administrative owner and approved data boundaries.
```

**Notes:** Manual-only. Workspace scope. Do not copy customer identities or other workspace identifiers. Inventory does not establish operational coverage. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — workspace-design](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/workspace-design)

## SENTINEL-SYS-006 — Analytics and Data Lake Applicability

Establish which Sentinel data tiers and experiences apply.

```text
Review existing owner evidence for Analytics and Data Lake onboarding, enabled features and applicable licenses. Record only the selected workspace’s tier applicability and any shared data lake dependency. Do not onboard, change tiers or query the lake.
```

**Notes:** Manual-only. Workspace scope. Data lake-wide and system-table permissions require separate scope approval. A workspace resource alone does not establish lake applicability. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — manage-table-tiers-retention](https://learn.microsoft.com/en-us/azure/sentinel/manage-table-tiers-retention), [Microsoft Learn — workspaces-defender-portal](https://learn.microsoft.com/en-us/azure/sentinel/workspaces-defender-portal)

## SENTINEL-SYS-007 — Workspace Architecture and Dependency Boundaries

Identify the approved shared service and cross-workspace dependencies.

```text
Review an existing architecture diagram and scope register. Record whether central or distributed SOC workspaces, shared collection infrastructure or delegated management are used, and which dependency reviews are separately approved.
```

**Notes:** Manual-only. Workspace scope. Do not traverse referenced subscriptions, workspaces or external tenants. Cross-workspace investigation belongs to separately authorized operational queries. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — workspace-design](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/workspace-design), [Microsoft Learn — workspaces-defender-portal](https://learn.microsoft.com/en-us/azure/sentinel/workspaces-defender-portal)
