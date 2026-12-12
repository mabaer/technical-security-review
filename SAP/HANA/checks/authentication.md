# Authentication

[Domain SQL script](../scripts/authentication.sql) | [Opt-in SQL script](../scripts/authentication.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-AUTH-001 — Current Connection Authentication Method

Retrieve the authentication method reported for the existing SQL connection.

```sql
SELECT
    'SAPHANA-AUTH-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "CONNECTION_ID" AS "ConnectionId",
    "AUTHENTICATION_METHOD" AS "AuthenticationMethod"
FROM "SYS"."M_CONNECTIONS"
WHERE "CONNECTION_ID" = CURRENT_CONNECTION;
```

**Notes:** Connection scope. This is evidence for the current connection only. A successful connection does not establish which other methods are allowed or whether an external identity provider enforces MFA. Multiple rows or missing metadata require interpretation; do not initiate another connection.

**References:** [M_CONNECTIONS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20abcf1f75191014a254a82b3d0f66bf.html), [Configuring user authentication and single sign-on](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/98d924f167f64b3aaa8213ac23df0b16.html)

## SAPHANA-AUTH-002 — Configured Authentication Mechanisms

Retrieve stored settings for the authentication mechanism allowlist.

```sql
SELECT
    'SAPHANA-AUTH-002' AS "CheckId",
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
  AND LOWER("SECTION") = 'authentication'
  AND LOWER("KEY") = 'authentication_methods'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";
```

**Notes:** System / Database scope. Opt-in. Requires approval for all visible layers and hosts; otherwise request filtered owner evidence. Compare applicable layer values and effective service settings using the installed parameter documentation and CFG-007 methodology. The comma-separated list describes allowed methods, not user assignments or actual usage. Distinguish password and PBKDF2 entries; see AUTH-009. No configuration change.

**References:** [Authentication methods](https://learning.sap.com/courses/installing-and-administering-sap-hana/describing-sap-hana-authentication-and-authorization_e8453ca8-9d08-44fc-8b81-0739cbd8dc84), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07), [Configuration parameter reference](https://help.sap.com/docs/SAP_HANA_PLATFORM/009e68bc5f3c440cb31823a3ec4bb95b/f1b759affa5f444992736273afb7d9fe.html)

## SAPHANA-AUTH-003 — Authentication Method Assignment Summary

Count visible account-level authentication flags without returning account names.

```sql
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
```

**Notes:** Database scope. Counts overlap because accounts may allow multiple methods. Includes all visible accounts, including deactivated and internal accounts; counts are not counts of usable accounts. Unknown flag values are not counted as enabled; zero or NULL does not establish absence. Catalog visibility may be incomplete.

**References:** [USERS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/21026099751910148e0cdbddc75652b8.html), [Configuring user authentication and single sign-on](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/98d924f167f64b3aaa8213ac23df0b16.html)

## SAPHANA-AUTH-004 — Account Authentication Method Assignments

Inspect visible per-account authentication flags and account deactivation status.

```sql
SELECT
    'SAPHANA-AUTH-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "USER_NAME" AS "UserName",
    "USER_DEACTIVATED" AS "UserDeactivated",
    "IS_PASSWORD_ENABLED",
    "IS_KERBEROS_ENABLED",
    "IS_SAML_ENABLED",
    "IS_X509_ENABLED",
    "IS_SAP_LOGON_TICKET_ENABLED",
    "IS_SAP_ASSERTION_TICKET_ENABLED",
    "IS_JWT_ENABLED",
    "IS_LDAP_ENABLED"
FROM "SYS"."USERS"
ORDER BY "USER_NAME";
```

**Notes:** Database scope. Opt-in. Requires explicit approval for account identifiers in the connected database. Compare with approved account purpose and AUTH-002; a flag alone does not establish provider trust, usable credentials or successful authentication. No external identities or mappings are selected.

**References:** [USERS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/21026099751910148e0cdbddc75652b8.html), [Configuring user authentication and single sign-on](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/98d924f167f64b3aaa8213ac23df0b16.html)

## SAPHANA-AUTH-005 — SAML and JWT Trust Configuration

Review existing identity provider trust and account binding evidence.

```text
For the approved database, request existing sanitized SAML/JWT provider and
certificate-collection configuration from the owner, or use a safely scoped
read-only cockpit display if available. Record approved issuer/provider,
trust purpose, certificate/key validity or rotation status, configured
identity mapping and token validation constraints where supported.
Compare automatic provisioning scope and group ownership with approved design.
Record upstream MFA/conditional access policy and available operational evidence
without obtaining assertions, tokens, keys or raw identity mappings.
Do not refresh trust, import certificates or initiate authentication.
```

**Notes:** Database scope. Manual-only. Do not assume SAML and JWT enforce identical validation rules. Identity provider assurance is external evidence; HANA account flags do not prove MFA. If provider display needs change privileges or reveals sensitive details, use owner evidence.

**References:** [Configuring user authentication and single sign-on](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/98d924f167f64b3aaa8213ac23df0b16.html), [Certificate management in the database](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/25307768a1bd429c87f9fc214de59f68.html), [SAML or JWT with LDAP-based provisioning](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/d6253612011c436ba755dc157c692575.html)

## SAPHANA-AUTH-006 — X.509 Client Authentication Trust

Review approved client-certificate trust and mapping policy.

```text
Review existing sanitized X.509 provider and certificate collection evidence
for the approved database. Identify trusted issuers, collection purpose,
certificate validity/rotation policy, mapping rule constraints and ownership.
Review the short-lived client certificate policy and the response to compromised
identities. Correlate with AUTH-004 where authorized. Record whether direct
client certificates or provider-based mappings are used, without raw subjects.
Do not export certificates/keys, present a certificate or test logon.
```

**Notes:** Database scope. Manual-only. Distinguish client authentication certificates from server TLS certificates. Trust configuration is not evidence that every client connection is protected or uses X.509.

**References:** [X.509 certificate-based user authentication](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/2b335f7eec6a450095f110ea961d77cc.html), [Certificate management in the database](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/25307768a1bd429c87f9fc214de59f68.html)

## SAPHANA-AUTH-007 — Kerberos and SAP Ticket Trust Evidence

Review existing Kerberos, SPNEGO and SAP logon/assertion ticket configuration.

```text
Request sanitized owner evidence of the mechanisms actually used, approved
realms or ticket issuers, service identity ownership, trust relationships,
credential/key rotation and validity settings where applicable. Check the
approved database and host scope, and compare with AUTH-002 and AUTH-004.
Record exceptions, unsupported methods and whether operational evidence exists.
Do not read keytabs, obtain tickets, inspect secret files or contact a KDC.
```

**Notes:** Database / Host scope. Manual-only. SPNEGO and ticket applicability depends on the client interface and deployment; dedicated XS application security is excluded. No authentication or cross-system tests.

**References:** [Configuring user authentication and single sign-on](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/98d924f167f64b3aaa8213ac23df0b16.html), [Authentication methods](https://learning.sap.com/courses/installing-and-administering-sap-hana/describing-sap-hana-authentication-and-authorization_e8453ca8-9d08-44fc-8b81-0739cbd8dc84)

## SAPHANA-AUTH-008 — LDAP Authentication and Provider Trust Evidence

Review existing LDAP authentication configuration and directory trust.

```text
Request existing sanitized provider evidence for the approved database.
Record enabled/default provider status, TLS/LDAPS configuration and trust
collection purpose, certificate validation evidence, lookup-account ownership,
and scope of automatic user creation if enabled. Obtain directory password
and MFA policy evidence separately as applicable. Record whether LDAP is used
for authentication, authorization or both; do not infer one from the other.
Do not retrieve bind credentials, URLs containing secrets, or raw directory
mappings; do not run provider validation or query the directory.
```

**Notes:** Database scope. Manual-only. Owner evidence only if display is unsafe. LDAP role mapping and authorization reuse are reviewed under privilege/integration security. Transport configuration alone does not prove a validated live connection.

**References:** [LDAP provider configuration](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/b8406c6e363747dea9098f00648d15b5.html), [LDAP user authentication](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/868f8b988e2d42ccb89ccaf263cd9986.html)

## SAPHANA-AUTH-009 — Configured Password Hash Methods

Retrieve the stored allowlist of supported password hash methods, not password material.

```sql
SELECT
    'SAPHANA-AUTH-009' AS "CheckId",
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
  AND LOWER("SECTION") = 'authentication'
  AND LOWER("KEY") = 'password_hash_methods'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";
```

**Notes:** System / Database scope. Opt-in. Requires approval for all visible configuration layers. SAP documents PBKDF2 and legacy SHA-256 support; compare the installed revision guidance and AUTH-002. The configured allowlist is not evidence of the format of every stored verifier or client negotiation. Reconcile effective values using CFG-007 methodology; never query password hashes or credential storage.

**References:** [Server-side data encryption services](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/b30fda1483b34628802a8d62bd5d39df.html), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07), [Configuration parameter reference](https://help.sap.com/docs/SAP_HANA_PLATFORM/009e68bc5f3c440cb31823a3ec4bb95b/f1b759affa5f444992736273afb7d9fe.html)
