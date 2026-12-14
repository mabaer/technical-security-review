# WannaCry / WannaCrypt — Published Sample Hashes

**Pack type:** Malware-specific

**Lifecycle:** `archived` (historical reference; not maintained as a live feed)  
**First pack publication:** 2026-12-14  
**Last source review (UTC):** 2026-12-14  
**Next review:** None scheduled; reassess sources, telemetry and indicator suitability before use or reactivation.

The default search window is the most recent seven days, not the original incident period. For retrospective investigations set an appropriate historical UTC window, align the editor time range and confirm retention. The original events may no longer be accessible. Read-only queries are independent; run only in authorized scopes. Missing or inaccessible tables are not negative evidence. Do not visit indicator domains. No automatic indicator updates, blocking, remediation or alert-rule deployment.

## Scope and applicability

WannaCry is a Windows ransomware family with worm capability. Microsoft describes exploitation of the patched SMB vulnerability CVE-2017-0145, with the original analysis focused on older unpatched Windows systems. This pack does not assess SMB patch status or vulnerability exposure and does not attempt to demonstrate encryption or propagation. It searches observable subject-file hashes in Defender for Endpoint file and process events (native or workspace-ingested).

## Sources and indicator provenance

- Microsoft Security Intelligence, [Ransom:Win32/WannaCrypt](https://www.microsoft.com/en-us/wdsi/threats/malware-encyclopedia-description?Name=Ransom%3AWin32%2FWannaCrypt&bc7d4b87-6a70-4399-aa61-382cf282dd03=True), published 2017-05-12, updated 2018-01-10; accessed 2026-12-14. Five sample SHA1 values are listed under the analysis section. Factual hashes reused with attribution, not copied source code or analysis prose. No numeric confidence rating or per-sample first/last observation dates are supplied.

| SHA1 | Provenance |
| --- | --- |
| `51e4307093f8ca8854359c0ac882ddca427a813c` | Microsoft analyzed sample, 2017 publication / 2018 update |
| `5ff465afaabcbf0150d1a3ab2c2e74f3a4426467` | Microsoft analyzed sample, 2017 publication / 2018 update |
| `bd44d0ab543bf814d93b719c24e90d8dd7111234` | Microsoft analyzed sample, 2017 publication / 2018 update |
| `87420a2791d18dad3f18be436045280a4cc16fc4` | Microsoft analyzed sample, 2017 publication / 2018 update |
| `e889544aff85ffaf8b0d0da705105dee7c97fe26` | Microsoft analyzed sample, 2017 publication / 2018 update |

## Interpretation

Exact case-insensitive SHA1 of the subject file, not the initiating process. Filenames are not required to match. Known samples may be encountered in quarantine, authorized labs or forensic collections; file activity does not prove execution, and process records alone do not prove encryption. Missing hashes, changed binaries, unavailable telemetry and retention limits may hide activity. These five samples are a reference subset of the malware family, not a complete malware inventory. No live samples or network retrieval included.

## Query inventory

| Query ID | Query | Type | Platform |
| --- | --- | --- | --- |
| SENTINEL-QRY-061 | [WannaCry Published SHA1 in File Events](Microsoft-Sentinel/sentinel-qry-061-wannacry-file-hashes.kql) | `ready-to-run` | Microsoft Sentinel |
| SENTINEL-QRY-062 | [WannaCry Published SHA1 in Process Events](Microsoft-Sentinel/sentinel-qry-062-wannacry-process-hashes.kql) | `ready-to-run` | Microsoft Sentinel |
| DEFENDERXDR-QRY-054 | [WannaCry Published SHA1 in File Events](Microsoft-Defender-XDR/defenderxdr-qry-054-wannacry-file-hashes.kql) | `ready-to-run` | Microsoft Defender XDR |
| DEFENDERXDR-QRY-055 | [WannaCry Published SHA1 in Process Events](Microsoft-Defender-XDR/defenderxdr-qry-055-wannacry-process-hashes.kql) | `ready-to-run` | Microsoft Defender XDR |

Technical validation: `static_reviewed`; native execution pending. See [Sentinel validation](../../../Microsoft-Sentinel/queries/VALIDATION.md) and [Defender XDR validation](../../../Microsoft-Defender-XDR/queries/VALIDATION.md).

## Change history

- 2026-12-14: Initial historical reference pack; selected source indicators and original read-only queries. No withdrawn indicators or prior pack versions.
