# Threat Packs

Threat packs group operational queries for a specific publicly documented vulnerability, campaign or threat. No packs published. See [query conventions](../../docs/QUERY_TEMPLATE.md) and [SIEM overview](../README.md).

## Layout

```text
threat-packs/
  YYYY/
    CVE-YYYY-NNNN/                  # or descriptive threat slug
      README.md
      Microsoft-Sentinel/
        sentinel-qry-NNN-description.kql
      Microsoft-Defender-XDR/
        defenderxdr-qry-NNN-description.kql
```

Illustrative only. Create the year and platform folders when content exists. Use first pack publication year, not necessarily CVE assignment year. Preserve the directory on updates. Each file has a platform-wide unique ID and `template` or `ready-to-run` type, plus a `Threat-Pack:` header. Index the original pack file from the relevant platform query README and include its status in that platform's query validation document. No duplicate copies, separate pack-query ID scheme or automated dispatch.

## Pack README contract

| Field | Required information |
| --- | --- |
| Identity | Threat/CVE identifier, descriptive name, scope and purpose |
| Lifecycle | First published, last reviewed (UTC date), `active`, `stale` or `archived`, next review date or reason none |
| Sources | Primary public advisories/intelligence, exact URLs, publication/update and access dates, attribution and permitted reuse |
| Indicators and behavior | Indicator type, provenance, observed timeframe if known, confidence as stated by source, exact matching/normalization and assumptions |
| Applicability | Affected products/versions as documented, platform telemetry, prerequisites and limitations |
| Query inventory | IDs, titles, types, links and expected investigative use |
| Interpretation | False-positive/negative possibilities, shared infrastructure, benign reuse, expired/changed IOCs and missing telemetry |
| Change history | Dates, material source/IOC updates, withdrawn indicators and reason for archival |

Include only publicly shareable, properly attributed intelligence. Defang IOCs in prose (never clickable malicious links); use exact matchable strings in query literals where necessary, with no network fetch or execution. Never use live credentials, malware binaries, customer incident artifacts or non-public intelligence. Do not assume that an indicator match proves compromise or that no match rules it out. A vulnerability inventory match does not establish exploitation.

Review date-dependent content before use. `active` means maintained as of the recorded review, not guaranteed current. If the review date passes without reassessment, treat the pack as stale even if its stored status is unchanged. Mark withdrawn, obsolete or superseded content archived and link replacements when available. Preserve IDs/history; remove or correct unsafe or unlawfully included content when needed. Pack lifecycle is separate from query execution validation. No automatic updates or review cadence are promised.
