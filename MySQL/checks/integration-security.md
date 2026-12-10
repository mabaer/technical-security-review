# Integration Security

[Shared domain SQL script](../scripts/integration-security.sql) · [MySQL-specific script](../scripts/integration-security.mysql.sql) · [MariaDB-specific script](../scripts/integration-security.mariadb.sql)

**Scope and prerequisites:** Draft collection targeting MySQL 8.0 / 8.4 and MariaDB 10.11 / 11.4; native syntax and runtime validation pending. Use an authorized, already established connection to the intended server. Confirm engine/version (MYSQL-SYS-001), then run only authorized statements from shared and applicable engine-specific scripts. All checks require instance-level assessment authorization; do not run for database-only assessments. No implicit database switching, privilege changes or external connections. Do not grant additional access merely for collection. Metadata visibility, privileges and feature availability vary; empty results, NULL and errors do not establish absence or secure configuration. Preserve native errors and protect evidence outside the repository. Disable client auto-reconnect and local file loading where possible; use an authenticated, verified encrypted connection. Normal database logging may record collection queries.

## MYSQL-INT-001 — External Integration Storage Engine Inventory

Identify visible storage engines capable of external data integration.

```sql
SELECT
    'MYSQL-INT-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    ENGINE AS EngineName,
    SUPPORT AS SupportStatus
FROM information_schema.ENGINES
WHERE UPPER(ENGINE) IN ('FEDERATED', 'FEDERATEDX', 'CONNECT', 'SPIDER')
ORDER BY ENGINE;
```

**Notes:** Instance scope. Engine: Shared. Focused subset of SYS-006 for integration reviews. Engine availability does not establish configured external objects or actual connectivity. Do not query external tables, inspect their statistics or retrieve connection definitions.

**References:** [MySQL ENGINES](https://dev.mysql.com/doc/refman/8.4/en/information-schema-engines-table.html), [MariaDB mysql.servers](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-servers-table)

## MYSQL-INT-002 — MySQL Replication Configuration

Collect selected global replication and GTID policy settings.

```sql
SELECT
    'MYSQL-INT-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'gtid_mode',
    'enforce_gtid_consistency',
    'log_replica_updates',
    'log_slave_updates',
    'relay_log_recovery',
    'skip_replica_start',
    'skip_slave_start',
    'replica_preserve_commit_order',
    'slave_preserve_commit_order')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MySQL. Older MySQL 8.0 versions expose legacy variable names; newer releases may omit them. Global settings do not establish channel configuration or actual replication. No GTID sets, endpoints or relay log files collected.

**References:** [MySQL replica options](https://dev.mysql.com/doc/refman/8.4/en/replication-options-replica.html), [MySQL 8.0 replica options](https://dev.mysql.com/doc/refman/8.0/en/replication-options-replica.html)

## MYSQL-INT-003 — MySQL Replication Channel Transport Configuration

Review configured transport properties for visible replication channels.

```sql
SELECT
    'MYSQL-INT-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    CHANNEL_NAME AS ChannelName,
    AUTO_POSITION AS AutoPosition,
    SSL_ALLOWED AS TlsAllowed,
    SSL_VERIFY_SERVER_CERTIFICATE AS VerifyServerCertificate,
    TLS_VERSION AS ConfiguredTlsVersions
FROM performance_schema.replication_connection_configuration
ORDER BY CHANNEL_NAME;
```

**Notes:** Instance scope. Engine: MySQL. Requires visibility of the Performance Schema replication table. SSL_ALLOWED describes permitted SSL use (including Ignored), not the negotiated connection. An empty channel name can represent the default channel. Internal group channels may appear. No source addresses, account identities, credentials, key paths or remote access.

**References:** [MySQL replication connection configuration](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-replication-connection-configuration-table.html)

## MYSQL-INT-004 — MySQL Replication Receiver Status

Retrieve receiver state and numeric last-error metadata.

```sql
SELECT
    'MYSQL-INT-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    CHANNEL_NAME AS ChannelName,
    SERVICE_STATE AS ReceiverState,
    LAST_ERROR_NUMBER AS LastErrorNumber
FROM performance_schema.replication_connection_status
ORDER BY CHANNEL_NAME;
```

**Notes:** Instance scope. Engine: MySQL. Status is a point-in-time view; error numbers may refer to a previous failure. No error messages, source identifiers, transaction identifiers or heartbeat payloads. Empty results may reflect visibility or lack of configured channels.

**References:** [MySQL replication connection status](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-replication-connection-status-table.html)

## MYSQL-INT-005 — MySQL Replication Applier Status

Retrieve visible channel applier state and retry counters.

```sql
SELECT
    'MYSQL-INT-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    CHANNEL_NAME AS ChannelName,
    SERVICE_STATE AS ApplierState,
    REMAINING_DELAY AS RemainingConfiguredDelaySeconds,
    COUNT_TRANSACTIONS_RETRIES AS TransactionRetries
FROM performance_schema.replication_applier_status
ORDER BY CHANNEL_NAME;
```

**Notes:** Instance scope. Engine: MySQL. Remaining delay refers to intentional delayed replication, not general replication lag. Running state and counters do not establish consistency, recovery readiness or end-to-end health. No worker error text or transaction payloads.

**References:** [MySQL replication applier status](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-replication-applier-status-table.html)

## MYSQL-INT-006 — MySQL Group Replication Transport Policy

Retrieve selected group communication and distributed recovery security settings.

```sql
SELECT
    'MYSQL-INT-006' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM performance_schema.global_variables
WHERE LOWER(VARIABLE_NAME) IN (
    'group_replication_ssl_mode',
    'group_replication_recovery_use_ssl',
    'group_replication_recovery_ssl_verify_server_cert',
    'group_replication_communication_stack',
    'group_replication_single_primary_mode')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MySQL. Plugin availability and variable names depend on version. Group communication and distributed recovery have distinct TLS settings, with communication-stack-specific behavior. No addresses, allowlists, certificate paths or recovery credentials.

**References:** [MySQL group replication system variables](https://dev.mysql.com/doc/refman/8.4/en/group-replication-system-variables.html), [MySQL securing group communication](https://dev.mysql.com/doc/refman/8.4/en/group-replication-secure-socket-layer-support-ssl.html), [MySQL distributed recovery TLS](https://dev.mysql.com/doc/refman/8.4/en/group-replication-configuring-ssl-for-recovery.html)

## MYSQL-INT-007 — MySQL Group Replication Member State Summary

Aggregate reported group member states and roles without returning member identities.

```sql
SELECT
    'MYSQL-INT-007' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    MEMBER_STATE AS MemberState,
    MEMBER_ROLE AS MemberRole,
    COUNT(*) AS MemberCount
FROM performance_schema.replication_group_members
GROUP BY MEMBER_STATE, MEMBER_ROLE
ORDER BY MEMBER_STATE, MEMBER_ROLE;
```

**Notes:** Instance scope. Engine: MySQL. MEMBER_ROLE requires MySQL 8.0.2+ (available in target GA releases). Local view of group membership; no hostnames, ports or UUIDs. Empty results or ONLINE status alone do not establish quorum health or resilience. Does not connect to members.

**References:** [MySQL replication group members](https://dev.mysql.com/doc/refman/8.4/en/performance-schema-replication-group-members-table.html)

## MYSQL-INT-008 — MariaDB Replication Configuration

Retrieve selected global replication and GTID settings.

```sql
SELECT
    'MYSQL-INT-008' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.GLOBAL_VARIABLES
WHERE LOWER(VARIABLE_NAME) IN (
    'gtid_strict_mode',
    'log_slave_updates',
    'relay_log_recovery',
    'skip_slave_start',
    'slave_parallel_threads',
    'slave_parallel_mode')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MariaDB. Global settings do not establish channel inventory, credentials, configured channel TLS or runtime health. Channel-specific review is INT-011. No GTID positions, replication addresses or free-form configuration.

**References:** [MariaDB replication variables](https://mariadb.com/docs/server/ha-and-performance/standard-replication/replication-and-binary-log-system-variables)

## MYSQL-INT-009 — MariaDB Galera Configuration

Retrieve selected wsrep configuration indicators.

```sql
SELECT
    'MYSQL-INT-009' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.GLOBAL_VARIABLES
WHERE LOWER(VARIABLE_NAME) IN (
    'wsrep_on',
    'wsrep_sst_method',
    'wsrep_desync',
    'wsrep_gtid_mode')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MariaDB. Settings describe local configuration; wsrep_on alone does not establish active cluster membership. SST method does not establish encrypted state transfer. Excludes wsrep_sst_auth, wsrep_provider_options and all addresses. Review inter-node TLS and SST protection through INT-013.

**References:** [Galera system variables](https://mariadb.com/docs/galera-cluster/reference/galera-cluster-system-variables), [Galera state snapshot transfers](https://mariadb.com/docs/galera-cluster/high-availability/state-snapshot-transfers-ssts-in-galera-cluster/introduction-to-state-snapshot-transfers-ssts)

## MYSQL-INT-010 — MariaDB Galera Runtime Status

Retrieve allowlisted local cluster health indicators.

```sql
SELECT
    'MYSQL-INT-010' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    VARIABLE_NAME AS VariableName,
    VARIABLE_VALUE AS VariableValue
FROM information_schema.GLOBAL_STATUS
WHERE LOWER(VARIABLE_NAME) IN (
    'wsrep_connected',
    'wsrep_ready',
    'wsrep_cluster_status',
    'wsrep_cluster_size',
    'wsrep_local_state_comment')
ORDER BY VARIABLE_NAME;
```

**Notes:** Instance scope. Engine: MariaDB. A local snapshot, not an independent quorum or replication-consistency test. Missing rows may reflect provider availability, privileges or version. No member names, network addresses, UUIDs, or provider error messages.

**References:** [Galera status variables](https://mariadb.com/docs/galera-cluster/reference/galera-cluster-status-variables)

## MYSQL-INT-011 — MariaDB Replication Channel and TLS Review

Review existing sanitized channel evidence for the authorized instance.

```sql
-- Review only approved, pre-sanitized replication status evidence.
-- Record channel aliases, receiver/applier state, numeric errors,
-- configured TLS and certificate verification indicators, and lag limitations.
-- Do not run a full SHOW REPLICA STATUS or SHOW ALL REPLICAS STATUS dump.
```

**Notes:** Instance scope. Engine: MariaDB. Manual-only. Manual correlation. The selectively queryable information_schema.SLAVE_STATUS table requires MariaDB 11.6+, outside the target baseline. On 10.11/11.4, use evidence supplied by an authorized replication administrator, with source addresses, login names, paths, error messages and other sensitive values removed before sharing. If unavailable, record the gap. Do not query replication metadata repositories, attempt failover or contact sources.

**References:** [MariaDB SHOW REPLICA STATUS](https://mariadb.com/docs/server/reference/sql-statements/administrative-sql-statements/show/show-replica-status), [MariaDB SLAVE_STATUS table](https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/information-schema-slave_status-table)

## MYSQL-INT-012 — External Server Definition Metadata

Review names and wrapper types of locally registered external server definitions.

```sql
SELECT Server_name AS ServerName, Wrapper AS WrapperType
FROM mysql.servers
ORDER BY Server_name;
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Requires existing authorization to read the selected columns of mysql.servers, which also stores credentials. Never select Password, Username, Host, Db, Socket or all columns. Some integrations use inline connection definitions instead and are not represented here. No remote object access or connection testing.

**References:** [MySQL CREATE SERVER](https://dev.mysql.com/doc/refman/8.4/en/create-server.html), [MariaDB mysql.servers](https://mariadb.com/docs/server/reference/system-tables/the-mysql-database-tables/mysql-servers-table)

## MYSQL-INT-013 — External Integration and Cluster Trust Review

Correlate approved configuration and architecture evidence.

```sql
-- Reuse INT-001 through INT-012 as applicable, and SYS-006 / ACC-007.
-- Review approved sanitized evidence of integration identity scope,
-- inter-node TLS and certificate validation, SST/recovery transport,
-- egress restrictions and credential rotation arrangements.
```

**Notes:** Instance scope. Engine: Shared. Manual-only. Manual correlation. Review configured FEDERATED/CONNECT/SPIDER objects from an existing sanitized inventory, plugin/component approvals, replication accounts, group/cluster trust and external destinations. Do not query external tables, run SHOW CREATE TABLE on external objects, dump options such as wsrep_provider_options or request any secrets. No active connection, recovery or failover test.

**References:** [MySQL FEDERATED](https://dev.mysql.com/doc/refman/8.4/en/federated-create-server.html), [Galera provider options](https://mariadb.com/docs/galera-cluster/reference/wsrep-variable-details/wsrep_provider_options), [MySQL group replication TLS](https://dev.mysql.com/doc/refman/8.4/en/group-replication-secure-socket-layer-support-ssl.html)
