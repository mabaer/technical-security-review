-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Logging and Auditing
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- Default checks only; see opt-in script and documentation for additional checks.
-- See ../checks/logging-and-auditing.md for scope, prerequisites and limitations.

-- SAPHANA-LOG-001 | Audit Policy Activation Summary | Scope: Database
SELECT
    'SAPHANA-LOG-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "IS_AUDIT_POLICY_ACTIVE",
    COUNT(DISTINCT "AUDIT_POLICY_NAME") AS "VisiblePolicyCount"
FROM "SYS"."AUDIT_POLICIES"
GROUP BY "IS_AUDIT_POLICY_ACTIVE"
ORDER BY "IS_AUDIT_POLICY_ACTIVE";
