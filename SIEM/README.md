# SIEM and Security Analytics

The Security Review and Operational Query Collection serve different purposes. Configuration checks gather security-relevant settings; operational queries investigate telemetry, alert activity and data availability. Operational queries are never dispatched by configuration collectors or included in configuration check counts.

## Security Review

| Collection | Status | Location |
| --- | --- | --- |
| Microsoft Sentinel configuration review | Implemented; static review, native validation pending | [Microsoft Sentinel](Microsoft-Sentinel/README.md) |

Microsoft Sentinel has 104 documented configuration checks: 9 default, 5 opt-in and 90 manual-only.

## Operational Query Collection

Foundation established; Sentinel package 1 implemented (static review, native execution pending). Defender XDR is a related security analytics platform, not a standalone SIEM.

| Platform or collection | Status | Query count | Location |
| --- | --- | ---: | --- |
| Microsoft Sentinel | Package 1; static review | 20 | [Queries](Microsoft-Sentinel/queries/README.md) |
| Microsoft Defender XDR | Foundation | 0 | [Queries](Microsoft-Defender-XDR/queries/README.md) |
| Threat packs | Foundation | 0 | [Threat packs](threat-packs/README.md) |

Threat-pack queries use their platform's query IDs and are counted once in platform totals, not added a second time. No threat packs are published yet.

Choose a query by use case, then read its header and platform-specific prerequisites. Templates require input customization; ready-to-run queries have useful defaults but still require scope and time review. Neither type is executed automatically. Threat packs group related time-sensitive queries with public intelligence sources and limitations.

- [Query design and authoring conventions](../docs/QUERY_TEMPLATE.md)
- [Implementation roadmap](../docs/SIEM_QUERY_OUTLOOK.md)
- [Repository authorization and evidence handling](../README.md#evidence-handling-and-interpretation)

Other platforms and category folders may be added when actual content exists. Do not assume compatibility merely because two environments support KQL.
