# Logging and Auditing

**Scope and prerequisites:** Microsoft commercial cloud; use existing sanitized owner evidence or read-only portal views filtered to one approved Sentinel workspace. Verify the tenant, subscription and full ARM workspace resource ID independently. Higher, cross-workspace, tenant-wide or external scopes require separate approval. Prefer the Defender portal for Sentinel configuration and Azure resource views for Azure-native settings where applicable. No commands or operational KQL are executed by this module. Do not edit, save, activate, test, run jobs or playbooks, access raw logs, credentials or customer content. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. Empty evidence, denied access, unsupported metadata or absent licensing are not proof of security. See [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles).

## SENTINEL-LOG-001 — Sentinel Health and Audit Monitoring Configuration

Review activation of Sentinel-native health and audit monitoring.

```text
Inspect the approved workspace Sentinel settings or existing sanitized diagnostic configuration for health and audit monitoring and configured categories. Record destination and enabled state.
```

**Notes:** Manual-only. Workspace scope. Do not enable monitoring or query SentinelHealth or SentinelAudit. Diagnostic settings REST API is preview; no automation in this module. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — enable-monitoring](https://learn.microsoft.com/en-us/azure/sentinel/enable-monitoring), [Microsoft Learn — health-audit](https://learn.microsoft.com/en-us/azure/sentinel/health-audit)

## SENTINEL-LOG-002 — Administrative Activity Log Collection

Review coverage of Azure control-plane activity relevant to the workspace.

```text
Obtain existing subscription owner evidence of Activity Log export categories, destination, retention and scope relevant to Sentinel. Correlate with Azure LOG domain.
```

**Notes:** Manual-only. Workspace scope. Subscription-wide collection requires separate approval. Do not retrieve AzureActivity records. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — audit-sentinel-data](https://learn.microsoft.com/en-us/azure/sentinel/audit-sentinel-data), [Microsoft Learn — diagnostic-settings](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/diagnostic-settings)

## SENTINEL-LOG-003 — Log Query Auditing Configuration

Review whether query activity is audited.

```text
Inspect the selected Log Analytics workspace diagnostic settings or sanitized owner evidence for query auditing (LAQueryLogs), enabled categories and approved destination.
```

**Notes:** Manual-only. Workspace scope. Do not run a query to test logging. Query texts and user identifiers in audit records can be sensitive. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — query-audit](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/query-audit), [Microsoft Learn — audit-sentinel-data](https://learn.microsoft.com/en-us/azure/sentinel/audit-sentinel-data)

## SENTINEL-LOG-004 — Data Lake and Graph Activity Auditing

Review applicable data lake and graph activity audit configuration.

```text
Request sanitized Purview audit configuration evidence for data lake and graph activity, relevant activity types, retention and administrative ownership.
```

**Notes:** Manual-only. Workspace scope. Tenant-wide Purview access requires separate approval. Do not perform audit searches or submit jobs. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — auditing-lake-activities](https://learn.microsoft.com/en-us/azure/sentinel/datalake/auditing-lake-activities)

## SENTINEL-LOG-005 — Audit and Health Retention Coverage

Review retention of required audit and health tables.

```text
Compare DAT-002 or existing table policy evidence for applicable SentinelHealth, SentinelAudit, AzureActivity and LAQueryLogs with required audit retention. Review any external destination separately.
```

**Notes:** Manual-only. Workspace scope. Table existence and retention do not establish that events were generated or delivered. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — health-audit](https://learn.microsoft.com/en-us/azure/sentinel/health-audit), [Microsoft Learn — query-audit](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/query-audit), [Microsoft Learn — data-retention-configure](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-retention-configure)

## SENTINEL-LOG-006 — Diagnostic Destination Protection

Review protection of destinations used for administrative and health logs.

```text
Review existing diagnostic routing metadata and sanitized destination-owner evidence of access restrictions, deletion protection and retention. Identify same-workspace dependencies.
```

**Notes:** Manual-only. Workspace scope. No traversal of linked resource IDs or access to destination logs. Independent retention may require separate resources. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — diagnostic-settings](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/diagnostic-settings), [Microsoft Learn — best-practices-logs](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/best-practices-logs)

## SENTINEL-LOG-007 — Health and Audit Alerting Configuration

Review configured monitoring for security-relevant administrative and service changes.

```text
Request existing alert configuration summaries covering applicable rule changes, connector failures, automation failures and ingestion interruption. Record owners, routing and response expectations.
```

**Notes:** Manual-only. Workspace scope. Do not execute rules, create alerts, or test response actions. Actual delivery and alert coverage are operational evidence. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — health-audit](https://learn.microsoft.com/en-us/azure/sentinel/health-audit), [Microsoft Learn — monitor-data-connector-health](https://learn.microsoft.com/en-us/azure/sentinel/monitor-data-connector-health)

## SENTINEL-LOG-008 — Automation and Playbook Audit Dependencies

Review diagnostic coverage of response automation.

```text
Review existing owner evidence of Logic Apps diagnostic configuration and Sentinel automation health coverage for approved playbooks. Record gaps and protected destinations.
```

**Notes:** Manual-only. Workspace scope. Playbooks can reside outside the workspace; separate approval required. No run histories, payloads, or playbook execution. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — enable-monitoring](https://learn.microsoft.com/en-us/azure/sentinel/enable-monitoring), [Microsoft Learn — health-audit](https://learn.microsoft.com/en-us/azure/sentinel/health-audit)

## SENTINEL-LOG-009 — Audit Evidence Access and Integrity

Review administrative separation and protection of audit evidence.

```text
Review approved audit-reader roles, change approval, independent retention and existing sanitized evidence of audit coverage review. Correlate with PRV and ACL domains.
```

**Notes:** Manual-only. Workspace scope. Do not retrieve raw audit events or grant roles. Distinguish configured controls from actual coverage. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — health-audit](https://learn.microsoft.com/en-us/azure/sentinel/health-audit), [Microsoft Learn — query-audit](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/query-audit), [Microsoft Learn — diagnostic-settings](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/diagnostic-settings)
