-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Integration Security
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- Default checks only; see opt-in script and documentation for additional checks.
-- See ../checks/integration-security.md for scope, prerequisites and limitations.

-- SAPHANA-INT-001 | Remote Source Adapter Summary | Scope: Database
SELECT
    'SAPHANA-INT-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "ADAPTER_NAME" AS "AdapterName",
    COUNT(*) AS "VisibleRemoteSourceCount"
FROM "SYS"."REMOTE_SOURCES"
GROUP BY "ADAPTER_NAME"
ORDER BY "ADAPTER_NAME";

-- SAPHANA-INT-003 | Virtual Table Inventory Summary | Scope: Database
SELECT
    'SAPHANA-INT-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    COUNT(*) AS "VisibleVirtualTableCount"
FROM "SYS"."VIRTUAL_TABLES";
