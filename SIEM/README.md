# SIEM and Security Analytics

The configuration review and Operational Query Collection serve different purposes. Configuration checks gather security-relevant settings; operational queries investigate telemetry, alert activity and data availability. Operational queries are not dispatched by configuration collectors or included in configuration check counts.

| Collection | Status | Location |
| --- | --- | --- |
| Microsoft Sentinel configuration review | Implemented; static review, native validation pending | [Microsoft Sentinel](Microsoft-Sentinel/README.md) |
| Microsoft Sentinel operational queries | Planned | [Outlook](../docs/SIEM_QUERY_OUTLOOK.md) |
| Microsoft Defender XDR operational queries | Planned | [Outlook](../docs/SIEM_QUERY_OUTLOOK.md) |

Microsoft Sentinel has 104 documented configuration checks: 9 default, 5 opt-in and 90 manual-only. Defender XDR is a related security analytics platform, not a standalone SIEM. Other platforms may be added when content exists. No empty query directories are required.

See the [repository README](../README.md) for authorization, evidence handling and project status.
