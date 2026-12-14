# Operational Query Template and Authoring Conventions

Status: foundation v0.1. Applies to operational queries and threat packs, not configuration checks. See [design principles](DESIGN_PRINCIPLES.md) and [SIEM overview](../SIEM/README.md).

## Identity and file layout

- One independent `.kql` file per query; all metadata is written as KQL `//` comments so the full file can be pasted into the intended editor. No companion metadata file per query, hidden setup, shared function dependency or generator is required.
- IDs: `SENTINEL-QRY-NNN` and `DEFENDERXDR-QRY-NNN`, independently numbered from 001 (minimum three digits; extend past 999). One platform-wide sequence includes recurring and threat-pack queries. IDs are immutable after publication; never reuse an ID. A change of question or evidence semantics needs a new ID; corrections retain the existing ID. Category and title changes do not change identity.
- Filename: lowercase ID followed by a descriptive kebab-case slug, e.g. `sentinel-qry-001-alerts-by-user.kql` (illustrative, not allocated). Place recurring queries in `SIEM/<platform>/queries/<category>/`; threat queries live only in their pack. Index links use the actual path. Do not copy the same query into multiple folders.
- Each platform query README indexes all published query IDs, titles, types, categories and links (including threat packs) at release consolidation. Incremental packages leave README files unchanged; inventory and statistics may lag actual files until consolidation. The per-query header and validation register are maintained with each package. Keep category folders absent until content exists. Keep configuration check and query counts separate; count each query ID once.

## Query types

| Type | Meaning |
| --- | --- |
| `template` | At least one required caller-specific input; adapt before running. |
| `ready-to-run` | No mandatory input changes; documented conservative defaults. Review scope and time range before running. |

A threat pack groups queries by public vulnerability, campaign or threat; its queries retain one of the two types. See [threat-pack conventions](../SIEM/threat-packs/README.md). Type does not imply runtime validation or safety in all environments.

## Categories

Use one primary category; optional tags can cover overlapping use cases. Apply only relevant categories per platform.

| Directory | Purpose |
| --- | --- |
| `alerts-and-incidents` | Alert/incident investigation, timelines and correlation |
| `ioc-search` | IP, URL, domain, hash and other indicator searches |
| `identity-investigation` | Authentication, identities and account activity |
| `host-investigation` | Device, process, file and host activity |
| `network-investigation` | Connections, DNS and network activity |
| `email-investigation` | Message delivery, attachments and links |
| `log-source-health` | Last seen, missing/stale sources and expected inventory |
| `data-ingestion` | Data volume, trends and ingestion patterns |
| `data-quality` | Missing fields, delays and telemetry quality |
| `detection-coverage` | Observed alert activity and telemetry prerequisites (not a proof of coverage) |
| `soc-metrics` | Operational counts, trends and documented metric definitions |

## Header contract

Every file begins with the fields below in order. Values are single-line comments; use `//` continuation lines where useful. Use `None` for genuinely absent inputs or dependencies, not for unknown prerequisites. Include vendor schema references with full URLs. For pack queries add `Threat-Pack:` after `Category:` and link to the pack README via a repository-relative path or identify the pack by its directory name. Pack README is authoritative for intelligence lifecycle; the query header remains authoritative for its own matching semantics.

```kusto
// ID: <PLATFORM>-QRY-<NNN>
// Title: <short descriptive title>
// Type: template | ready-to-run
// Platform: Microsoft Sentinel | Microsoft Defender XDR
// Execution: <specific engine/editor and scope>
// Category: <one category slug>
// Purpose: <question answered>
// Tables: <exact table names or explicitly described discovery scope>
// Prerequisites: <data sources, permissions, schema and feature dependencies>
// Inputs: <name, type, required/optional, example/default and constraints>
// Time: <timestamp field, default UTC window and boundary semantics>
// Output: <row meaning and important columns>
// Limitations: <matching, visibility, truncation, cost and interpretation>
// Validation: draft | static_reviewed | tested | deprecated
// References: <authoritative schema/source URLs>
// Parameters
// <editable let statements>
// Query
// <self-contained query body>
```

The above is a non-executable skeleton, not a published query. Avoid mandatory inputs buried in the query body. Keep notes concise but retain material assumptions. Include relevant source licensing/attribution for adapted code; do not copy proprietary content.

## Parameter and execution rules

- Put editable inputs first, immediately after the header, as native `let` declarations. Use descriptive names (e.g. `p_UserPrincipalName`, `p_DeviceName`, `p_StartTime`, `p_EndTime`). Prefix caller inputs with `p_` to distinguish them from intermediate expressions. Keep all `let` statements and the query body together without blank lines between them; some KQL editors use blank lines as query boundaries.
- Prefer a bounded UTC time interval, e.g. `p_StartTime = ago(24h)` and `p_EndTime = now()` with `>=` and `<`. Choose a shorter default for expensive queries. Explain alternative time semantics if needed. Apply time filters early in every independent event-table branch; inventory tables without event timestamps require an explicit exception. Align the editor time range and retention with the intended window.
- Required inputs use recognizable synthetic sentinel values. Where practical, add a predicate rejecting the unchanged sentinel and empty input, plus invalid/reversed time intervals. Never make an empty required value mean all users, all devices or all indicators. A guard may produce zero rows rather than a runtime error; it is not an authorization boundary. Users must review inputs before execution.
- Do not use wildcard filters or implicit broad fallback for required identities. Explain exact, case-insensitive, suffix, token, substring, URL normalization or hash matching semantics as appropriate. Document optional inputs and the scope change when omitted. For multiple values use a typed dynamic array or explicit inline table and validate its intended contents.
- Prefer explicit tables, early selective predicates, explicit projected columns and meaningful aggregation. Broad discovery (`search`, wildcard `union`) is exceptional: clearly label cost and scope, use short windows and require explicit analyst review. Narrow to known tables after discovery. A row limit does not bound scan cost. Document any caps and resulting incompleteness.
- Queries use authorized existing data only. No management commands, cross-tenant or implicit cross-workspace expansion, external data fetches, writes, response actions, rule deployment, or automatic execution. No secret retrieval or unnecessary raw payloads. Treat even projected identities and security telemetry as sensitive.
- Failures and missing tables are not no-match results. Avoid silently suppressing missing branches; if optional sources are allowed, state exactly what may be omitted and how to verify actual coverage. No hits do not prove absence, security, compromise, or a functioning detection.

### Illustrative parameter layout (not a published query)

This synthetic example is solely to demonstrate the format; no platform table or ID is allocated. Replace the sample identity to see a match.

```kusto
// Parameters
let p_UserPrincipalName = "REPLACE_WITH_USER";
let p_StartTime = ago(24h);
let p_EndTime = now();
// Query (synthetic fixture only)
datatable(UserPrincipalName:string, MinutesAgo:long)["analyst@example.invalid", 5]
| extend EventTime = now() - MinutesAgo * 1m
| where EventTime >= p_StartTime and EventTime < p_EndTime
| where p_StartTime < p_EndTime
| where isnotempty(p_UserPrincipalName) and p_UserPrincipalName != "REPLACE_WITH_USER"
| where UserPrincipalName =~ p_UserPrincipalName
| project EventTime, UserPrincipalName
```

## Validation and lifecycle

Use the existing TSR status vocabulary. Record the current status in each query header; record evidence, environment/date, test inputs, coverage and exceptions in that platform's query `VALIDATION.md`. Update both together only when status genuinely changes. Static inspection is not native syntax or live validation.

| Status | Meaning |
| --- | --- |
| `draft` | Not fully statically reviewed. |
| `static_reviewed` | Header, syntax by inspection, documented schema, bounds, matching semantics and read-only design reviewed; no native execution claim. |
| `tested` | Native query executed with documented scope, schema, representative positive and negative inputs and expected results; record limitations and test date. |
| `deprecated` | Retained for history with reason and replacement if available; do not use for current investigations. |

Before publishing an incremental package, check ID and filename consistency, source references, required parameters, branch time bounds, joins/aggregation, result semantics, sensitive output and missing-data behavior. At release consolidation, reconcile README inventories, counts and index links against all implemented files. Native tests should include known matching/nonmatching records, unchanged/empty required input, invalid time interval, missing telemetry/access, and result limits where applicable. Use synthetic data when possible. A fixture-only test or parser check is useful but insufficient to claim target-platform runtime compatibility; record partial testing separately. Reassess schema or semantic changes; do not silently inherit tested status. Preserve repository revision with evidence, not actual customer results in Git.

## References

- [Kusto let statement](https://learn.microsoft.com/en-us/kusto/query/let-statement)
- [Kusto query best practices](https://learn.microsoft.com/en-us/kusto/query/best-practices)
- [Azure Monitor query optimization](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/query-optimization)
- [Advanced hunting best practices](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-best-practices)
