-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Privilege Management | Shared
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: Shared. Execute only authorized statements; inspect scope annotations.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/privilege-management.md.

-- MYSQL-PRV-001 | Visible Explicit Global Privileges | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-PRV-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    GRANTEE AS Grantee,
    PRIVILEGE_TYPE AS PrivilegeType,
    IS_GRANTABLE AS IsGrantable
FROM information_schema.USER_PRIVILEGES
ORDER BY GRANTEE, PRIVILEGE_TYPE;

-- MYSQL-PRV-002 | Current Session Role Context | Scope: Connection | Engine: Shared
SELECT
    'MYSQL-PRV-002' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    CURRENT_USER() AS MatchedAccount,
    CURRENT_ROLE() AS CurrentRole,
    CONNECTION_ID() AS ConnectionId;
