# SIEM Query Collection — Outlook

Status: [Operational Query Collection](../SIEM/README.md#operational-query-collection) initial implementation complete for v0.1.0 preview (117 queries, including 12 threat-specific; native execution pending). The [Sentinel configuration review](../SIEM/Microsoft-Sentinel/README.md) remains separate.

## Purpose

Maintain a practical reference of recurring operational queries used in SOC operations, incident response and technical assessments. Start with Sentinel workspace KQL, then native Defender XDR advanced hunting. Add other platforms only when content exists. See [query authoring conventions](QUERY_TEMPLATE.md) for the current structure, categories, IDs and validation methodology.

## Roadmap

| Phase | Scope | Status |
| --- | --- | --- |
| Foundation | Shared format, platform navigation, validation and threat-pack conventions | Established |
| Sentinel package 1 | Alerts and incidents; IOC search; identity investigation; host investigation | Implemented; static review (20 queries) |
| Sentinel package 2 | Network and email investigation; log source health; data ingestion | Implemented; static review (20 queries) |
| Sentinel package 3 | Data quality; detection coverage; SOC metrics | Implemented; static review (15 queries) |
| Defender XDR | Platform-specific operational queries across 10 categories | Implemented; static review (50 queries) |
| Threat packs | Source-backed vulnerability, campaign and malware references | Implemented; 3 archived packs (12 queries) |
| Repository review | Cross-links, consistency, validation inventory and release preparation | Initial desk review and offline regression complete; see [release validation](RELEASE_VALIDATION.md) |
| Native validation | Parser, synthetic and authorized target execution | Outstanding |
| Future expansion | Additional threat packs and meaningful platform-specific use cases | As needed; no committed cadence |

Package boundaries are a proposed implementation order, not a commitment to query counts or unsupported data sources. Defender XDR does not need workspace-ingestion categories unless a meaningful native use case exists. Avoid creating empty category directories.

## Priority use cases

- Alerts for a specific user/device/timeframe, including incident correlation when supported.
- Exact and normalized IP/domain/URL/hash matching; bounded broad discovery only when needed, followed by table-specific searches.
- Last log receipt by host/table, expected sources that stopped reporting, ingestion volumes and deviations, ingestion lag and field completeness.
- Host, identity, network and email investigations; observed detection activity, telemetry prerequisites and interpretable SOC metrics.

Distinguish agent heartbeat from security telemetry. Compare stale sources against an expected inventory; a recently observed set cannot reveal a source that never reported. Absence of results does not prove absence of activity or detection coverage. See the platform-specific query READMEs for actual inventory and limitations.

## References

- [Sentinel query tasks](https://learn.microsoft.com/en-us/kusto/query/tutorials/common-tasks-microsoft-sentinel)
- [Advanced hunting overview](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-overview)
- [Azure Monitor Heartbeat table](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/heartbeat)
