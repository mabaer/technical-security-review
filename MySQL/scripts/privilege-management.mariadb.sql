-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Privilege Management | MariaDB
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MariaDB. Execute only authorized statements; inspect scope annotations.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/privilege-management.md.

-- MYSQL-PRV-005 | MariaDB Current Account Applicable Roles | Scope: Connection | Engine: MariaDB
SELECT
    'MYSQL-PRV-005' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    GRANTEE AS Grantee,
    ROLE_NAME AS RoleName,
    IS_GRANTABLE AS IsGrantable,
    IS_DEFAULT AS IsDefault
FROM information_schema.APPLICABLE_ROLES
ORDER BY GRANTEE, ROLE_NAME;

-- MYSQL-PRV-012 | MariaDB Enabled Roles in Current Session | Scope: Connection | Engine: MariaDB
SELECT
    'MYSQL-PRV-012' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    ROLE_NAME AS RoleName
FROM information_schema.ENABLED_ROLES
ORDER BY ROLE_NAME;
