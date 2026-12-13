# Logging & Auditing

**Scope and prerequisites:** Microsoft Entra ID commercial cloud, approved workforce tenant. All checks are manual-only. Independently verify the tenant GUID and read-only access before reviewing existing sanitized owner evidence or authorized portal views. Use least-privilege roles and relevant licensing; do not activate roles, switch tenants, edit settings, export raw logs, initiate tests or access additional systems. If safe viewing is unavailable, stop and request existing sanitized evidence. Keep evidence outside the repository; record revision, UTC, approved scope, collection status, period and visibility limitations. Empty, denied, unavailable or incomplete evidence is not proof of security.

## ENTRA-LOG-001 — Activity Log Category Coverage

Identify expected and available identity activity log types.

```text
In Entra ID > Monitoring & health, review availability of audit, interactive/noninteractive user sign-in, service principal, managed identity and provisioning logs as applicable. Compare expected categories against tenant licenses and enabled workloads.
```

**Notes:** Manual-only. Tenant scope. Record category availability and visibility limits, not event contents. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — concept-diagnostic-settings-logs-options](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/concept-diagnostic-settings-logs-options), [Microsoft Learn — concept-activity-log-schemas](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/concept-activity-log-schemas)

## ENTRA-LOG-002 — Diagnostic Settings and Log Routing

Review configured export categories and destinations.

```text
In Entra ID > Monitoring & health > Diagnostic settings, inspect approved existing settings without editing. Record selected log categories, destination types, approved destination references and disabled or missing expected categories.
```

**Notes:** Manual-only. Tenant scope. Do not navigate to external destinations or create settings. Configuration does not prove ingestion. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — concept-diagnostic-settings-logs-options](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/concept-diagnostic-settings-logs-options), [Microsoft Learn — howto-access-activity-logs](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/howto-access-activity-logs)

## ENTRA-LOG-003 — Native Retention and Archive Policy

Review the effective retention obligations for each available log category.

```text
Compare feature-specific native retention and license availability with the organizational retention requirement. Obtain existing archive-owner evidence for destination retention, lifecycle and deletion policies, including any gaps before routing was enabled.
```

**Notes:** Manual-only. Tenant scope. Do not equate Entra retention with Microsoft 365 Unified Audit Log retention. Archive and destination evidence require separately authorized scope. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — reference-reports-data-retention](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/reference-reports-data-retention), [Microsoft Learn — howto-archive-logs-to-storage-account](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/howto-archive-logs-to-storage-account)

## ENTRA-LOG-004 — Directory Audit Event Coverage Evidence

Review whether expected administrative changes appear in existing evidence.

```text
Request an approved recent time-window summary of directory audit activities covering role assignment, policy changes, group changes and application consent. Compare with known change records, recording category-level coverage and unexplained gaps.
```

**Notes:** Manual-only. Tenant scope. No raw event exports, actor identifiers, modified-property values or generated test changes. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — concept-audit-logs](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/concept-audit-logs), [Microsoft Learn — howto-customize-filter-logs](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/howto-customize-filter-logs)

## ENTRA-LOG-005 — Sign-In Log Coverage Evidence

Review observed authentication telemetry across supported principal types.

```text
Use an approved bounded existing report to compare expected interactive and noninteractive user, service principal and managed identity sign-in categories with recorded coverage. Correlate authentication and Conditional Access evidence with ENTRA-AUTH-009 and ENTRA-ACL-009.
```

**Notes:** Manual-only. Tenant scope. Do not initiate sign-ins, collect IP addresses, user identifiers, device details or token information. Empty reports can reflect license, visibility or latency. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — concept-sign-ins](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/concept-sign-ins), [Microsoft Learn — concept-diagnostic-settings-logs-options](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/concept-diagnostic-settings-logs-options)

## ENTRA-LOG-006 — Provisioning and Synchronization Log Evidence

Review existing monitoring of identity provisioning operations.

```text
Use sanitized existing provisioning and synchronization health summaries for approved jobs. Compare success/failure categories, last observed activity, alerting ownership and unexplained gaps with the approved integration inventory.
```

**Notes:** Manual-only. Tenant scope. No raw provisioning payloads, attribute changes, job restart or synchronization request. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — concept-audit-logs](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/concept-audit-logs), [Microsoft Learn — concept-diagnostic-settings-logs-options](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/concept-diagnostic-settings-logs-options), [Microsoft Learn — howto-customize-filter-logs](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/howto-customize-filter-logs)

## ENTRA-LOG-007 — Central Ingestion and Alert Coverage

Review evidence that configured log routing is operational.

```text
Request destination-owner summaries of most recent ingestion timestamps per expected category, ingestion lag, missing-category alerts and monitored critical administrative events. Compare with configured diagnostic settings and escalation ownership.
```

**Notes:** Manual-only. Tenant scope. No SIEM connection, live alert creation, synthetic events or queries outside the tenant scope. Operational hunting belongs in the SIEM collection. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — howto-access-activity-logs](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/howto-access-activity-logs), [Microsoft Learn — plan-monitoring-and-reporting](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/plan-monitoring-and-reporting)

## ENTRA-LOG-008 — Log Access and Evidence Protection

Review authorization and integrity protections for identity logs.

```text
Review approved roles for reading identity logs and existing destination-owner evidence for access segregation, retention enforcement, deletion authority, export controls and monitoring of configuration changes. Record gaps against organizational evidence-handling policy.
```

**Notes:** Manual-only. Tenant scope. No access grants, log downloads or destination access. Azure resource RBAC is a separate platform. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify feature-specific licensing and role requirements against the referenced documentation.

**References:** [Microsoft Learn — howto-access-activity-logs](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/howto-access-activity-logs), [Microsoft Learn — reference-reports-data-retention](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/reference-reports-data-retention), [Microsoft Learn — howto-archive-logs-to-storage-account](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/howto-archive-logs-to-storage-account)
