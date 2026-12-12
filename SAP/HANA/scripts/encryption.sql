-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Encryption
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- Default checks only; see opt-in script and documentation for additional checks.
-- See ../checks/encryption.md for scope, prerequisites and limitations.

-- SAPHANA-ENC-001 | Data-at-Rest Encryption Overview | Scope: Database
SELECT
    'SAPHANA-ENC-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "SCOPE" AS "EncryptionScope",
    "IS_ENCRYPTION_ACTIVE" AS "IsEncryptionActive",
    "CONFIGURATION_CONTROL" AS "ConfigurationControl"
FROM "SYS"."M_ENCRYPTION_OVERVIEW"
ORDER BY "SCOPE";

-- SAPHANA-ENC-002 | Current SQL Connection Encryption | Scope: Connection
SELECT
    'SAPHANA-ENC-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "CONNECTION_ID" AS "ConnectionId",
    "IS_ENCRYPTED" AS "IsEncrypted"
FROM "SYS"."M_CONNECTIONS"
WHERE "CONNECTION_ID" = CURRENT_CONNECTION;
