# Microsoft Defender XDR — Operational Query Validation

Package 1: 20 query IDs allocated and statically reviewed against public Microsoft Learn schemas. No native parsing or execution performed. This record is independent of configuration review validation.

| Query ID | Status | Static/schema review | Native execution | Environment/date | Limitations |
| --- | --- | --- | --- | --- | --- |
| DEFENDERXDR-QRY-001 | `static_reviewed` | Documented AlertEvidence, AlertInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-002 | `static_reviewed` | Documented AlertEvidence, AlertInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-003 | `static_reviewed` | Documented AlertInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-004 | `static_reviewed` | Documented AlertEvidence; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-005 | `static_reviewed` | Documented AlertInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-006 | `static_reviewed` | Documented DeviceNetworkEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-007 | `static_reviewed` | Documented DeviceNetworkEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-008 | `static_reviewed` | Documented DeviceNetworkEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-009 | `static_reviewed` | Documented DeviceFileEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-010 | `static_reviewed` | Documented DeviceProcessEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-011 | `static_reviewed` | Documented IdentityLogonEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-012 | `static_reviewed` | Documented IdentityDirectoryEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-013 | `static_reviewed` | Documented IdentityDirectoryEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-014 | `static_reviewed` | Documented IdentityQueryEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-015 | `static_reviewed` | Documented CloudAppEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-016 | `static_reviewed` | Documented DeviceProcessEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-017 | `static_reviewed` | Documented DeviceFileEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-018 | `static_reviewed` | Documented DeviceLogonEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-019 | `static_reviewed` | Documented DeviceProcessEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-020 | `static_reviewed` | Documented DeviceRegistryEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |

Add one row per published query (including threat-pack queries for this platform). The query header must match its status here. Record evidence without tenant identifiers, real user/device inputs or raw results. Status definitions: [query authoring conventions](../../../docs/QUERY_TEMPLATE.md#validation-and-lifecycle).

## Validation procedure

1. Verify header, ID, filename, index (at release consolidation), sources, required inputs, timestamp and bounded independent event branches, matching and output semantics.
2. Compare tables/columns and operators against vendor documentation; record schema assumptions and any unverified feature dependencies.
3. When available, parse/execute in a native approved context (one authorized Defender tenant with required workload telemetry); record date, engine, schema and repository revision. Distinguish parser or fixture-only testing from live integration testing.
4. Exercise positive/negative matches, unchanged/empty required inputs, invalid intervals, missing/denied telemetry, join behavior and limits as applicable. Record expected vs observed outcomes with synthetic values and protect evidence outside Git.
5. Update header and validation entry together; do not claim tested from static review alone. Revisit after material query, schema or intelligence changes.

No runtime environment was used for the foundation or Package 1. The illustrative template is not a published query and is not included in query counts.

## Package 1 native test plan (pending)

| IDs | Representative positive and negative cases |
| --- | --- |
| 001–002 | Exact matching evidence, case variants, different UPN suffix/FQDN, multiple evidence rows per alert, missing IDs, metadata or evidence outside window, repeated and tied alert snapshots. |
| 003–005 | Known and unknown IDs, case differences, evidence role/direction, missing evidence fields, repeated metadata versions and alert without recent records. |
| 006–008 | Local and remote IP matches, alternate IPv6 spelling, host-only and full URL records, trailing dot/case, deceptive suffix, subdomain, malformed host and URL, differing URL path case. |
| 009–010 | MD5/SHA1/SHA256 matching, invalid lengths/hex, empty hash fields, initiating-process-only hash, file record versus process event. |
| 011–015 | Known UPN and alias, actor versus target, missing UPN, identity source limitations, matching GUID and incorrect/malformed GUID, disconnected cloud app. |
| 016–020 | Exact FQDN versus short/renamed device, process owner versus initiating user, missing hashes and remote IP, repeated PID, registry event versus inventory. |
| All | Start-inclusive/end-exclusive boundaries; reversed interval; unchanged, empty and whitespace-only required inputs; missing/denied telemetry; query scope, editor time range and result caps. Record positive/negative outcomes and performance without customer data in Git. |

Package 1 adds four recurring-query categories. README inventories and statistics are deferred to release consolidation. No configuration review files or Sentinel queries are modified. Static review is not proof of native syntax, tenant-specific availability, completeness or performance. Native incident inventory is not supplied by these alert queries.
