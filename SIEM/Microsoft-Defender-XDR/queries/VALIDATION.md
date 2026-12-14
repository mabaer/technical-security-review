# Microsoft Defender XDR — Operational Query Validation

Packages 1–3: 50 recurring queries; initial threat packs: 5 additional queries. Static/schema review only; no native parser or tenant execution.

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
| DEFENDERXDR-QRY-021 | `static_reviewed` | Documented DeviceNetworkEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-022 | `static_reviewed` | Documented DeviceNetworkEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-023 | `static_reviewed` | Documented DeviceNetworkEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-024 | `static_reviewed` | Documented DeviceNetworkEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-025 | `static_reviewed` | Documented DeviceNetworkEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-026 | `static_reviewed` | Documented EmailEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-027 | `static_reviewed` | Documented EmailEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-028 | `static_reviewed` | Documented EmailAttachmentInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-029 | `static_reviewed` | Documented EmailUrlInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-030 | `static_reviewed` | Documented EmailPostDeliveryEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-031 | `static_reviewed` | Documented DeviceInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-032 | `static_reviewed` | Documented DeviceInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-033 | `static_reviewed` | Documented DeviceInfo; header, filters and semantics reviewed; QA03-002 whole-inventory guard reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-034 | `static_reviewed` | Documented DeviceInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-035 | `static_reviewed` | Documented DeviceProcessEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-036 | `static_reviewed` | Documented DeviceFileEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-037 | `static_reviewed` | Documented DeviceProcessEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-038 | `static_reviewed` | Documented DeviceNetworkEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-039 | `static_reviewed` | Documented EmailEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-040 | `static_reviewed` | Documented DeviceProcessEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-041 | `static_reviewed` | Documented AlertInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-042 | `static_reviewed` | Documented AlertInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-043 | `static_reviewed` | Documented AlertInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-044 | `static_reviewed` | Documented DeviceProcessEvents, DeviceNetworkEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-045 | `static_reviewed` | Documented DeviceProcessEvents, IdentityLogonEvents, EmailEvents, CloudAppEvents; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-046 | `static_reviewed` | Documented AlertInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-047 | `static_reviewed` | Documented AlertInfo; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-048 | `static_reviewed` | Documented AlertInfo, AlertEvidence; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-049 | `static_reviewed` | Documented AlertInfo, AlertEvidence; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-050 | `static_reviewed` | Documented AlertInfo, AlertEvidence; header, filters and semantics reviewed | Not run | Static review 2026-12-14; no tenant | See query header |
| DEFENDERXDR-QRY-051 | `static_reviewed` | Documented DeviceFileEvents; source indicator and query semantics reviewed | Not run | Static review 2026-12-14; no tenant | Archived pack; see query header and pack README |
| DEFENDERXDR-QRY-052 | `static_reviewed` | Documented DeviceNetworkEvents; source indicator and query semantics reviewed | Not run | Static review 2026-12-14; no tenant | Archived pack; see query header and pack README |
| DEFENDERXDR-QRY-053 | `static_reviewed` | Documented DeviceFileEvents; source indicator and query semantics reviewed | Not run | Static review 2026-12-14; no tenant | Archived pack; see query header and pack README |
| DEFENDERXDR-QRY-054 | `static_reviewed` | Documented DeviceFileEvents; source indicator and query semantics reviewed | Not run | Static review 2026-12-14; no tenant | Archived pack; see query header and pack README |
| DEFENDERXDR-QRY-055 | `static_reviewed` | Documented DeviceProcessEvents; source indicator and query semantics reviewed | Not run | Static review 2026-12-14; no tenant | Archived pack; see query header and pack README |

Add one row per published query (including threat-pack queries for this platform). The query header must match its status here. Record evidence without tenant identifiers, real user/device inputs or raw results. Status definitions: [query authoring conventions](../../../docs/QUERY_TEMPLATE.md#validation-and-lifecycle).

## Validation procedure

1. Verify header, ID, filename, index (at release consolidation), sources, required inputs, timestamp and bounded independent event branches, matching and output semantics.
2. Compare tables/columns and operators against vendor documentation; record schema assumptions and any unverified feature dependencies.
3. When available, parse/execute in a native approved context (one authorized Defender tenant with required workload telemetry); record date, engine, schema and repository revision. Distinguish parser or fixture-only testing from live integration testing.
4. Exercise positive/negative matches, unchanged/empty required inputs, invalid intervals, missing/denied telemetry, join behavior and limits as applicable. Record expected vs observed outcomes with synthetic values and protect evidence outside Git.
5. Update header and validation entry together; do not claim tested from static review alone. Revisit after material query, schema or intelligence changes.

No runtime environment was used for the foundation or Packages 1–3. The illustrative template is not a published query and is not included in query counts.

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

## Package 2 native test plan (pending)

| IDs | Representative positive and negative cases |
| --- | --- |
| 021–025 | Exact FQDN vs short name, same filename on different devices, missing UPN and process name, port 1/65535 and invalid -1/0/65536, same remote destination with different protocols/actions, empty remote IP and URL, repeated event rows. |
| 026–030 | FROM vs envelope sender, aliases and expanded recipients, valid SHA256 vs malformed hash and missing field, exact URL case, known network ID vs InternetMessageId, multiple recipients/actions, failed vs successful remediation. |
| 031–032, 034 | Multiple snapshots, newest onboarding status, missing state, tied timestamps, empty device IDs, old records and cutoff equality, merged IDs, no observed device in window. |
| 033 | Known expected ID with recent snapshot, stale or absent ID, duplicates, empty/placeholder list, mixed valid and placeholder items (reject entire input), renamed/merged IDs, invalid recent window; independently confirm access and DeviceInfo population. |
| 035 | Active and idle devices, no records in interval, multiple process events, renamed IDs, confirm no heartbeat or offline inference. |
| 036–040 | All populated, partly populated and all-empty fields, overlapping missing counts, action/direction grouping, local/service accounts, no rows, expected percentage denominator and rounding. |
| All | Start-inclusive/end-exclusive boundaries; reversed interval; unchanged/empty/whitespace-only required inputs where applicable; missing/denied telemetry; query scope, editor time range and result caps. Record expected vs observed outcomes and performance without customer data in Git. |

Package 2 adds 20 recurring queries (021–040). Public native Advanced Hunting schemas were reviewed on 2026-12-14. No parser, fixture, live tenant or performance tests were run. Device snapshot and event activity are not authoritative heartbeat checks. Validate health observations against independent inventory and telemetry. README updates are deferred to release consolidation.

## Package 3 native test plan (pending)

| IDs | Representative positive and negative cases |
| --- | --- |
| 041, 043, 047 | Duplicate alert records, changed title/source/severity, tied latest timestamps, missing IDs and empty metadata; verify counts after deduplication and accessible Sentinel-origin records. |
| 042 | Repeated technique IDs, multiple IDs per alert, subtechniques, lowercase IDs, missing/invalid tags, changed tags across records; verify syntactic extraction and distinct alert-technique counts against fixtures. |
| 044 | Valid device with records in both tables, one empty table, both empty, unknown ID, unchanged/empty/whitespace input, exact case, merged ID, unavailable branch; invalid input must produce no rows. |
| 045 | All tables populated, accessible empty tables, missing/denied table, different retention and service deployment; verify counts are not treated as coverage or connector state. |
| 046 | Duplicate records on same and different UTC days, earliest record before start, partial days, empty days and timestamp boundaries; first observed is not creation. |
| 048–049 | Repeated identifiers/roles, multiple devices or UPNs per alert, multiple roles, blank IDs, case variants for UPN, metadata/evidence outside interval, missing metadata and aliases; confirm association counts, not compromise. |
| 050 | Alerts with zero, one or multiple matching evidence rows, orphan evidence, evidence outside interval, missing source and empty metadata; verify exact denominator, percentages and no inflation. |
| All | Start-inclusive/end-exclusive boundaries; reversed interval; missing/denied telemetry; query scope, editor time range and result caps. Record expected vs observed outcomes and performance without customer data in Git. |

Package 3 adds 10 recurring queries (041–050), completing the initial ten-category Defender XDR collection. Public schemas were reviewed on 2026-12-14. No native parser, fixture, live tenant or performance tests were run. Alert metrics describe visible records only; they are not incident lifecycle or detection effectiveness measurements. README and roadmap updates remain deferred to release consolidation. The pre-existing blank line separating validation rows 020 and 021 was removed to restore one Markdown table.

## Initial threat packs — native test plan (pending)

| Query ID | Representative positive and negative cases |
| --- | --- |
| DEFENDERXDR-QRY-051 | Current name, previous name, case variants, other server, unrelated names, placeholder/empty input; confirm exact recorded device name. |
| DEFENDERXDR-QRY-052 | Full URL, bare FQDN, uppercase/trailing dot, explicit port, lookalike suffix/prefix, unrelated URL path, missing or malformed URL; confirm host parsing in engine. |
| DEFENDERXDR-QRY-053 | Each published hash, uppercase variant, absent/other SHA256, legitimate DLL with same name and different hash, renamed matching file; verify no match solely by filename. |
| DEFENDERXDR-QRY-054 | Each listed SHA1, uppercase variant, unrelated/missing SHA1, matching hash under renamed file, hash present only on initiating process; inspect event semantics. |
| DEFENDERXDR-QRY-055 | Each listed SHA1, uppercase variant, unrelated/missing SHA1, matching hash under renamed file, hash present only on initiating process; inspect event semantics. |
| All | Verify inclusive start/exclusive end and reversed time window; missing/denied/empty tables, retained historical data, result caps and performance. Compare expected and observed results with synthetic fixtures or authorized tenant data; never commit customer data. |

All new pack queries are archived intelligence references with `static_reviewed` technical status. Source indicators were checked against the public references on 2026-12-14; no native parser, fixture or authenticated execution tests were run. Existing README inventories are intentionally deferred to release consolidation.

## QA-FIX-03 — expected-inventory input (2026-12-14)

DEFENDERXDR-QRY-033 retains its ID and evidence contract. Validate the original array items before casting/deduplication; invalid lists must not produce results for a valid subset. Static review only. Native test cases: all expected IDs observed, one missing, exact duplicates, mixed valid/placeholder (including case variants), blank or whitespace-only string, surrounding whitespace, number, boolean, null, nested array/object, empty array, non-array dynamic scalar/bag, and reversed interval or invalid recent window. Valid IDs use exact string matching. Invalid inputs return no rows; distinguish this from a valid inventory with no observed gaps by inspecting inputs and telemetry independently. Native parser, synthetic execution and authorized tenant tests pending.
