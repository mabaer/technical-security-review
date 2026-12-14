# Microsoft Defender XDR — Operational Queries

Status: initial collection implemented for v0.1.0 preview; 55 queries (32 templates, 23 ready-to-run), all `static_reviewed`; native execution pending. Native Defender XDR advanced hunting is the target; the [platform overview](../README.md) does not claim configuration review coverage.

## Scope and usage

Select one independently authorized tenant and the appropriate hunting context; confirm access to the specific workload/device groups and tables. Required Defender services, licenses, onboarded devices, data coverage, retention and RBAC vary. Use the actual hunting schema; do not assume that a table visible in the editor has populated data or that Sentinel tables and Defender tables are interchangeable.

Use the documented event timestamp (commonly `Timestamp`) for event windows. Inventory tables may require different semantics. Align the editor time range and actual available retention. Advanced hunting query duration, result size and resource limits can affect completeness. Do not assume a common time window or table schema across all Defender services.

Open the selected `.kql` file, review its header, adapt required `let` inputs and run the complete query in the authorized editor. No automated execution, API integration, custom detection deployment or response actions. Keep sensitive output outside Git. Verify known telemetry and query errors before interpreting zero results.

## Query inventory

50 recurring queries. Select a category or search by stable ID.

### Alerts and Incidents

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| DEFENDERXDR-QRY-001 | Alerts by User | `template` | `alerts-and-incidents` | [KQL](alerts-and-incidents/defenderxdr-qry-001-alerts-by-user.kql) |
| DEFENDERXDR-QRY-002 | Alerts by Device | `template` | `alerts-and-incidents` | [KQL](alerts-and-incidents/defenderxdr-qry-002-alerts-by-device.kql) |
| DEFENDERXDR-QRY-003 | Alert Details by ID | `template` | `alerts-and-incidents` | [KQL](alerts-and-incidents/defenderxdr-qry-003-alert-details-by-id.kql) |
| DEFENDERXDR-QRY-004 | Alert Evidence by ID | `template` | `alerts-and-incidents` | [KQL](alerts-and-incidents/defenderxdr-qry-004-alert-evidence-by-id.kql) |
| DEFENDERXDR-QRY-005 | Recent Observed Alerts | `ready-to-run` | `alerts-and-incidents` | [KQL](alerts-and-incidents/defenderxdr-qry-005-recent-observed-alerts.kql) |

### IOC Search

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| DEFENDERXDR-QRY-006 | IP in Endpoint Network Events | `template` | `ioc-search` | [KQL](ioc-search/defenderxdr-qry-006-ip-in-endpoint-network-events.kql) |
| DEFENDERXDR-QRY-007 | Domain in Endpoint Network Events | `template` | `ioc-search` | [KQL](ioc-search/defenderxdr-qry-007-domain-in-endpoint-network-events.kql) |
| DEFENDERXDR-QRY-008 | URL in Endpoint Network Events | `template` | `ioc-search` | [KQL](ioc-search/defenderxdr-qry-008-url-in-endpoint-network-events.kql) |
| DEFENDERXDR-QRY-009 | Hash in Endpoint File Events | `template` | `ioc-search` | [KQL](ioc-search/defenderxdr-qry-009-hash-in-endpoint-file-events.kql) |
| DEFENDERXDR-QRY-010 | Hash in Endpoint Process Events | `template` | `ioc-search` | [KQL](ioc-search/defenderxdr-qry-010-hash-in-endpoint-process-events.kql) |

### Identity Investigation

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| DEFENDERXDR-QRY-011 | Identity Logons by User | `template` | `identity-investigation` | [KQL](identity-investigation/defenderxdr-qry-011-identity-logons-by-user.kql) |
| DEFENDERXDR-QRY-012 | Directory Events by Acting User | `template` | `identity-investigation` | [KQL](identity-investigation/defenderxdr-qry-012-directory-events-by-acting-user.kql) |
| DEFENDERXDR-QRY-013 | Directory Events by Target User | `template` | `identity-investigation` | [KQL](identity-investigation/defenderxdr-qry-013-directory-events-by-target-user.kql) |
| DEFENDERXDR-QRY-014 | Identity Query Events by User | `template` | `identity-investigation` | [KQL](identity-investigation/defenderxdr-qry-014-identity-query-events-by-user.kql) |
| DEFENDERXDR-QRY-015 | Cloud App Activity by Account Object ID | `template` | `identity-investigation` | [KQL](identity-investigation/defenderxdr-qry-015-cloud-app-activity-by-account-object-id.kql) |

### Host Investigation

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| DEFENDERXDR-QRY-016 | Endpoint Process Events by Device | `template` | `host-investigation` | [KQL](host-investigation/defenderxdr-qry-016-endpoint-process-events-by-device.kql) |
| DEFENDERXDR-QRY-017 | Endpoint File Events by Device | `template` | `host-investigation` | [KQL](host-investigation/defenderxdr-qry-017-endpoint-file-events-by-device.kql) |
| DEFENDERXDR-QRY-018 | Endpoint Logon Events by Device | `template` | `host-investigation` | [KQL](host-investigation/defenderxdr-qry-018-endpoint-logon-events-by-device.kql) |
| DEFENDERXDR-QRY-019 | Endpoint Process Events by User | `template` | `host-investigation` | [KQL](host-investigation/defenderxdr-qry-019-endpoint-process-events-by-user.kql) |
| DEFENDERXDR-QRY-020 | Endpoint Registry Events by Device | `template` | `host-investigation` | [KQL](host-investigation/defenderxdr-qry-020-endpoint-registry-events-by-device.kql) |

### Network Investigation

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| DEFENDERXDR-QRY-021 | Endpoint Network Events by Device | `template` | `network-investigation` | [KQL](network-investigation/defenderxdr-qry-021-endpoint-network-events-by-device.kql) |
| DEFENDERXDR-QRY-022 | Endpoint Network Events by Remote Port | `template` | `network-investigation` | [KQL](network-investigation/defenderxdr-qry-022-endpoint-network-events-by-remote-port.kql) |
| DEFENDERXDR-QRY-023 | Endpoint Network Events by Process | `template` | `network-investigation` | [KQL](network-investigation/defenderxdr-qry-023-endpoint-network-events-by-process.kql) |
| DEFENDERXDR-QRY-024 | Endpoint Network Events by Initiating User | `template` | `network-investigation` | [KQL](network-investigation/defenderxdr-qry-024-endpoint-network-events-by-initiating-user.kql) |
| DEFENDERXDR-QRY-025 | Endpoint Remote Destination Summary by Device | `template` | `network-investigation` | [KQL](network-investigation/defenderxdr-qry-025-endpoint-remote-destination-summary-by-device.kql) |

### Email Investigation

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| DEFENDERXDR-QRY-026 | Email Events by Sender | `template` | `email-investigation` | [KQL](email-investigation/defenderxdr-qry-026-email-events-by-sender.kql) |
| DEFENDERXDR-QRY-027 | Email Events by Recipient | `template` | `email-investigation` | [KQL](email-investigation/defenderxdr-qry-027-email-events-by-recipient.kql) |
| DEFENDERXDR-QRY-028 | Email Attachments by SHA256 | `template` | `email-investigation` | [KQL](email-investigation/defenderxdr-qry-028-email-attachments-by-sha256.kql) |
| DEFENDERXDR-QRY-029 | Email URLs by Exact URL | `template` | `email-investigation` | [KQL](email-investigation/defenderxdr-qry-029-email-urls-by-exact-url.kql) |
| DEFENDERXDR-QRY-030 | Email Post-Delivery Events by Message ID | `template` | `email-investigation` | [KQL](email-investigation/defenderxdr-qry-030-email-post-delivery-events-by-message-id.kql) |

### Log Source Health

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| DEFENDERXDR-QRY-031 | Latest Observed Device Snapshots | `ready-to-run` | `log-source-health` | [KQL](log-source-health/defenderxdr-qry-031-latest-observed-device-snapshots.kql) |
| DEFENDERXDR-QRY-032 | Stale Observed Onboarded Device Snapshots | `ready-to-run` | `log-source-health` | [KQL](log-source-health/defenderxdr-qry-032-stale-observed-onboarded-device-snapshots.kql) |
| DEFENDERXDR-QRY-033 | Expected Device IDs Without Recent Snapshots | `template` | `log-source-health` | [KQL](log-source-health/defenderxdr-qry-033-expected-device-ids-without-recent-snapshots.kql) |
| DEFENDERXDR-QRY-034 | Observed Onboarded Device Sensor Health Distribution | `ready-to-run` | `log-source-health` | [KQL](log-source-health/defenderxdr-qry-034-observed-onboarded-device-sensor-health-distribution.kql) |
| DEFENDERXDR-QRY-035 | Endpoint Process Telemetry Last Seen by Device | `ready-to-run` | `log-source-health` | [KQL](log-source-health/defenderxdr-qry-035-endpoint-process-telemetry-last-seen-by-device.kql) |

### Data Quality

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| DEFENDERXDR-QRY-036 | Endpoint File Event Hash Availability | `ready-to-run` | `data-quality` | [KQL](data-quality/defenderxdr-qry-036-endpoint-file-event-hash-availability.kql) |
| DEFENDERXDR-QRY-037 | Endpoint Process Event Hash Availability | `ready-to-run` | `data-quality` | [KQL](data-quality/defenderxdr-qry-037-endpoint-process-event-hash-availability.kql) |
| DEFENDERXDR-QRY-038 | Endpoint Network Missing Investigation Fields | `ready-to-run` | `data-quality` | [KQL](data-quality/defenderxdr-qry-038-endpoint-network-missing-investigation-fields.kql) |
| DEFENDERXDR-QRY-039 | Email Missing Correlation Fields | `ready-to-run` | `data-quality` | [KQL](data-quality/defenderxdr-qry-039-email-missing-correlation-fields.kql) |
| DEFENDERXDR-QRY-040 | Endpoint Process Account Identifier Availability | `ready-to-run` | `data-quality` | [KQL](data-quality/defenderxdr-qry-040-endpoint-process-account-identifier-availability.kql) |

### Detection Coverage

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| DEFENDERXDR-QRY-041 | Observed Alert Activity by Title | `ready-to-run` | `detection-coverage` | [KQL](detection-coverage/defenderxdr-qry-041-observed-alert-activity-by-title.kql) |
| DEFENDERXDR-QRY-042 | Observed MITRE ATT&CK Technique Activity | `ready-to-run` | `detection-coverage` | [KQL](detection-coverage/defenderxdr-qry-042-observed-mitre-att-ck-technique-activity.kql) |
| DEFENDERXDR-QRY-043 | Observed Alert Activity by Detection Source | `ready-to-run` | `detection-coverage` | [KQL](detection-coverage/defenderxdr-qry-043-observed-alert-activity-by-detection-source.kql) |
| DEFENDERXDR-QRY-044 | Endpoint Detection Telemetry by Device ID | `template` | `detection-coverage` | [KQL](detection-coverage/defenderxdr-qry-044-endpoint-detection-telemetry-by-device-id.kql) |
| DEFENDERXDR-QRY-045 | Observed Workload Telemetry Availability | `ready-to-run` | `detection-coverage` | [KQL](detection-coverage/defenderxdr-qry-045-observed-workload-telemetry-availability.kql) |

### SOC Metrics

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| DEFENDERXDR-QRY-046 | Daily First Observed Alert Activity | `ready-to-run` | `soc-metrics` | [KQL](soc-metrics/defenderxdr-qry-046-daily-first-observed-alert-activity.kql) |
| DEFENDERXDR-QRY-047 | Observed Alert Severity Distribution | `ready-to-run` | `soc-metrics` | [KQL](soc-metrics/defenderxdr-qry-047-observed-alert-severity-distribution.kql) |
| DEFENDERXDR-QRY-048 | Alert Evidence Linked Devices by Role | `ready-to-run` | `soc-metrics` | [KQL](soc-metrics/defenderxdr-qry-048-alert-evidence-linked-devices-by-role.kql) |
| DEFENDERXDR-QRY-049 | Alert Evidence Linked Identities by Role | `ready-to-run` | `soc-metrics` | [KQL](soc-metrics/defenderxdr-qry-049-alert-evidence-linked-identities-by-role.kql) |
| DEFENDERXDR-QRY-050 | Observed Alert Evidence Availability | `ready-to-run` | `soc-metrics` | [KQL](soc-metrics/defenderxdr-qry-050-observed-alert-evidence-availability.kql) |

## Threat-specific queries

5 queries stored in their original [threat packs](../../threat-packs/README.md); all initial packs are archived historical references. Review intelligence before use.

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |
| DEFENDERXDR-QRY-051 | MOVEit Human2 Web Shell File Events | `template` | `host-investigation` | [KQL](../../threat-packs/2026/CVE-2023-34362/Microsoft-Defender-XDR/defenderxdr-qry-051-moveit-human2-file-events.kql) |
| DEFENDERXDR-QRY-052 | SUNBURST Domain in Endpoint Network Events | `ready-to-run` | `ioc-search` | [KQL](../../threat-packs/2026/solarwinds-sunburst/Microsoft-Defender-XDR/defenderxdr-qry-052-sunburst-network-domain.kql) |
| DEFENDERXDR-QRY-053 | SUNBURST Published DLL Hashes in File Events | `ready-to-run` | `ioc-search` | [KQL](../../threat-packs/2026/solarwinds-sunburst/Microsoft-Defender-XDR/defenderxdr-qry-053-sunburst-dll-hashes.kql) |
| DEFENDERXDR-QRY-054 | WannaCry Published SHA1 in File Events | `ready-to-run` | `ioc-search` | [KQL](../../threat-packs/2026/wannacry/Microsoft-Defender-XDR/defenderxdr-qry-054-wannacry-file-hashes.kql) |
| DEFENDERXDR-QRY-055 | WannaCry Published SHA1 in Process Events | `ready-to-run` | `ioc-search` | [KQL](../../threat-packs/2026/wannacry/Microsoft-Defender-XDR/defenderxdr-qry-055-wannacry-process-hashes.kql) |

55 allocated IDs (001–055); count each query once. See [validation](VALIDATION.md) and [roadmap](../../../docs/SIEM_QUERY_OUTLOOK.md).

## Investigation and engineering notes

- Alert metadata and evidence are correlated by AlertId within bounded time windows. Evidence-linked entities are not necessarily compromised. The observed alert scope may include Sentinel alerts.
- Hash availability varies; missing SHA256 is not by itself a defect. Endpoint and email searches use their documented workload tables.
- Device snapshots, sensor state and event activity are distinct observations. Expected device lists must be valid in their entirety; an invalid list returns no rows, not a clean health result.
- Observed ATT&CK techniques and representative workload activity do not prove detection effectiveness. Native incident lifecycle metrics are outside this baseline. Multi-table queries require the named tables.

## References

- [Query template and authoring conventions](../../../docs/QUERY_TEMPLATE.md)
- [Advanced hunting overview](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-overview)
- [Advanced hunting schema](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-schema-tables)
- [Advanced hunting best practices](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-best-practices)
