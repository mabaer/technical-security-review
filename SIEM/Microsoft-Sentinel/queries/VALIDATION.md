# Microsoft Sentinel — Operational Query Validation

Package 1: 20 queries statically reviewed against linked vendor documentation; no native parser or workspace execution. This record is independent of configuration review validation.

| Query ID | Status | Static/schema review | Native execution | Environment/date | Limitations |
| --- | --- | --- | --- | --- | --- |

| SENTINEL-QRY-001 | `static_reviewed` | Documented SecurityAlert; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-002 | `static_reviewed` | Documented SecurityAlert; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-003 | `static_reviewed` | Documented SecurityAlert; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-004 | `static_reviewed` | Documented SecurityIncident, SecurityAlert; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-005 | `static_reviewed` | Documented SecurityIncident; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-006 | `static_reviewed` | Documented SigninLogs; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-007 | `static_reviewed` | Documented DeviceNetworkEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-008 | `static_reviewed` | Documented DeviceNetworkEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-009 | `static_reviewed` | Documented DeviceNetworkEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-010 | `static_reviewed` | Documented DeviceFileEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-011 | `static_reviewed` | Documented SigninLogs; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-012 | `static_reviewed` | Documented AADNonInteractiveUserSignInLogs; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-013 | `static_reviewed` | Documented AuditLogs; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-014 | `static_reviewed` | Documented AuditLogs; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-015 | `static_reviewed` | Documented SigninLogs; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-016 | `static_reviewed` | Documented DeviceProcessEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-017 | `static_reviewed` | Documented DeviceFileEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-018 | `static_reviewed` | Documented DeviceLogonEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-019 | `static_reviewed` | Documented SecurityEvent; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-020 | `static_reviewed` | Documented DeviceProcessEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |

Add one row per published query (including threat-pack queries for this platform). The query header must match its status here. Record evidence without tenant identifiers, real user/device inputs or raw results. Status definitions: [query authoring conventions](../../../docs/QUERY_TEMPLATE.md#validation-and-lifecycle).

## Validation procedure

1. Verify header, ID, filename, index, sources, required inputs, timestamp and bounded independent event branches, matching and output semantics.
2. Compare tables/columns and operators against vendor documentation; record schema assumptions and any unverified feature dependencies.
3. When available, parse/execute in a native approved context (one authorized Log Analytics workspace with required tables); record date, engine, schema and repository revision. Distinguish parser or fixture-only testing from live integration testing.
4. Exercise positive/negative matches, unchanged/empty required inputs, invalid intervals, missing/denied telemetry, join behavior and limits as applicable. Record expected vs observed outcomes with synthetic values and protect evidence outside Git.
5. Update header and validation entry together; do not claim tested from static review alone. Revisit after material query, schema or intelligence changes.

No runtime environment was used. The illustrative foundation template is not a published query and is not included in query counts. Static review does not certify tenant-specific entity serialization, table availability, performance or native syntax compatibility.

### Package 1 native test plan (pending)

| IDs | Representative positive and negative cases |
| --- | --- |
| 001–002 | Full UPN composed from Name + UPNSuffix, legacy full Name, same prefix different suffix, FQDN versus unrelated host, missing/malformed entity array, multiple matching entities in one alert record. |
| 003–005 | Known and unknown alert/incident IDs, duplicate snapshots, equal snapshot timestamps, linked alerts inside/outside time bounds, empty AlertIds, incidents without recent snapshots. |
| 006–010 | Exact IP and alternate IPv6 representation, similar domain suffix and subdomain, trailing-dot host, complete URL with different path case, valid hash lengths and invalid hex, absent hash fields. |
| 011–015 | Known interactive/non-interactive sign-ins, UPN case and aliases, actor versus target and multiple targets, 0/nonzero/empty result codes, no UPN. |
| 016–020 | Known device/account event, different device/UPN, renamed device, 4624/4625 versus unrelated event, absent IP/parent metadata. |
| All | Start-inclusive/end-exclusive boundaries, reversed interval, unchanged/empty/whitespace required parameter, missing/denied source, editor result limits. Verify positive and negative results without recording real customer data in Git. |
