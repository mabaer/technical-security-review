-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Privilege Management
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- Default checks only; see opt-in script and documentation for additional checks.
-- See ../checks/privilege-management.md for scope, prerequisites and limitations.

-- SAPHANA-PRV-001 | Direct Role Grant Summary | Scope: Database
SELECT
    'SAPHANA-PRV-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "IS_GRANTABLE",
    COUNT(*) AS "VisibleGrantCount"
FROM "SYS"."GRANTED_ROLES"
GROUP BY "IS_GRANTABLE"
ORDER BY "IS_GRANTABLE";

-- SAPHANA-PRV-003 | Direct Privilege Grant Summary | Scope: Database
SELECT
    'SAPHANA-PRV-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "OBJECT_TYPE",
    "GRANTEE_TYPE",
    "IS_GRANTABLE",
    COUNT(*) AS "VisibleGrantCount"
FROM "SYS"."GRANTED_PRIVILEGES"
GROUP BY "OBJECT_TYPE", "GRANTEE_TYPE", "IS_GRANTABLE"
ORDER BY "OBJECT_TYPE", "GRANTEE_TYPE", "IS_GRANTABLE";
