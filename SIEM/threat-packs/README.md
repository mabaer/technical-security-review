# Threat Packs

Threat packs group operational queries for a specific publicly documented vulnerability, campaign or threat. Three archived historical reference packs are included in v0.1.0 preview. See [query conventions](../../docs/QUERY_TEMPLATE.md) and [SIEM overview](../README.md).

## Pack inventory

| Pack | Type | Lifecycle | Sentinel | Defender XDR |
| --- | --- | --- | ---: | ---: |
| [MOVEit Transfer](2026/CVE-2023-34362/README.md) | Vulnerability-specific | `archived` | 2 | 1 |
| [SolarWinds / SUNBURST](2026/solarwinds-sunburst/README.md) | Campaign-specific | `archived` | 3 | 2 |
| [WannaCry / WannaCrypt](2026/wannacry/README.md) | Malware-specific | `archived` | 2 | 2 |
| **Total** | | | **7** | **5** |

## Creating new threat packs

Use the [Threat Pack Generator prompt](TSR_Threat_Pack_Generator_Prompt.md) with a GenAI tool that can inspect the repository, verify public sources and create files. Supply the latest repository archive (or accessible current branch) and a threat name, CVE or advisory URL. Review the proposed pack, indicator provenance, ID allocation and validation entries before merging. Do not execute generated queries automatically. Allocate IDs from actual files, not potentially stale README counts; merge concurrent changes carefully. Update existing README inventories at release consolidation, and retain the new pack README with its validation metadata.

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
