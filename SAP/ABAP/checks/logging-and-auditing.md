# Logging and Auditing

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Menus and parameter availability vary by release and kernel. If a display-only path is unavailable, stop and record the limitation; never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, run tests, create jobs, install reports, enable GUI scripting or change settings as part of these procedures. Normal transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary profile dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only. Audit configuration and event evidence can contain personal data, security-sensitive filters and infrastructure details. Use narrowly bounded existing read-only reports only when selection, visibility and execution scope can be confirmed before execution; otherwise use sanitized existing owner evidence. No unfiltered log reads, remote instance reads, traces, raw log files, exports, log activation, filter changes, deletion, reorganization or archiving actions. Record the observed time zone and normalized UTC interval where applicable.

## SAPABAP-LOG-001 — Security Audit Log Activation and Storage Configuration

Inspect reported Security Audit Log (SAL) parameters and storage mode.

```text
RSAU_CONFIG -> Parameters, using an explicitly display-only path.
Record reported audit activation, storage mode and relevant parameter source if shown.
On releases using SM19, use its existing display-only configuration view instead.
If unavailable, request an existing sanitized configuration extract.
Do not change parameters, activate logging or save.
```

**Notes:** Manual-only. System / Instance scope, depending on parameter and release. Record whether each value is saved, effective or unknown. File and database storage options are release-dependent; activation does not establish event coverage or successful writes.

**References:** [Preparing the Security Audit Log](https://help.sap.com/docs/ABAP_PLATFORM_NEW/025d1fb2f02c42c097f04f45df09106a/9751acc340474445ade287ff397706b9.html), [Security Audit Log (AS ABAP 7.51)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_751_IP/56bf1265a92e4b4d9a72448c579887af/c769bcb7f36611d3a6510000e835363f.html)

## SAPABAP-LOG-002 — Persisted Security Audit Log Profiles

Review the saved profile and filter selection intended for audit recording.

```text
RSAU_CONFIG (or SM19 where applicable) -> Static Configuration, display only.
Inspect the approved saved profile and its filters.
Record profile reference, activation designation, filter enabled state,
client/user selection, event classes or event IDs and severity selection if shown.
Redact user identifiers and do not retain unrelated profiles or filters.
Do not activate, distribute, edit or save a profile.
```

**Notes:** Manual-only. System scope. Profiles may contain cross-client selections; require system authorization. Record the distinction between a saved profile and one designated for use. A saved or selected static profile need not match current runtime filters.

**References:** [Maintaining static profiles](https://help.sap.com/docs/ABAP_PLATFORM_NEW/025d1fb2f02c42c097f04f45df09106a/4d41bd72aa601c86e10000000a42189b.html?version=202210.000), [Example audit filters](https://help.sap.com/docs/ABAP_PLATFORM_NEW/025d1fb2f02c42c097f04f45df09106a/6c57bf393b57ac22e10000000a11402f.html)

## SAPABAP-LOG-003 — Effective Security Audit Log Filter Coverage

Review reported runtime filter selection and compare it with the intended event coverage.

```text
RSAU_CONFIG (or SM19 where applicable) -> display current/dynamic configuration
only if this view is explicitly read-only and limited to the approved context.
Otherwise obtain existing per-instance effective filter evidence from the owner.
Record enabled filters, client/user selectors, event selection and effective status.
Compare with SAPABAP-LOG-002 and the approved audit event requirements,
including relevant logon failures, user administration and security changes.
Do not apply static profiles or activate/deactivate dynamic filters.
```

**Notes:** Manual-only. System / Instance scope. Dynamic filters can supersede static settings; behavior varies by release. Compare combined filter coverage rather than assuming each filter must record every event. Do not refresh across remote instances or generate audit test events.

**References:** [Changing filters dynamically](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_751_IP/280f016edb8049e998237fcbd80558e7/4d42b26d9b88122be10000000a42189b.html), [Maintaining static profiles](https://help.sap.com/docs/ABAP_PLATFORM_NEW/025d1fb2f02c42c097f04f45df09106a/4d41bd72aa601c86e10000000a42189b.html?version=202210.000), [Example audit filters](https://help.sap.com/docs/ABAP_PLATFORM_NEW/025d1fb2f02c42c097f04f45df09106a/6c57bf393b57ac22e10000000a11402f.html)

## SAPABAP-LOG-004 — Audit Storage Capacity and Retention Evidence

Inspect existing limits and retention arrangements for the configured SAL storage.

```text
RSAU_CONFIG -> Parameters (display only, or existing owner evidence).
Record available storage-related limits, units, storage mode and observed status.
For file-backed logging, inspect the displayed per-file and total size limits if available.
Request existing owner evidence for retention, archive/rotation schedules,
capacity monitoring and oldest available observation for the approved source.
Do not open SM18, RSAU_ADMIN or any deletion/archiving function.
```

**Notes:** Manual-only. System / Instance scope. Record release-dependent field names exactly. File limits are not retention durations; database-backed retention and file housekeeping may differ. Owner evidence does not independently establish recoverability or complete coverage.

**References:** [Preparing the Security Audit Log](https://help.sap.com/docs/ABAP_PLATFORM_NEW/025d1fb2f02c42c097f04f45df09106a/9751acc340474445ade287ff397706b9.html), [Security Audit Log (AS ABAP 7.51)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_751_IP/56bf1265a92e4b4d9a72448c579887af/c769bcb7f36611d3a6510000e835363f.html), [Design of the Security Audit Log](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/280f016edb8049e998237fcbd80558e7/4d41bf80aa601c86e10000000a42189b.html)

## SAPABAP-LOG-005 — Existing Security Audit Event Evidence

Review a narrow sample of already recorded events for an approved audit category.

```text
Use RSAU_READ_LOG or SM20, as supported by the installed release, only if
an approved read-only selection can be bounded before execution by time,
client, user/event category and data source/instance as applicable.
Use only the approved local data source; do not request remote instance logs.
If local scope or sensitivity cannot be assured, request a sanitized owner summary.
Record selection, event identifiers/categories, count, timestamps and reported gaps.
Do not retain message text, terminals, user names or raw log records.
```

**Notes:** Manual-only. Manual observation within authorized System / Instance or Client scope according to source visibility. Explicitly approve the sensitive sample and bounded interval. A zero count may reflect filters, retention, missing activity, permissions or selection; it is not proof of effective logging or absence of incidents. No event generation.

**References:** [Displaying the audit analysis report](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/280f016edb8049e998237fcbd80558e7/4d41bcc4aa601c86e10000000a42189b.html), [Security Audit Log (AS ABAP 7.51)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_751_IP/56bf1265a92e4b4d9a72448c579887af/c769bcb7f36611d3a6510000e835363f.html), [Example audit filters](https://help.sap.com/docs/ABAP_PLATFORM_NEW/025d1fb2f02c42c097f04f45df09106a/6c57bf393b57ac22e10000000a11402f.html)

## SAPABAP-LOG-006 — Table Change Logging Client Selection

Inspect the runtime parameter governing table change logging by client.

```text
RZ11 -> rec/client -> Display.
Record current value, instance, parameter documentation and source if shown.
Compare the configured client selection with the approved client logging requirements.
Do not modify the parameter or inspect unapproved clients.
```

**Notes:** Manual-only. Instance scope, with system-level authorization for cross-client metadata. The parameter alone does not enable logging for every table; the technical table flag is separately relevant. Transport imports can have distinct logging settings.

**References:** [Table logging](https://help.sap.com/docs/SUPPORT_CONTENT/abap/3353524292.html), [Table change logging (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/521cd184dd2f491a9a4179edb66951c3/4db6d15036311dcee10000000a42189c.html), [Working with transaction RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-LOG-007 — Selected Table Change Logging Flags

Inspect technical logging attributes of approved security-relevant tables.

```text
SE13 -> enter one approved table name -> Display (only if available).
Alternatively SE11 -> approved table -> Display -> Technical Settings,
provided the resulting view remains display-only.
Record the Log data changes flag for that table and active-definition status if shown.
Compare with existing rec/client evidence for the relevant scope.
Do not open table contents, change technical settings or activate the object.
```

**Notes:** Manual-only. System scope for Dictionary metadata. Use only a predefined approved table list. A flag and profile setting are prerequisites, not proof of historical completeness. If a safe display path is unavailable, obtain sanitized owner evidence.

**References:** [Table change logging (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/521cd184dd2f491a9a4179edb66951c3/4db6d15036311dcee10000000a42189c.html), [Logging changes to table data](https://help.sap.com/docs/SAP_NETWEAVER_702/ff61dde16c551014a292df8a8bbcf2d0/c769bcd2f36611d3a6510000e835363f.html)

## SAPABAP-LOG-008 — Existing Table Change History Evidence

Review existing change-log coverage for a selected approved table.

```text
Request a sanitized existing SCU3 Table History summary from the owner for
one approved table and a bounded time interval/client where applicable.
Record selection, reported count, change categories, time range and known gaps.
Do not retrieve raw before/after values, table keys or free-text change details.
Compare with existing table flag and rec/client evidence.
```

**Notes:** Manual-only. System / Client scope, depending on table and log visibility. Owner evidence only to avoid exposing potentially sensitive before/after values. Table logging and application change documents have distinct semantics; absence of entries is inconclusive.

**References:** [Logging changes to table data](https://help.sap.com/docs/SAP_NETWEAVER_702/ff61dde16c551014a292df8a8bbcf2d0/c769bcd2f36611d3a6510000e835363f.html), [Audit Trail](https://help.sap.com/docs/abap_platform/854a52b763004c1087e27e1b4bfe4285/5c75c9c74b614cf08dd533e4c2fd5448.html)

## SAPABAP-LOG-009 — User and Role Change Document Evidence

Review existing evidence of changes to selected user or role administration objects.

```text
Request a sanitized existing SUIM -> Change Documents summary:
For Users (RSUSR100N), For Roles (RSSCD100_PFCG), or For Role Assignment.
Restrict the requested evidence to approved identities/roles and a bounded interval.
Record pseudonymized object references, change categories, timestamps, count
and approved change reference if available; omit raw old/new values.
Do not request the technical view or underlying change-document table contents.
```

**Notes:** Manual-only. Client scope. Owner evidence only; do not retrieve credential-related fields or arbitrary before/after values. Current assignments (Authorization Management) and their historical changes are distinct. Change documents are not a complete record of all access events.

**References:** [Evaluating change documents](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/90c3e45b841f214ca32fcc17f7eb059e.html), [Audit Trail](https://help.sap.com/docs/abap_platform/854a52b763004c1087e27e1b4bfe4285/5c75c9c74b614cf08dd533e4c2fd5448.html)

## SAPABAP-LOG-010 — Local System Log Capacity

Inspect the configured capacity of the application server system log.

```text
RZ11 -> rslg/max_diskspace/local -> Display.
Record current value, units, instance and parameter documentation.
If unsupported, record the limitation rather than guessing an alternate name.
Compare with existing local system log capacity/rotation requirements.
```

**Notes:** Manual-only. Instance scope. The system log is distinct from SAL. File size limits alone do not establish history duration, coverage or central retention.

**References:** [System log file size](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ba879a6e2ea04d9bb94c7ccd7cdac446/1df3c4e55a2249999a3e45f4ffdf6d84.html), [Working with transaction RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html), [System log architecture and RFC reads](https://help.sap.com/docs/SUPPORT_CONTENT/nwtech/3362693874.html)

## SAPABAP-LOG-011 — Existing System Log Evidence

Review existing system log coverage without triggering remote log retrieval.

```text
Request an existing sanitized SM21 summary for one approved local instance
and a bounded interval and relevant message category.
Record source instance, interval, reported count, message identifiers or
severity categories and known visibility gaps; omit raw message text.
Do not execute SM21 with an empty instance selector or remote/all-instance scope.
```

**Notes:** Manual-only. Instance scope; system authorization where records expose multiple clients. Owner evidence only. SM21 can use internal RFC for remote instances; no such reads are initiated by this check. System log observations are not equivalent to SAL event coverage.

**References:** [Displaying system logs](https://help.sap.com/docs/PRODUCT_ID/e067931e0b0a4b2089f4db327879cd55/b1f4652c0f4d4e8fa04e165d161e386f.html), [System log architecture and RFC reads](https://help.sap.com/docs/SUPPORT_CONTENT/nwtech/3362693874.html)

## SAPABAP-LOG-012 — Central Log Collection and Monitoring Evidence

Review existing evidence of collection, access restrictions and monitoring for SAP logs.

```text
Obtain approved existing owner evidence for the SAL and system log collection paths.
Record source types, approved instance/client coverage, destination class,
last reported ingestion, configured retention and existing collection-health alerts.
Record documented log read/delete privilege restrictions and review ownership.
Compare intended source coverage with existing collection-health evidence.
Do not connect to destinations, send test events or retrieve connector secrets.
```

**Notes:** Manual-only. System scope; separately authorized landscape scope for aggregated evidence. Owner evidence only. A configured forwarding path, successful recent ingestion and completeness are different observations. Central SIEM configuration and detection validation are outside this module.

**References:** [Design of the Security Audit Log](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/280f016edb8049e998237fcbd80558e7/4d41bf80aa601c86e10000000a42189b.html), [System log architecture and RFC reads](https://help.sap.com/docs/SUPPORT_CONTENT/nwtech/3362693874.html)
