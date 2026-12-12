# Encryption

[Domain SQL script](../scripts/encryption.sql) | [Opt-in SQL script](../scripts/encryption.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-ENC-001 — Data-at-Rest Encryption Overview

Retrieve reported encryption activation and configuration ownership for visible encryption scopes.

```sql
SELECT
    'SAPHANA-ENC-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "SCOPE" AS "EncryptionScope",
    "IS_ENCRYPTION_ACTIVE" AS "IsEncryptionActive",
    "CONFIGURATION_CONTROL" AS "ConfigurationControl"
FROM "SYS"."M_ENCRYPTION_OVERVIEW"
ORDER BY "SCOPE";
```

**Notes:** Database scope. Review PERSISTENCE (data volumes), LOG (redo logs) and BACKUP independently; compare with the installed scope labels. Does not prove every historical backup or storage artifact is encrypted. Configuration control identifies local versus system database administration; never switch databases automatically.

**References:** [M_ENCRYPTION_OVERVIEW](https://help.sap.com/docs/r/4fe29514fd584807ac9f2a04f6754767/2.0.07/en-US/ee1a50a49a684124ba3cc4815ecc7189.html), [M_ENCRYPTION_OVERVIEW SPS 08](https://help.sap.com/docs/PRODUCT_ID/4fe29514fd584807ac9f2a04f6754767/ee1a50a49a684124ba3cc4815ecc7189.html?locale=en-US&state=PRODUCTION&version=2.0.08), [Server-side data encryption services](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/b30fda1483b34628802a8d62bd5d39df.html)

## SAPHANA-ENC-002 — Current SQL Connection Encryption

Retrieve the reported transport encryption flag for the existing SQL session.

```sql
SELECT
    'SAPHANA-ENC-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "CONNECTION_ID" AS "ConnectionId",
    "IS_ENCRYPTED" AS "IsEncrypted"
FROM "SYS"."M_CONNECTIONS"
WHERE "CONNECTION_ID" = CURRENT_CONNECTION;
```

**Notes:** Connection scope. Does not establish certificate or hostname verification, negotiated protocol or other clients’ protection. Missing or multiple rows require interpretation; do not reconnect.

**References:** [M_CONNECTIONS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20abcf1f75191014a254a82b3d0f66bf.html), [Secure JDBC/ODBC communication](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/dbd3d887bb571014bf05ca887f897b99.html?locale=en-US&source=redirect)

## SAPHANA-ENC-003 — External SQL TLS Enforcement

Retrieve stored SQL client TLS enforcement configuration.

```sql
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
```

**Notes:** System / Database scope. Opt-in. Requires explicit approval for every visible configuration layer and host; otherwise use filtered owner evidence. Resolve applicable defaults, overrides and effective service values using CFG-006/007; absent rows are inconclusive. Distinguish the SQL interface from internal channels and HTTP services. Compare with ENC-002 and approved client configuration. No non-TLS connection attempt.

**References:** [External communication TLS properties](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/64065bc94ccb4f64bfb544686db23e60.html?locale=en-us), [Secure JDBC/ODBC communication](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/dbd3d887bb571014bf05ca887f897b99.html?locale=en-US&source=redirect), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07)

## SAPHANA-ENC-004 — External SQL TLS Protocol and Cipher Policy

Retrieve stored SQL-interface protocol and cipher restrictions.

```sql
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
```

**Notes:** System / Database scope. Opt-in. Requires explicit approval for every visible configuration layer and host; otherwise use filtered owner evidence. Resolve applicable defaults, overrides and effective service values using CFG-006/007; absent rows are inconclusive. Assess against the installed revision and crypto provider syntax; this is allowed configuration, not a negotiated cipher or proof of client verification.

**References:** [External communication TLS properties](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/64065bc94ccb4f64bfb544686db23e60.html?locale=en-us), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07)

## SAPHANA-ENC-005 — Persistence and Backup Encryption Coverage Evidence

Correlate active encryption with persistence and existing backup coverage.

```text
Review ENC-001 and request the owner’s existing status evidence for data
volumes, redo logs and backup encryption, including any transition periods,
older retained backups and external backup media. Record exceptions and
coverage boundaries, not backup paths or contents. Do not force savepoints,
create backups or run encryption changes.
```

**Notes:** Database / Host scope. Manual-only. Current scope activation does not establish historic coverage; backup recoverability is reviewed in Backup and Recovery.

**References:** [Data and log volume encryption](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/dc01f36fbb5710148b668201a6e95cf2.html?locale=en-US&state=PRODUCTION&version=2.0.08), [Server-side data encryption services](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/b30fda1483b34628802a8d62bd5d39df.html)

## SAPHANA-ENC-006 — Secure Store and Root Key Lifecycle Evidence

Review the configured root key protection model and management controls.

```text
Request existing evidence of instance SSFS or LSS usage, applicable key
ownership, access separation, approved rotation history and protection of
master key material. For LSS/external KMS where applicable, record custody,
availability and policy evidence without exporting provider configuration.
Do not inspect secure store files, extract keys or trigger key operations.
```

**Notes:** Database / System / Host scope. Manual-only. System and host details require separate approval; key management model varies by revision and deployment.

**References:** [Server-side secure stores](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/555997ccf3e24fb39cf018b1182acae3.html?locale=en-US), [Local secure store](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/5a43dc48190f4543b0d840952d3dec55.html), [LSS with external key management](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/cf998f5a07af4c58bbb270659d4d0fc7.html)

## SAPHANA-ENC-007 — Root Key Recovery Readiness Evidence

Review existing root key backup and recovery governance.

```text
Request the approved owner’s evidence of root key backup completion,
protected independent custody and recovery readiness, including applicable
LSS backup or external KMS dependencies. Record dates and test outcomes from
existing records only. Do not retrieve backup files, keys or backup passwords,
create key backups, or invoke recovery or validation procedures.
```

**Notes:** Database / System scope. Manual-only. Root-key recovery is distinct from data-backup recovery. A backup success record is not proof that all required key material is recoverable.

**References:** [Root key backups](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/b1e7562e2c704c19bd86f2f9f4feedc4.html), [Local secure store](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/5a43dc48190f4543b0d840952d3dec55.html), [LSS with external key management](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/cf998f5a07af4c58bbb270659d4d0fc7.html)

## SAPHANA-ENC-008 — SQL TLS Certificate and Client Verification Evidence

Review existing server certificate and client trust verification evidence.

```text
Request sanitized certificate metadata for the approved SQL endpoint:
expiry, intended server identity, issuing trust chain and rotation ownership.
Review existing client configuration for encryption, certificate validation
and hostname verification, and any approved proxy termination/re-encryption.
Do not export private keys, trust-store contents or connection strings;
do not start a TLS handshake or test a connection.
```

**Notes:** Database / Host scope. Manual-only. Server-side enforcement alone does not establish client verification. X.509 user authentication trust belongs to AUTH-006.

**References:** [External communication TLS properties](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/64065bc94ccb4f64bfb544686db23e60.html?locale=en-us), [Secure JDBC/ODBC communication](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/dbd3d887bb571014bf05ca887f897b99.html?locale=en-US&source=redirect)

## SAPHANA-ENC-009 — Internal Service TLS Protection Evidence

Review the secure communication policy for internal HANA services.

```text
Request existing authorized configuration and status evidence for internal
service TLS and system PKI, including applicable communication parameters,
certificate lifecycle and known exceptions. Compare with actual approved
service topology and NET-002. Do not inspect key files, initiate connections
or change the internal communication configuration.
```

**Notes:** System / Host scope. Manual-only. Do not infer internal TLS from external SQL sslEnforce. System replication-specific channels are covered by INT-009.

**References:** [Internal communication TLS properties](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/d78461eccb78429a9b638bbb5d9bc491.html), [Communication channels](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/dbbe3e28bb571014ad62c73d8bac100b.html?locale=en-us)
