# Microsoft Defender XDR — Operational Query Validation

Foundation only. No query IDs allocated, no queries statically reviewed, parsed or executed. This record is independent of configuration review validation.

| Query ID | Status | Static/schema review | Native execution | Environment/date | Limitations |
| --- | --- | --- | --- | --- | --- |

Add one row per published query (including threat-pack queries for this platform). The query header must match its status here. Record evidence without tenant identifiers, real user/device inputs or raw results. Status definitions: [query authoring conventions](../../../docs/QUERY_TEMPLATE.md#validation-and-lifecycle).

## Validation procedure

1. Verify header, ID, filename, index, sources, required inputs, timestamp and bounded independent event branches, matching and output semantics.
2. Compare tables/columns and operators against vendor documentation; record schema assumptions and any unverified feature dependencies.
3. When available, parse/execute in a native approved context (one authorized Defender tenant with required workload telemetry); record date, engine, schema and repository revision. Distinguish parser or fixture-only testing from live integration testing.
4. Exercise positive/negative matches, unchanged/empty required inputs, invalid intervals, missing/denied telemetry, join behavior and limits as applicable. Record expected vs observed outcomes with synthetic values and protect evidence outside Git.
5. Update header and validation entry together; do not claim tested from static review alone. Revisit after material query, schema or intelligence changes.

No runtime environment was used for the foundation. The illustrative template is not a published query and is not included in query counts.
