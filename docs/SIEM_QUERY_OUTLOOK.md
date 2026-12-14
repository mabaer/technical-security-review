# SIEM Query Collection — Outlook

Status: [Microsoft Sentinel configuration review](../SIEM/Microsoft-Sentinel/README.md) implemented (static review; native validation pending). The separate Operational Query Collection remains planned. This note records the intended query expansion of Technical Security Review (TSR).

## Purpose

Maintain a practical, lightweight reference of recurring SIEM and security analytics queries used during SOC operations, incident response, and technical assessments. Each query should be independently reusable and easy to customize. Start with Microsoft Sentinel KQL; keep Microsoft Defender XDR queries separate because their schema and execution environment differ. Add Splunk, Elastic or other platforms only when content exists.

## Proposed structure

```text
SIEM/
  Microsoft-Sentinel/
    checks/                     # SIEM configuration review
    queries/                    # recurring operational queries
      ioc-search.md
      log-source-health.md
      data-ingestion.md
      host-investigation.md
      identity-investigation.md
      detection-coverage.md
      data-quality.md
  Microsoft-Defender-XDR/
    queries/
  Splunk/
    queries/
  Elastic/
    queries/
```

This is a conceptual structure, not a requirement to create empty directories. Defender XDR is a related security analytics platform, not a standalone SIEM.

## Initial backlog

| Category | Questions |
| --- | --- |
| IOC search | Was a URL, domain, IP, hash or other indicator observed? Which tables contain matches? |
| Log source health | Did a particular host provide logs? When was it last seen by table? Which expected sources stopped reporting? |
| Data ingestion | How much data is ingested per table? Which sources changed volume unexpectedly? |
| Data quality | What is the ingestion delay? Are important fields populated? |
| Host investigation | What network, process and authentication activity is associated with a host? |
| Identity investigation | Where and when did a user authenticate? |
| Detection coverage | Which rules generated alerts? Is the required telemetry available for a detection use case? |
| Configuration review | Review RBAC, data connector configuration, retention, analytics rules and auditing independently of operational queries. |

## Lightweight query format

Use a stable query ID (e.g. `SENTINEL-QRY-001`), descriptive title, one or two sentences, a copyable query, and short notes/references where relevant. Automation is not required. Include the intended platform, tables, time window, placeholders and material limitations. Do not mix operational query IDs with configuration check IDs.

## Example questions and caveats

- URL search: start with a short, explicit time window and a literal test URL; identify matching tables before querying a specific schema. Broad searches can be expensive, and encoded or truncated values may not match.
- Host log availability: distinguish agent heartbeat from actual records in the expected security log tables. Group by a reliable host identifier and table where possible. Missing events do not prove an outage; source coverage, retention, permissions, filters and ingestion delay may explain gaps.
- Stale log sources: compare against an expected source inventory; a query restricted to recently observed sources cannot discover a source that never reported in that window.
- Keep real organizational hostnames, tenant identifiers, user identities, tokens, incident data and proprietary query content out of the public repository. Use synthetic placeholders and generic query logic.
- Queries are read-only but can consume capacity, incur query charges, produce sensitive results and generate audit records. Use narrow time ranges and authorized workspaces. Record platform/schema validation before claiming a query is tested.

## References

- [KQL search operator](https://learn.microsoft.com/en-us/kusto/query/search-operator)
- [Common tasks with KQL for Microsoft Sentinel](https://learn.microsoft.com/en-us/kusto/query/tutorials/common-tasks-microsoft-sentinel)
- [Azure Monitor Heartbeat table](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/heartbeat)
- [Azure Monitor log query optimization](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/query-optimization)
