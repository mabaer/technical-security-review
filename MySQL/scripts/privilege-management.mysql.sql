-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Privilege Management | MySQL
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: MySQL. Execute only authorized statements; inspect scope annotations.
-- Independent SELECT statements; no implicit USE or configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/privilege-management.md.

-- MYSQL-PRV-003 | MySQL Global Role Activation Policy | Scope: Instance | Engine: MySQL
SELECT
    'MYSQL-PRV-003' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    @@GLOBAL.activate_all_roles_on_login AS ActivateAllRolesOnLogin,
    @@GLOBAL.mandatory_roles AS MandatoryRoles;

-- MYSQL-PRV-004 | MySQL Current Account Applicable Roles | Scope: Connection | Engine: MySQL
SELECT
    'MYSQL-PRV-004' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    GRANTEE AS GranteeUser,
    GRANTEE_HOST AS GranteeHost,
    ROLE_NAME AS RoleUser,
    ROLE_HOST AS RoleHost,
    IS_GRANTABLE AS IsGrantable,
    IS_DEFAULT AS IsDefault,
    IS_MANDATORY AS IsMandatory
FROM information_schema.APPLICABLE_ROLES
ORDER BY GRANTEE, GRANTEE_HOST, ROLE_NAME, ROLE_HOST;
