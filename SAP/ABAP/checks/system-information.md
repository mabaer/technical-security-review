# System Information

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Menus and parameter availability vary by release and kernel. If a display-only path is unavailable, stop and record the limitation; never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, run tests, create jobs, install reports, enable GUI scripting or change settings as part of these procedures. Normal transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary profile dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only.

## SAPABAP-SYS-001 — SAP System Identity and Product Information

Identify the approved ABAP system and its reported product release.

```text
SAP GUI -> System -> Status
Read System ID (SID) and the displayed product/component version.
Compare the SID with the approved system inventory.
Record only SID (or approved alias) and reported product/release.
```

**Notes:** Manual-only. System scope. A SID is not a globally unique system identity; confirm the target using the approved inventory. The product version is not a patch-compliance verdict. Do not open unrelated usage or licensing details.

**References:** [System status and kernel information](https://help.sap.com/docs/SUPPORT_CONTENT/basis/3354611593.html), [Checking the source release](https://help.sap.com/docs/SLTOOLSET/dee104dbfead4f54a25ba3f00e5cb7af/2085f910bca64fd2b8b5593c11580844.html)

## SAPABAP-SYS-002 — Installed Software Component Inventory

Record installed software component versions and support package levels.

```text
SAP GUI -> System -> Status -> installed software component details
Record component name, release and support package level where shown.
Include SAP_BASIS and installed application/add-on components visible in scope.
Do not export the entire System Status dialog.
```

**Notes:** Manual-only. System scope. Installed components are inventory, not evidence that every correction or SAP Security Note is applied. The details button or tab label varies by release. Patch assessment belongs to the later Patch & Security Note Management domain.

**References:** [System status and kernel information](https://help.sap.com/docs/SUPPORT_CONTENT/basis/3354611593.html), [Checking the source release](https://help.sap.com/docs/SLTOOLSET/dee104dbfead4f54a25ba3f00e5cb7af/2085f910bca64fd2b8b5593c11580844.html)

## SAPABAP-SYS-003 — Current Logon and Application Server Context

Record the client and application server servicing the assessment session.

```text
SAP GUI -> System -> Status (or status bar system information)
Verify the SID, client number, current user and application server.
Record client, instance/server identifier and approved reviewer alias.
Confirm the context against the assessment authorization.
```

**Notes:** Manual-only. Connection scope. A client is a logical application partition, not a separate database. A user name is client-context evidence, not an effective authorization calculation. Do not record personal user details or log on elsewhere to verify.

**References:** [System status and kernel information](https://help.sap.com/docs/SUPPORT_CONTENT/basis/3354611593.html), [SAP GUI status fields](https://help.sap.com/docs/sap_gui_for_windows/63bd20104af84112973ad59590645513/f1589815d8d24a7c90d55ab28439a263.html)

## SAPABAP-SYS-004 — Registered Application Server Inventory

Inspect the ABAP application server instances registered with the message server.

```text
SM51 -> application server overview
Read the displayed instance/server names, status and service types if available.
Record the observation time and only approved infrastructure identifiers.
Remain in the overview; do not invoke Remote Logon or state-management functions.
```

**Notes:** Manual-only. System scope. SM51 is a point-in-time view of registered ABAP application servers, not a complete landscape, host, ASCS or database inventory. It may show other instances even from a single client; requires system-level scope.

**References:** [Application server instance overview (SM51)](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/47a032c0305e0b3ae10000000a42189d.html), [Application server instance overview (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/290ce8983cbc4848a9d7b6f5e77491b9/47a032c0305e0b3ae10000000a42189d.html?version=7.52.latest)

## SAPABAP-SYS-005 — Selected Application Server Kernel Release

Identify the reported kernel release and patch information for the authorized instance.

```text
SM51 -> select the approved application server -> Release Information / Release Notes
Record kernel release and patch level where shown.
Verify that the displayed release details refer to the selected server.
Alternatively use the kernel details in System -> Status for the current instance.
```

**Notes:** Manual-only. Instance scope. Inspect only an explicitly approved instance. Displaying selected server metadata through SM51 may involve normal internal management requests; do not remotely log on, restart or administer it. One instance does not establish uniform kernel patch levels.

**References:** [Application server instance overview (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/290ce8983cbc4848a9d7b6f5e77491b9/47a032c0305e0b3ae10000000a42189d.html?version=7.52.latest), [System status and kernel information](https://help.sap.com/docs/SUPPORT_CONTENT/basis/3354611593.html)

## SAPABAP-SYS-006 — Reported Database and Host Platform

Identify the database technology and reported server operating system for the ABAP deployment.

```text
SAP GUI -> System -> Status -> Host data / Database data
Record the reported server OS family, database product and release (if shown).
If needed, use SM51 -> Release Information for the approved instance only.
Record unavailable fields as unknown.
```

**Notes:** Manual-only. Instance scope. These are ABAP-reported platform indicators, not independent host/database security evidence. Do not open DBA Cockpit, connect to the database or retrieve connection settings as part of this check.

**References:** [System status and kernel information](https://help.sap.com/docs/SUPPORT_CONTENT/basis/3354611593.html), [Application server instance overview (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/290ce8983cbc4848a9d7b6f5e77491b9/47a032c0305e0b3ae10000000a42189d.html?version=7.52.latest)
