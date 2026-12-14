# Data Access Control

[Domain script](../scripts/data-access-control.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft commercial cloud; supported PowerShell 7 and Az.Accounts loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant, subscription and Sentinel Log Analytics workspace. Independently verify the GUIDs and full ARM workspace resource ID (replace the examples). The helper requires AzureCloud and the commercial ARM endpoint, verifies active tenant/subscription/account context before and after each read, and checks the returned resource ID and type against the approved workspace. This is SDK context and resource identity validation, not independent token validation. Do not switch context, auto-login, consent, activate roles, install modules or use HTTP/debug tracing; do not change context concurrently. Automated checks use fixed ARM GET endpoints and emit selected metadata only. The workspace response is retrieved in process; never export the raw object. All remote automated checks require `Microsoft.OperationalInsights/workspaces/read` at the named workspace plus any additional read actions below. No log-query or data-plane permissions are required. No listing or following linked IDs; singleton requests reject continuation metadata. No extra TSR retries; the caller owns SDK timeout/retry behavior and should stop on throttling or errors. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views filtered to the approved scope; higher, cross-workspace, tenant-wide or external scopes require separate approval. Prefer the Defender portal for Sentinel configuration and Azure resource views for Azure-native settings where applicable. Never edit, save, activate, test, execute queries or playbooks, retrieve keys, customer data or publish assessment output. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence) and [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles).

Run `.\SIEM\Microsoft-Sentinel\scripts\data-access-control.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001 -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel` for default checks. For an individual check use the invocation below.

## SENTINEL-ACL-001 — Workspace Access Control Mode

Read the workspace flag governing workspace and resource-context permissions.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\data-access-control.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-ACL-001
```

**Notes:** Workspace scope. The flag is configuration evidence, not effective data access. True permits resource or workspace permissions; false requires workspace permissions. Null is unknown. Correlate with ACL-003/004. **Permissions:** Microsoft.OperationalInsights/workspaces/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/loganalytics/workspaces/get?view=rest-loganalytics-2023-09-01), [Microsoft Learn — manage-access](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/manage-access)

## SENTINEL-ACL-002 — Workspace Public Network Access Settings

Read public network access settings for ingestion and queries.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\data-access-control.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-ACL-002
```

**Notes:** Opt-in. Workspace scope. Network configuration is sensitive. Public access flags do not prove actual network reachability or cover every ingestion path. No endpoint testing. **Permissions:** Microsoft.OperationalInsights/workspaces/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/loganalytics/workspaces/get?view=rest-loganalytics-2023-09-01), [Microsoft Learn — private-link-configure](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/private-link-configure)

## SENTINEL-ACL-003 — Resource-context Data Access Boundaries

Review which resource permissions can expose associated workspace logs.

```text
Review the approved data access design and sanitized role mapping for resource-context access. Compare with ACL-001 and confirm that resource ownership boundaries match data classification.
```

**Notes:** Manual-only. Workspace scope. No resource enumeration or log queries; separately authorize review of referenced resources. Resource-context access is not equivalent to unrestricted workspace access. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — manage-access](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/manage-access), [Microsoft Learn — resource-context-rbac](https://learn.microsoft.com/en-us/azure/sentinel/resource-context-rbac)

## SENTINEL-ACL-004 — Table-level and Protected Table Access

Review permissions for sensitive log tables.

```text
Review existing table access and protected-table configuration evidence. Compare approved table classes with role Actions, DataActions and applicable granular conditions. Record table categories and permission gaps without viewing log rows.
```

**Notes:** Manual-only. Workspace scope. Legacy table permissions and granular RBAC differ; broad grants may affect intended restrictions. Do not enumerate unrelated tables or query records. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — manage-table-access](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/manage-table-access), [Microsoft Learn — manage-access](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/manage-access)

## SENTINEL-ACL-005 — Defender Sentinel Scoping and Row-level Access

Review applicable row-level scoping in Defender.

```text
Request existing sanitized evidence of Sentinel scoping configuration, assignments and tagging coverage for the authorized workspace. Review whether the intended populations and telemetry classes are covered and whether multiple assigned scopes broaden access.
```

**Notes:** Manual-only. Workspace scope. Feature applicability and enforcement depend on the supported experience and correct scope tagging. Do not disclose actual scope tags or run validation queries. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — scoping](https://learn.microsoft.com/en-us/azure/sentinel/scoping)

## SENTINEL-ACL-006 — Data Lake Access and System Table Boundaries

Review separation of workspace, data lake and system-table permissions.

```text
Review existing evidence of data lake access roles relevant to the selected workspace. Identify any permissions over the default workspace, system tables or other workspace data and record whether separately authorized.
```

**Notes:** Manual-only. Workspace scope. Lake-wide roles may exceed workspace scope. No notebook execution, KQL jobs or lake inventory. Do not infer access from Analytics-tier roles alone. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles), [Microsoft Learn — manage-table-tiers-retention](https://learn.microsoft.com/en-us/azure/sentinel/manage-table-tiers-retention)

## SENTINEL-ACL-007 — Private Link and Approved Network Paths

Review network access design for the workspace.

```text
Compare ACL-002 to the approved Azure Monitor Private Link Scope, private endpoints, DNS and ingestion/query path design using existing sanitized owner evidence. Record exceptions and path applicability.
```

**Notes:** Manual-only. Workspace scope. No follow-up of linked resource IDs, DNS probes or connectivity tests. Some platform ingestion paths are not controlled by the workspace public access flags. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — private-link-configure](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/private-link-configure), [Microsoft Learn — private-link-design](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/private-link-design)

## SENTINEL-ACL-008 — Cross-workspace Queries and Shared Data Access

Review authorization boundaries for cross-workspace data access.

```text
Review the approved SOC data-access model, shared query and workbook governance, and existing evidence of authorized workspace dependencies. Record whether additional workspaces require separately approved roles or scope.
```

**Notes:** Manual-only. Workspace scope. No cross-workspace query, workbook execution or external request. Actual results depend on identity, query surface and permissions. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — workspace-design](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/workspace-design), [Microsoft Learn — manage-access](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/manage-access)

## SENTINEL-ACL-009 — Effective Data Access and Evidence Handling

Review the effective data-access assessment and evidence handling model.

```text
Correlate ACL-001 through ACL-008 and the applicable privilege evidence. Review existing sanitized access assessment results and approved analyst export, sharing and evidence custody procedures. Record gaps in restricted data access or export governance.
```

**Notes:** Manual-only. Workspace scope. No access tests, sample log extraction, export or customer data retrieval. Configuration does not prove effective enforcement. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — manage-access](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/manage-access), [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles)
