# Security Protection

**Scope and prerequisites:** Microsoft commercial cloud; use existing sanitized owner evidence or read-only portal views filtered to one approved Sentinel workspace. Verify the tenant, subscription and full ARM workspace resource ID independently. Higher, cross-workspace, tenant-wide or external scopes require separate approval. Prefer the Defender portal for Sentinel configuration and Azure resource views for Azure-native settings where applicable. No commands or operational KQL are executed by this module. Do not edit, save, activate, test, run jobs or playbooks, access raw logs, credentials or customer content. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. Empty evidence, denied access, unsupported metadata or absent licensing are not proof of security. See [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles).

## SENTINEL-PRO-001 — UEBA Feature Activation

Review whether User and Entity Behavior Analytics is configured for the workspace.

```text
Inspect approved UEBA configuration or sanitized owner evidence for activation state and applicable workspace/portal scope. Record licensing and applicability.
```

**Notes:** Manual-only. Workspace scope. Do not activate features or query behavior analytics tables. Product settings interfaces may differ by portal and API version. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — enable-entity-behavior-analytics](https://learn.microsoft.com/en-us/azure/sentinel/enable-entity-behavior-analytics), [Microsoft Learn — identify-threats-with-entity-behavior-analytics](https://learn.microsoft.com/en-us/azure/sentinel/identify-threats-with-entity-behavior-analytics)

## SENTINEL-PRO-002 — UEBA Source Coverage and Entity Scope

Review configured UEBA input and identity dependencies.

```text
Request existing evidence of selected source types, supported connectors, identity enrichment dependencies and authorized entity scope. Compare with INT and ACL.
```

**Notes:** Manual-only. Workspace scope. No entity profiles, activity logs, identity records or graph queries. Configured inputs do not prove ingestion or model quality. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — enable-entity-behavior-analytics](https://learn.microsoft.com/en-us/azure/sentinel/enable-entity-behavior-analytics), [Microsoft Learn — identify-threats-with-entity-behavior-analytics](https://learn.microsoft.com/en-us/azure/sentinel/identify-threats-with-entity-behavior-analytics)

## SENTINEL-PRO-003 — Anomaly Detection Configuration

Review governance of applicable built-in or customized anomaly detection.

```text
Review sanitized configuration summaries for enabled anomaly rules or models, source requirements, owners and approved tuning exceptions.
```

**Notes:** Manual-only. Workspace scope. Do not query anomaly results, modify models or run tests. Feature availability may vary. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — identify-threats-with-entity-behavior-analytics](https://learn.microsoft.com/en-us/azure/sentinel/identify-threats-with-entity-behavior-analytics), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/sentinel/best-practices)

## SENTINEL-PRO-004 — Threat Intelligence Source Governance

Review approved threat intelligence integrations.

```text
Review existing inventory of feed types, ownership, authentication method, trust criteria, access scopes, intended consumers and update cadence. Compare connector authorization against INT.
```

**Notes:** Manual-only. Workspace scope. Do not retrieve indicators, credentials, feed payloads or external records. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — use-threat-indicators-in-analytics-rules](https://learn.microsoft.com/en-us/azure/sentinel/use-threat-indicators-in-analytics-rules), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/sentinel/best-practices)

## SENTINEL-PRO-005 — Threat Intelligence Lifecycle and Sharing

Review controls on indicator quality, retention and sharing.

```text
Request existing policy and configuration evidence for confidence handling, expiration, revocation, source markings and approved export/sharing destinations.
```

**Notes:** Manual-only. Workspace scope. No indicator listing or import/export. Tenant-wide and external systems require separate approval. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — use-threat-indicators-in-analytics-rules](https://learn.microsoft.com/en-us/azure/sentinel/use-threat-indicators-in-analytics-rules), [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/sentinel/best-practices)

## SENTINEL-PRO-006 — Watchlist Ownership and Access

Review approved watchlist use and access governance.

```text
Request sanitized owner inventory of watchlist purpose, classification, owner, authorized editors and consumers. Record review cadence and applicable access restrictions.
```

**Notes:** Manual-only. Workspace scope. Do not call watchlist or watchlist-item APIs, retrieve entries, download files or query watchlists. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — watchlists](https://learn.microsoft.com/en-us/azure/sentinel/watchlists), [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles)

## SENTINEL-PRO-007 — Watchlist Integrity and Lifecycle

Review the integrity of enrichment lists used in detections.

```text
Review existing evidence of source verification, approved update process, expiry or refresh requirements, validation and change history for critical watchlists.
```

**Notes:** Manual-only. Workspace scope. Do not open list content or trigger refresh. Configuration review does not prove current content accuracy. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — watchlists](https://learn.microsoft.com/en-us/azure/sentinel/watchlists), [Microsoft Learn — detection-lifecycle-management-recommendations](https://learn.microsoft.com/en-us/azure/sentinel/detection-lifecycle-management-recommendations)

## SENTINEL-PRO-008 — Threat Detection and Enrichment Dependencies

Review security feature dependencies and failure ownership.

```text
Compare approved UEBA, anomaly, intelligence and watchlist dependency summaries with the connector, retention and analytics rule domains. Record documented degradation behavior and alert ownership.
```

**Notes:** Manual-only. Workspace scope. Do not query logs or test detections. Missing feature evidence may reflect licensing, permissions or scope. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/sentinel/best-practices), [Microsoft Learn — identify-threats-with-entity-behavior-analytics](https://learn.microsoft.com/en-us/azure/sentinel/identify-threats-with-entity-behavior-analytics), [Microsoft Learn — use-threat-indicators-in-analytics-rules](https://learn.microsoft.com/en-us/azure/sentinel/use-threat-indicators-in-analytics-rules)

## SENTINEL-PRO-009 — Security Feature Exceptions and Monitoring

Review governance of disabled, unsupported or degraded protection features.

```text
Review existing feature baselines, documented exceptions, monitoring configurations, accountable owners and periodic reassessment criteria. Record portal and licensing applicability.
```

**Notes:** Manual-only. Workspace scope. Do not activate features, generate detections or retrieve operational findings. See LOG for health auditing. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — best-practices](https://learn.microsoft.com/en-us/azure/sentinel/best-practices), [Microsoft Learn — health-audit](https://learn.microsoft.com/en-us/azure/sentinel/health-audit), [Microsoft Learn — microsoft-sentinel-defender-portal](https://learn.microsoft.com/en-us/azure/sentinel/microsoft-sentinel-defender-portal)
