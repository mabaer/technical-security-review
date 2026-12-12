# RFC and Integration Security

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Landscape scope requires separate authorization. Menus and parameter availability vary by release and kernel. If a safe local display-only path is unavailable, stop and request existing sanitized owner evidence. Never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, initiate RFC calls, run tests, create jobs, install reports, enable GUI scripting or change settings. Normal local transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary configuration dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only. Inspect only already configured local destinations and approved interfaces. No connection tests, remote logon, callback execution, trust maintenance, ACL reloads or scenario initialization.

## SAPABAP-INT-001 — RFC Destination Inventory

Review locally configured integration destinations and their approved purpose.

```text
SM59 -> expand only approved destination categories and use display mode.
Record destination alias/category, connection type, approved target zone,
owner/purpose and target client category where known.
Compare with the approved integration inventory; record unmatched entries.
If the view exposes out-of-scope destinations, use a sanitized owner extract.
```

**Notes:** Manual-only. System / Connection scope. Destination definitions can be cross-client; a configured destination does not prove availability or use. Do not retain host names, full URLs, program IDs or connection strings. Do not use Connection Test, Authorization Test, Remote Logon or Unicode Test.

**References:** [Displaying RFC destinations](https://help.sap.com/docs/ABAP_PLATFORM_NEW/753088fc00704d0a80e7fbd6803c8adb/4889632084b84e6fe10000000a421937.html)

## SAPABAP-INT-002 — RFC Destination Authentication Policy

Inspect authentication modes and configured account purpose for selected destinations.

```text
SM59 -> approved destination -> Display -> Logon & Security, if safe.
Record applicable mode (current user, fixed technical identity, trusted RFC,
certificate or other supported mode), target client category and identity
ownership/rotation evidence from the owner. For HTTP destinations record
only the authentication method and whether credentials are configured,
if already visible without exposing them.
If sensitive fields cannot be avoided, request existing sanitized evidence.
```

**Notes:** Manual-only. Connection scope. Do not reveal, copy or validate stored credentials; do not collect user names unless necessary and approved. A configured mode is not proof of target-side authorization. Logical destinations may refer to another destination; resolve only from approved existing local metadata. CTS-specific accounts are covered in Transport Management.

**References:** [Displaying RFC destinations](https://help.sap.com/docs/ABAP_PLATFORM_NEW/753088fc00704d0a80e7fbd6803c8adb/4889632084b84e6fe10000000a421937.html), [RFC logon and security settings](https://help.sap.com/docs/ABAP_PLATFORM_2021/753088fc00704d0a80e7fbd6803c8adb/488c727789603987e10000000a421937.html)

## SAPABAP-INT-003 — RFC Destination Transport Protection

Inspect selected destination-specific SNC and HTTPS settings.

```text
SM59 -> approved destination -> Display -> Logon & Security.
For supported RFC connection types record SNC active/inactive and QoP
category, including whether the default is selected.
For applicable HTTP destinations record SSL setting and selected client
PSE category from the supported display fields.
Request existing owner evidence for resolved defaults and peer-side policy.
```

**Notes:** Manual-only. Connection scope. SNC authentication alone does not establish encryption; compare QoP and applicable defaults with SAPABAP-ENC-001. HTTPS configuration is not proof of verified peer identity or runtime negotiation; correlate SAPABAP-ENC-005. Do not open remote connections, collect SNC names or export PSEs.

**References:** [RFC logon and security settings](https://help.sap.com/docs/ABAP_PLATFORM_2021/753088fc00704d0a80e7fbd6803c8adb/488c727789603987e10000000a421937.html), [RFC destination SNC options](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e73bba71770e4c0ca5fb2a3c17e8e229/57898009a859493a8bce56caaf0f8e13.html)

## SAPABAP-INT-004 — Trusted RFC Relationship Inventory

Review trust direction and scope without invoking trusted logon.

```text
SMT1 -> existing trust list in display mode (only if confirmed local).
Record which approved systems the current system trusts and, where a local
list is available, which systems trust it. Record direction, intended client
boundary, purpose and approval status using aliases.
Use existing owner evidence for the reverse relationship or any view
that would contact another system; do not navigate to the remote system.
```

**Notes:** Manual-only. System / Connection scope. An incoming trusted call is accepted by the trusting (called) system subject to its checks. Relationship metadata alone does not establish permitted users, effective authorization or runtime availability. No creation, maintenance, remote logon or trust validation.

**References:** [SAP trust relationships](https://help.sap.com/docs/ABAP_PLATFORM_NEW/753088fc00704d0a80e7fbd6803c8adb/489bdd740c1c73e7e10000000a42189b.html), [RFC authorizations](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c495ada972d045b2be2869f5573af8e7/488de31b81cd0e27e10000000a421937.html)

## SAPABAP-INT-005 — RFC Authorization Check Configuration

Review the effective instance setting for RFC authorization checks.

```text
RZ11 -> auth/rfc_authority_check -> Display.
Record the current value and installed-release/kernel parameter documentation.
Record any documented exclusions or special cases relevant to the approved
interfaces; obtain existing evidence for other instances if authorized.
```

**Notes:** Manual-only. Instance scope. Do not apply a legacy value interpretation to every kernel; a parameter setting alone does not prove all remote function calls are authorized. Application checks and trust-specific checks are separate. No RFC invocation or authorization trace.

**References:** [Checking RFC authorizations](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_FOR_SOH_740/753088fc00704d0a80e7fbd6803c8adb/48996462ec0973e9e10000000a42189b.html?version=7.40.27), [Working with RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-INT-006 — RFC Execution and Administration Authorizations

Review assigned permissions for remote function access and destination administration.

```text
SUIM -> Roles -> By Authorization Values (release-specific report).
Restrict to approved role/user population and inspect S_RFC and S_RFC_ADM
separately. For S_RFC record ACTVT, RFC_TYPE and RFC_NAME scope category;
for S_RFC_ADM record activity and configured destination/type scope using
installed object documentation. Review selected roles in PFCG display.
Record wildcard/broad grants and assignment validity, not complete role dumps.
```

**Notes:** Manual-only. Client scope. Function-group and function-module grants differ. An assigned role is not proof of effective access; refer to SAPABAP-PRV-011. If SUIM cannot constrain the result, request existing sanitized owner evidence. No function execution or destination administration.

**References:** [RFC authorizations](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c495ada972d045b2be2869f5573af8e7/488de31b81cd0e27e10000000a421937.html), [Checking RFC authorizations](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_FOR_SOH_740/753088fc00704d0a80e7fbd6803c8adb/48996462ec0973e9e10000000a42189b.html?version=7.40.27)

## SAPABAP-INT-007 — Trusted RFC Authorization Restrictions

Inspect authorization values permitting trusted RFC access and administration.

```text
SUIM -> Roles -> By Authorization Values, restricted to approved roles.
Inspect S_RFCACL and S_RFC_TT separately in display-only results/PFCG.
For S_RFCACL record calling system/client/user scope categories,
same-user restriction and transaction restriction where applicable.
For S_RFC_TT record granted activities using installed object documentation.
Record assigned role validity and approved trust purpose.
```

**Notes:** Manual-only. Client scope, on the relevant local system. S_RFCACL is evaluated on the called system; do not infer its values from the calling destination. Transaction restrictions depend on the trust configuration and release. No identity assumption, trusted logon or wildcard tests.

**References:** [RFC authorizations](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c495ada972d045b2be2869f5573af8e7/488de31b81cd0e27e10000000a421937.html), [SAP trust relationships](https://help.sap.com/docs/ABAP_PLATFORM_NEW/753088fc00704d0a80e7fbd6803c8adb/489bdd740c1c73e7e10000000a42189b.html)

## SAPABAP-INT-008 — RFC Callback Security Policy

Review instance callback enforcement and destination-specific allowlist status.

```text
RZ11 -> rfc/callback_security_method -> Display.
Record effective value and installed-release interpretation.
SM59 -> approved destination -> Display -> Logon & Security, where supported.
Record callback allowlist activation and summarized coverage for the approved
interface; use existing owner evidence if safe display is unavailable.
```

**Notes:** Manual-only. Instance / Connection scope. Interpret allowlist enforcement jointly with the parameter and destination setting; an inactive or empty list has release/mode-specific implications. Do not generate callback allowlists, enable simulation, execute callbacks or record complete function-pair lists.

**References:** [RFC logon and security settings](https://help.sap.com/docs/ABAP_PLATFORM_2021/753088fc00704d0a80e7fbd6803c8adb/488c727789603987e10000000a421937.html), [Working with RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-INT-009 — Gateway ACL Configuration and Fallback Policy

Review configured access-control file references and fallback behavior.

```text
RZ11 -> display each applicable parameter separately:
gw/acl_mode
gw/sec_info
gw/reg_info
gw/prxy_info (where supported)
Record effective mode and reference presence/category, not raw paths.
Compare with the installed-release gateway parameter descriptions.
```

**Notes:** Manual-only. Instance scope. gw/acl_mode concerns fallback when relevant ACL files are unavailable; a configured path is not evidence that a file is loaded or restrictive. Standalone gateways require existing owner evidence, not a connection. Do not read arbitrary files or change parameters.

**References:** [RFC gateway security parameters](https://help.sap.com/docs/ABAP_PLATFORM_NEW/621bb4e3951b4a8ca633ca7ed1c0aba2/48ad5b358bc96744e10000000a421937.html), [RFC gateway security files](https://help.sap.com/docs/ABAP_PLATFORM_NEW/621bb4e3951b4a8ca633ca7ed1c0aba2/e216d0427a2440fc8bfc25e786b8e11c.html), [Working with RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-INT-010 — Gateway ACL Rule Coverage

Inspect loaded gateway restrictions on external programs and registrations.

```text
SMGW -> Goto -> Expert Functions -> External Security ->
ACL display (Sec/reg/prxyinfo ACL or release-equivalent).
Use only a confirmed display-only view of the current gateway's ACL monitor.
Record secinfo external-start, reginfo registration/access/cancellation,
and applicable prxyinfo proxy rule coverage by approved source and purpose.
Record broad rule categories, rule ordering/default behavior and whether
fallback rather than file rules is shown. Request owner evidence if needed.
```

**Notes:** Manual-only. Instance scope. Do not enter an editable ACL view, reread/reload files (local or global), check syntax via reload, start programs or cancel registrations. The monitor representation and runtime enforcement are distinct; record partial evidence if loaded state is uncertain. No raw ACL export, hosts or program identifiers.

**References:** [Gateway ACL display](https://help.sap.com/docs/ABAP_PLATFORM_NEW/fbaae893ab3c486fb58bc18cfc01a543/8483f6fa13ca45d9b084be4084bc1d5f.html), [RFC gateway security files](https://help.sap.com/docs/ABAP_PLATFORM_NEW/621bb4e3951b4a8ca633ca7ed1c0aba2/e216d0427a2440fc8bfc25e786b8e11c.html), [RFC gateway security parameters](https://help.sap.com/docs/ABAP_PLATFORM_NEW/621bb4e3951b4a8ca633ca7ed1c0aba2/48ad5b358bc96744e10000000a421937.html)

## SAPABAP-INT-011 — Gateway Security Logging

Review configured gateway security event coverage and retention evidence.

```text
RZ11 -> gw/logging -> Display, where supported.
Alternatively use the current local SMGW logging display if read-only.
Record enabled action categories, rotation/size/file-count settings and
whether the security category is included; omit file names and paths.
Request existing sanitized retention and monitoring evidence from the owner.
```

**Notes:** Manual-only. Instance scope. Configuration does not establish actual log delivery or retained event coverage. Do not activate logging, change trace level, export gateway logs or generate events. Correlate central monitoring with SAPABAP-LOG-012.

**References:** [RFC gateway logging](https://help.sap.com/docs/ABAP_PLATFORM_NEW/621bb4e3951b4a8ca633ca7ed1c0aba2/48b2a710ca1c3079e10000000a42189b.html), [RFC gateway security parameters](https://help.sap.com/docs/ABAP_PLATFORM_NEW/621bb4e3951b4a8ca633ca7ed1c0aba2/48ad5b358bc96744e10000000a421937.html)

## SAPABAP-INT-012 — UCON RFC Basic Scenario Enforcement

Review existing Unified Connectivity restrictions for remote-enabled function modules.

```text
Request existing sanitized UCONCOCKPIT / RFC Basic (UCONPHTL) display evidence,
or use a confirmed local display-only view of an already initialized scenario.
Record scenario applicability, logging/evaluation/productive phase coverage,
communication assembly assignment coverage and documented exceptions.
Record effective runtime activation evidence if available.
```

**Notes:** Manual-only. System scope. Logging or evaluation alone is not enforcement; productive phase evidence and applicable communication assembly policy must be interpreted together. Do not initialize the scenario, schedule collection, switch phases, change assemblies or use Role Builder to generate roles. No complete function inventory.

**References:** [RFC Basic scenario phases](https://help.sap.com/docs/ABAP_PLATFORM_NEW/1ca554ffe75a4d44a7bb882b5454236f/f291605ee68b4d78961095dc0a53e75c.html), [Using the UCON Cockpit](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_FOR_SOH_740/1ca554ffe75a4d44a7bb882b5454236f/4c8537483cae4a0ea4bfde6197b73118.html)

## SAPABAP-INT-013 — Inbound HTTP Integration Authentication

Review authentication policy for selected approved ICF integration endpoints.

```text
SICF -> restrict to approved service paths -> display selected service only.
Record configured logon procedure, applicable method categories/order,
use of all logon procedures where shown, and inherited settings where known.
For service-stored identities, request owner evidence of account purpose,
credential configuration status and authorization scope without secrets.
Use sanitized owner evidence if the Logon Data view is not safe to inspect.
```

**Notes:** Manual-only. System / Connection scope. Applies to approved HTTP integration services only; service activation and TLS requirements belong to SAPABAP-NET-004/005. Configured logon methods do not prove anonymous access or effective application authorization. Do not invoke the service, inspect stored credentials or change logon data.

**References:** [ICF logon using service data](https://help.sap.com/docs/ABAP_PLATFORM_NEW/753088fc00704d0a80e7fbd6803c8adb/48c7c22cda5e31ebe10000000a42189b.html), [ICF logon procedure logic](https://help.sap.com/docs/SUPPORT_CONTENT/abapconn/3354079494.html?version=1.0)
