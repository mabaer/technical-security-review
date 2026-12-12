-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Security Configuration
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- Default checks only; see opt-in script and documentation for additional checks.
-- See ../checks/security-configuration.md for scope, prerequisites and limitations.

-- SAPHANA-CFG-001 | Current Transaction Isolation Level | Scope: Connection
SELECT
    'SAPHANA-CFG-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    CURRENT_TRANSACTION_ISOLATION_LEVEL AS "TransactionIsolationLevel"
FROM "SYS"."DUMMY";
