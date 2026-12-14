# Data Protection and Retention

[Domain script](../scripts/data-protection-and-retention.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft commercial cloud; supported PowerShell 7 and Az.Accounts loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant, subscription and Sentinel Log Analytics workspace. Independently verify the GUIDs and full ARM workspace resource ID (replace the examples). The helper requires AzureCloud and the commercial ARM endpoint, verifies active tenant/subscription/account context before and after each read, and checks the returned resource ID and type against the approved workspace. This is SDK context and resource identity validation, not independent token validation. Do not switch context, auto-login, consent, activate roles, install modules or use HTTP/debug tracing; do not change context concurrently. Automated checks use fixed ARM GET endpoints and emit selected metadata only. The workspace response is retrieved in process; never export the raw object. All remote automated checks require `Microsoft.OperationalInsights/workspaces/read` at the named workspace plus any additional read actions below. No log-query or data-plane permissions are required. Singleton requests reject continuation metadata. Never follow linked resource IDs. Only the opt-in table inventory uses bounded pagination on the fixed workspace table endpoint; unsupported continuation shapes fail closed. No other listing is performed by these modules. No extra TSR retries; the caller owns SDK timeout/retry behavior and should stop on throttling or errors. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views filtered to the approved scope; higher, cross-workspace, tenant-wide or external scopes require separate approval. Prefer the Defender portal for Sentinel configuration and Azure resource views for Azure-native settings where applicable. Never edit, save, activate, test, execute queries or playbooks, retrieve keys, customer data or publish assessment output. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence) and [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles).

Run `.\SIEM\Microsoft-Sentinel\scripts\data-protection-and-retention.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001 -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel` for default checks. For an individual check use the invocation below.

## SENTINEL-DAT-001 — Workspace Default Retention

Read the workspace default retention value.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\data-protection-and-retention.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-DAT-001
```

**Notes:** Workspace scope. This is the workspace default, not effective retention for each table or data lake tier. Null is unknown. **Permissions:** Microsoft.OperationalInsights/workspaces/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/loganalytics/workspaces/get?view=rest-loganalytics-2023-09-01), [Microsoft Learn — data-retention-configure](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-retention-configure)

## SENTINEL-DAT-002 — Table Plans and Retention Inventory

Collect selected retention and plan metadata for tables in the approved workspace.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\data-protection-and-retention.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-DAT-002
```

**Notes:** Opt-in. Workspace scope. Opt-in: table names disclose telemetry coverage and the list can be large. At most 20 pages and 5,000 rows; reject unsupported continuation shapes or duplicate IDs and stop on error. No table schema, log content or query execution in output. The API returns table definitions in process. Compare inherited versus explicit settings; no proof of historical data availability. **Permissions:** Microsoft.OperationalInsights/workspaces/read; Microsoft.OperationalInsights/workspaces/tables/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — list-by-workspace](https://learn.microsoft.com/en-us/rest/api/loganalytics/tables/list-by-workspace?view=rest-loganalytics-2025-07-01), [Microsoft Learn — data-retention-configure](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-retention-configure), [Microsoft Learn — manage-table-tiers-retention](https://learn.microsoft.com/en-us/azure/sentinel/manage-table-tiers-retention)

## SENTINEL-DAT-003 — Data Lake Tier and Retention Configuration

Review applicable data lake retention separately from workspace settings.

```text
In the Defender portal, review the selected workspace’s approved data management / table tier and retention configuration. Compare analytics and lake retention for required telemetry classes.
```

**Notes:** Manual-only. Workspace scope. Data lake-wide access needs separate approval. DAT-002 is not authoritative for all data lake tables or tiers. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — manage-table-tiers-retention](https://learn.microsoft.com/en-us/azure/sentinel/manage-table-tiers-retention), [Microsoft Learn — sentinel-lake-onboarding](https://learn.microsoft.com/en-us/azure/sentinel/datalake/sentinel-lake-onboarding)

## SENTINEL-DAT-004 — Retention Requirements and Table Exceptions

Review retention against investigation and legal requirements.

```text
Compare DAT-001/002 and existing tier evidence with approved retention requirements by data class. Record exceptions, accountable owners and expiration dates.
```

**Notes:** Manual-only. Workspace scope. Retention is not proof of recoverability or complete historical coverage. No historical searches. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — data-retention-configure](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-retention-configure), [Microsoft Learn — manage-table-tiers-retention](https://learn.microsoft.com/en-us/azure/sentinel/manage-table-tiers-retention)

## SENTINEL-DAT-005 — Data Export and Independent Preservation

Review configured export and preservation boundaries.

```text
Inspect existing sanitized data export rule metadata for enabled state, table coverage, destination category and approved ownership. Request destination-side retention and protection evidence from its owner.
```

**Notes:** Manual-only. Workspace scope. No destination access, data export creation or actual exported data. Export applies prospectively and is not necessarily a backup. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — logs-data-export](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/logs-data-export), [Microsoft Learn — best-practices-logs](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/best-practices-logs)

## SENTINEL-DAT-006 — Data Deletion and Purge Authorization

Review governance of destructive data operations.

```text
Request existing role and approval evidence for table deletion, retention reductions and authorized data deletion/purge. Review separation of duties and monitoring of these actions.
```

**Notes:** Manual-only. Workspace scope. Do not invoke purge, deletion, retention changes or restore operations; do not assume resource locks protect every operation. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — personal-data-mgmt](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/personal-data-mgmt), [Microsoft Learn — delete-log-data](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/delete-log-data)

## SENTINEL-DAT-007 — Data Residency and Regional Boundaries

Review approved locations of security telemetry.

```text
Compare workspace region from SYS-002 with documented analytics, data lake, export and processing locations. Record approved exceptions and cross-region dependencies.
```

**Notes:** Manual-only. Workspace scope. Workspace region alone does not establish residency for all Sentinel features. Review current feature-specific guidance and owner evidence. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — geographical-availability-data-residency](https://learn.microsoft.com/en-us/azure/sentinel/geographical-availability-data-residency)

## SENTINEL-DAT-008 — Sensitive Data Minimization

Review controls limiting unnecessary sensitive telemetry.

```text
Review approved data classification, source selection, masking or filtering design and access restrictions for sensitive log classes. Correlate with INT-006 and ACL domain controls.
```

**Notes:** Manual-only. Workspace scope. Do not inspect sample events or customer content. Actual data quality belongs to operational queries. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — data-transformation](https://learn.microsoft.com/en-us/azure/sentinel/data-transformation), [Microsoft Learn — best-practices-logs](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/best-practices-logs)

## SENTINEL-DAT-009 — Historical Access and Recovery Readiness

Review existing evidence of historical data accessibility.

```text
Request sanitized records of prior approved retrieval or recovery exercises and documented dependencies for long-term logs. Compare required investigation windows with configured tiers and retention.
```

**Notes:** Manual-only. Workspace scope. Do not run search jobs, restore tables, submit lake jobs or access historical logs. Retention and export do not establish recoverability. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — data-retention-configure](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-retention-configure), [Microsoft Learn — manage-table-tiers-retention](https://learn.microsoft.com/en-us/azure/sentinel/manage-table-tiers-retention), [Microsoft Learn — logs-data-export](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/logs-data-export)
