# Logging and Auditing

[Domain SQL script](../scripts/logging-and-auditing.sql) | [Opt-in SQL script](../scripts/logging-and-auditing.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-LOG-001 — Audit Policy Activation Summary

Count distinct visible audit policies by reported activation flag, without policy or user names.

```sql
SELECT
    'SAPHANA-LOG-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "IS_AUDIT_POLICY_ACTIVE",
    COUNT(DISTINCT "AUDIT_POLICY_NAME") AS "VisiblePolicyCount"
FROM "SYS"."AUDIT_POLICIES"
GROUP BY "IS_AUDIT_POLICY_ACTIVE"
ORDER BY "IS_AUDIT_POLICY_ACTIVE";
```

**Notes:** Database scope. A policy can have multiple rows; do not sum across status categories as a unique total without checking consistency. Policy activation does not establish database-wide auditing or event coverage.

**References:** [AUDIT_POLICIES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/209e4d3d75191014b419a2dc6e6a202a.html?locale=ru-RU&state=PRODUCTION&version=2.0.08), [Auditing details](https://help.sap.com/docs/PRODUCT_ID/afa922439b204e9caf22c78b6b69e4f2/bba4311a67fe4b20b6583839a69e3b6b.html?locale=en-US&state=PRODUCTION&version=2.10.0.0)

## SAPHANA-LOG-002 — Database Audit Activation Configuration

Retrieve stored audit activation settings for the applicable database configuration files.

```sql
SELECT
    'SAPHANA-LOG-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('global.ini', 'nameserver.ini')
  AND LOWER("SECTION") = 'auditing configuration'
  AND LOWER("KEY") IN ('global_auditing_state')
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";
```

**Notes:** System / Database scope. Opt-in. Requires explicit approval for every visible configuration layer and host; otherwise use filtered owner evidence. Resolve applicable defaults, overrides and effective service values using CFG-006/007; absent rows are inconclusive. SYSTEMDB uses nameserver.ini for this setting; correlate with the connected tenant or SYSTEMDB, not another database.

**References:** [System properties for configuring auditing](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/71f75e298af4497abed7ce54e12c81d4.html?locale=en-US), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07)

## SAPHANA-LOG-003 — Audit Trail Destination Configuration

Inspect stored default audit trail destination without returning destination paths.

```sql
SELECT
    'SAPHANA-LOG-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('global.ini', 'nameserver.ini')
  AND LOWER("SECTION") = 'auditing configuration'
  AND LOWER("KEY") IN ('default_audit_trail_type')
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";
```

**Notes:** System / Database scope. Opt-in. Requires explicit approval for every visible configuration layer and host; otherwise use filtered owner evidence. Resolve applicable defaults, overrides and effective service values using CFG-006/007; absent rows are inconclusive. Destination settings can be overridden by audit level or individual policies; confirm routing and delivery with LOG-005/008.

**References:** [System properties for configuring auditing](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/71f75e298af4497abed7ce54e12c81d4.html?locale=en-US), [Audit trails](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/db560e7bbb57101490d4a1364440077f.html), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07)

## SAPHANA-LOG-004 — Audit Policy Action and Outcome Coverage

Review visible policy action, outcome, severity and origin metadata without principal or target-object filters.

```sql
SELECT
    'SAPHANA-LOG-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "AUDIT_POLICY_NAME",
    "EVENT_ACTION",
    "EVENT_STATUS",
    "EVENT_LEVEL",
    "IS_AUDIT_POLICY_ACTIVE",
    "IS_DATABASE_LOCAL"
FROM "SYS"."AUDIT_POLICIES"
GROUP BY "AUDIT_POLICY_NAME", "EVENT_ACTION", "EVENT_STATUS", "EVENT_LEVEL",
         "IS_AUDIT_POLICY_ACTIVE", "IS_DATABASE_LOCAL"
ORDER BY "AUDIT_POLICY_NAME", "EVENT_ACTION", "EVENT_STATUS";
```

**Notes:** Database scope. Opt-in. Requires approval for policy identifiers; local and SYSTEMDB-created tenant policies may coexist. Compare successful/failed authentication, account/role/privilege changes, configuration changes and critical actions against SAP and local requirements. Filter restrictions and actual logging need separate evidence.

**References:** [AUDIT_POLICIES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/209e4d3d75191014b419a2dc6e6a202a.html?locale=ru-RU&state=PRODUCTION&version=2.0.08), [Audit policies for tenant databases](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/e97713b81eee4fe0a2f542808729d35f.html), [Audit policy recommendations](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/35eb4e567d53456088755b8131b7ed1d.html)

## SAPHANA-LOG-005 — Audit Policy Filters and Routing Evidence

Review the effective policy definitions and destination precedence.

```text
For approved policies, obtain a sanitized read-only Auditing page export or
owner summary for the connected database. Compare event outcomes, included
and excluded principals, object filters, severity, policy-specific targets
and severity/default routing against required coverage. Record whether the
policy was created locally or centrally and whether it is enabled. Do not
open change controls or collect unrestricted policy definitions.
```

**Notes:** Database scope. Manual-only. Use LOG-001–004 as context. Do not access other tenants through SYSTEMDB; ask their owners for approved evidence. No synthetic audit events.

**References:** [Auditing details](https://help.sap.com/docs/PRODUCT_ID/afa922439b204e9caf22c78b6b69e4f2/bba4311a67fe4b20b6583839a69e3b6b.html?locale=en-US&state=PRODUCTION&version=2.10.0.0), [Audit policies for tenant databases](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/e97713b81eee4fe0a2f542808729d35f.html), [Audit trails](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/db560e7bbb57101490d4a1364440077f.html)

## SAPHANA-LOG-006 — Audit Retention and Capacity Evidence

Review retention and storage controls for the configured audit trail.

```text
Request existing retention configuration and capacity/rotation evidence for
approved trails: database-table policy retention, syslog destination handling
or CSV storage where applicable. Record oldest retained interval, configured
retention, storage limits and capacity alerting. Compare with required policy.
Do not truncate, rotate, download or open raw logs.
```

**Notes:** Database / Host scope. Manual-only. A table retention period is configurable for an explicitly selected table target, not merely a default table destination. Owner evidence must distinguish current retention from a configured duration.

**References:** [Audit trails](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/db560e7bbb57101490d4a1364440077f.html), [System properties for configuring auditing](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/71f75e298af4497abed7ce54e12c81d4.html?locale=en-US)

## SAPHANA-LOG-007 — Audit Event Collection Evidence

Assess whether approved audit actions have produced records in an existing bounded interval.

```text
Ask the audit owner for existing sanitized counts by action, event status
and time interval from the approved database trail. For table trails use the
existing AUDIT_LOG reporting capability; for syslog/CSV use approved existing
reports. Record time basis, coverage window, access limitations and missing
categories. Do not export SQL text, parameter values or raw audit records.
```

**Notes:** Database scope. Manual-only. Do not query ALL_AUDIT_LOG or perform unbounded counts on audit data. Existing AUDIT READ or owner evidence is preferred; no audit administration privilege grants or test events. Missing events may reflect workload, retention, visibility or collection failure.

**References:** [AUDIT_LOG](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/d1fe1244d29510148f69be8b0e060dcc.html), [Audit trails](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/db560e7bbb57101490d4a1364440077f.html)

## SAPHANA-LOG-008 — Central Audit Forwarding and Monitoring Evidence

Review existing end-to-end forwarding and monitoring evidence.

```text
Request approved local and central collection health summaries for the same
interval, showing target, last successful ingestion, delays, gaps, access
controls and alert ownership. Compare routing with LOG-003/005. Record
secondary-site audit handling separately if replication is in scope. Do not
connect to a SIEM, generate events or inspect unredacted payloads.
```

**Notes:** Database / Landscape scope. Manual-only. External monitoring is separate scope; existing owner evidence only. A configured syslog target is not proof of receipt or detection.

**References:** [Audit trails](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/db560e7bbb57101490d4a1364440077f.html), [System properties for configuring auditing](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/71f75e298af4497abed7ce54e12c81d4.html?locale=en-US)

## SAPHANA-LOG-009 — Trace and Diagnostic Data Protection

Review diagnostic collection settings and access safeguards.

```text
Request an existing sanitized trace configuration summary covering SQL,
expensive statements and diagnostic traces, their detail levels, retention,
access controls and approved support transfers. Identify unnecessarily broad
or prolonged tracing and capture of bind values/results. Do not enable a trace,
read trace or dump contents, or create a support bundle.
```

**Notes:** Database / Host scope. Manual-only. Trace files are not audit trails and may include sensitive statement and workload data. Host storage and support workflows require separately authorized evidence.

**References:** [Security risks of trace, dump and captured workload files](https://help.sap.com/docs/r/b3ee5778bc2e4a089d3299b82ec762a7/LATEST/en-US/0bf41211c7a940cbbf1b4bb9876ddd8f.html)
