# Data Connectors and Integration

[Domain script](../scripts/data-connectors-and-integration.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft commercial cloud; supported PowerShell 7 and Az.Accounts loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant, subscription and Sentinel Log Analytics workspace. Independently verify the GUIDs and full ARM workspace resource ID (replace the examples). The helper requires AzureCloud and the commercial ARM endpoint, verifies active tenant/subscription/account context before and after each read, and checks the returned resource ID and type against the approved workspace. This is SDK context and resource identity validation, not independent token validation. Do not switch context, auto-login, consent, activate roles, install modules or use HTTP/debug tracing; do not change context concurrently. Automated checks use fixed ARM GET endpoints and emit selected metadata only. The workspace response is retrieved in process; never export the raw object. All remote automated checks require `Microsoft.OperationalInsights/workspaces/read` at the named workspace plus any additional read actions below. No log-query or data-plane permissions are required. Singleton requests reject continuation metadata. Never follow linked resource IDs. Only the opt-in table inventory uses bounded pagination on the fixed workspace table endpoint; unsupported continuation shapes fail closed. No other listing is performed by these modules. No extra TSR retries; the caller owns SDK timeout/retry behavior and should stop on throttling or errors. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views filtered to the approved scope; higher, cross-workspace, tenant-wide or external scopes require separate approval. Prefer the Defender portal for Sentinel configuration and Azure resource views for Azure-native settings where applicable. Never edit, save, activate, test, execute queries or playbooks, retrieve keys, customer data or publish assessment output. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence) and [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles).

Run `.\SIEM\Microsoft-Sentinel\scripts\data-connectors-and-integration.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001 -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel` for default checks. For an individual check use the invocation below.

## SENTINEL-INT-001 — Default Workspace Data Collection Rule Linkage

Review whether a default workspace DCR reference is configured.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\data-connectors-and-integration.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-INT-001
```

**Notes:** Workspace scope. Only the presence of the returned reference is emitted. A missing property is unknown. A default DCR is not an inventory of all associated DCRs or proof of effective routing. **Permissions:** Microsoft.OperationalInsights/workspaces/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/loganalytics/workspaces/get?view=rest-loganalytics-2023-09-01), [Microsoft Learn — data-collection-rule-overview](https://learn.microsoft.com/en-us/azure/azure-monitor/essentials/data-collection-rule-overview)

## SENTINEL-INT-002 — Connector Inventory and Ownership

Review the configuration inventory of approved connectors.

```text
In the Defender portal, select the authorized Sentinel workspace and inspect Data & connectors / classic connectors as applicable. Record connector type, configuration state, source category and accountable owner. Use an existing sanitized inventory for connectors with sensitive configuration.
```

**Notes:** Manual-only. Workspace scope. Do not export connector JSON or open authentication fields. Connected status is not proof of ingestion; data lake-only connectors may have a different view. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — connect-data-sources](https://learn.microsoft.com/en-us/azure/sentinel/connect-data-sources), [Microsoft Learn — sentinel-lake-connectors](https://learn.microsoft.com/en-us/azure/sentinel/datalake/sentinel-lake-connectors)

## SENTINEL-INT-003 — Connector Authentication and Credential Custody

Review the authorization model used by integrations.

```text
Ask the connector owner for a sanitized matrix of authentication method, credential custodian, permitted source scope, rotation and expiration monitoring. Confirm use of scoped identities where supported.
```

**Notes:** Manual-only. Workspace scope. Do not retrieve API keys, client secrets, authorization headers, tokens or shared keys; do not reconnect a connector. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — create-codeless-connector](https://learn.microsoft.com/en-us/azure/sentinel/create-codeless-connector), [Microsoft Learn — data-connector-connection-rules-reference](https://learn.microsoft.com/en-us/azure/sentinel/data-connector-connection-rules-reference)

## SENTINEL-INT-004 — Source and Destination Boundary Configuration

Review approved telemetry routing and trust boundaries.

```text
Compare the approved source inventory and destination workspace with existing sanitized connector and DCR routing evidence. Record external tenant, account or region dependencies as categories and flag unapproved destinations.
```

**Notes:** Manual-only. Workspace scope. Do not follow destination resource IDs or contact sources. Separate authorization is required for source systems and other workspaces. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — connect-data-sources](https://learn.microsoft.com/en-us/azure/sentinel/connect-data-sources), [Microsoft Learn — data-collection-rule-overview](https://learn.microsoft.com/en-us/azure/azure-monitor/essentials/data-collection-rule-overview)

## SENTINEL-INT-005 — Data Collection Rule Association and Stream Coverage

Review whether collection rules are mapped to intended sources and streams.

```text
Request an existing DCR association matrix for the selected workspace. Compare source classes, destination tables and stream coverage with the logging requirements. Correlate with INT-001 without treating the default rule as exhaustive.
```

**Notes:** Manual-only. Workspace scope. DCRs and their associations can reside outside the workspace; review separately authorized owner evidence, not discovery across the subscription. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — data-collection-rule-overview](https://learn.microsoft.com/en-us/azure/azure-monitor/essentials/data-collection-rule-overview)

## SENTINEL-INT-006 — Ingestion Transformation Governance

Review filters and transformations that can alter security telemetry.

```text
Review sanitized, approved transformation definitions or owner summaries for filtering, field removal, normalization, error handling and change authorization. Compare with required detection fields.
```

**Notes:** Manual-only. Workspace scope. Do not execute transformation KQL or submit sample data. Review actual field completeness in the operational collection. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — data-transformation](https://learn.microsoft.com/en-us/azure/sentinel/data-transformation), [Microsoft Learn — data-collection-transformations](https://learn.microsoft.com/en-us/azure/azure-monitor/essentials/data-collection-transformations)

## SENTINEL-INT-007 — Collector and Ingestion Endpoint Security

Review network and identity controls for agent and API ingestion.

```text
Request existing evidence of approved agents, ingestion endpoints, transport protection, access restrictions and migration plans. Correlate with ACL-002 and CFG-001.
```

**Notes:** Manual-only. Workspace scope. Do not inspect external hosts, retrieve keys, install agents, contact endpoints or test connectivity. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — data-collection-endpoint-overview](https://learn.microsoft.com/en-us/azure/azure-monitor/data-collection/data-collection-endpoint-overview), [Microsoft Learn — connect-data-sources](https://learn.microsoft.com/en-us/azure/sentinel/connect-data-sources)

## SENTINEL-INT-008 — Connector Lifecycle and Compatibility

Review support and lifecycle status for deployed connectors.

```text
Compare approved connector types and versions with current Microsoft and vendor support guidance. Review planned migration of legacy collection methods and ownership of custom integrations.
```

**Notes:** Manual-only. Workspace scope. Use existing version evidence; no connector updates, external source calls or automatic advisory downloads. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — connect-data-sources](https://learn.microsoft.com/en-us/azure/sentinel/connect-data-sources), [Microsoft Learn — data-connectors-reference](https://learn.microsoft.com/en-us/azure/sentinel/data-connectors-reference)

## SENTINEL-INT-009 — Connector Health Monitoring Configuration

Review whether connector health monitoring is governed.

```text
Review existing connector health monitoring settings, alert ownership, severity and escalation coverage for applicable sources. Cross-reference LOG-001 and the approved source inventory.
```

**Notes:** Manual-only. Workspace scope. Configured monitoring does not establish that events arrive or alerts fire. Do not query SentinelHealth or generate test events. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — health-audit](https://learn.microsoft.com/en-us/azure/sentinel/health-audit), [Microsoft Learn — monitor-data-connector-health](https://learn.microsoft.com/en-us/azure/sentinel/monitor-data-connector-health)
