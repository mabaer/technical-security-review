-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Integration Security | Shared
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: Shared. All checks are instance scope; do not run for database-only assessments.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/integration-security.md.

-- MYSQL-INT-001 | External Integration Storage Engine Inventory | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-INT-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    ENGINE AS EngineName,
    SUPPORT AS SupportStatus
FROM information_schema.ENGINES
WHERE UPPER(ENGINE) IN ('FEDERATED', 'FEDERATEDX', 'CONNECT', 'SPIDER')
ORDER BY ENGINE;
