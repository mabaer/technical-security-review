-- SPDX-License-Identifier: MIT
-- Technical Security Review | MySQL / MariaDB | Encryption | Shared
-- Draft targets: MySQL 8.0 / 8.4; MariaDB 10.11 / 11.4 (not runtime-tested).
-- Use an authorized existing connection. Confirm engine/version before execution.
-- Applicability: Shared. Execute only authorized statements; inspect scope annotations.
-- Select the intended database in the client for database checks; no implicit USE.
-- Independent SELECT statements; no configuration changes.
-- Native errors remain visible; a client may stop on error. Re-run independently.
-- Manual-only checks are documented in ../checks/encryption.md.

-- MYSQL-ENC-001 | Encryption and Key Management Plugin Inventory | Scope: Instance | Engine: Shared
SELECT
    'MYSQL-ENC-001' AS CheckId,
    UTC_TIMESTAMP() AS CollectedAtUtc,
    PLUGIN_NAME AS PluginName,
    PLUGIN_TYPE AS PluginType,
    PLUGIN_STATUS AS PluginStatus,
    LOAD_OPTION AS LoadOption
FROM information_schema.PLUGINS
WHERE PLUGIN_TYPE IN ('KEYRING', 'ENCRYPTION')
ORDER BY PLUGIN_TYPE, PLUGIN_NAME;
