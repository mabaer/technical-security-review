# Logging & Auditing

[Domain SQL script](../scripts/logging-and-auditing.sql)

**Scope and prerequisites:** Draft collection for traditional SQL Server 2017+ on Windows or Linux (runtime validation pending). Mixed instance and current-database scope. Run the entire script only for an authorized instance and selected database review. For a database-only review, run LOG-003 independently. Metadata visibility is permission-dependent; empty results, NULL values and SQL errors are not evidence of absence or security. Do not grant additional rights simply to run these checks. Treat collected metadata as sensitive. No automatic database switching or configuration changes.

## MSSQL-LOG-001 — Server Audit Configuration

Retrieve configured audits, target types and failure handling.

```sql
SELECT
    'MSSQL-LOG-001' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    audit_id,
    name AS AuditName,
    audit_guid,
    type_desc AS TargetType,
    is_state_enabled,
    on_failure_desc,
    queue_delay,
    CASE WHEN predicate IS NULL THEN 0 ELSE 1 END AS HasPredicate
FROM sys.server_audits
ORDER BY name;
```

**Notes:** Instance scope. Predicate contents and file paths are excluded. Configured enabled state does not establish runtime operation or delivery.

**References:** [sys.server_audits](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-audits-transact-sql)

## MSSQL-LOG-002 — Server Audit Specifications

Retrieve visible server audit specifications and configured actions.

```sql
SELECT
    'MSSQL-LOG-002' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    s.server_specification_id,
    s.name AS SpecificationName,
    s.audit_guid,
    a.name AS VisibleAuditName,
    s.is_state_enabled,
    d.audit_action_id,
    d.audit_action_name,
    d.audited_result
FROM sys.server_audit_specifications AS s
LEFT JOIN sys.server_audits AS a
    ON s.audit_guid = a.audit_guid
LEFT JOIN sys.server_audit_specification_details AS d
    ON s.server_specification_id = d.server_specification_id
ORDER BY s.name, d.audit_action_name;
```

**Notes:** Instance scope. Specification and parent audit must both be considered. A missing visible audit name does not prove that the linked audit is absent.

**References:** [sys.server_audit_specifications](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-audit-specifications-transact-sql), [sys.server_audit_specification_details](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-audit-specification-details-transact-sql)

## MSSQL-LOG-003 — Database Audit Specifications

Retrieve visible audit specifications and configured actions in the selected database.

```sql
SELECT
    'MSSQL-LOG-003' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    DB_NAME() AS DatabaseName,
    s.database_specification_id,
    s.name AS SpecificationName,
    s.audit_guid,
    s.is_state_enabled,
    d.audit_action_id,
    d.audit_action_name,
    d.class_desc AS AuditedClass,
    d.major_id,
    d.minor_id,
    d.audited_principal_id,
    p.name AS VisibleAuditedPrincipalName,
    d.audited_result,
    d.is_group
FROM sys.database_audit_specifications AS s
LEFT JOIN sys.database_audit_specification_details AS d
    ON s.database_specification_id = d.database_specification_id
LEFT JOIN sys.database_principals AS p
    ON d.audited_principal_id = p.principal_id
ORDER BY s.name, d.audit_action_name;
```

**Notes:** Database scope. Compare audit_guid with LOG-001 when an instance review is authorized. Object IDs are class-dependent. No other database is queried. Visibility requires suitable database permissions.

**References:** [sys.database_audit_specifications](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-audit-specifications-transact-sql), [sys.database_audit_specification_details](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-audit-specification-details-transact-sql)

## MSSQL-LOG-004 — Server Audit Runtime Status

Retrieve reported runtime status for server audits without reading audit files.

```sql
SELECT
    'MSSQL-LOG-004' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    audit_id,
    name AS AuditName,
    status,
    status_desc,
    status_time,
    audit_file_size
FROM sys.dm_server_audit_status
ORDER BY name;
```

**Notes:** Instance scope. Requires appropriate server state/security state permission (version-dependent). Status time is the last status transition, not the last delivered event. File size applies to file audits only. Compare with LOG-001; missing rows or errors do not establish that auditing is disabled.

**References:** [sys.dm_server_audit_status](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-objects/sys-dm-server-audit-status-transact-sql)

## MSSQL-LOG-005 — Audit File Retention and Destinations

Retrieve file audit size and rollover limits and configured paths.

```sql
SELECT
    'MSSQL-LOG-005' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    audit_id,
    name AS AuditName,
    log_file_path,
    max_file_size,
    max_rollover_files,
    max_files,
    reserve_disk_space
FROM sys.server_file_audits
ORDER BY name;
```

**Notes:** Manual only. Instance scope. Paths are sensitive and are not accessed. Size is in MB; limits are file-based, not a guarantee of retention duration. No files are read.

**References:** [sys.server_file_audits](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-file-audits-transact-sql)

## MSSQL-LOG-006 — Extended Events Session Configuration

Retrieve visible server-scoped Extended Events session definitions and event retention mode.

```sql
SELECT
    'MSSQL-LOG-006' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    event_session_id,
    name AS SessionName,
    startup_state,
    event_retention_mode_desc,
    max_dispatch_latency,
    max_memory,
    track_causality
FROM sys.server_event_sessions
ORDER BY name;
```

**Notes:** Instance scope. Startup configuration is not runtime status. Does not retrieve predicates, field values or event payloads.

**References:** [sys.server_event_sessions](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-event-sessions-transact-sql)

## MSSQL-LOG-007 — Extended Events Event and Target Inventory

Retrieve configured event names and target types without reading target data.

```sql
SELECT
    'MSSQL-LOG-007' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    s.name AS SessionName,
    N'Event' AS ComponentType,
    e.name AS ComponentName,
    e.package AS PackageName
FROM sys.server_event_sessions AS s
JOIN sys.server_event_session_events AS e
    ON s.event_session_id = e.event_session_id
UNION ALL
SELECT
    'MSSQL-LOG-007' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    s.name AS SessionName,
    N'Target' AS ComponentType,
    t.name AS ComponentName,
    t.package AS PackageName
FROM sys.server_event_sessions AS s
JOIN sys.server_event_session_targets AS t
    ON s.event_session_id = t.event_session_id
ORDER BY SessionName, ComponentType, ComponentName;
```

**Notes:** Instance scope. Does not retrieve action definitions, predicates, field values or event payloads. Sessions without visible events or targets can still appear in LOG-006.

**References:** [sys.server_event_session_events](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-event-session-events-transact-sql), [sys.server_event_session_targets](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-event-session-targets-transact-sql)

## MSSQL-LOG-008 — Extended Events Runtime Status

Retrieve active server-scoped Extended Events sessions and reported event loss counters.

```sql
SELECT
    'MSSQL-LOG-008' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS SessionName,
    create_time,
    dropped_event_count,
    dropped_buffer_count
FROM sys.dm_xe_sessions
ORDER BY name;
```

**Notes:** Instance scope. Requires VIEW SERVER STATE on SQL Server 2019 and earlier or VIEW SERVER PERFORMANCE STATE on SQL Server 2022 and later. Compare active sessions with LOG-006; counters are not evidence of delivery. No target data is requested.

**References:** [sys.dm_xe_sessions](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-objects/sys-dm-xe-sessions-transact-sql)

## MSSQL-LOG-009 — Login Auditing Configuration

Inspect the traditional SQL Server login auditing setting on Windows.

In SSMS Object Explorer, open the authorized server Properties > Security > Login auditing. Record the displayed setting (none, failed, successful, or both). Close using Cancel without saving.

**Notes:** Manual only. Instance scope. Windows only. A configured change requires a service restart to take effect; do not restart or modify the service during collection. SQL Server Audit and Extended Events are separate mechanisms.

**References:** [Microsoft: Configure login auditing](https://learn.microsoft.com/en-us/ssms/configure-login-auditing-sql-server-management-studio)

## MSSQL-LOG-010 — SQL Server Error Log Configuration

Inspect error log retention and configured location without reading log entries.

On Windows, inspect SSMS Object Explorer > Management > SQL Server Logs > Configure for archive count (and size where available); close without saving. Review the SQL Server service startup parameter -e in SQL Server Configuration Manager for the configured location. On Linux, have an authorized host administrator inspect only the filelocation.errorlogfile, errorlog.numerrorlogs and applicable errorlog size settings in mssql.conf. Do not dump the full configuration file.

**Notes:** Manual only. Instance scope. Windows/Linux settings differ. Record only configuration metadata, not log contents. Do not cycle logs, change settings, or access an unapproved path.

**References:** [Microsoft: View SQL Server error log](https://learn.microsoft.com/en-us/sql/tools/configuration-manager/viewing-the-sql-server-error-log), [Microsoft: Linux configuration](https://learn.microsoft.com/en-us/sql/linux/configure/mssql-conf)

## MSSQL-LOG-011 — Server Audit Predicates

Retrieve configured audit filter expressions for targeted review.

```sql
SELECT
    'MSSQL-LOG-011' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    audit_id,
    name AS AuditName,
    predicate
FROM sys.server_audits
WHERE name = N'ExampleAudit';
```

**Notes:** Manual only. Instance scope. Replace ExampleAudit with the intended audit name. Filter literals may be sensitive; do not publish raw evidence. A NULL predicate means no predicate is reported for that visible audit, not that all events are audited.

**References:** [sys.server_audits](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-server-audits-transact-sql)
