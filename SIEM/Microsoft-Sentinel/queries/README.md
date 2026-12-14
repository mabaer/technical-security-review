# Microsoft Sentinel — Operational Queries

Status: initial collection implemented for v0.1.0 preview; 62 queries (34 templates, 28 ready-to-run), all `static_reviewed`; native execution pending. This is separate from the [configuration review](../README.md), ARM collectors and configuration validation.

## Scope and usage

Initial target: Microsoft Sentinel Log Analytics workspace, using its analytics-tier workspace tables and a Logs/KQL experience supporting the named tables. Use one independently authorized tenant and workspace; verify the selected scope and editor time range before executing. Unified Defender advanced hunting can expose Sentinel data, but compatibility with workspace KQL is not assumed. Data lake, cross-workspace and other execution modes are outside the initial baseline.

Use existing authorized log-query access to the named tables; workspace ARM reader alone does not establish log access. Required connectors, table plans, retention, fields, access and feature availability vary. Prefer `TimeGenerated` for workspace event windows unless the table semantics call for another documented column. Streamed Defender tables can contain a distinct `Timestamp`; do not equate the two without reviewing their semantics.

Open the selected `.kql` file, review its header, adapt all required `let` inputs, align the editor time range and run the complete query. Begin with a short approved window, then expand only if needed. Review query errors, truncation, permissions and actual source coverage; protect results outside Git. There is no batch runner or connection to `collect-all.ps1`.

## Query inventory

55 recurring queries. Select a category or search by stable ID.

### Alerts and Incidents

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| SENTINEL-QRY-001 | Alerts by User | `template` | `alerts-and-incidents` | [KQL](alerts-and-incidents/sentinel-qry-001-alerts-by-user.kql) |
| SENTINEL-QRY-002 | Alerts by Device | `template` | `alerts-and-incidents` | [KQL](alerts-and-incidents/sentinel-qry-002-alerts-by-device.kql) |
| SENTINEL-QRY-003 | Alert Details by ID | `template` | `alerts-and-incidents` | [KQL](alerts-and-incidents/sentinel-qry-003-alert-details-by-id.kql) |
| SENTINEL-QRY-004 | Alerts Linked to Incident | `template` | `alerts-and-incidents` | [KQL](alerts-and-incidents/sentinel-qry-004-alerts-linked-to-incident.kql) |
| SENTINEL-QRY-005 | Recent Incident Snapshots | `ready-to-run` | `alerts-and-incidents` | [KQL](alerts-and-incidents/sentinel-qry-005-recent-incident-snapshots.kql) |

### IOC Search

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| SENTINEL-QRY-006 | IP in Interactive Sign-ins | `template` | `ioc-search` | [KQL](ioc-search/sentinel-qry-006-ip-in-interactive-sign-ins.kql) |
| SENTINEL-QRY-007 | IP in Endpoint Network Events | `template` | `ioc-search` | [KQL](ioc-search/sentinel-qry-007-ip-in-endpoint-network-events.kql) |
| SENTINEL-QRY-008 | Domain in Endpoint Network Events | `template` | `ioc-search` | [KQL](ioc-search/sentinel-qry-008-domain-in-endpoint-network-events.kql) |
| SENTINEL-QRY-009 | URL in Endpoint Network Events | `template` | `ioc-search` | [KQL](ioc-search/sentinel-qry-009-url-in-endpoint-network-events.kql) |
| SENTINEL-QRY-010 | Hash in Endpoint File Events | `template` | `ioc-search` | [KQL](ioc-search/sentinel-qry-010-hash-in-endpoint-file-events.kql) |

### Identity Investigation

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| SENTINEL-QRY-011 | Interactive Sign-ins by User | `template` | `identity-investigation` | [KQL](identity-investigation/sentinel-qry-011-interactive-sign-ins-by-user.kql) |
| SENTINEL-QRY-012 | Non-interactive Sign-ins by User | `template` | `identity-investigation` | [KQL](identity-investigation/sentinel-qry-012-non-interactive-sign-ins-by-user.kql) |
| SENTINEL-QRY-013 | Directory Audit by Initiating User | `template` | `identity-investigation` | [KQL](identity-investigation/sentinel-qry-013-directory-audit-by-initiating-user.kql) |
| SENTINEL-QRY-014 | Directory Audit by Target User | `template` | `identity-investigation` | [KQL](identity-investigation/sentinel-qry-014-directory-audit-by-target-user.kql) |
| SENTINEL-QRY-015 | Interactive Sign-in Failures by User | `ready-to-run` | `identity-investigation` | [KQL](identity-investigation/sentinel-qry-015-interactive-sign-in-failures-by-user.kql) |

### Host Investigation

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| SENTINEL-QRY-016 | Endpoint Process Events by Device | `template` | `host-investigation` | [KQL](host-investigation/sentinel-qry-016-endpoint-process-events-by-device.kql) |
| SENTINEL-QRY-017 | Endpoint File Events by Device | `template` | `host-investigation` | [KQL](host-investigation/sentinel-qry-017-endpoint-file-events-by-device.kql) |
| SENTINEL-QRY-018 | Endpoint Logon Events by Device | `template` | `host-investigation` | [KQL](host-investigation/sentinel-qry-018-endpoint-logon-events-by-device.kql) |
| SENTINEL-QRY-019 | Windows Logon Events by Computer | `template` | `host-investigation` | [KQL](host-investigation/sentinel-qry-019-windows-logon-events-by-computer.kql) |
| SENTINEL-QRY-020 | Endpoint Process Events by User | `template` | `host-investigation` | [KQL](host-investigation/sentinel-qry-020-endpoint-process-events-by-user.kql) |

### Network Investigation

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| SENTINEL-QRY-021 | Endpoint Network Events by Device | `template` | `network-investigation` | [KQL](network-investigation/sentinel-qry-021-endpoint-network-events-by-device.kql) |
| SENTINEL-QRY-022 | Endpoint Network Events by Remote Port | `template` | `network-investigation` | [KQL](network-investigation/sentinel-qry-022-endpoint-network-events-by-remote-port.kql) |
| SENTINEL-QRY-023 | Endpoint Network Events by Process | `template` | `network-investigation` | [KQL](network-investigation/sentinel-qry-023-endpoint-network-events-by-process.kql) |
| SENTINEL-QRY-024 | CEF Network Events by IP | `template` | `network-investigation` | [KQL](network-investigation/sentinel-qry-024-cef-network-events-by-ip.kql) |
| SENTINEL-QRY-025 | CEF Network Events by Source and Destination | `template` | `network-investigation` | [KQL](network-investigation/sentinel-qry-025-cef-network-events-by-source-and-destination.kql) |

### Email Investigation

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| SENTINEL-QRY-026 | Email Events by Sender | `template` | `email-investigation` | [KQL](email-investigation/sentinel-qry-026-email-events-by-sender.kql) |
| SENTINEL-QRY-027 | Email Events by Recipient | `template` | `email-investigation` | [KQL](email-investigation/sentinel-qry-027-email-events-by-recipient.kql) |
| SENTINEL-QRY-028 | Email Events by Network Message ID | `template` | `email-investigation` | [KQL](email-investigation/sentinel-qry-028-email-events-by-network-message-id.kql) |
| SENTINEL-QRY-029 | Email Attachments by SHA256 | `template` | `email-investigation` | [KQL](email-investigation/sentinel-qry-029-email-attachments-by-sha256.kql) |
| SENTINEL-QRY-030 | Email URLs by Exact URL | `template` | `email-investigation` | [KQL](email-investigation/sentinel-qry-030-email-urls-by-exact-url.kql) |

### Log Source Health

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| SENTINEL-QRY-031 | Heartbeat Last Seen by Computer | `ready-to-run` | `log-source-health` | [KQL](log-source-health/sentinel-qry-031-heartbeat-last-seen-by-computer.kql) |
| SENTINEL-QRY-032 | Stale Observed Heartbeat Computers | `ready-to-run` | `log-source-health` | [KQL](log-source-health/sentinel-qry-032-stale-observed-heartbeat-computers.kql) |
| SENTINEL-QRY-033 | Expected Computers Without Recent Heartbeats | `template` | `log-source-health` | [KQL](log-source-health/sentinel-qry-033-expected-computers-without-recent-heartbeats.kql) |
| SENTINEL-QRY-034 | Syslog Last Seen by Originating Computer | `ready-to-run` | `log-source-health` | [KQL](log-source-health/sentinel-qry-034-syslog-last-seen-by-originating-computer.kql) |
| SENTINEL-QRY-035 | CEF Last Seen by Reporting Device | `ready-to-run` | `log-source-health` | [KQL](log-source-health/sentinel-qry-035-cef-last-seen-by-reporting-device.kql) |

### Data Ingestion

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| SENTINEL-QRY-036 | Reported Ingestion Volume by Table | `ready-to-run` | `data-ingestion` | [KQL](data-ingestion/sentinel-qry-036-reported-ingestion-volume-by-table.kql) |
| SENTINEL-QRY-037 | Daily Reported Ingestion Trend by Table | `ready-to-run` | `data-ingestion` | [KQL](data-ingestion/sentinel-qry-037-daily-reported-ingestion-trend-by-table.kql) |
| SENTINEL-QRY-038 | Hourly Reported Ingestion for Selected Table | `template` | `data-ingestion` | [KQL](data-ingestion/sentinel-qry-038-hourly-reported-ingestion-for-selected-table.kql) |
| SENTINEL-QRY-039 | Reported Ingestion Change Versus Previous Week | `ready-to-run` | `data-ingestion` | [KQL](data-ingestion/sentinel-qry-039-reported-ingestion-change-versus-previous-week.kql) |
| SENTINEL-QRY-040 | Reported Ingestion Volume by Table Plan | `ready-to-run` | `data-ingestion` | [KQL](data-ingestion/sentinel-qry-040-reported-ingestion-volume-by-table-plan.kql) |

### Data Quality

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| SENTINEL-QRY-041 | Interactive Sign-in Ingestion Latency by Application | `ready-to-run` | `data-quality` | [KQL](data-quality/sentinel-qry-041-interactive-sign-in-ingestion-latency-by-application.kql) |
| SENTINEL-QRY-042 | Windows Security Event Ingestion Latency by Computer | `ready-to-run` | `data-quality` | [KQL](data-quality/sentinel-qry-042-windows-security-event-ingestion-latency-by-computer.kql) |
| SENTINEL-QRY-043 | Interactive Sign-in Missing Investigation Fields | `ready-to-run` | `data-quality` | [KQL](data-quality/sentinel-qry-043-interactive-sign-in-missing-investigation-fields.kql) |
| SENTINEL-QRY-044 | Windows Logon Missing Investigation Fields | `ready-to-run` | `data-quality` | [KQL](data-quality/sentinel-qry-044-windows-logon-missing-investigation-fields.kql) |
| SENTINEL-QRY-045 | Alert Activity Timestamp Quality | `ready-to-run` | `data-quality` | [KQL](data-quality/sentinel-qry-045-alert-activity-timestamp-quality.kql) |

### Detection Coverage

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| SENTINEL-QRY-046 | Observed Alert Activity by Type | `ready-to-run` | `detection-coverage` | [KQL](detection-coverage/sentinel-qry-046-observed-alert-activity-by-type.kql) |
| SENTINEL-QRY-047 | Observed MITRE ATT&CK Tactic Activity | `ready-to-run` | `detection-coverage` | [KQL](detection-coverage/sentinel-qry-047-observed-mitre-att-ck-tactic-activity.kql) |
| SENTINEL-QRY-048 | Analytics Rule Execution Health Summary | `ready-to-run` | `detection-coverage` | [KQL](detection-coverage/sentinel-qry-048-analytics-rule-execution-health-summary.kql) |
| SENTINEL-QRY-049 | Analytics Rule Failure Records by Resource ID | `template` | `detection-coverage` | [KQL](detection-coverage/sentinel-qry-049-analytics-rule-failure-records-by-resource-id.kql) |
| SENTINEL-QRY-050 | Expected Detection Tables With Reported Usage | `template` | `detection-coverage` | [KQL](detection-coverage/sentinel-qry-050-expected-detection-tables-with-reported-usage.kql) |

### SOC Metrics

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| SENTINEL-QRY-051 | Daily Observed Incident Creations | `ready-to-run` | `soc-metrics` | [KQL](soc-metrics/sentinel-qry-051-daily-observed-incident-creations.kql) |
| SENTINEL-QRY-052 | Incident Creation Cohort Severity Distribution | `ready-to-run` | `soc-metrics` | [KQL](soc-metrics/sentinel-qry-052-incident-creation-cohort-severity-distribution.kql) |
| SENTINEL-QRY-053 | Incident Creation Cohort Time to Closure | `ready-to-run` | `soc-metrics` | [KQL](soc-metrics/sentinel-qry-053-incident-creation-cohort-time-to-closure.kql) |
| SENTINEL-QRY-054 | Observed Open Incident Backlog and Age | `ready-to-run` | `soc-metrics` | [KQL](soc-metrics/sentinel-qry-054-observed-open-incident-backlog-and-age.kql) |
| SENTINEL-QRY-055 | Closed Incident Creation Cohort Classification | `ready-to-run` | `soc-metrics` | [KQL](soc-metrics/sentinel-qry-055-closed-incident-creation-cohort-classification.kql) |

## Threat-specific queries

7 queries stored in their original [threat packs](../../threat-packs/README.md); all initial packs are archived historical references. Review intelligence before use.

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| SENTINEL-QRY-056 | MOVEit Human2 Web Shell File Events | `template` | `host-investigation` | [KQL](../../threat-packs/2026/CVE-2023-34362/Microsoft-Sentinel/sentinel-qry-056-moveit-human2-file-events.kql) |
| SENTINEL-QRY-057 | MOVEit Human2 IIS Requests | `template` | `network-investigation` | [KQL](../../threat-packs/2026/CVE-2023-34362/Microsoft-Sentinel/sentinel-qry-057-moveit-human2-iis-requests.kql) |
| SENTINEL-QRY-058 | SUNBURST Domain in DNS Events | `ready-to-run` | `ioc-search` | [KQL](../../threat-packs/2026/solarwinds-sunburst/Microsoft-Sentinel/sentinel-qry-058-sunburst-dns-domain.kql) |
| SENTINEL-QRY-059 | SUNBURST Domain in Endpoint Network Events | `ready-to-run` | `ioc-search` | [KQL](../../threat-packs/2026/solarwinds-sunburst/Microsoft-Sentinel/sentinel-qry-059-sunburst-network-domain.kql) |
| SENTINEL-QRY-060 | SUNBURST Published DLL Hashes in File Events | `ready-to-run` | `ioc-search` | [KQL](../../threat-packs/2026/solarwinds-sunburst/Microsoft-Sentinel/sentinel-qry-060-sunburst-dll-hashes.kql) |
| SENTINEL-QRY-061 | WannaCry Published SHA1 in File Events | `ready-to-run` | `ioc-search` | [KQL](../../threat-packs/2026/wannacry/Microsoft-Sentinel/sentinel-qry-061-wannacry-file-hashes.kql) |
| SENTINEL-QRY-062 | WannaCry Published SHA1 in Process Events | `ready-to-run` | `ioc-search` | [KQL](../../threat-packs/2026/wannacry/Microsoft-Sentinel/sentinel-qry-062-wannacry-process-hashes.kql) |

62 allocated IDs (001–062); count each query once. See [validation](VALIDATION.md) and [roadmap](../../../docs/SIEM_QUERY_OUTLOOK.md).

## Investigation and engineering notes

- Alert user/device queries match documented top-level mapped entities, not arbitrary text or all related alerts. The user query requires a full UPN, reconstructs the UPN from Name and UPNSuffix and handles legacy full Name values. Incident queries use snapshot ingestion time; linked alerts have an independently bounded TimeGenerated window.
- IOC matching is table-specific: IPs are exact text, domains are exact normalized hostnames, URLs are exact case-sensitive strings, and file hashes are checked by algorithm length. No network lookups or wildcard discovery. Other connectors and telemetry require separate queries.
- Endpoint queries require the named Defender for Endpoint event tables actually streamed into the selected Sentinel workspace; native Defender advanced hunting is not assumed. Windows SecurityEvent is a separate source. A missing table/denied access is an error, not evidence of no activity.
- Raw command lines, alert descriptions, raw entity bags, URL strings in IOC output and directory modified-property values are intentionally omitted. Projected identifiers and paths still require protection. Results are not capped by these queries; use short approved windows and check editor truncation.

- Expected-source comparisons require a separately maintained inventory. Usage records describe reported ingestion; missing intervals are not automatically zero. Ingestion time is approximate.
- Observed alerts and tactics are not validated detection coverage. Incident metrics deduplicate observed snapshots; an older incident without a snapshot in the lookback may be absent. Time to closure is not an SLA or MTTR measure.

## References

- [Query template and authoring conventions](../../../docs/QUERY_TEMPLATE.md)
- [Azure Monitor table reference](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/tables-resources)
- [Common Sentinel KQL tasks](https://learn.microsoft.com/en-us/kusto/query/tutorials/common-tasks-microsoft-sentinel)
- [Azure Monitor query optimization](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/query-optimization)
- [Advanced hunting with Sentinel data](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-microsoft-defender)
