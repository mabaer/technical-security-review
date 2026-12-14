# Microsoft Sentinel — Operational Query Validation

Packages 1–3: 55 recurring queries; initial threat packs: 7 additional queries. Statically reviewed against linked documentation; no native parser or workspace execution. This record is independent of configuration review validation.

| Query ID | Status | Static/schema review | Native execution | Environment/date | Limitations |
| --- | --- | --- | --- | --- | --- |
| SENTINEL-QRY-001 | `static_reviewed` | Documented SecurityAlert; header, guards, schema and semantics inspected; QA03-001 full-UPN guard reviewed | Not run | Static review 2026-12-14; no workspace | See query header |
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
| SENTINEL-QRY-021 | `static_reviewed` | Documented DeviceNetworkEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-022 | `static_reviewed` | Documented DeviceNetworkEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-023 | `static_reviewed` | Documented DeviceNetworkEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-024 | `static_reviewed` | Documented CommonSecurityLog; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-025 | `static_reviewed` | Documented CommonSecurityLog; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-026 | `static_reviewed` | Documented EmailEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-027 | `static_reviewed` | Documented EmailEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-028 | `static_reviewed` | Documented EmailEvents; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-029 | `static_reviewed` | Documented EmailAttachmentInfo; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-030 | `static_reviewed` | Documented EmailUrlInfo; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-031 | `static_reviewed` | Documented Heartbeat; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-032 | `static_reviewed` | Documented Heartbeat; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-033 | `static_reviewed` | Documented Heartbeat; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-034 | `static_reviewed` | Documented Syslog; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-035 | `static_reviewed` | Documented CommonSecurityLog; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-036 | `static_reviewed` | Documented Usage; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-037 | `static_reviewed` | Documented Usage; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-038 | `static_reviewed` | Documented Usage; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-039 | `static_reviewed` | Documented Usage; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-040 | `static_reviewed` | Documented Usage; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-041 | `static_reviewed` | Documented SigninLogs; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-042 | `static_reviewed` | Documented SecurityEvent; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-043 | `static_reviewed` | Documented SigninLogs; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-044 | `static_reviewed` | Documented SecurityEvent; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-045 | `static_reviewed` | Documented SecurityAlert; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-046 | `static_reviewed` | Documented SecurityAlert; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-047 | `static_reviewed` | Documented SecurityAlert; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-048 | `static_reviewed` | Documented SentinelHealth; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-049 | `static_reviewed` | Documented SentinelHealth; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-050 | `static_reviewed` | Documented Usage; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-051 | `static_reviewed` | Documented SecurityIncident; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-052 | `static_reviewed` | Documented SecurityIncident; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-053 | `static_reviewed` | Documented SecurityIncident; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-054 | `static_reviewed` | Documented SecurityIncident; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-055 | `static_reviewed` | Documented SecurityIncident; header, guards, schema and semantics inspected | Not run | Static review 2026-12-14; no workspace | See query header |
| SENTINEL-QRY-056 | `static_reviewed` | Documented DeviceFileEvents; source indicator and query semantics reviewed | Not run | Static review 2026-12-14; no workspace | Archived pack; see query header and pack README |
| SENTINEL-QRY-057 | `static_reviewed` | Documented W3CIISLog; source indicator and query semantics reviewed | Not run | Static review 2026-12-14; no workspace | Archived pack; see query header and pack README |
| SENTINEL-QRY-058 | `static_reviewed` | Documented DnsEvents; source indicator and query semantics reviewed | Not run | Static review 2026-12-14; no workspace | Archived pack; see query header and pack README |
| SENTINEL-QRY-059 | `static_reviewed` | Documented DeviceNetworkEvents; source indicator and query semantics reviewed | Not run | Static review 2026-12-14; no workspace | Archived pack; see query header and pack README |
| SENTINEL-QRY-060 | `static_reviewed` | Documented DeviceFileEvents; source indicator and query semantics reviewed | Not run | Static review 2026-12-14; no workspace | Archived pack; see query header and pack README |
| SENTINEL-QRY-061 | `static_reviewed` | Documented DeviceFileEvents; source indicator and query semantics reviewed | Not run | Static review 2026-12-14; no workspace | Archived pack; see query header and pack README |
| SENTINEL-QRY-062 | `static_reviewed` | Documented DeviceProcessEvents; source indicator and query semantics reviewed | Not run | Static review 2026-12-14; no workspace | Archived pack; see query header and pack README |

Add one row per published query (including threat-pack queries for this platform). The query header must match its status here. Record evidence without tenant identifiers, real user/device inputs or raw results. Status definitions: [query authoring conventions](../../../docs/QUERY_TEMPLATE.md#validation-and-lifecycle).

## Validation procedure

1. Verify header, ID, filename, index (at release consolidation), sources, required inputs, timestamp and bounded independent event branches, matching and output semantics.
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

### Package 2 native test plan (pending)

| IDs | Representative positive and negative cases |
| --- | --- |
| 021–023 | Exact device FQDN versus short name, remote port boundaries and invalid placeholder, same process filename in different paths, missing process metadata. |
| 024–025 | Source and destination matches, reversed pair, translated-only address, vendor-specific actions, incomplete identifiers. |
| 026–030 | From versus envelope sender, expanded recipient, exact network message ID versus InternetMessageId, multiple processing records, 64-digit hash and malformed hash, URL case and encoded variants. |
| 031–032 | Case variants, duplicate names, recent/stale records and exact age threshold, fully silent host not visible, reversed interval and invalid stale threshold. |
| 033 | Expected list containing healthy, stale and never-observed hosts; duplicates, whitespace and case variants; empty inventory; unchanged placeholder alone or mixed with real names; no matching heartbeat records; missing or denied table. |
| 034–035 | Separate collectors, missing origin/collector, CEF device name versus address fallback, duplicate or absent names, quiet source. |
| 036–038, 040 | Decimal MB-to-GB conversion, billable/nonbillable records, unknown plan, hour boundaries, absent table name, gaps and delayed usage, no implicit zero fill. |
| 039 | Complete periods, partial observed hours, one period entirely absent, zero baseline, both increase and decrease, midnight boundary, non-midnight end input. Verify coverage notes and null handling. |
| All | Start-inclusive/end-exclusive boundaries; invalid required parameters; missing/denied tables must not be interpreted as no hits; verify editor scope, results and performance without publishing customer data. |

Package 2 does not modify existing query files or configuration review files. README inventories and counts are intentionally deferred to release consolidation; the query headers and validation register track incremental implementation.

### Package 3 native test plan (pending)

| IDs | Representative positive and negative cases |
| --- | --- |
| 041–042 | Known positive, zero, negative and null ingestion delays; all-invalid group, small sample group, late-arriving records outside event window; percentile units and null behavior. |
| 043–045 | Blank/whitespace/dash where documented, valid local logon without IP, overlapping missing fields, null start/end and reversed or equal activity timestamps. |
| 046–047 | Repeated alert IDs and equal timestamps; missing IDs, duplicate/case-variant tactics, multiple comma-delimited labels, unlabelled alerts, same alert across categories. |
| 048–049 | Scheduled and NRT health records; success/failure/other states; case variants and wrong resource ID; disabled health monitoring or missing table; invalid placeholder. |
| 050 | Expected names with case variants and duplicates, observed/unobserved usage, zero reported quantity, invalid or empty inventory, mixed placeholder with valid names, no usage records and denied table. |
| 051–055 | Repeated incident snapshots and equal timestamps, severity change, creation outside window, reopened incident, closure after end, negative/missing closure duration, null classification, older open incident with recent snapshot, untouched old incident outside lookback. |
| All | Start-inclusive/end-exclusive boundaries, reversed interval, authorized scope and editor range, source availability and result limits; do not interpret zero rows as proof of absence. |

Package 3 completes the initial eleven Sentinel operational query categories. All previous queries and configuration files remain unchanged. README inventories and statistics are deferred to release consolidation. No native parser, synthetic KQL execution or authenticated workspace test was performed.

## Initial threat packs — native test plan (pending)

| Query ID | Representative positive and negative cases |
| --- | --- |
| SENTINEL-QRY-056 | Current name, previous name, case variants, other server, unrelated names, placeholder/empty input; confirm exact recorded device name. |
| SENTINEL-QRY-057 | Exact path, virtual directory, mixed case, unrelated suffix, encoded path limitation, alternate server, placeholder/empty input; status codes do not prove execution. |
| SENTINEL-QRY-058 | Root, true subdomain, uppercase/trailing dot, lookalike suffix and prefixed lookalike, blank value, failed lookup; check sinkhole interpretation. |
| SENTINEL-QRY-059 | Full URL, bare FQDN, uppercase/trailing dot, explicit port, lookalike suffix/prefix, unrelated URL path, missing or malformed URL; confirm host parsing in engine. |
| SENTINEL-QRY-060 | Each published hash, uppercase variant, absent/other SHA256, legitimate DLL with same name and different hash, renamed matching file; verify no match solely by filename. |
| SENTINEL-QRY-061 | Each listed SHA1, uppercase variant, unrelated/missing SHA1, matching hash under renamed file, hash present only on initiating process; inspect event semantics. |
| SENTINEL-QRY-062 | Each listed SHA1, uppercase variant, unrelated/missing SHA1, matching hash under renamed file, hash present only on initiating process; inspect event semantics. |
| All | Verify inclusive start/exclusive end and reversed time window; missing/denied/empty tables, retained historical data, result caps and performance. Compare expected and observed results with synthetic fixtures or authorized tenant data; never commit customer data. |

All new pack queries are archived intelligence references with `static_reviewed` technical status. Source indicators were checked against the public references on 2026-12-14; no native parser, fixture or authenticated execution tests were run. Existing README inventories are intentionally deferred to release consolidation.

## QA-FIX-03 — full-UPN input (2026-12-14)

SENTINEL-QRY-001 retains its ID, time bounds, entity matching and projection. The new input guard requires one `@` with a non-whitespace prefix and suffix; it is not complete directory validation. Static review only. Native test cases: same prefix at different suffixes, legacy full Name, mixed case, short name, blank/placeholder, missing prefix/suffix, repeated `@`, leading/trailing/internal whitespace, object-ID-only entity, invalid interval. Invalid UPNs must return no matches; no rows is not evidence of absence. Native parser, synthetic execution and authorized workspace tests pending.
