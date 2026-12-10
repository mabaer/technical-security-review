-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Account Management | Shared
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: Shared. Execute only authorized statements; inspect scope annotations.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/account-management.md.

-- MYSQL-ACC-001 | Observed Client Account Statistics | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-ACC-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.performance_schema AS PerformanceSchemaEnabled,
    COUNT(*) AS RecordedClientAccountRows,
    COUNT(CASE WHEN CURRENT_CONNECTIONS > 0 THEN 1 END) AS RowsWithCurrentConnections,
    SUM(CURRENT_CONNECTIONS) AS RecordedCurrentConnections,
    SUM(TOTAL_CONNECTIONS) AS RecordedTotalConnections
FROM performance_schema.accounts
WHERE `USER` IS NOT NULL AND `HOST` IS NOT NULL;

-- MYSQL-ACC-002 | Global Connection Resource Defaults | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-ACC-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.max_connections AS MaxConnections,
    @@GLOBAL.max_user_connections AS MaxUserConnections;
