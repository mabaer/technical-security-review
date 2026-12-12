# Transport Management

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Landscape scope requires separate authorization. Menus and parameter availability vary by release and kernel. If a safe local display-only path is unavailable, stop and request existing sanitized owner evidence. Never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, initiate RFC calls, run tests, create jobs, install reports, enable GUI scripting or change settings. Normal local transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary configuration dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only. This module uses the supply-chain and component integrity domain for transport controls. STMS may initiate inter-system communication or invoke transport tools even for some display operations. Prefer existing sanitized owner evidence unless the selected view is confirmed local and display-only. Do not refresh queues, check transport routes, release/import requests, approve changes, distribute configuration or execute transport tools.

## SAPABAP-SUP-001 — Transport Domain Configuration

Review membership and administrative ownership of the transport domain.

```text
Request existing sanitized STMS -> Overview -> Systems / domain configuration
display evidence from the approved TMS owner. Use a confirmed local-only
display of cached configuration only if it cannot initiate remote calls.
Record approved domain/controller/backup-controller roles, membership and
transport group categories, configuration consistency status if already known,
and owner-approved exceptions.
```

**Notes:** Manual-only. Landscape scope. A local configuration copy does not establish agreement across systems. Do not log on to client 000, contact the controller, distribute configuration, check connections or synchronize systems. Use owner evidence rather than STMS if local-only behavior is uncertain.

**References:** [Displaying transport domain configuration](https://help.sap.com/docs/latest/4a368c163b08418890a406d413933ba7/44b4a1507acc11d1899e0000e829fbbd.html), [Transport Management System](https://help.sap.com/docs/ABAP_PLATFORM_NEW/4a368c163b08418890a406d413933ba7/0988f339db9911d2b41a00609419f767.html)

## SAPABAP-SUP-002 — Transport Routes and Target Boundaries

Review configured development, quality and production transport paths.

```text
Request existing sanitized STMS -> Overview -> Transport Routes display evidence.
Record approved source and target role categories, consolidation/delivery
routes, transport layers and client-specific routing where applicable.
Compare with the approved release path and record direct or exceptional routes.
```

**Notes:** Manual-only. Landscape scope. Route definitions are not evidence of actual transport imports, approval enforcement or target client protection. Do not enter route editor/change mode, distribute routes or navigate to another system. Review SCC4 and SE06 separately in SAPABAP-DAT-002/003 and SAPABAP-CFG-008.

**References:** [Transport route display](https://help.sap.com/docs/LATEST/4a368c163b08418890a406d413933ba7/44b4a2a27acc11d1899e0000e829fbbd.html), [Transport Management System](https://help.sap.com/docs/ABAP_PLATFORM_NEW/4a368c163b08418890a406d413933ba7/0988f339db9911d2b41a00609419f767.html)

## SAPABAP-SUP-003 — Transport QA Approval Policy

Review configured approval requirements and release governance.

```text
Request existing sanitized STMS domain QA Approval Process and transport
route/QA system configuration display evidence.
Record approval procedure applicability, configured approval steps, required
approver role categories and scope of target systems/clients.
Compare with existing change-management policy and documented exceptions.
```

**Notes:** Manual-only. Landscape scope. TMS QA configuration is distinct from an external approval workflow. Record alternative workflow evidence if used. Do not execute approval worklists, approve/reject requests or change QA configuration. Configured steps do not prove approvals occurred.

**References:** [Displaying transport domain configuration](https://help.sap.com/docs/latest/4a368c163b08418890a406d413933ba7/44b4a1507acc11d1899e0000e829fbbd.html), [QA system and approval procedure](https://help.sap.com/docs/ABAP_PLATFORM_NEW/4a368c163b08418890a406d413933ba7/9ca544ccc57111d2b438006094b9ea64.html?locale=en-US)

## SAPABAP-SUP-004 — Transport Administration and Import Authorizations

Review assigned permissions for transport creation, release, approval and import.

```text
SUIM -> Roles -> By Authorization Values, restricted to approved roles.
Inspect S_TRANSPRT and S_CTS_ADMI separately; review matching roles in PFCG display.
Record ACTVT and transport-type scope for S_TRANSPRT and CTS_ADMFCT
categories for S_CTS_ADMI, using installed-release object documentation.
Review applicable additional CTS authorization objects and role assignments
from existing owner evidence; record development/approval/import role overlap.
```

**Notes:** Manual-only. Client scope. Object coverage varies by CTS version and workflow. Assigned authorizations are not proof of effective access or segregation of duties; correlate SAPABAP-PRV-011. No release, import, approval, role changes or transport authorization testing.

**References:** [CTS roles and authorizations](https://help.sap.com/docs/ABAP_PLATFORM_NEW/621bb4e3951b4a8ca633ca7ed1c0aba2/3145ef39521e3314e10000000a11402f.html), [CTS authorization objects](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/4a368c163b08418890a406d413933ba7/520e5ed7c03311d2851c0000e8a57770.html)

## SAPABAP-SUP-005 — TMS Technical Accounts and Communication Destinations

Review transport-specific service identity permissions and RFC trust boundaries.

```text
For already authorized local client/destinations only:
SU01 -> Display approved TMSADM and applicable TMSADM_WF accounts.
Record user type, assigned role/profile categories and approved purpose;
compare with installed-release SAP baseline and approved extensions.
SM59 -> Display approved TMS-related destinations (safe metadata only).
Record authentication category, target role/client and SNC/SSL category.
Request existing owner evidence for other clients/systems and TMS Trusted
Services activation, credential rotation and documented exceptions.
```

**Notes:** Manual-only. Client / Connection scope; broader domain review requires Landscape authorization. Do not switch to client 000, reveal stored credentials, inspect secure storage contents, run connection tests or reset TMS passwords. General account status is covered in SAPABAP-ACC-006; this check focuses on CTS-specific privileges and communication.

**References:** [CTS user administration and authentication](https://help.sap.com/docs/ABAP_PLATFORM/864321b9b3dd487d94c70f6a007b0397/de6b0d99f34d11d3a6510000e835363f.html?version=1709.013), [CTS communication destinations](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_FOR_SOH_740/864321b9b3dd487d94c70f6a007b0397/bad2bf22f6b74905aa29dbdee3cd8da6.html?version=7.40.27), [TMS Trusted Services (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/864321b9b3dd487d94c70f6a007b0397/4246b3fe886e11d3b48100609419f767.html?locale=en-US&state=PRODUCTION&version=7.52.8)

## SAPABAP-SUP-006 — Critical Transport Object Policy

Review configured critical-object identification rules.

```text
Request existing sanitized STMS critical transport objects display evidence
(STMS_TCRI or equivalent) from the approved domain owner.
Record whether critical-object definitions exist, covered object categories,
review/approval ownership and documented exceptions.
Compare with the approved list of security-sensitive change categories.
```

**Notes:** Manual-only. Landscape scope. Critical-object definitions assist review but do not by themselves prove import blocking or complete coverage. Do not create or change definitions, execute critical-object checks against requests or export full object lists.

**References:** [Critical transport objects (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/4a368c163b08418890a406d413933ba7/60e3fd03e36811d184810000e8a57770.html), [Transport Management System](https://help.sap.com/docs/ABAP_PLATFORM_NEW/4a368c163b08418890a406d413933ba7/0988f339db9911d2b41a00609419f767.html)

## SAPABAP-SUP-007 — Transport Import History and Approval Evidence

Review existing evidence for a bounded sample of imported requests.

```text
Request an existing sanitized STMS import history and associated approval
records for one approved target and a defined time interval/sample limit.
Record pseudonymous request references, target role/client where available,
import date, maximum return code, approval-before-import status and
exception/reimport handling evidence.
Record any missing records, mismatched references or evidence coverage gaps.
```

**Notes:** Manual-only. System / Landscape scope as applicable. Import history and return codes alone do not prove approvals, completeness or integrity. Owner evidence only: even queue/history display may trigger RFC or transport tool activity. No refresh, import, import simulation, request release, object/source export or raw log collection.

**References:** [Using import history](https://help.sap.com/docs/ABAP_PLATFORM_NEW/4a368c163b08418890a406d413933ba7/85b8e942db8911d2b449006094b9ea64.html?locale=en-US), [QA system and approval procedure](https://help.sap.com/docs/ABAP_PLATFORM_NEW/4a368c163b08418890a406d413933ba7/9ca544ccc57111d2b438006094b9ea64.html?locale=en-US)

## SAPABAP-SUP-008 — Transport Directory and Tool Access Protection

Review OS and shared-storage permissions protecting transport artifacts and tooling.

```text
Request existing sanitized Basis/OS owner evidence for the approved
transport directory (DIR_TRANS), transport groups and tp/R3trans tooling.
Record access categories for required service identities, administrators and
other users; include shared-storage boundaries, write restrictions for
transport artifacts/configuration and executable integrity controls.
Record review date, authorized exceptions and evidence coverage.
```

**Notes:** Manual-only. System / Landscape scope. Directory sharing is not a security finding by itself; compare with the approved trust boundaries and required operational access. Do not use AL11, shell commands, remote mounts, arbitrary file reads, transport tool invocations or permission changes. Detailed host and storage review is separate.

**References:** [Securing the transport directory](https://help.sap.com/docs/SAP_NETWEAVER_701/6f3c4a7b6c4b1014a618b83e6fade755/a8007853a65ae047e10000000a441470.html?locale=de-DE), [Transport directory operating system permissions](https://help.sap.com/docs/SOFTWARE_LOGISTICS_TOOLSET_CTS_PLUG-IN/05c12df5b54849c49940a14bc089d8b4/3dad5acb4ebc11d182bf0000e829fbfe.html?locale=en-US&state=PRODUCTION&version=2.0), [CTS roles and authorizations](https://help.sap.com/docs/ABAP_PLATFORM_NEW/621bb4e3951b4a8ca633ca7ed1c0aba2/3145ef39521e3314e10000000a11402f.html)
