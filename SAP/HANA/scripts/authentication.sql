-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Authentication
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- Default checks only; see opt-in script and documentation for additional checks.
-- See ../checks/authentication.md for scope, prerequisites and limitations.

-- SAPHANA-AUTH-001 | Current Connection Authentication Method | Scope: Connection
SELECT
    'SAPHANA-AUTH-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "CONNECTION_ID" AS "ConnectionId",
    "AUTHENTICATION_METHOD" AS "AuthenticationMethod"
FROM "SYS"."M_CONNECTIONS"
WHERE "CONNECTION_ID" = CURRENT_CONNECTION;

-- SAPHANA-AUTH-003 | Authentication Method Assignment Summary | Scope: Database
SELECT
    'SAPHANA-AUTH-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    SUM(CASE WHEN "IS_PASSWORD_ENABLED" = 'TRUE' THEN 1 ELSE 0 END) AS "IS_PASSWORD_ENABLEDCount",
    SUM(CASE WHEN "IS_KERBEROS_ENABLED" = 'TRUE' THEN 1 ELSE 0 END) AS "IS_KERBEROS_ENABLEDCount",
    SUM(CASE WHEN "IS_SAML_ENABLED" = 'TRUE' THEN 1 ELSE 0 END) AS "IS_SAML_ENABLEDCount",
    SUM(CASE WHEN "IS_X509_ENABLED" = 'TRUE' THEN 1 ELSE 0 END) AS "IS_X509_ENABLEDCount",
    SUM(CASE WHEN "IS_SAP_LOGON_TICKET_ENABLED" = 'TRUE' THEN 1 ELSE 0 END) AS "IS_SAP_LOGON_TICKET_ENABLEDCount",
    SUM(CASE WHEN "IS_SAP_ASSERTION_TICKET_ENABLED" = 'TRUE' THEN 1 ELSE 0 END) AS "IS_SAP_ASSERTION_TICKET_ENABLEDCount",
    SUM(CASE WHEN "IS_JWT_ENABLED" = 'TRUE' THEN 1 ELSE 0 END) AS "IS_JWT_ENABLEDCount",
    SUM(CASE WHEN "IS_LDAP_ENABLED" = 'TRUE' THEN 1 ELSE 0 END) AS "IS_LDAP_ENABLEDCount",
    COUNT(*) AS "VisibleUserCount"
FROM "SYS"."USERS";
