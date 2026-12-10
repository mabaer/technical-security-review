# Integration Security

[Domain SQL script](../scripts/integration-security.sql)

**Scope and prerequisites:** Draft targets PostgreSQL 15–18; native syntax and runtime validation pending. Use an authorized, already established connection in a dedicated trusted client session with a trusted search path (pg_catalog first and no untrusted writable schemas). System catalog objects and built-in functions are schema-qualified where practical. Do not change roles, session authorization, search path, or database as part of these scripts. Connect to the approved database explicitly. Instance checks may disclose cluster-wide metadata; for database-only assessments execute only authorized Database and Connection checks. Do not grant privileges solely to run these checks. Missing rows, NULLs and errors are not evidence of secure settings. Protect output outside the repository. No business data, credentials, configuration changes, external connections or security verdicts are intended. Ordinary query logging and resource consumption may occur. Run standalone statements outside an existing transaction; retain native errors.

## PGSQL-INT-001 — Installed Extension Inventory

Retrieve registered extensions, versions, owners and associated schemas in the connected database.

```sql
SELECT
    'PGSQL-INT-001' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    e.extname AS "ExtensionName",
    e.extversion AS "ExtensionVersion",
    n.nspname AS "AssociatedSchema",
    r.rolname AS "OwnerRole",
    e.extrelocatable AS "Relocatable"
FROM pg_catalog.pg_extension AS e
JOIN pg_catalog.pg_namespace AS n ON n.oid = e.extnamespace
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = e.extowner
ORDER BY e.extname;
```

**Notes:** Database scope. Registration is not proof of package provenance, patch status or runtime use. The associated schema need not contain every extension object. No extension functions, configuration table contents or available-extension file scans are used.

**References:** [pg_extension](https://www.postgresql.org/docs/15/catalog-pg-extension.html), [Extensions](https://www.postgresql.org/docs/15/extend-extensions.html)

## PGSQL-INT-002 — Procedural Language Trust Inventory

Retrieve language registration and native trust attributes.

```sql
SELECT
    'PGSQL-INT-002' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    l.lanname AS "LanguageName",
    r.rolname AS "OwnerRole",
    l.lanispl AS "ProceduralLanguageIndicator",
    l.lanpltrusted AS "TrustedLanguage"
FROM pg_catalog.pg_language AS l
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = l.lanowner
ORDER BY l.lanname;
```

**Notes:** Database scope. Includes internal languages; interpret lanispl and lanpltrusted together. A false trust flag is not by itself a finding (for example internal and C languages). Trusted means PostgreSQL permits appropriate non-superusers to create functions in the language, not an assurance of safe code. No handlers or routines are executed.

**References:** [pg_language](https://www.postgresql.org/docs/15/catalog-pg-language.html)

## PGSQL-INT-003 — Foreign Data Wrapper Inventory

Identify registered foreign data wrappers and ownership.

```sql
SELECT
    'PGSQL-INT-003' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    f.fdwname AS "WrapperName",
    r.rolname AS "OwnerRole",
    f.fdwhandler <> 0 AS "HandlerConfigured",
    f.fdwvalidator <> 0 AS "ValidatorConfigured"
FROM pg_catalog.pg_foreign_data_wrapper AS f
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = f.fdwowner
ORDER BY f.fdwname;
```

**Notes:** Database scope. No wrapper options, handler execution or external calls. A registered wrapper does not establish that it is used or that its remote access is secure.

**References:** [pg_foreign_data_wrapper](https://www.postgresql.org/docs/15/catalog-pg-foreign-data-wrapper.html)

## PGSQL-INT-004 — Foreign Server Definition Metadata

Identify foreign server definitions, associated wrappers and owners.

```sql
SELECT
    'PGSQL-INT-004' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    s.srvname AS "ServerName",
    f.fdwname AS "WrapperName",
    r.rolname AS "OwnerRole"
FROM pg_catalog.pg_foreign_server AS s
JOIN pg_catalog.pg_foreign_data_wrapper AS f ON f.oid = s.srvfdw
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = s.srvowner
ORDER BY s.srvname;
```

**Notes:** Database scope. Server names are configured labels, not resolved endpoints. Server options, remote addresses and connection strings are excluded. No connection is opened.

**References:** [pg_foreign_server](https://www.postgresql.org/docs/15/catalog-pg-foreign-server.html)

## PGSQL-INT-005 — Foreign Table Registration Metadata

Retrieve local foreign-table names and their configured server associations.

```sql
SELECT
    'PGSQL-INT-005' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    n.nspname AS "SchemaName",
    c.relname AS "ForeignTableName",
    s.srvname AS "ServerName",
    f.fdwname AS "WrapperName"
FROM pg_catalog.pg_foreign_table AS t
JOIN pg_catalog.pg_class AS c ON c.oid = t.ftrelid
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
JOIN pg_catalog.pg_foreign_server AS s ON s.oid = t.ftserver
JOIN pg_catalog.pg_foreign_data_wrapper AS f ON f.oid = s.srvfdw
ORDER BY n.nspname, c.relname;
```

**Notes:** Database scope. Catalog metadata only, including registered tables in any namespace in the connected database. Do not query, explain, analyze or inspect size/statistics of foreign tables as part of this check. Table options and remote data are excluded. Large catalogs can yield substantial output.

**References:** [pg_foreign_table](https://www.postgresql.org/docs/15/catalog-pg-foreign-table.html)

## PGSQL-INT-006 — Logical Replication Publication Inventory

Retrieve publication ownership, operation flags and all-table scope.

```sql
SELECT
    'PGSQL-INT-006' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    p.pubname AS "PublicationName",
    r.rolname AS "OwnerRole",
    p.puballtables AS "AllTables",
    p.pubinsert AS "PublishInsert",
    p.pubupdate AS "PublishUpdate",
    p.pubdelete AS "PublishDelete",
    p.pubtruncate AS "PublishTruncate",
    p.pubviaroot AS "PublishViaPartitionRoot"
FROM pg_catalog.pg_publication AS p
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = p.pubowner
ORDER BY p.pubname;
```

**Notes:** Database scope. AllTables can include future eligible tables. False does not mean a narrow publication: schema-level publication can also expand. Operation flags do not describe actual subscriber delivery. No row-filter expressions or replicated payloads are returned.

**References:** [pg_publication](https://www.postgresql.org/docs/15/catalog-pg-publication.html), [Logical replication publications](https://www.postgresql.org/docs/15/logical-replication-publication.html)

## PGSQL-INT-007 — Replication Capacity and Retention Configuration

Retrieve selected sender, receiver, worker and slot resource settings.

```sql
SELECT
    'PGSQL-INT-007' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    name AS "SettingName",
    setting AS "EffectiveValue",
    unit AS "Unit",
    source AS "Source",
    context AS "Context",
    pending_restart AS "PendingRestart"
FROM pg_catalog.pg_settings
WHERE name IN (
    'wal_level',
    'max_wal_senders',
    'max_replication_slots',
    'max_slot_wal_keep_size',
    'wal_keep_size',
    'max_logical_replication_workers',
    'max_sync_workers_per_subscription',
    'max_parallel_apply_workers_per_subscription',
    'wal_sender_timeout',
    'wal_receiver_timeout',
    'hot_standby',
    'hot_standby_feedback',
    'idle_replication_slot_timeout'
)
ORDER BY name;
```

**Notes:** Instance scope. Some settings are version-specific; missing rows are not disabled settings. Scope is the instance, not a particular replication channel. No primary connection strings, slot configuration strings or synchronous standby names are returned. Capacity does not prove active replication.

**References:** [Replication settings (15)](https://www.postgresql.org/docs/15/runtime-config-replication.html), [Replication settings (18)](https://www.postgresql.org/docs/18/runtime-config-replication.html)

## PGSQL-INT-008 — Replication Slot Inventory and Retention State

Retrieve cluster-wide physical and logical slot metadata without reading WAL.

```sql
SELECT
    'PGSQL-INT-008' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    slot_name AS "SlotName",
    slot_type AS "SlotType",
    database AS "DatabaseName",
    plugin AS "OutputPlugin",
    temporary AS "Temporary",
    active AS "Active",
    wal_status AS "WalStatus",
    safe_wal_size AS "SafeWalSizeBytes"
FROM pg_catalog.pg_replication_slots
ORDER BY slot_name;
```

**Notes:** Instance scope. Physical slots have no associated database. Inactive slots may retain WAL or catalog rows; active does not mean healthy. NULL safe_wal_size can indicate an unlimited retention setting or lost slot; interpret with wal_status and max_slot_wal_keep_size. Newer slot features and invalidation reasons are outside this baseline. No slot is created, advanced or consumed.

**References:** [Replication slots (15)](https://www.postgresql.org/docs/15/view-pg-replication-slots.html), [Replication slots (18)](https://www.postgresql.org/docs/18/view-pg-replication-slots.html)

## PGSQL-INT-009 — Observed WAL Sender State Summary

Aggregate existing WAL sender state and synchronization indicators without connection identities.

```sql
SELECT
    'PGSQL-INT-009' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    state AS "SenderState",
    sync_state AS "SynchronizationState",
    COUNT(*) AS "VisibleSenderCount"
FROM pg_catalog.pg_stat_replication
GROUP BY state, sync_state
ORDER BY state NULLS LAST, sync_state NULLS LAST;
```

**Notes:** Instance scope. Only directly connected WAL senders are represented; downstream topology is not established. Limited statistics privileges may yield NULL fields or incomplete visibility; preserve NULLs and empty output. This is a snapshot, not delivery, encryption or failover proof. No client addresses, usernames or application names are selected.

**References:** [Statistics views](https://www.postgresql.org/docs/15/monitoring-stats.html)

## PGSQL-INT-010 — Observed WAL Receiver State

Retrieve local WAL receiver state and last message timestamp.

```sql
SELECT
    'PGSQL-INT-010' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    status AS "ReceiverStatus",
    last_msg_receipt_time AS "LastMessageReceivedAt"
FROM pg_catalog.pg_stat_wal_receiver;
```

**Notes:** Instance scope. No remote sender identity, port, slot name or conninfo is selected. Statistics access may hide values. Empty output can be normal for a primary or disconnected standby; correlate SYS-003 and existing operational evidence. No network request or replication action is initiated.

**References:** [Statistics views](https://www.postgresql.org/docs/15/monitoring-stats.html)

## PGSQL-INT-011 — Foreign User Mapping Metadata

Review existing foreign user mapping identities and associated server labels.

```sql
SELECT
    'PGSQL-INT-011' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    srvname AS "ServerName",
    usename AS "MappedLocalRole",
    umuser = 0 AS "PublicMapping"
FROM pg_catalog.pg_user_mappings
ORDER BY srvname, usename;
```

**Notes:** Database scope. Manual only: confirm authorization for mapping identities; the view may expose credential-bearing options to authorized callers, so never select umoptions or expand the full row. PUBLIC mapping is identified by OID 0. Review applicable access grants and remote identity policy using approved redacted evidence, not the actual remote credentials.

**References:** [pg_user_mappings](https://www.postgresql.org/docs/15/view-pg-user-mappings.html)

## PGSQL-INT-012 — Selected Database Logical Subscription Configuration

Review enabled state, owner and selected non-secret subscription flags.

```sql
SELECT
    'PGSQL-INT-012' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    s.subname AS "SubscriptionName",
    r.rolname AS "OwnerRole",
    s.subenabled AS "Enabled",
    s.subdisableonerr AS "DisableOnError",
    s.subsynccommit AS "WorkerSynchronousCommit",
    s.subslotname IS NOT NULL AS "RemoteSlotConfigured"
FROM pg_catalog.pg_subscription AS s
JOIN pg_catalog.pg_database AS d ON d.oid = s.subdbid
LEFT JOIN pg_catalog.pg_roles AS r ON r.oid = s.subowner
WHERE d.datname = pg_catalog.current_database()
ORDER BY s.subname;
```

**Notes:** Database scope. Manual only: the catalog is shared across the instance and contains connection credentials. Explicit projection and current-database filter are mandatory. Never select subconninfo or serialize the complete catalog row. Review version-specific apply identity, password requirements and failover configuration separately using approved non-secret evidence. Enabled is configured state, not worker health.

**References:** [pg_subscription (15)](https://www.postgresql.org/docs/15/catalog-pg-subscription.html), [pg_subscription (18)](https://www.postgresql.org/docs/18/catalog-pg-subscription.html)

## PGSQL-INT-013 — Selected Database Logical Subscription Runtime Status

Review local subscription error counters and reset times.

```sql
SELECT
    'PGSQL-INT-013' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    s.subname AS "SubscriptionName",
    t.apply_error_count AS "ApplyErrorCount",
    t.sync_error_count AS "SyncErrorCount",
    t.stats_reset AS "StatisticsResetAt"
FROM pg_catalog.pg_subscription AS s
JOIN pg_catalog.pg_database AS d ON d.oid = s.subdbid
LEFT JOIN pg_catalog.pg_stat_subscription_stats AS t ON t.subid = s.oid
WHERE d.datname = pg_catalog.current_database()
ORDER BY s.subname;
```

**Notes:** Database scope. Manual only: use a pre-authorized role with access to the projected metadata; the join scopes a shared catalog to the selected database. No connection strings, transaction payloads or error text. NULL counters are unknown, not zero; counters can reset. Zero errors is not proof of active apply, complete synchronization or secure transport. Review existing worker status separately if authorized.

**References:** [Statistics views](https://www.postgresql.org/docs/15/monitoring-stats.html), [pg_subscription](https://www.postgresql.org/docs/15/catalog-pg-subscription.html)

## PGSQL-INT-014 — Targeted Publication Relation Coverage

Review the expanded table membership and row-filter presence for one explicitly selected publication.

```sql
SELECT
    'PGSQL-INT-014' AS "CheckId",
    pg_catalog.timezone('UTC', pg_catalog.statement_timestamp()) AS "CollectedAtUtc",
    pubname AS "PublicationName",
    schemaname AS "SchemaName",
    tablename AS "TableName",
    rowfilter IS NOT NULL AS "RowFilterPresent"
FROM pg_catalog.pg_publication_tables
WHERE pubname = 'ExamplePublication'
ORDER BY schemaname, tablename;
```

**Notes:** Database scope. Manual only: replace ExamplePublication with the approved exact publication name using safe SQL literal quoting or client parameters. Expansion may be expensive for large publications; schedule accordingly. No row-filter expression or column list is returned. Review column selection and filter effectiveness using separately approved redacted evidence. Does not read relation data.

**References:** [pg_publication_tables](https://www.postgresql.org/docs/15/view-pg-publication-tables.html)

## PGSQL-INT-015 — External Integration and Replication Trust Review

Review approved existing evidence for replication and external integration trust boundaries.

**Notes:** Instance scope. Manual only. For the authorized instance and explicitly approved database integrations, compare configured replication identities and HBA rules (AUTH-006), TLS requirements, existing transport evidence, publication scope, remote identity restrictions, wrapper/server USAGE privileges, and extension provenance. Review untrusted-language routine ownership and grants without retrieving routine bodies. For standby and subscriber transport use redacted configuration attestations; never retrieve primary_conninfo, subscription connection strings, foreign options, passwords or key material. No remote probes, role changes, replication actions or external table queries. Record unavailable evidence separately.

**References:** [Replication settings](https://www.postgresql.org/docs/15/runtime-config-replication.html), [Logical replication security](https://www.postgresql.org/docs/15/logical-replication-security.html), [Foreign data](https://www.postgresql.org/docs/15/ddl-foreign-data.html)
