# Microsoft Sentinel — Operational Queries

Status: package 1 implemented; 20 queries (18 templates, 2 ready-to-run), static review only; native execution pending. This is separate from the [configuration review](../README.md), ARM collectors and configuration validation.

## Scope and usage

Initial target: Microsoft Sentinel Log Analytics workspace, using its analytics-tier workspace tables and a Logs/KQL experience supporting the named tables. Use one independently authorized tenant and workspace; verify the selected scope and editor time range before executing. Unified Defender advanced hunting can expose Sentinel data, but compatibility with workspace KQL is not assumed. Data lake, cross-workspace and other execution modes are outside the initial baseline.

Use existing authorized log-query access to the named tables; workspace ARM reader alone does not establish log access. Required connectors, table plans, retention, fields, access and feature availability vary. Prefer `TimeGenerated` for workspace event windows unless the table semantics call for another documented column. Streamed Defender tables can contain a distinct `Timestamp`; do not equate the two without reviewing their semantics.

Open the selected `.kql` file, review its header, adapt all required `let` inputs, align the editor time range and run the complete query. Begin with a short approved window, then expand only if needed. Review query errors, truncation, permissions and actual source coverage; protect results outside Git. There is no batch runner or connection to `collect-all.ps1`.

## Query inventory

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |

| SENTINEL-QRY-001 | Alerts by User | `template` | `alerts-and-incidents` | [KQL](alerts-and-incidents/sentinel-qry-001-alerts-by-user.kql) |
| SENTINEL-QRY-002 | Alerts by Device | `template` | `alerts-and-incidents` | [KQL](alerts-and-incidents/sentinel-qry-002-alerts-by-device.kql) |
| SENTINEL-QRY-003 | Alert Details by ID | `template` | `alerts-and-incidents` | [KQL](alerts-and-incidents/sentinel-qry-003-alert-details-by-id.kql) |
| SENTINEL-QRY-004 | Alerts Linked to Incident | `template` | `alerts-and-incidents` | [KQL](alerts-and-incidents/sentinel-qry-004-alerts-linked-to-incident.kql) |
| SENTINEL-QRY-005 | Recent Incident Snapshots | `ready-to-run` | `alerts-and-incidents` | [KQL](alerts-and-incidents/sentinel-qry-005-recent-incident-snapshots.kql) |
| SENTINEL-QRY-006 | IP in Interactive Sign-ins | `template` | `ioc-search` | [KQL](ioc-search/sentinel-qry-006-ip-in-interactive-sign-ins.kql) |
| SENTINEL-QRY-007 | IP in Endpoint Network Events | `template` | `ioc-search` | [KQL](ioc-search/sentinel-qry-007-ip-in-endpoint-network-events.kql) |
| SENTINEL-QRY-008 | Domain in Endpoint Network Events | `template` | `ioc-search` | [KQL](ioc-search/sentinel-qry-008-domain-in-endpoint-network-events.kql) |
| SENTINEL-QRY-009 | URL in Endpoint Network Events | `template` | `ioc-search` | [KQL](ioc-search/sentinel-qry-009-url-in-endpoint-network-events.kql) |
| SENTINEL-QRY-010 | Hash in Endpoint File Events | `template` | `ioc-search` | [KQL](ioc-search/sentinel-qry-010-hash-in-endpoint-file-events.kql) |
| SENTINEL-QRY-011 | Interactive Sign-ins by User | `template` | `identity-investigation` | [KQL](identity-investigation/sentinel-qry-011-interactive-sign-ins-by-user.kql) |
| SENTINEL-QRY-012 | Non-interactive Sign-ins by User | `template` | `identity-investigation` | [KQL](identity-investigation/sentinel-qry-012-non-interactive-sign-ins-by-user.kql) |
| SENTINEL-QRY-013 | Directory Audit by Initiating User | `template` | `identity-investigation` | [KQL](identity-investigation/sentinel-qry-013-directory-audit-by-initiating-user.kql) |
| SENTINEL-QRY-014 | Directory Audit by Target User | `template` | `identity-investigation` | [KQL](identity-investigation/sentinel-qry-014-directory-audit-by-target-user.kql) |
| SENTINEL-QRY-015 | Interactive Sign-in Failures by User | `ready-to-run` | `identity-investigation` | [KQL](identity-investigation/sentinel-qry-015-interactive-sign-in-failures-by-user.kql) |
| SENTINEL-QRY-016 | Endpoint Process Events by Device | `template` | `host-investigation` | [KQL](host-investigation/sentinel-qry-016-endpoint-process-events-by-device.kql) |
| SENTINEL-QRY-017 | Endpoint File Events by Device | `template` | `host-investigation` | [KQL](host-investigation/sentinel-qry-017-endpoint-file-events-by-device.kql) |
| SENTINEL-QRY-018 | Endpoint Logon Events by Device | `template` | `host-investigation` | [KQL](host-investigation/sentinel-qry-018-endpoint-logon-events-by-device.kql) |
| SENTINEL-QRY-019 | Windows Logon Events by Computer | `template` | `host-investigation` | [KQL](host-investigation/sentinel-qry-019-windows-logon-events-by-computer.kql) |
| SENTINEL-QRY-020 | Endpoint Process Events by User | `template` | `host-investigation` | [KQL](host-investigation/sentinel-qry-020-endpoint-process-events-by-user.kql) |

20 allocated IDs (001–020). Future threat-pack entries link to their original file; count each platform query once. See [roadmap](../../../docs/SIEM_QUERY_OUTLOOK.md) for planned categories and [validation](VALIDATION.md) for evidence status.

## Package 1 usage notes

- Alert user/device queries match documented top-level mapped entities, not arbitrary text or all related alerts. The user query reconstructs the UPN from Name and UPNSuffix and handles legacy full Name values. Incident queries use snapshot ingestion time; linked alerts have an independently bounded TimeGenerated window.
- IOC matching is table-specific: IPs are exact text, domains are exact normalized hostnames, URLs are exact case-sensitive strings, and file hashes are checked by algorithm length. No network lookups or wildcard discovery. Other connectors and telemetry require separate queries.
- Endpoint queries require the named Defender for Endpoint event tables actually streamed into the selected Sentinel workspace; native Defender advanced hunting is not assumed. Windows SecurityEvent is a separate source. A missing table/denied access is an error, not evidence of no activity.
- Raw command lines, alert descriptions, raw entity bags, URL strings in IOC output and directory modified-property values are intentionally omitted. Projected identifiers and paths still require protection. Results are not capped by these queries; use short approved windows and check editor truncation.

## References

- [Query template and authoring conventions](../../../docs/QUERY_TEMPLATE.md)
- [Azure Monitor table reference](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/tables-resources)
- [Common Sentinel KQL tasks](https://learn.microsoft.com/en-us/kusto/query/tutorials/common-tasks-microsoft-sentinel)
- [Azure Monitor query optimization](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/query-optimization)
- [Advanced hunting with Sentinel data](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-microsoft-defender)
