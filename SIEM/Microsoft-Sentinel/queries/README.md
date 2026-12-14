# Microsoft Sentinel — Operational Queries

Status: foundation; no published queries. This is separate from the [configuration review](../README.md), ARM collectors and configuration validation.

## Scope and usage

Initial target: Microsoft Sentinel Log Analytics workspace, using its analytics-tier workspace tables and a Logs/KQL experience supporting the named tables. Use one independently authorized tenant and workspace; verify the selected scope and editor time range before executing. Unified Defender advanced hunting can expose Sentinel data, but compatibility with workspace KQL is not assumed. Data lake, cross-workspace and other execution modes are outside the initial baseline.

Use existing authorized log-query access to the named tables; workspace ARM reader alone does not establish log access. Required connectors, table plans, retention, fields, access and feature availability vary. Prefer `TimeGenerated` for workspace event windows unless the table semantics call for another documented column. Streamed Defender tables can contain a distinct `Timestamp`; do not equate the two without reviewing their semantics.

Open the selected `.kql` file, review its header, adapt all required `let` inputs, align the editor time range and run the complete query. Begin with a short approved window, then expand only if needed. Review query errors, truncation, permissions and actual source coverage; protect results outside Git. There is no batch runner or connection to `collect-all.ps1`.

## Query inventory

| ID | Title | Type | Category | Query |
| --- | --- | --- | --- | --- |

No IDs allocated. Future threat-pack entries link to their original file; count each platform query once. See [roadmap](../../../docs/SIEM_QUERY_OUTLOOK.md) for planned categories and [validation](VALIDATION.md) for evidence status.

## References

- [Query template and authoring conventions](../../../docs/QUERY_TEMPLATE.md)
- [Azure Monitor table reference](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/tables-resources)
- [Common Sentinel KQL tasks](https://learn.microsoft.com/en-us/kusto/query/tutorials/common-tasks-microsoft-sentinel)
- [Azure Monitor query optimization](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/query-optimization)
- [Advanced hunting with Sentinel data](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-microsoft-defender)
