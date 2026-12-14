# Microsoft Defender XDR — Operational Queries

Status: foundation; no published queries. Initial target: native Defender XDR advanced hunting tables in the Microsoft Defender portal, not Sentinel workspace table equivalents. The [platform overview](../README.md) does not claim configuration review coverage.

## Scope and usage

Select one independently authorized tenant and the appropriate hunting context; confirm access to the specific workload/device groups and tables. Required Defender services, licenses, onboarded devices, data coverage, retention and RBAC vary. Use the actual hunting schema; do not assume that a table visible in the editor has populated data or that Sentinel tables and Defender tables are interchangeable.

Use the documented event timestamp (commonly `Timestamp`) for event windows. Inventory tables may require different semantics. Align the editor time range and actual available retention. Advanced hunting query duration, result size and resource limits can affect completeness. Do not assume a common time window or table schema across all Defender services.

Open the selected `.kql` file, review its header, adapt required `let` inputs and run the complete query in the authorized editor. No automated execution, API integration, custom detection deployment or response actions. Keep sensitive output outside Git. Verify known telemetry and query errors before interpreting zero results.

## Query inventory

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |

No IDs allocated. Future threat-pack entries link to their original file; count each platform query once. See [roadmap](../../../docs/SIEM_QUERY_OUTLOOK.md) and [validation](VALIDATION.md).

## References

- [Query template and authoring conventions](../../../docs/QUERY_TEMPLATE.md)
- [Advanced hunting overview](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-overview)
- [Advanced hunting schema](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-schema-tables)
- [Advanced hunting best practices](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-best-practices)
