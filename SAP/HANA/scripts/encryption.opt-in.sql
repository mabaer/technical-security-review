-- SPDX-License-Identifier: MIT
-- Technical Security Review | SAP HANA | Encryption
-- Draft: HANA 2.0 SPS 07–08; native syntax/runtime not tested.
-- Existing authorized dedicated connection only. Verify SID/database with SAPHANA-SYS-001.
-- Independent SELECT statements; no implicit connections, switching or privilege changes.
-- Retain native errors; execute statements individually if the client stops on error.
-- OPT-IN ONLY: execute individual approved checks; never run as part of default collection.
-- See ../checks/encryption.md for scope, prerequisites and limitations.

-- SAPHANA-ENC-003 | External SQL TLS Enforcement | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-ENC-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('global.ini')
  AND LOWER("SECTION") = 'communication'
  AND LOWER("KEY") IN ('sslenforce')
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";

-- SAPHANA-ENC-004 | External SQL TLS Protocol and Cipher Policy | Scope: System / Database | Mode: Opt-in
SELECT
    'SAPHANA-ENC-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('global.ini')
  AND LOWER("SECTION") = 'communication'
  AND LOWER("KEY") IN ('sslminprotocolversion', 'sslmaxprotocolversion', 'sslciphersuites')
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";
