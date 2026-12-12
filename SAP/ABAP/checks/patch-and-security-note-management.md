# Patch and Security Note Management

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Landscape scope requires separate authorization. Menus and parameter availability vary by release and kernel. If a safe local display-only path is unavailable, stop and request existing sanitized owner evidence. Never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, initiate RFC calls, run tests, create jobs, install reports, enable GUI scripting or change settings. Normal local transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary configuration dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only. Use dated, existing vendor and owner evidence; do not refresh external recommendations or connect to SAP support services from the target. References below are documentation for the reviewer, not instructions to execute maintenance. No patch or note downloads, uploads, verification runs or implementation actions.

## SAPABAP-PAT-001 — Product and Component Maintenance Status

Compare installed product and component releases against dated maintenance evidence.

```text
Reuse installed product/component evidence from SAPABAP-SYS-001/002.
Request an existing dated SAP Product Availability Matrix and applicable
maintenance-policy extract for the exact release and contractual scope.
Record release, maintenance phase/end date, coverage source and any
confirmed extended-maintenance entitlement or unknown applicability.
```

**Notes:** Manual-only. System scope. No generic date assumption for all ABAP products or add-ons. Maintenance coverage does not demonstrate current patching. Do not log on to SAP support services as part of this procedure.

**References:** [SAP maintenance and Product Availability Matrix](https://support.sap.com/en/release-upgrade-maintenance.html), [Support Package Stack strategy](https://support.sap.com/en/my-support/software-downloads/support-package-stacks/support-package-stack-strategy.html)

## SAPABAP-PAT-002 — Support Package Baseline and Import Status

Review the installed package baseline and existing package import status.

```text
SPAM -> Status -> Package Level, only in confirmed local display mode.
Record component/release, installed package level and comparison with
SAPABAP-SYS-002. Where safe, inspect the existing package status display
for approved components; otherwise request sanitized owner evidence of
completed, incomplete or terminated imports and observation date.
```

**Notes:** Manual-only. System scope. Do not load packages, calculate/define queues, confirm imports, open external SAP Notes or run SPAM/SAINT maintenance actions. A package level is not a complete list of individual corrections.

**References:** [Displaying additional Support Package status information](https://help.sap.com/saphelp_em92/helpdata/en/49/3e921529002221e10000000a42189d/content.htm), [Support Package Stack strategy](https://support.sap.com/en/my-support/software-downloads/support-package-stacks/support-package-stack-strategy.html)

## SAPABAP-PAT-003 — Kernel Patch Coverage Across Approved Instances

Compare existing running kernel evidence with applicable kernel fix requirements.

```text
Reuse SAPABAP-SYS-005 and existing sanitized owner evidence for each
approved running instance. Record kernel release, patch level, platform
and evidence time. Compare offline with the owner-provided dated SAP
kernel fix/stack requirements for each applicable component and release.
Record observed differences and instances with missing evidence.
```

**Notes:** Manual-only. Instance / System scope. Kernel patch numbers are not comparable across release tracks without vendor context. Installed binaries may differ from running versions. No remote logon, OS command, restart or patch download; do not assume identical levels across instances.

**References:** [Support Package Stack components](https://support.sap.com/en/my-support/software-downloads/support-package-stacks/support-package-stack-components.html), [Support Package Stack strategy](https://support.sap.com/en/my-support/software-downloads/support-package-stacks/support-package-stack-strategy.html), [SAP Security Notes and News](https://support.sap.com/en/my-support/knowledge-base/security-notes-news.html)

## SAPABAP-PAT-004 — Supporting Component Security Patch Coverage

Review patch evidence for in-scope ABAP supporting software not covered by the ABAP package level.

```text
Reuse SAPABAP-ENC-003 and approved owner inventory for CommonCryptoLib,
SAP Web Dispatcher, SAProuter, IGS or other applicable components.
Record product, version/patch, running versus installed evidence and date.
Compare offline with existing dated component-specific SAP fix guidance.
Record components lacking applicable version or fix evidence.
```

**Notes:** Manual-only. System / Instance scope for explicitly approved components only; separate systems need separate authorization. No automatic landscape discovery, OS access or external connection. Database and host OS patch reviews belong to their respective platforms.

**References:** [Support Package Stack components](https://support.sap.com/en/my-support/software-downloads/support-package-stacks/support-package-stack-components.html), [SAP Security Notes and News](https://support.sap.com/en/my-support/knowledge-base/security-notes-news.html), [Support Package Stack strategy](https://support.sap.com/en/my-support/software-downloads/support-package-stacks/support-package-stack-strategy.html)

## SAPABAP-PAT-005 — Security Note Applicability and Recommendation Evidence

Review a dated, system-specific list of relevant SAP Security Notes.

```text
Request existing sanitized Security Note assessment evidence from the
patch owner (for example System Recommendations, Maintenance Planner
or a documented manual SAP Security Note review).
Record source/snapshot date, inventory date, note ID and revision,
affected component/release, priority, applicability and correction route.
Record stale inventory or unresolved applicability separately.
```

**Notes:** Manual-only. System scope. Recommendations may be stale, incomplete or manually marked; reconcile against local evidence. Patch Day notes and Support Package security corrections have different delivery routes. No recommendation refresh, upload of inventory, portal connection or external tool execution.

**References:** [SAP Security Notes and News](https://support.sap.com/en/my-support/knowledge-base/security-notes-news.html), [System Recommendations](https://support.sap.com/en/alm/solution-manager/integrated-tools/system-recommendations.html), [View Recommended Notes](https://help.sap.com/docs/maintenance-planner/user-guide/view-recommended-notes)

## SAPABAP-PAT-006 — Local SAP Note Implementation and Processing Status

Inspect existing local Note Assistant status for selected relevant SAP Notes.

```text
SNOTE -> Goto -> SAP Note Browser -> restrict to approved note numbers
-> display existing local results (do not download missing notes).
Record note number/version if shown, implementation status, processing
status and inconsistency indicators. If safe display is not confirmed,
request existing sanitized owner evidence.
```

**Notes:** Manual-only. System scope. Implementation and processing status are distinct. Missing local notes do not prove absence of a fix; Cannot be implemented requires applicability/alternative correction evidence. No status recalculation, new downloads, correction instructions execution or source-code display.

**References:** [Note Assistant](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_751_IP/9d6aa238582042678952ab3b4aa5cc71/48b41a66fc096ff4e10000000a42189b.html?version=7.51.13), [Implementation status](https://help.sap.com/docs/ABAP_PLATFORM_NEW/9d6aa238582042678952ab3b4aa5cc71/48b419cbfc096ff4e10000000a42189b.html), [Implementation and processing status](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/9d6aa238582042678952ab3b4aa5cc71/48b419c2fc096ff4e10000000a42189b.html), [SAP Note implementation FAQ](https://help.sap.com/docs/SUPPORT_CONTENT/sl/3362917612.html)

## SAPABAP-PAT-007 — Alternative Fix and Manual Correction Evidence

Reconcile Note Assistant status with package-delivered, kernel or manual corrections.

```text
For selected applicable notes, request existing owner evidence of the
relevant correction route, prerequisite notes, superseding fixes and
manual pre/post-implementation actions required by the note revision.
Correlate installed package/kernel evidence and completed manual actions
with dated approval and implementation records; record gaps explicitly.
```

**Notes:** Manual-only. System / Instance scope. A note may be delivered in a Support Package or require non-ABAP/manual steps not established by SNOTE status. Do not inspect sensitive change contents, run correction checks, implement notes or repeat manual actions.

**References:** [Note Assistant](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_751_IP/9d6aa238582042678952ab3b4aa5cc71/48b41a66fc096ff4e10000000a42189b.html?version=7.51.13), [Implementation status](https://help.sap.com/docs/ABAP_PLATFORM_NEW/9d6aa238582042678952ab3b4aa5cc71/48b419cbfc096ff4e10000000a42189b.html), [SAP Note implementation FAQ](https://help.sap.com/docs/SUPPORT_CONTENT/sl/3362917612.html), [Support Package Stack strategy](https://support.sap.com/en/my-support/software-downloads/support-package-stacks/support-package-stack-strategy.html)

## SAPABAP-PAT-008 — SAP Note Authenticity and Signature Verification Evidence

Review the existing trusted acquisition and integrity-verification process for applicable SAP Notes.

```text
Request existing sanitized Note Assistant/patch-owner evidence of the
approved note acquisition route, signed-note support for the installed
release, signature verification policy and outcome for selected notes.
Where available, review existing SNOTE signature failure indicators
in a confirmed local display-only view; record summarized exceptions.
```

**Notes:** Manual-only. System scope. Verification behavior depends on release and acquisition route (including upload versus download); do not infer verification solely from a note being present. No note download/upload, SAPCAR execution, signature test or trust configuration changes. Do not retain signing files or full logs.

**References:** [Verifying digital signatures of SAP Notes (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/9d6aa238582042678952ab3b4aa5cc71/d37dc3341e20429183615a7639277b44.html?version=7.52.13), [Consuming digitally signed SAP Notes](https://help.sap.com/docs/ABAP_PLATFORM_NEW/9d6aa238582042678952ab3b4aa5cc71/c87b1e2da88148a2b682869c5b1d1c3d.html), [Viewing SAP Notes with signature verification failures](https://help.sap.com/docs/ABAP_PLATFORM_1809/9d6aa238582042678952ab3b4aa5cc71/82a9930310a44e4682a7e301f3aace8d.html)

## SAPABAP-PAT-009 — Security Patch Backlog and Exception Evidence

Review existing governance evidence for outstanding applicable corrections and accepted exceptions.

```text
Request a dated, sanitized patch register for the approved system.
For selected applicable notes record priority, first identified date,
owner role, target date, implementation/verification evidence status and
approved exception expiry or compensating control evidence if applicable.
Reconcile with SAPABAP-PAT-005/006/007; distinguish unresolved items from
not-applicable items and already corrected items with supporting evidence.
```

**Notes:** Manual-only. System scope. This is collection of owner records, not an SLA, risk or compliance verdict. No automatic changes, ticket creation, vulnerability scans or remediation. Record missing evidence and dated policy separately.

**References:** [SAP Security Notes and News](https://support.sap.com/en/my-support/knowledge-base/security-notes-news.html), [System Recommendations](https://support.sap.com/en/alm/solution-manager/integrated-tools/system-recommendations.html), [Support Package Stack strategy](https://support.sap.com/en/my-support/software-downloads/support-package-stacks/support-package-stack-strategy.html)
