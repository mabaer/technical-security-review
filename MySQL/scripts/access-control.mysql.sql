-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Access Control | MySQL
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MySQL. Execute only authorized statements; inspect scope annotations.
-- Select the intended database in the client for database checks; no implicit USE.
-- Independent SELECT statements; no configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/access-control.md.

-- MYSQL-ACL-008 | MySQL Partial Revokes Configuration | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-ACL-008' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.partial_revokes AS PartialRevokes;
