# SolarWinds / SUNBURST — 2020 Supply Chain Campaign

**Pack type:** Campaign-specific

**Lifecycle:** `archived` (historical reference; not maintained as a live feed)  
**First pack publication:** 2026-12-14  
**Last source review (UTC):** 2026-12-14  
**Next review:** None scheduled; reassess sources, telemetry and indicator suitability before use or reactivation.

The default search window is the most recent seven days, not the original incident period. For retrospective investigations set an appropriate historical UTC window, align the editor time range and confirm retention. The original events may no longer be accessible. Read-only queries are independent; run only in authorized scopes. Missing or inaccessible tables are not negative evidence. Do not visit indicator domains. No automatic indicator updates, blocking, remediation or alert-rule deployment.

## Scope and applicability

Historical 2020 SolarWinds Orion supply-chain compromise. Selected indicators relate to the SUNBURST implant in Orion, not every stage of the broader campaign. Use with retained DNS telemetry and Defender for Endpoint file/network data, including Sentinel workspace copies where available. Hashes identify particular malicious DLL builds, not all affected product versions. Consult the linked guidance and current vendor advice for applicable releases and remediation.

## Sources and indicator provenance

- Microsoft Security Response Center (MSRC), [Customer Guidance on Recent Nation-State Cyber Attacks](https://www.microsoft.com/en-us/msrc/blog/2020/12/customer-guidance-on-recent-nation-state-cyber-attacks), published 2020-12-14; subsequently revised (see source revision history); accessed 2026-12-14. Source table lists observed malicious DLL hashes and first-seen dates; source encourages defensive use. Only factual IOCs reused, not source code or advisory prose.
- Mandiant (then FireEye), [SUNBURST Additional Technical Details](https://cloud.google.com/blog/topics/threat-intelligence/sunburst-additional-technical-details), 2020-12-24, accessed 2026-12-14. Confirms DNS suffix and historical sinkhole. Factual observations paraphrased; attribution retained.

| Indicator | Type | Observed period | Provenance / confidence |
| --- | --- | --- | --- |
| `avsvmcloud[.]com` and dot-delimited subdomains | Domain | 2020 campaign; no per-host dates here | MSRC C2 IOC; Mandiant DNS analysis. No numeric confidence given. |
| 17 SHA256 values below | File hash | Feb–May 2020 or unspecified | MSRC malicious DLL table; no numeric confidence given. |

The exact SHA256 values are listed below in MSRC table order. The two October 2019 anomalous files are intentionally omitted because MSRC notes that they did not contain active malicious code. No other hash algorithms are inferred.

| SHA256 | First seen (source) |
| --- | --- |
| `e0b9eda35f01c1540134aba9195e7e6393286dde3e001fce36fb661cc346b91d` | Feb 2020 |
| `a58d02465e26bdd3a839fd90e4b317eece431d28cab203bbdde569e11247d9e2` | Mar 2020 |
| `32519b85c0b422e4656de6e6c41878e95fd95026267daab4215ee59c107d6c77` | Mar 2020 |
| `dab758bf98d9b36fa057a66cd0284737abf89857b73ca89280267ee7caf62f3b` | Mar 2020 |
| `eb6fab5a2964c5817fb239a7a5079cabca0a00464fb3e07155f28b0a57a2c0ed` | Mar 2020 |
| `c09040d35630d75dfef0f804f320f8b3d16a481071076918e9b236a321c1ea77` | Mar 2020 |
| `ffdbdd460420972fd2926a7f460c198523480bc6279dd6cca177230db18748e8` | Mar 2020 |
| `b8a05cc492f70ffa4adcd446b693d5aa2b71dc4fa2bf5022bf60d7b13884f666` | Mar 2020 |
| `20e35055113dac104d2bb02d4e7e33413fae0e5a426e0eea0dfd2c1dce692fd9` | Mar 2020 |
| `0f5d7e6dfdd62c83eb096ba193b5ae394001bac036745495674156ead6557589` | Mar 2020 |
| `cc082d21b9e880ceb6c96db1c48a0375aaf06a5f444cb0144b70e01dc69048e6` | Mar 2020 |
| `ac1b2b89e60707a20e9eb1ca480bc3410ead40643b386d624c5d21b47c02917c` | Apr 2020 |
| `019085a76ba7126fff22770d71bd901c325fc68ac55aa743327984e89f4b0134` | Apr 2020 |
| `ce77d116a074dab7a22a0fd4f2c1ab475f16eec42e1ded3c0b0aa8211fe858d6` | May 2020 |
| `2b3445e42d64c85a5475bdbc88a50ba8c013febb53ea97119a11604b7595e53d` | May 2020 |
| `92bd1c3d2a11fc4aba2735d9547bd0261560fb20f36a0e7ca2f2d451f1b62690` | May 2020 |
| `a3efbc07068606ba1c19a7ef21f4de15d15b41ef680832d7bcba485143668f2d` | Not available |

## Interpretation

Hostname matching is root or label-boundary suffix, lowercased with trailing dots removed. Network URL parsing does not search arbitrary paths or substrings. Hash matching is exact case-insensitive SHA256. A file match is not execution evidence. Historical domain ownership/control changed: Mandiant reports a Microsoft-controlled sinkhole in December 2020. Research, security tooling and sinkhole traffic may match; do not treat a current match as active attacker infrastructure or automatically block it. Verify surrounding DNS, endpoint and incident evidence; SHA256 may be absent, and this subset does not cover follow-on activity or all variants.

## Query inventory

| Query ID | Query | Type | Platform |
| --- | --- | --- | --- |
| SENTINEL-QRY-058 | [SUNBURST Domain in DNS Events](Microsoft-Sentinel/sentinel-qry-058-sunburst-dns-domain.kql) | `ready-to-run` | Microsoft Sentinel |
| SENTINEL-QRY-059 | [SUNBURST Domain in Endpoint Network Events](Microsoft-Sentinel/sentinel-qry-059-sunburst-network-domain.kql) | `ready-to-run` | Microsoft Sentinel |
| SENTINEL-QRY-060 | [SUNBURST Published DLL Hashes in File Events](Microsoft-Sentinel/sentinel-qry-060-sunburst-dll-hashes.kql) | `ready-to-run` | Microsoft Sentinel |
| DEFENDERXDR-QRY-052 | [SUNBURST Domain in Endpoint Network Events](Microsoft-Defender-XDR/defenderxdr-qry-052-sunburst-network-domain.kql) | `ready-to-run` | Microsoft Defender XDR |
| DEFENDERXDR-QRY-053 | [SUNBURST Published DLL Hashes in File Events](Microsoft-Defender-XDR/defenderxdr-qry-053-sunburst-dll-hashes.kql) | `ready-to-run` | Microsoft Defender XDR |

Technical validation: `static_reviewed`; native execution pending. See [Sentinel validation](../../../Microsoft-Sentinel/queries/VALIDATION.md) and [Defender XDR validation](../../../Microsoft-Defender-XDR/queries/VALIDATION.md).

## Change history

- 2026-12-14: Initial historical reference pack; selected source indicators and original read-only queries. No withdrawn indicators or prior pack versions.
