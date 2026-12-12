# Encryption

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Menus and parameter availability vary by release and kernel. If a display-only path is unavailable, stop and record the limitation; never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, run tests, create jobs, install reports, enable GUI scripting or change settings as part of these procedures. Normal transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary profile dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only. For ICM parameters, use SMICM profile-parameter display on releases where RZ11 does not expose the current ICM values (notably ABAP Platform 2025 vector parameters). Use only existing local display access; if it is unavailable or values are not exposed, request a sanitized existing owner extract. Never enter parameter change functions. For indexed parameters, use only indices from the approved configuration inventory; do not assume index 0 is exhaustive. Do not retain full parameter strings containing unrelated or sensitive data.

## SAPABAP-ENC-001 — SNC Data Protection Levels

Review the instance policy for SNC quality of protection.

```text
RZ11 -> display each parameter separately:
snc/enable
snc/data_protection/min
snc/data_protection/use
snc/data_protection/max
Record current values, availability and instance.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. SNC activation is also recorded in SAPABAP-AUTH-006; it is included here as context. Authentication-only, integrity and privacy are different protection levels. The minimum applies to SNC communication; use and max concern outbound SNC defaults/maximum selection, not a blanket requirement for every connection. Interpret special QoP values using installed-release documentation. Destination-specific settings and non-SNC connections require separate evidence.

**References:** [SNC profile parameters](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/e73bba71770e4c0ca5fb2a3c17e8e229/19164442c1a1c353e10000000a1550b0.html?version=7.31.25), [SNC minimum protection level](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e73bba71770e4c0ca5fb2a3c17e8e229/8bce69dfc3d84978a425d5e471b5c491.html), [Working with RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-ENC-002 — SAP GUI Encryption Enforcement

Inspect whether SAP GUI connections must use encryption rather than SNC authentication alone.

```text
RZ11 -> display each parameter separately:
snc/only_encrypted_gui
snc/accept_insecure_gui
Record current values, availability and instance.
Compare with snc/enable and the approved SNC protection-level evidence.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. The authentication exception is intentionally repeated from SAPABAP-AUTH-006 for interpretation. Encryption, SNC authentication and password logon are distinct. Do not initiate a GUI connection, change frontend settings or capture traffic.

**References:** [SNC GUI encryption enforcement](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e73bba71770e4c0ca5fb2a3c17e8e229/dcfc76d5dd204cd29969cd52ceac4d7d.html), [SNC profile parameters](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/e73bba71770e4c0ca5fb2a3c17e8e229/19164442c1a1c353e10000000a1550b0.html?version=7.31.25), [Working with RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-ENC-003 — Cryptographic Library Configuration and Version

Identify configured cryptographic providers and available version evidence.

```text
RZ11 -> display each parameter separately, where supported:
ssl/ssl_lib
snc/gssapi_lib
ssf/ssfapi_lib
Record provider/library basename, availability and instance; omit full paths.
Request existing component inventory or startup evidence identifying the
loaded cryptographic library and version for the approved instance.
Exit without changing parameters.
```

**Notes:** Manual-only. Instance scope. A configured library path does not prove which library is loaded or its patch level. Owner evidence must identify the component and observation time; do not execute sapgenpse, OS commands, traces or library tests. Assess support and patch status in Patch and Security Note Management.

**References:** [SSL profile parameters](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/e73bba71770e4c0ca5fb2a3c17e8e229/4923691cbf5a1902e10000000a42189c.html), [SNC profile parameters](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/e73bba71770e4c0ca5fb2a3c17e8e229/19164442c1a1c353e10000000a1550b0.html?version=7.31.25)

## SAPABAP-ENC-004 — TLS Protocol and Cipher Configuration

Inspect inbound and outbound TLS policy and known server-specific overrides.

```text
RZ11 -> Display (or SMICM -> profile parameter display, as supported):
ssl/ciphersuites
ssl/client_ciphersuites
For each approved configured HTTPS listener, inspect its associated
icm/server_port_<xx> SSLCONFIG selection and icm/ssl_config_<xx> CIPHERS field
using the approved index mapping and display-only parameter view.
Record configured values, direction, overrides, instance and availability.
Use installed CommonCryptoLib/kernel documentation to interpret the settings.
```

**Notes:** Manual-only. Instance scope. Inbound and outbound cipher policies may differ; per-listener settings can override global values. Interpret numeric flags, aliases and protocol support against the installed library, not generic OpenSSL syntax. Record undecoded values as partial if necessary. No TLS handshake, scan or connection test; configuration is not negotiated-session evidence.

**References:** [SSL profile parameters](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/e73bba71770e4c0ca5fb2a3c17e8e229/4923691cbf5a1902e10000000a42189c.html), [SMICM profile parameter UI](https://help.sap.com/docs/ABAP_PLATFORM/66906ae3920c4fc684cf588290fb9267/585f7a900cf5434b8af4936ff1e1d338.html?version=100), [ABAP Platform 2025 parameter changes](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/5ccabdb46ed34aeba508182724c1d248.html), [ICM server port parameters](https://help.sap.com/docs/SAP_NETWEAVER_740/683d6a1797a34730a6e005d1e8de6f22/c0fb25665548424b824cdf6efcfcca30.html)

## SAPABAP-ENC-005 — HTTPS Client Certificate Verification

Review TLS client certificate request and verification settings for approved HTTPS listeners.

```text
RZ11 -> icm/HTTPS/verify_client -> Display (or SMICM parameter display).
Using the approved HTTPS listener inventory, inspect only VCLIENT and
SSLCONFIG fields of icm/server_port_<xx> and VCLIENT of any associated
icm/ssl_config_<xx> in display mode, as supported.
Record global setting, per-listener overrides and availability.
Resolve precedence using installed-release documentation.
```

**Notes:** Manual-only. Instance scope. Distinguish no request, optional certificate and required certificate according to applicable parameter semantics. TLS client verification is not application-level identity mapping or authorization. Correlate with SAPABAP-AUTH-008 where relevant. Do not present certificates or test logons.

**References:** [HTTPS client certificate verification](https://help.sap.com/saphelp_em700_ehp01/helpdata/en/48/3e87afca6b72d0e10000000a42189c/content.htm?no_cache=true), [SSL profile parameters](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/e73bba71770e4c0ca5fb2a3c17e8e229/4923691cbf5a1902e10000000a42189c.html), [ICM server port parameters](https://help.sap.com/docs/SAP_NETWEAVER_740/683d6a1797a34730a6e005d1e8de6f22/c0fb25665548424b824cdf6efcfcca30.html), [ABAP Platform 2025 parameter changes](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/5ccabdb46ed34aeba508182724c1d248.html)

## SAPABAP-ENC-006 — SSL Server PSE and Certificate Validity

Review metadata for approved server personal security environments (PSEs) and their own certificates.

```text
STRUST -> verify Display mode before selecting the approved SSL server PSE.
Select the relevant instance-specific entry if shown and within scope.
Display the own certificate details, not the private key or PSE contents.
Record PSE category, availability, validity dates and public-key/signature
algorithm metadata where shown, plus distribution status if available.
Correlate with existing approved listener-to-PSE mapping evidence.
```

**Notes:** Manual-only. System / Instance scope. STRUST can show PSEs for other instances; use sanitized owner evidence if visibility exceeds scope. Do not retain certificate subjects, serial numbers, full certificates, private keys or PINs. Stored certificate validity is not proof of active deployment, trust-chain validation or hostname matching. Never distribute, renew, export or import a PSE.

**References:** [SSL server PSEs](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e73bba71770e4c0ca5fb2a3c17e8e229/492371abbf5a1902e10000000a42189c.html), [Trust Manager](https://help.sap.com/SAPHELP_SCM700_EHP02/helpdata/EN/4c/5b218c980a7514e10000000a42189b/content.htm?no_cache=true), [SSL profile parameters](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/e73bba71770e4c0ca5fb2a3c17e8e229/4923691cbf5a1902e10000000a42189c.html)

## SAPABAP-ENC-007 — SSL Client PSE and Trust Store Metadata

Inspect approved outbound SSL client PSE categories and certificate trust metadata.

```text
STRUST -> verify Display mode -> select only the approved SSL client PSE.
Record PSE category (standard, anonymous or approved individual identity),
certificate list count and own-certificate presence/validity where applicable.
For a bounded owner-approved subset, display certificate validity and
algorithm metadata only; record counts or summarized observations.
Request existing evidence of intended destination-to-PSE mapping if needed.
```

**Notes:** Manual-only. System / Connection scope. An anonymous client PSE need not carry an own client identity. A stored certificate list does not prove path validation, hostname verification, revocation checking or use by a particular destination. Do not export certificates, enumerate all identities, edit trust or contact remote services. Destination-specific review belongs to RFC and Integration Security.

**References:** [Trust Manager](https://help.sap.com/SAPHELP_SCM700_EHP02/helpdata/EN/4c/5b218c980a7514e10000000a42189b/content.htm?no_cache=true), [SSL profile parameters](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/e73bba71770e4c0ca5fb2a3c17e8e229/4923691cbf5a1902e10000000a42189c.html)

## SAPABAP-ENC-008 — Secure Storage and Key Management Evidence

Review protection of AS ABAP secure storage without accessing stored secrets.

```text
Request existing sanitized evidence from the ABAP secure-storage owner for:
  database-based secure storage and file-system secure storage (SSFS),
  where used; individual key configuration and key lifecycle,
  file access restrictions, key/data separation and protected recovery.
Record applicable storage types, control state, evidence date and owner role.
Record unavailable or unsupported fields explicitly.
```

**Notes:** Manual-only. System scope. This is owner-evidence-only; do not open credential tables, secure-store entries, data/key files or key administration tools. Do not retrieve values, run rsecssfx, rotate keys or perform recovery. Secure storage protects selected application secrets, not all business data or backups.

**References:** [Data storage security](https://help.sap.com/docs/ABAP_PLATFORM_NEW/621bb4e3951b4a8ca633ca7ed1c0aba2/1792a7ee81e1449d9652a9c53e6c8ab5.html), [Secure storage in the file system (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/683d6a1797a34730a6e005d1e8de6f22/a082dd0abbde4696b98a8be133b27f3b.html?locale=en-US&state=PRODUCTION&version=7.52.10)

## SAPABAP-ENC-009 — Reverse Proxy and Web Dispatcher TLS Path Evidence

Review encryption and peer verification across each approved HTTP(S) communication segment.

```text
Request existing approved sanitized proxy/Web Dispatcher and AS ABAP evidence.
For each approved path, record TLS termination, pass-through or re-encryption,
front-end and back-end protocol policy, peer verification and documented exceptions.
For SAP Web Dispatcher, include applicable wdisp/ssl_encrypt and per-system
SSL_ENCRYPT override and certificate hostname-verification policy if supported.
Record the source and date of each segment's evidence; mark missing segments.
```

**Notes:** Manual-only. Connection scope; separate authorization is required for infrastructure outside AS ABAP. HTTPS at the edge does not establish encryption to the back end. Re-encryption is not the same as TLS pass-through, and encryption without peer verification does not establish peer identity. Do not contact proxies, fetch URLs or create new connections.

**References:** [Web Dispatcher SSL profile parameters](https://help.sap.com/docs/ABAP_PLATFORM_NEW/683d6a1797a34730a6e005d1e8de6f22/493e9e2382a33e90e10000000a42189c.html), [Web Dispatcher back-end configuration](https://help.sap.com/docs/SAP_NETWEAVER_740/683d6a1797a34730a6e005d1e8de6f22/04c5c0060f54456585952fd41db449ac.html)

## SAPABAP-ENC-010 — Database Communication and Data-at-Rest Encryption Evidence

Review the ABAP-to-database encryption boundary and applicable storage protection.

```text
Request existing sanitized evidence for the approved AS ABAP system from
application, database and storage owners as applicable.
Record database connection encryption and peer verification policy,
coverage of approved primary and secondary connections if separately scoped,
and documented data, log and backup encryption coverage with key ownership.
Record evidence date, applicable components and unverified boundaries.
```

**Notes:** Manual-only. System / Connection scope. Owner-evidence-only. Database technology, driver and deployment determine implementation. Do not open DBCO/DBACOCKPIT connections, query database catalogs, inspect connection secrets or execute backup/restore. Detailed database configuration review belongs to its own platform; disk, database and backup encryption are separate controls.

**References:** [Network security for AS ABAP (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/d0739d980ecf42ae9f3b4c19e21a4b6e/7dd560501c2ff015e10000000a44176d.html), [Data storage security](https://help.sap.com/docs/ABAP_PLATFORM_NEW/621bb4e3951b4a8ca633ca7ed1c0aba2/1792a7ee81e1449d9652a9c53e6c8ab5.html)
