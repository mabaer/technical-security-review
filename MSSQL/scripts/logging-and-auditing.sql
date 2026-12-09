-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Logging & Auditing
-- Draft: intended for traditional SQL Server 2017+; runtime validation pending.
-- Mixed instance and current-database scope. Run the entire script only for an authorized instance and selected database review. For a database-only review, run LOG-003 independently.
-- Each SELECT is independent. Run selected statements or the complete file.
-- No GO or client-specific directives. Native errors remain visible; a batch error
-- may prevent subsequent statements from running. Re-run checks independently.
-- Empty results / NULL values do not prove absence or security. No automatic verdicts.
-- Manual-only checks are documented in ../checks/logging-and-auditing.md.

-- MSSQL-LOG-001 | Server Audit Configuration | Scope: Instance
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

-- MSSQL-LOG-002 | Server Audit Specifications | Scope: Instance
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

-- MSSQL-LOG-003 | Database Audit Specifications | Scope: Database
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

-- MSSQL-LOG-004 | Server Audit Runtime Status | Scope: Instance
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

-- MSSQL-LOG-006 | Extended Events Session Configuration | Scope: Instance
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

-- MSSQL-LOG-007 | Extended Events Event and Target Inventory | Scope: Instance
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

-- MSSQL-LOG-008 | Extended Events Runtime Status | Scope: Instance
SELECT
    'MSSQL-LOG-008' AS CheckId,
    SYSUTCDATETIME() AS CollectedAtUtc,
    name AS SessionName,
    create_time,
    dropped_event_count,
    dropped_buffer_count
FROM sys.dm_xe_sessions
ORDER BY name;
