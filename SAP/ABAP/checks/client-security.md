# Client Security

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Menus and parameter availability vary by release and kernel. If a display-only path is unavailable, stop and record the limitation; never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, run tests, create jobs, install reports, enable GUI scripting or change settings as part of these procedures. Normal transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary profile dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only. SCC4 client directory metadata is cross-client; even reviewing the current client through SCC4 requires explicitly authorized system-level visibility. Use display-only access and record only approved client records. If opening a screen would expose out-of-scope clients, use an existing sanitized owner extract. Never execute client copy, comparison, deletion, export, import, lock reset or test tools.

## SAPABAP-DAT-001 — Client Inventory and Role

Review the approved client inventory and declared client purpose.

```text
SCC4 -> Display View "Clients": Overview (display mode only).
Record approved client IDs and configured client roles.
Compare against the existing approved client inventory and intended use.
Record missing or unexpected entries only within the approved population.
```

**Notes:** Manual-only. System scope. The client role is configuration metadata, not proof of isolation or the system landscape role. Do not retain client descriptions unless needed. A client-scoped review alone does not authorize SCC4.

**References:** [Defining client administration](https://help.sap.com/docs/ABAP_PLATFORM_NEW/07983b89456f4bc7b83c1f521e89dd88/4a547e836a8a1cd4e10000000a421937.html), [Multiclient administration (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/27812d1fd8db4cdf98b4f25994e717ea/4ec36952d8f9657fe10000000a42189b.html)

## SAPABAP-DAT-002 — Client-Specific Change and Transport Policy

Inspect the settings governing changes to client-specific Customizing.

```text
SCC4 -> display the approved client details.
Record the selected setting under Changes and Transports for Client-Specific Objects.
Compare with the documented intended client role and change process.
Exit without selecting Display/Change or saving.
```

**Notes:** Manual-only. System scope; client-specific setting. Distinguish change prohibition, automatic recording and other available recording/transport modes using installed documentation. This is not a blanket prohibition on business data updates or all application changes.

**References:** [Defining client administration](https://help.sap.com/docs/ABAP_PLATFORM_NEW/07983b89456f4bc7b83c1f521e89dd88/4a547e836a8a1cd4e10000000a421937.html), [Multiclient administration (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/27812d1fd8db4cdf98b4f25994e717ea/4ec36952d8f9657fe10000000a42189b.html)

## SAPABAP-DAT-003 — Cross-Client Object Change Policy

Inspect the client setting governing changes to repository and cross-client Customizing objects.

```text
SCC4 -> display the approved client details.
Record the selected Cross-Client Object Changes setting.
Compare with existing global changeability evidence (SAPABAP-CFG-008)
and documented intended client role; do not enter SE06 change mode.
```

**Notes:** Manual-only. System scope; client-specific setting with cross-client implications. Global system changeability, component/namespace policy and authorizations are separate layers. Do not exercise any change path.

**References:** [Defining client administration](https://help.sap.com/docs/ABAP_PLATFORM_NEW/07983b89456f4bc7b83c1f521e89dd88/4a547e836a8a1cd4e10000000a421937.html), [System and client changeability](https://help.sap.com/docs/SUPPORT_CONTENT/abap/3353523685.html), [Multiclient administration (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/27812d1fd8db4cdf98b4f25994e717ea/4ec36952d8f9657fe10000000a42189b.html)

## SAPABAP-DAT-004 — Client Copy and Comparison Protection

Review the configured client protection level for copy and comparison tooling.

```text
SCC4 -> display the approved client details.
Record the Client Copy and Comparison Tool Protection level and displayed meaning.
Compare with the approved client role and copy policy.
Do not launch a copy, comparison or copy simulation.
```

**Notes:** Manual-only. System scope. Interpret the level with release-specific documentation and applicable source/target direction. It is not a universal cross-client access restriction or a substitute for user authorizations.

**References:** [Defining client administration](https://help.sap.com/docs/ABAP_PLATFORM_NEW/07983b89456f4bc7b83c1f521e89dd88/4a547e836a8a1cd4e10000000a421937.html), [Multiclient administration (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/27812d1fd8db4cdf98b4f25994e717ea/4ec36952d8f9657fe10000000a42189b.html)

## SAPABAP-DAT-005 — CATT and eCATT Execution Restrictions

Review client-specific restrictions for automated SAP test tooling.

```text
SCC4 -> display the approved client details.
Record the selected CATT/eCATT restriction and displayed description, if present.
Compare with the approved client purpose and test automation policy.
Do not launch CATT, SECATT or any test procedure.
```

**Notes:** Manual-only. System scope. Available options and enforcement depend on release and tool. The setting is not a general restriction on every automation or remote execution mechanism.

**References:** [Defining client administration](https://help.sap.com/docs/ABAP_PLATFORM_NEW/07983b89456f4bc7b83c1f521e89dd88/4a547e836a8a1cd4e10000000a421937.html)

## SAPABAP-DAT-006 — Client Copy History Evidence

Review an existing, approved client copy record and its reported outcome.

```text
Request an existing sanitized SCC3 copy-log summary for an approved copy operation.
Record source/target context (pseudonymized), operation type, copy profile,
start/end time, status and approved change reference if available.
Compare with the authorized refresh/copy record; note any reported failures.
Do not open raw file logs or execute SCC3 administrative actions.
```

**Notes:** Manual-only. System scope; landscape scope if the copy crosses systems, separately authorized. Owner evidence only: SCC3 can expose other clients and includes lock-reset functions. Existing logs may be incomplete or absent due to retention. No copy or refresh is initiated.

**References:** [Client copier (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/318b5415de53444aacfc267dc60bd5b4/4d7ce15219a00f88e10000000a42189b.html), [Client copy error handling and SCC3](https://help.sap.com/docs/ABAP_PLATFORM_2021/4a368c163b08418890a406d413933ba7/4d8066dc095114afe10000000a42189c.html), [Client copy changes in ABAP Platform 2023](https://help.sap.com/docs/PRODUCTS/66906ae3920c4fc684cf588290fb9267/2a6ac26c17094324916e133bccfe0aef.html)

## SAPABAP-DAT-007 — Client Refresh and Isolation Governance Evidence

Review existing safeguards for approved client refreshes and cross-client access.

```text
Obtain existing approved client refresh procedures and evidence for a selected operation.
Record source/target classification, approval, copy profile, post-copy access review,
masking or data minimization requirements and existing completion evidence.
Obtain existing authorization-review evidence for client copy/comparison operators.
Record coverage and exceptions without retaining business records or user lists.
```

**Notes:** Manual-only. System scope; landscape scope only where separately authorized. Owner evidence only. Refer generic table maintenance authorization metadata to SAPABAP-PRV-007. Copy protection, operator authorization and actual data handling are separate controls. Do not verify masking by reading copied business data or run cross-client access tests.

**References:** [Multiclient administration (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/27812d1fd8db4cdf98b4f25994e717ea/4ec36952d8f9657fe10000000a42189b.html), [Client copier (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/318b5415de53444aacfc267dc60bd5b4/4d7ce15219a00f88e10000000a42189b.html), [Client copy authorizations](https://help.sap.com/docs/ABAP_PLATFORM_NEW/b5670aaaa2364a29935f40b16499972d/4d806528095114afe10000000a42189c.html)
