# SIEM and Security Analytics

The Security Review and Operational Query Collection serve different purposes. Configuration checks gather security-relevant settings; operational queries investigate telemetry, alert activity and data availability. Operational queries are never dispatched by configuration collectors or included in configuration check counts.

## Security Review

| Collection | Status | Location |
| --- | --- | --- |
| Microsoft Sentinel configuration review | Implemented; static review, native validation pending | [Microsoft Sentinel](Microsoft-Sentinel/README.md) |

Microsoft Sentinel has 104 documented configuration checks: 9 default, 5 opt-in and 90 manual-only.

## Operational Query Collection

Initial collection implemented for v0.1.0 preview; all queries static-reviewed, native execution pending. Defender XDR is a related security analytics platform, not a standalone SIEM.

| Platform | Recurring | Threat-specific | Total | Location |
| --- | ---: | ---: | ---: | --- |
| Microsoft Sentinel | 55 | 7 | 62 | [Queries](Microsoft-Sentinel/queries/README.md) |
| Microsoft Defender XDR | 50 | 5 | 55 | [Queries](Microsoft-Defender-XDR/queries/README.md) |
| **Total** | **105** | **12** | **117** | |

Threat-pack queries use their platform's query IDs and are counted once in platform totals, not added a second time. Three [historical threat packs](threat-packs/README.md) are included, all archived. The [generator prompt](threat-packs/TSR_Threat_Pack_Generator_Prompt.md) supports creating additional packs. Of the 117 queries, 66 are templates and 51 ready-to-run.

Choose a query by use case, then read its header and platform-specific prerequisites. Templates require input customization; ready-to-run queries have useful defaults but still require scope and time review. Neither type is executed automatically. Threat packs group related time-sensitive queries with public intelligence sources and limitations.

- [Query design and authoring conventions](../docs/QUERY_TEMPLATE.md)
- [Implementation roadmap](../docs/SIEM_QUERY_OUTLOOK.md)
- [Repository authorization and evidence handling](../README.md#evidence-handling-and-interpretation)

Other platforms and category folders may be added when actual content exists. Do not assume compatibility merely because two environments support KQL.
