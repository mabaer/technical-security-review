# Logging and Auditing

[Domain script](../scripts/logging-and-auditing.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

Review monitoring configuration and existing coverage evidence. No log or message content is queried. Workspace metadata and alert rule inventory are not proof of ingestion or alert delivery. This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below. Resource IDs and configuration metadata may be sensitive; authorize subscription-wide inventory explicitly. Missing ARG properties may be null or absent; verify service-specific defaults through approved owner evidence.

## AZURE-LOG-001 — Log Analytics Workspace Retention and Daily Cap

Review workspace-level retention and ingestion cap settings.

```powershell
.\Cloud\Azure\scripts\logging-and-auditing.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-LOG-001
```

**Notes:** Opt-in. Subscription scope. Workspace defaults do not establish table-level retention; some tables use distinct retention settings. Review cap-related collection interruption evidence and service-specific quota semantics. Missing cap values are not proof that collection is unlimited. **Permissions:** Microsoft.OperationalInsights/workspaces/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — workspaces](https://learn.microsoft.com/en-us/azure/templates/microsoft.operationalinsights/2023-09-01/workspaces), [Microsoft Learn — data-retention-configure](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-retention-configure), [Microsoft Learn — daily-cap](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/daily-cap), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-LOG-002 — Log Analytics Workspace Network and Access Mode

Review configured public ingestion/query access and workspace access mode.

```powershell
.\Cloud\Azure\scripts\logging-and-auditing.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-LOG-002
```

**Notes:** Opt-in. Subscription scope. The feature flag concerns resource-context access, not effective table permissions. Public access configuration does not establish reachability; review private link and actual authorized access separately. **Permissions:** Microsoft.OperationalInsights/workspaces/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — workspaces](https://learn.microsoft.com/en-us/azure/templates/microsoft.operationalinsights/2023-09-01/workspaces), [Microsoft Learn — manage-access](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/manage-access), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-LOG-003 — Activity Log Alert Rule Inventory

Review the enabled state of existing Activity Log alert rules.

```powershell
.\Cloud\Azure\scripts\logging-and-auditing.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-LOG-003
```

**Notes:** Opt-in. Subscription scope. No rule expressions, recipient addresses or action group endpoints are collected. Review approved alert scope, conditions and action routing under AZURE-LOG-008; an enabled rule alone is not evidence of security coverage. **Permissions:** Microsoft.Insights/activityLogAlerts/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — activitylogalerts](https://learn.microsoft.com/en-us/azure/templates/microsoft.insights/activitylogalerts), [Microsoft Learn — activity-log](https://learn.microsoft.com/en-us/azure/azure-monitor/fundamentals/activity-log), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-LOG-004 — Subscription Activity Log Export Configuration

Review long-term export of control-plane audit events.

```text
In the approved subscription, open Monitor > Activity log > Export Activity Logs (diagnostic settings). Record enabled categories, approved destination type and retention evidence. Compare administrative, security and policy event coverage with requirements.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Native Activity Log retention is 90 days; export settings do not prove delivery or retention at the destination. Do not query events, edit settings or follow out-of-scope destinations. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — activity-log](https://learn.microsoft.com/en-us/azure/azure-monitor/fundamentals/activity-log), [Microsoft Learn — diagnostic-settings](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/diagnostic-settings)

## AZURE-LOG-005 — Resource Diagnostic Setting Coverage

Review selected services for required resource-log categories.

```text
For approved representative resources (for example Key Vault, Storage services, SQL and network resources), inspect Monitoring > Diagnostic settings and compare categories/category groups and destination types to the service logging baseline. Record unconfigured resources and exceptions using existing coverage evidence.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Resource logs are not the same as Activity Log events. Some services require subresource-specific settings or use other collection mechanisms. No bulk enumeration of unapproved resources or diagnostic changes. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — diagnostic-settings](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/diagnostic-settings), [Microsoft Learn — activity-log](https://learn.microsoft.com/en-us/azure/azure-monitor/fundamentals/activity-log)

## AZURE-LOG-006 — Table Retention and Log Access Evidence

Review table-level retention and access boundaries.

```text
In approved Log Analytics workspaces, review Tables configuration, workspace access control mode and owner-supplied table-level permission summaries. Compare interactive and total retention, access separation and exceptions with policy.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No log queries, search jobs, table exports or permission tests. Cross-reference AZURE-LOG-001 and AZURE-LOG-002. Resource-context access and table RBAC can differ from workspace-level assignments. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — data-retention-configure](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-retention-configure), [Microsoft Learn — manage-access](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/manage-access), [Microsoft Learn — manage-table-access](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/manage-table-access)

## AZURE-LOG-007 — Diagnostic Destination and Collection Health Evidence

Review the integrity and availability of configured log routing.

```text
Obtain existing sanitized ingestion freshness, volume, dropped-event and delivery-failure summaries for required sources and destinations. Review retention, access separation, network exceptions and quota/cap monitoring.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No test events, raw logs, destination connections or key retrieval. For destinations outside the approved subscription, obtain separately authorized owner evidence. No evidence is not proof of successful collection. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — diagnostic-settings](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/diagnostic-settings), [Microsoft Learn — daily-cap](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/daily-cap), [Microsoft Learn — service-limits](https://learn.microsoft.com/en-us/azure/azure-monitor/fundamentals/service-limits)

## AZURE-LOG-008 — Security-Relevant Alert Conditions and Routing

Review alert rule coverage and notification ownership.

```text
Inspect approved Activity Log alert configurations and existing action group summaries. Compare conditions and scopes against privileged role changes, security configuration changes, monitoring changes and other approved control-plane events. Review notification ownership and existing delivery evidence.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not trigger alerts, send test notifications, inspect webhook URLs or export recipient details. Cross-reference AZURE-LOG-003; Sentinel analytics rules belong to the separate SIEM collection. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — activitylogalerts](https://learn.microsoft.com/en-us/azure/templates/microsoft.insights/activitylogalerts), [Microsoft Learn — activity-log](https://learn.microsoft.com/en-us/azure/azure-monitor/fundamentals/activity-log)

## AZURE-LOG-009 — Audit Evidence Protection and Monitoring Governance

Review protection against loss or inappropriate access to audit records.

```text
Request existing evidence of log access and deletion controls, retention exceptions, monitoring ownership, collection-gap review and approved escalation procedures. Review evidence of protected destination configuration without accessing customer logs.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not delete or purge logs, test access, or export raw activity records. Distinguish configuration, coverage and existing operational evidence. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — manage-access](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/manage-access), [Microsoft Learn — data-retention-configure](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-retention-configure), [Microsoft Learn — diagnostic-settings](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/diagnostic-settings)
