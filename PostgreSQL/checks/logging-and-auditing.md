# Logging & Auditing

[Domain SQL script](../scripts/logging-and-auditing.sql)

**Scope and prerequisites:** Draft targets PostgreSQL 15–18; native syntax and runtime validation pending. Use an authorized, already established connection in a dedicated trusted client session with a trusted search path (pg_catalog first and no untrusted writable schemas). System catalog objects and built-in functions are schema-qualified where practical. Do not change roles, session authorization, search path, or database as part of these scripts. Connect to the approved database explicitly. Instance checks may disclose cluster-wide metadata; for database-only assessments execute only authorized Database and Connection checks. Do not grant privileges solely to run these checks. Missing rows, NULLs and errors are not evidence of secure settings. Protect output outside the repository. No business data, credentials, configuration changes, external connections or security verdicts are intended. Ordinary query logging and resource consumption may occur. Run standalone statements outside an existing transaction; retain native errors.

## PGSQL-LOG-001 — Log Collector and Destination Configuration

Retrieve configured PostgreSQL logging destinations and collector settings.

```sql
SELECT
    'PGSQL-LOG-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'logging_collector',
    'log_destination',
    'syslog_facility',
    'syslog_sequence_numbers',
    'syslog_split_messages'
)
ORDER BY name;
```

**Notes:** Instance scope. stderr may be captured by the service manager without logging_collector. CSV and JSON output require the collector. No destination paths or external forwarding configuration are collected. Settings alone do not prove delivery.

**References:** [runtime-config-logging](https://www.postgresql.org/docs/17/runtime-config-logging.html), [view-pg-settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Logging (18)](https://www.postgresql.org/docs/18/runtime-config-logging.html)

## PGSQL-LOG-002 — Connection and Disconnection Logging

Retrieve effective connection-related logging settings.

```sql
SELECT
    'PGSQL-LOG-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'log_connections',
    'log_disconnections',
    'log_hostname'
)
ORDER BY name;
```

**Notes:** Connection scope. PostgreSQL 15–17 log_connections is boolean; 18 supports a list of connection stages, including all, with legacy boolean spellings accepted. Preserve raw effective values rather than normalize them. log_hostname can introduce DNS lookup overhead during normal server operation; this check does not perform lookups. Session settings may differ.

**References:** [runtime-config-logging](https://www.postgresql.org/docs/17/runtime-config-logging.html), [view-pg-settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Logging (18)](https://www.postgresql.org/docs/18/runtime-config-logging.html)

## PGSQL-LOG-003 — Statement and Duration Logging

Retrieve effective statement logging categories and sampling thresholds without statement text.

```sql
SELECT
    'PGSQL-LOG-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'log_statement',
    'log_duration',
    'log_min_duration_statement',
    'log_min_duration_sample',
    'log_statement_sample_rate',
    'log_transaction_sample_rate'
)
ORDER BY name;
```

**Notes:** Connection scope. Sampling, duration thresholds and statement classes are not equivalent to comprehensive auditing. Statement logs can contain sensitive data. This query reads settings only; the assessment SQL itself may be logged.

**References:** [runtime-config-logging](https://www.postgresql.org/docs/17/runtime-config-logging.html), [view-pg-settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Logging (18)](https://www.postgresql.org/docs/18/runtime-config-logging.html)

## PGSQL-LOG-004 — Error and Security-Relevant Diagnostic Logging

Inspect error severity, statement-on-error and selected diagnostic logging controls.

```sql
SELECT
    'PGSQL-LOG-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'log_min_messages',
    'log_min_error_statement',
    'log_error_verbosity',
    'log_lock_waits',
    'log_temp_files',
    'log_checkpoints'
)
ORDER BY name;
```

**Notes:** Connection scope. Some settings are instance-wide; the group is Connection because the error severity and other settings can depend on session context. Does not read error messages. Lock and temporary file logging are operational indicators, not a security audit substitute.

**References:** [runtime-config-logging](https://www.postgresql.org/docs/17/runtime-config-logging.html), [view-pg-settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Logging (18)](https://www.postgresql.org/docs/18/runtime-config-logging.html)

## PGSQL-LOG-005 — Statement Parameter Logging Exposure

Retrieve configuration limits for statement parameter values written to logs.

```sql
SELECT
    'PGSQL-LOG-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'log_parameter_max_length',
    'log_parameter_max_length_on_error'
)
ORDER BY name;
```

**Notes:** Connection scope. Limits are in bytes; -1 allows full values and 0 disables parameter inclusion for the corresponding setting. Literal SQL text may still contain secrets; parameter limits do not redact literals or all other error context. No actual parameters are collected.

**References:** [runtime-config-logging](https://www.postgresql.org/docs/17/runtime-config-logging.html), [view-pg-settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Logging (18)](https://www.postgresql.org/docs/18/runtime-config-logging.html)

## PGSQL-LOG-006 — Local Log Rotation and File Permissions

Inspect configured rotation, truncation and log file mode settings.

```sql
SELECT
    'PGSQL-LOG-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'log_rotation_age',
    'log_rotation_size',
    'log_truncate_on_rotation',
    'log_file_mode'
)
ORDER BY name;
```

**Notes:** Instance scope. Applies to collector-managed files where enabled. Rotation is not retention or secure deletion; file mode is configured, not verified filesystem ACLs. External service manager or syslog rotation may differ. No directory paths are returned.

**References:** [runtime-config-logging](https://www.postgresql.org/docs/17/runtime-config-logging.html), [view-pg-settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Logging (18)](https://www.postgresql.org/docs/18/runtime-config-logging.html)

## PGSQL-LOG-007 — pgAudit Extension Registration

Identify whether pgAudit is registered in the connected database.

```sql
SELECT
    'PGSQL-LOG-007' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    e.extname AS "ExtensionName",
    e.extversion AS "ExtensionVersion",
    n.nspname AS "ExtensionSchema",
    pg_catalog.pg_get_userbyid(e.extowner) AS "Owner"
FROM pg_catalog.pg_extension AS e
JOIN pg_catalog.pg_namespace AS n ON n.oid = e.extnamespace
WHERE e.extname = 'pgaudit';
```

**Notes:** Database scope. Registration is database-specific and does not prove shared preload or active logging. A missing row does not rule out session audit logging by a preloaded module. No extension installation or function execution.

**References:** [pgAudit project documentation](https://github.com/pgaudit/pgaudit), [runtime-config-logging](https://www.postgresql.org/docs/17/runtime-config-logging.html), [view-pg-settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Logging (18)](https://www.postgresql.org/docs/18/runtime-config-logging.html), [catalog-pg-extension](https://www.postgresql.org/docs/17/catalog-pg-extension.html)

## PGSQL-LOG-008 — Effective pgAudit Settings

Inspect selected effective pgAudit event selection and payload controls where available.

```sql
SELECT
    'PGSQL-LOG-008' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'pgaudit.log',
    'pgaudit.log_catalog',
    'pgaudit.log_relation',
    'pgaudit.log_parameter',
    'pgaudit.log_parameter_max_size',
    'pgaudit.log_statement',
    'pgaudit.log_statement_once',
    'pgaudit.log_rows',
    'pgaudit.log_level',
    'pgaudit.log_client'
)
ORDER BY name;
```

**Notes:** Connection scope. Optional and version-specific. Missing rows can mean absent module, unsupported setting or visibility limitation. Values alone do not prove preload or event delivery. Session logging classes differ from object audit selection; disabling parameter logging does not redact SQL literals. No audit payload is retrieved. Treat values from custom module configurations as internal metadata.

**References:** [pgAudit project documentation](https://github.com/pgaudit/pgaudit), [runtime-config-logging](https://www.postgresql.org/docs/17/runtime-config-logging.html), [view-pg-settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Logging (18)](https://www.postgresql.org/docs/18/runtime-config-logging.html)

## PGSQL-LOG-009 — pgAudit Preload Indicator

Inspect only an indicator for pgAudit in the effective shared preload library list.

```sql
SELECT
    'PGSQL-LOG-009' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    pg_catalog.current_setting('shared_preload_libraries', true) IS NOT NULL AS "SettingVisible",
    CASE WHEN pg_catalog.current_setting('shared_preload_libraries', true) IS NULL THEN NULL
         ELSE pg_catalog.current_setting('shared_preload_libraries', true)
              ~ '(^|,)[[:space:]]*"?pgaudit"?[[:space:]]*(,|$)'
    END AS "SimplePgAuditNamePresent";
```

**Notes:** Instance scope. Manual only: may require elevated existing visibility. Regex matches a simple library name only; paths, alternate names or unusual quoting may not match. NULL means unavailable; false is not proof of absence. Do not retrieve arbitrary library paths; verify module loading through approved existing deployment evidence. No library loading or configuration changes.

**References:** [pgAudit project documentation](https://github.com/pgaudit/pgaudit), [runtime-config-logging](https://www.postgresql.org/docs/17/runtime-config-logging.html), [view-pg-settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Logging (18)](https://www.postgresql.org/docs/18/runtime-config-logging.html), [runtime-config-client](https://www.postgresql.org/docs/17/runtime-config-client.html)

## PGSQL-LOG-010 — pgAudit Object Audit Role Review

Review the effective object audit role and its intended relation privileges using authorized existing evidence.

```sql
SELECT
    'PGSQL-LOG-010' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    source AS "Source"
FROM pg_catalog.pg_settings
WHERE name = 'pgaudit.role';
```

**Notes:** Database scope. Manual only: value is a role identifier, or empty/unavailable, and can disclose internal naming. Review direct relation ACLs and memberships (PGSQL-ACL-003, PGSQL-PRV-002). Object audit logging uses privileges of the configured audit role, not simply the session audit class setting. Review supported statement classes and role membership against the matching pgAudit version. No role change, privilege changes or test queries.

**References:** [pgAudit project documentation](https://github.com/pgaudit/pgaudit), [runtime-config-logging](https://www.postgresql.org/docs/17/runtime-config-logging.html), [view-pg-settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Logging (18)](https://www.postgresql.org/docs/18/runtime-config-logging.html)

## PGSQL-LOG-011 — Operational Logging Evidence Review

Review existing operational indicators for the configured logging pipeline.

**Notes:** Instance scope. Manual only: use approved service health, logging collector/service-manager status, existing log write error counters or monitoring alerts. Confirm recent expected event metadata via approved monitoring without retrieving statement text, raw error messages or audit payloads. Do not generate test events, read log files, rotate logs, or contact monitoring endpoints from TSR. Record unverified delivery explicitly.

**References:** [runtime-config-logging](https://www.postgresql.org/docs/17/runtime-config-logging.html), [view-pg-settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Logging (18)](https://www.postgresql.org/docs/18/runtime-config-logging.html)

## PGSQL-LOG-012 — Log Retention, Protection and Forwarding Review

Review retention and integrity controls using already available approved operational evidence.

**Notes:** Instance scope. Manual only: assess local access restrictions, storage capacity, rotation, deletion policy, protected retention, forwarder configuration and central receipt metadata. Review log redaction and access to SQL text separately using approved processes. No log records, paths, credentials, forwarder configurations or remote connections are collected. Correlate with future SIEM assessment; configured rotation alone does not establish retention or receipt.

**References:** [runtime-config-logging](https://www.postgresql.org/docs/17/runtime-config-logging.html), [view-pg-settings](https://www.postgresql.org/docs/17/view-pg-settings.html), [Logging (18)](https://www.postgresql.org/docs/18/runtime-config-logging.html)
