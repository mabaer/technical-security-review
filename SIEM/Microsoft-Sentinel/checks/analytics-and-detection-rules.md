# Analytics and Detection Rules

[Domain script](../scripts/analytics-and-detection-rules.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft commercial cloud; supported PowerShell 7 and Az.Accounts loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant, subscription and Sentinel Log Analytics workspace. Independently verify the GUIDs and full ARM workspace resource ID. The shared helper checks AzureCloud, commercial ARM endpoint, active tenant/subscription/account context and returned resource identities; this is SDK context validation, not independent token validation. No login, context switching, role activation, module installation, concurrent context changes or HTTP/debug tracing. Automated collection is opt-in only: explicitly select the approved check ID. Fixed workspace-bound ARM GETs require workspace read and the named collection read permission. The API can return full configuration objects in process, including sensitive definitions; approve that access separately, never export raw objects, and use manual owner evidence instead if access is not approved. Only selected metadata is emitted. Pagination is bounded; unsupported continuation shapes and mismatched resource identities fail closed. No extra TSR retries; the caller owns SDK timeout/retry behavior and should stop on throttling or errors. No linked resource traversal, raw logs, operational KQL, rule or playbook execution, modifications or credential retrieval. Manual evidence must be sanitized and limited to the approved workspace; higher, cross-workspace, tenant-wide or external scopes require separate approval. Prefer the Defender portal for Sentinel configuration. Record repository revision, UTC, scope, status and limitations; protect evidence outside the repository. Empty output, null metadata, access denial and unsupported features are not proof of security. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence) and [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles).

There are no default checks in this domain. Use the explicit invocation below for the approved automated check.

## SENTINEL-SVC-001 — Analytics Rule Configuration Inventory

Read selected metadata of workspace-native analytics rules.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\analytics-and-detection-rules.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-SVC-001
```

**Notes:** Workspace scope. Opt-in. Returns resource names, rule kinds, enabled state, severity, suppression state and incident creation state where supplied. Missing fields are unknown or not applicable; rule kinds differ. Does not cover Defender custom detections or prove effective detection coverage. Full rule definitions, including KQL, may be present in the in-process API response; do not run the script if this access is not approved. **Permissions:** Microsoft.OperationalInsights/workspaces/read and Microsoft.SecurityInsights/alertRules/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — list](https://learn.microsoft.com/en-us/rest/api/securityinsights/alert-rules/list?view=rest-securityinsights-2025-09-01), [Microsoft Learn — scheduled-rules-overview](https://learn.microsoft.com/en-us/azure/sentinel/scheduled-rules-overview), [Microsoft Learn — compare-analytics-rules-custom-detections](https://learn.microsoft.com/en-us/azure/sentinel/compare-analytics-rules-custom-detections)

## SENTINEL-SVC-002 — Detection Use Case and Ownership Coverage

Review whether required use cases have assigned and approved detections.

```text
Compare existing approved detection inventory and ownership records with configured rule metadata. Record use case, required telemetry, owner, state and documented exceptions without collecting queries or event results.
```

**Notes:** Manual-only. Workspace scope. Do not infer detection effectiveness from enabled rules or MITRE mappings. Cross-workspace and Defender custom detections require separate evidence. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — detection-lifecycle-management-recommendations](https://learn.microsoft.com/en-us/azure/sentinel/detection-lifecycle-management-recommendations), [Microsoft Learn — compare-analytics-rules-custom-detections](https://learn.microsoft.com/en-us/azure/sentinel/compare-analytics-rules-custom-detections)

## SENTINEL-SVC-003 — Scheduled Rule Timing and Thresholds

Review configured evaluation intervals, lookback windows and thresholds.

```text
Inspect existing sanitized scheduled-rule configuration for frequency, lookback, threshold operator and threshold, including expected ingestion delay assumptions. Compare with approved use-case requirements.
```

**Notes:** Manual-only. Workspace scope. Do not execute the query, simulate alerts or retrieve actual event counts. NRT and other rule types have different semantics. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — scheduled-rules-overview](https://learn.microsoft.com/en-us/azure/sentinel/scheduled-rules-overview), [Microsoft Learn — create-analytics-rules](https://learn.microsoft.com/en-us/azure/sentinel/create-analytics-rules), [Microsoft Learn — create-nrt-rules](https://learn.microsoft.com/en-us/azure/sentinel/create-nrt-rules)

## SENTINEL-SVC-004 — Alert Suppression and Detection Exceptions

Review governance of suppression and exclusions.

```text
Review configured suppression state and duration plus sanitized exception summaries for detection filters, affected scope, rationale, approval and expiry. Compare to the approved detection baseline.
```

**Notes:** Manual-only. Workspace scope. Suppression and query-based filtering differ; disabled suppression does not prove that no exclusions exist. Do not copy query text or exclusion values. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — scheduled-rules-overview](https://learn.microsoft.com/en-us/azure/sentinel/scheduled-rules-overview), [Microsoft Learn — create-analytics-rules](https://learn.microsoft.com/en-us/azure/sentinel/create-analytics-rules), [Microsoft Learn — detection-lifecycle-management-recommendations](https://learn.microsoft.com/en-us/azure/sentinel/detection-lifecycle-management-recommendations)

## SENTINEL-SVC-005 — Alert and Incident Creation Configuration

Review alert aggregation and incident creation settings.

```text
Inspect applicable event grouping, incident creation, incident grouping, grouping criteria and reopen behavior from configuration summaries. Record the intended alert-to-incident behavior and exceptions.
```

**Notes:** Manual-only. Workspace scope. Defender portal correlation and custom detections may differ from workspace-native incident settings. No raw alerts or incidents. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — create-analytics-rules](https://learn.microsoft.com/en-us/azure/sentinel/create-analytics-rules), [Microsoft Learn — scheduled-rules-overview](https://learn.microsoft.com/en-us/azure/sentinel/scheduled-rules-overview), [Microsoft Learn — compare-analytics-rules-custom-detections](https://learn.microsoft.com/en-us/azure/sentinel/compare-analytics-rules-custom-detections)

## SENTINEL-SVC-006 — Entity Mapping and Alert Enrichment

Review mappings and enrichment required for investigations.

```text
Review the approved rule mapping design, entity types and identifier selection, custom details and dynamic alert fields. Check whether each field has a documented purpose and expected source.
```

**Notes:** Manual-only. Workspace scope. Use sanitized configuration summaries only; do not retrieve entity values, alert payloads or sample results. Presence of mapping does not establish field quality. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — map-data-fields-to-entities](https://learn.microsoft.com/en-us/azure/sentinel/map-data-fields-to-entities), [Microsoft Learn — create-analytics-rules](https://learn.microsoft.com/en-us/azure/sentinel/create-analytics-rules)

## SENTINEL-SVC-007 — Detection Dependencies and Scope

Review the approved data and function dependencies of analytics rules.

```text
Request an owner-maintained dependency summary covering required tables, parsers, watchlists, functions and external or cross-workspace references. Compare against INT and DAT evidence.
```

**Notes:** Manual-only. Workspace scope. No traversal of referenced resources, watchlist entries or query execution. Actual telemetry availability belongs to operational queries. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — scheduled-rules-overview](https://learn.microsoft.com/en-us/azure/sentinel/scheduled-rules-overview), [Microsoft Learn — sentinel-solutions](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions)

## SENTINEL-SVC-008 — Detection Lifecycle and Change Control

Review authorization and traceability of detection changes.

```text
Review existing rule version, peer review, deployment approval, test sign-off and rollback evidence; record exceptions and ownership for disabled or retired rules.
```

**Notes:** Manual-only. Workspace scope. Use existing sanitized test summaries only. Do not deploy, migrate, enable or execute detections. See SUP for content provenance. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — detection-lifecycle-management-recommendations](https://learn.microsoft.com/en-us/azure/sentinel/detection-lifecycle-management-recommendations), [Microsoft Learn — ci-cd](https://learn.microsoft.com/en-us/azure/sentinel/ci-cd)

## SENTINEL-SVC-009 — Detection Health and Platform Transition

Review configured health monitoring and migration governance.

```text
Review owner evidence of monitoring for disabled or failing rules, response ownership, platform limits, and applicable migration mapping between Sentinel analytics and Defender custom detections.
```

**Notes:** Manual-only. Workspace scope. Do not run health queries or infer delivery from configured monitoring. Custom detections are a distinct scope; refer to LOG and CFG. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — health-audit](https://learn.microsoft.com/en-us/azure/sentinel/health-audit), [Microsoft Learn — sentinel-service-limits](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-service-limits), [Microsoft Learn — compare-analytics-rules-custom-detections](https://learn.microsoft.com/en-us/azure/sentinel/compare-analytics-rules-custom-detections), [Microsoft Learn — microsoft-sentinel-defender-portal](https://learn.microsoft.com/en-us/azure/sentinel/microsoft-sentinel-defender-portal)
