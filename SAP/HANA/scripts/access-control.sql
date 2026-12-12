-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Access Control
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- Default checks only; see opt-in script and documentation for additional checks.
-- See ../checks/access-control.md for scope, prerequisites and limitations.

-- SAPHANA-ACL-001 | Visible Schema Inventory Count | Scope: Database
SELECT
    'SAPHANA-ACL-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    COUNT(*) AS "VisibleSchemaCount"
FROM "SYS"."SCHEMAS";

-- SAPHANA-ACL-005 | Procedure Execution Context Summary | Scope: Database
SELECT
    'SAPHANA-ACL-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "SQL_SECURITY",
    "READ_ONLY",
    "IS_VALID",
    COUNT(*) AS "VisibleProcedureCount"
FROM "SYS"."PROCEDURES"
GROUP BY "SQL_SECURITY", "READ_ONLY", "IS_VALID"
ORDER BY "SQL_SECURITY", "READ_ONLY", "IS_VALID";
