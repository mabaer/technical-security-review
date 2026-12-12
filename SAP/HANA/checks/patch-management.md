# Patch Management

All checks in this domain are manual-only; reuse existing inventory evidence rather than repeating collection.

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-PAT-001 — Installed Revision and Maintenance Eligibility

Assess the observed revision against the applicable SAP maintenance branch.

```text
Reuse SYS-001 for the database revision and SYS-007 for deployment context.
Obtain the owner's current dated maintenance baseline and approved evidence
from SAP Note 2378962 and applicable release/revision notes. Compare exact
revision and maintenance branch, contractual coverage and planned upgrade
path. Record source date, scope, discrepancies and unknowns.
```

**Notes:** Database / System scope. Manual-only. SPS 07/08 are review baselines, not statements that every revision remains supported. No hard-coded latest release, automatic support portal query or update.

**References:** [HANA revision strategy](https://learning.sap.com/courses/installing-and-administering-sap-hana/explaining-the-revision-strategy-of-sap-hana_a1629561-794e-435f-b583-4a07ad64f2bd), [Important HANA SAP Notes](https://help.sap.com/docs/SAP_HANA_PLATFORM/eb3777d5495d46c5b2fa773206bbfb46/e1526511ad1048b892a6af5605a08927.html), [SPS 08 release information](https://help.sap.com/docs/SAP_HANA_PLATFORM/42668af650f84f9384a3337bcd373692/cd03fe35657c405bacdaeab995f1dbb5.html)

## SAPHANA-PAT-002 — Running Revision Coverage Across Hosts and Sites

Review version consistency for the authorized HANA deployment.

```text
Reuse SYS-004/006/007 and request existing running-service version evidence
for approved hosts and replication sites. Compare reported build/revision,
active software and staged or partially completed updates. Record approved
mixed-version maintenance windows and deviations. Do not connect to other
hosts, tenants or replication partners or execute lifecycle commands.
```

**Notes:** System / Host / Landscape scope. Manual-only. Host build properties do not prove the running version of every service. Site-wide evidence requires separate approval. Mixed revisions can be valid temporarily depending on supported update procedures.

**References:** [HANA revision strategy](https://learning.sap.com/courses/installing-and-administering-sap-hana/explaining-the-revision-strategy-of-sap-hana_a1629561-794e-435f-b583-4a07ad64f2bd), [Important HANA SAP Notes](https://help.sap.com/docs/SAP_HANA_PLATFORM/eb3777d5495d46c5b2fa773206bbfb46/e1526511ad1048b892a6af5605a08927.html), [Security aspects of lifecycle management](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/de848612bb571014a06fb3d9a66e0936.html)

## SAPHANA-PAT-003 — Applicable SAP Security Note Assessment

Review the owner-maintained security note applicability record.

```text
Request dated SAP Security Note assessment records for the exact installed
HANA revision and used features. Include applicable notes, affected and fixed
revision ranges, updated or superseded notes, prerequisites, severity,
applicability rationale and status. Compare with PAT-001/002. If an existing
Maintenance Planner report is used, record its inventory date and limitations.
Do not refresh recommendations, authenticate to SAP Support or download fixes.
```

**Notes:** Database / System scope. Manual-only. A public patch-day listing or a version string alone does not establish applicability or remediation. Restricted note details must be obtained by the authorized owner; record unknown if unavailable.

**References:** [SAP Security Notes and News](https://support.sap.com/en/my-support/knowledge-base/security-notes-news.html), [Maintenance Planner recommended notes](https://help.sap.com/docs/maintenance-planner/user-guide/viewing-recommended-notes?locale=en-US&state=PRODUCTION&version=latest), [Important HANA SAP Notes](https://help.sap.com/docs/SAP_HANA_PLATFORM/eb3777d5495d46c5b2fa773206bbfb46/e1526511ad1048b892a6af5605a08927.html)

## SAPHANA-PAT-004 — Supporting Component and Client Patch Coverage

Review security patch coverage of applicable HANA-adjacent components.

```text
Request a dated installed-component inventory and security patch assessment
for applicable CommonCryptoLib, HANA client libraries/drivers, HANA cockpit,
SDI data provisioning agents and Backint integrations. Record versions,
component owner, support status, security note coverage and exceptions.
Use existing owner evidence only; do not query remote endpoints or read
library binaries or vendor configuration files.
```

**Notes:** System / Host / Landscape scope. Manual-only. Separate component versions and advisory sources from the database revision. Include only deployed components within approved scope. XS application assessment remains excluded.

**References:** [SAP HANA Security Guide](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/c3d9889e3c9843bdb834e9eb56f1b041.html), [HANA revision strategy](https://learning.sap.com/courses/installing-and-administering-sap-hana/explaining-the-revision-strategy-of-sap-hana_a1629561-794e-435f-b583-4a07ad64f2bd), [Important HANA SAP Notes](https://help.sap.com/docs/SAP_HANA_PLATFORM/eb3777d5495d46c5b2fa773206bbfb46/e1526511ad1048b892a6af5605a08927.html), [Security aspects of lifecycle management](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/de848612bb571014a06fb3d9a66e0936.html)

## SAPHANA-PAT-005 — Operating System and Platform Patch Dependencies

Review platform maintenance compatibility and security patch evidence.

```text
Request existing OS and platform inventory, supported platform evidence,
security patch records and SAP-specific compatibility exceptions for approved
hosts. Include relevant firmware or virtualization dependencies when owned
within scope. Correlate with SYS-006/007 and the existing Linux review where
applicable. Do not run OS commands, update packages or access hosts.
```

**Notes:** Host / System scope. Manual-only. This is a HANA dependency review, not a substitute for OS vulnerability or configuration assessment. Distinguish vendor support requirements from actual deployed patch evidence.

**References:** [Updating and patching the OS](https://help.sap.com/docs/SAP_HANA_PLATFORM/eb3777d5495d46c5b2fa773206bbfb46/e2d05644bb571014abbcc380bc5ff47a.html), [SAP HANA Security Guide](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/c3d9889e3c9843bdb834e9eb56f1b041.html), [Important HANA SAP Notes](https://help.sap.com/docs/SAP_HANA_PLATFORM/eb3777d5495d46c5b2fa773206bbfb46/e1526511ad1048b892a6af5605a08927.html)

## SAPHANA-PAT-006 — Implemented Fix and Mitigation Evidence

Review implementation evidence for applicable security corrections.

```text
For owner-identified applicable notes, compare required fixed revisions or
other documented corrections with existing deployment records and observed
versions (PAT-001/002/004). Review alternative mitigation evidence, scope,
limitations, expiry and planned permanent correction. Record unresolved or
unverified items without attempting vulnerability reproduction.
```

**Notes:** Database / System scope. Manual-only. HANA revision-based fixes are not ABAP SNOTE implementation records. Mitigation is not equivalent to a vendor fix unless the applicable note explicitly supports that conclusion. No active testing.

**References:** [HANA revision strategy](https://learning.sap.com/courses/installing-and-administering-sap-hana/explaining-the-revision-strategy-of-sap-hana_a1629561-794e-435f-b583-4a07ad64f2bd), [SAP Security Notes and News](https://support.sap.com/en/my-support/knowledge-base/security-notes-news.html), [SAP HANA Security Guide](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/c3d9889e3c9843bdb834e9eb56f1b041.html)

## SAPHANA-PAT-007 — Patch Package Provenance and Update Governance

Review existing evidence of trusted software acquisition and controlled updates.

```text
Request approved lifecycle records showing authorized SAP or vendor package
sources, applicable signature/integrity verification results, approvals,
pre-update backup and rollback planning, installation outcomes and post-update
version confirmation. Record verification status and unresolved exceptions.
Do not obtain packages, read media, run hdblcm or verify signatures anew.
```

**Notes:** System / Host scope. Manual-only. Review existing evidence only; exact verification mechanisms depend on the component and release. A valid package does not prove installation succeeded. Cross-reference BAK-012 for recovery evidence.

**References:** [Security aspects of lifecycle management](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/de848612bb571014a06fb3d9a66e0936.html), [HANA revision strategy](https://learning.sap.com/courses/installing-and-administering-sap-hana/explaining-the-revision-strategy-of-sap-hana_a1629561-794e-435f-b583-4a07ad64f2bd), [Backup and recovery strategy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/ef085cd5949c40b788bba8fd3c65743e.html)

## SAPHANA-PAT-008 — Security Patch Backlog and Exception Governance

Review whether identified security patch gaps are tracked and owned.

```text
Request existing patch backlog and exception records for the approved HANA
scope. Record advisory identifiers, applicability, first identification date,
priority, target remediation date, responsible owner, approved exception
expiry, compensating controls and reassessment evidence. Compare with
PAT-003/004/005/006. Keep unknown or unsupported items visible.
```

**Notes:** Database / System / Landscape scope. Manual-only. Do not assign a compliance verdict, refresh external scans, disclose internal ticket contents unnecessarily or treat an accepted exception as a technical fix.

**References:** [SAP Security Notes and News](https://support.sap.com/en/my-support/knowledge-base/security-notes-news.html), [SAP HANA Security Guide](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/c3d9889e3c9843bdb834e9eb56f1b041.html), [HANA revision strategy](https://learning.sap.com/courses/installing-and-administering-sap-hana/explaining-the-revision-strategy-of-sap-hana_a1629561-794e-435f-b583-4a07ad64f2bd)
