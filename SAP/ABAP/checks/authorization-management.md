# Authorization Management

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Menus and parameter availability vary by release and kernel. If a display-only path is unavailable, stop and record the limitation; never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, run tests, create jobs, install reports, enable GUI scripting or change settings as part of these procedures. Normal transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary profile dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only. Use only narrowly filtered standard read-only report executions in the approved client; confirm report scope and selection before executing. If selection cannot be bounded, use existing sanitized owner evidence. Do not select change, mass maintenance, comparison, generation, export or follow-on execution functions. Treat authorization and account metadata as sensitive.

## SAPABAP-PRV-001 — User Role Assignments and Validity

Inspect roles assigned to an approved user and their assignment periods.

```text
SU01 -> enter one approved user -> Display -> Roles.
Record selected role names (or approved aliases), assignment start/end dates,
and direct/indirect assignment indicators where displayed.
Record the system date and distinguish current, future and expired assignments.
```

**Notes:** Manual-only. Client scope. Do not infer effective privileges from role names or dates. Generated profiles and user master synchronization are separate; avoid navigating to maintenance or performing user comparison.

**References:** [Roles tab](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/c5726ee5d803da43857584bb4daa9ddd.html), [User master record comparison](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/c6e6d078ab99452db94ed7b3b7bbcccf/4f4e1fdb09342893e10000000a42189b.html?version=7.31.28)

## SAPABAP-PRV-002 — User Profiles and Reference User Assignment

Identify authorization sources not apparent from the user role list alone.

```text
SU01 -> enter one approved user -> Display -> Profiles.
Record selected profile names and any displayed assignment/source indicators.
On Logon Data, record the reference-user assignment if present and authorized.
If the referenced user is separately approved, inspect its Roles and Profiles tabs in Display.
Record unresolved sources without expanding to other users automatically.
```

**Notes:** Manual-only. Client scope. Distinguish generated role profiles, manually assigned profiles and reference-user contributions only where supported by evidence. Do not assume all listed profiles are direct assignments or that all inherited access is visible in one tab. Do not change reference users or profiles.

**References:** [Profiles tab](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/526711b8439b11d1896f0000e8322d00.html), [Roles tab](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/c5726ee5d803da43857584bb4daa9ddd.html), [Logon Data tab](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4b04325ec2ad2b5ce10000000a42189c.html)

## SAPABAP-PRV-003 — Broad SAP Authorization Profiles

Identify approved-scope assignments of SAP_ALL and SAP_NEW authorization profiles.

```text
SUIM -> Users -> Users by Complex Selection Criteria (RSUSR002).
Use the profile assignment criterion, or the matching Profiles in Users
where-used report if available; restrict to the approved population.
Search exact profile SAP_ALL and SAP_NEW separately.
Record matching counts and pseudonymized user references, then confirm selected
matches in SU01 -> Display -> Profiles. Correlate with account validity and lock evidence.
For approved users, inspect relevant composite profiles/reference users only in display.
```

**Notes:** Manual-only. Client scope. SAP_ALL represents broad AS ABAP authorization; SAP_NEW is intended for transition to new checks and may differ by release (including role-based delivery). Separately inspect the applicable SAP_NEW role via the role criterion where present. Exact-name searches do not cover custom equivalents, nested assignments or all effective access. Do not execute an unbounded report or assign these profiles.

**References:** [Profiles tab](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/526711b8439b11d1896f0000e8322d00.html), [Evaluating users by complex selection criteria](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/81ba904062b76e1de10000000a1550b0.html), [SUIM where-used lists](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/7abccb634b494a1f9f1ca6f933e336cd.html?locale=en-US&version=202210.latest), [Roles tab](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/c5726ee5d803da43857584bb4daa9ddd.html)

## SAPABAP-PRV-004 — Role Structure and Assignment Status

Inspect selected single/composite roles and their authorization and assignment metadata.

```text
PFCG -> enter one approved existing role -> Display.
Record role type, contained single roles (for composite roles),
parent/derived role relationship if shown, and selected assignment validity/status.
Record the displayed profile generation and user master comparison status if available.
For composite roles, inspect only separately approved constituent roles in Display.
```

**Notes:** Manual-only. Client scope. Composite roles group single roles and do not contain their own authorization data. A displayed status is a snapshot, not proof of current session access. Do not click Generate, User Comparison, change, download or upload functions.

**References:** [Working with transaction PFCG](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4c93141f5c153c91e10000000a42189c.html), [Composite roles](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/42271d24d86211d2961a0000e82de14a.html?version=202310.latest), [User master record comparison](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/c6e6d078ab99452db94ed7b3b7bbcccf/4f4e1fdb09342893e10000000a42189b.html?version=7.31.28)

## SAPABAP-PRV-005 — Role Authorization Values and Organizational Restrictions

Review configured authorization field restrictions in a selected role.

```text
PFCG -> enter one approved existing single role -> Display -> Authorizations.
Open the authorization data only through the explicit display function.
For owner-selected critical objects, record active/status indicators, field names,
configured values or ranges, full-value indicators and relevant organizational restrictions.
Record the displayed generated-profile status separately.
```

**Notes:** Manual-only. Client scope. Keep fields belonging to the same authorization instance together; do not combine unrelated object instances to infer access. Role maintenance data can differ from generated profiles and active user buffers. Menu entries are not authorization grants. Avoid storing business-sensitive field values unnecessarily.

**References:** [Managing authorizations](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/625e0ed136084caf92a82bcb7923a549.html), [Working with transaction PFCG](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4c93141f5c153c91e10000000a42189c.html), [Evaluating roles by complex selection criteria (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/c6e6d078ab99452db94ed7b3b7bbcccf/718fba30840c6e4d90da3526971cc684.html)

## SAPABAP-PRV-006 — User and Role Administration Authorizations

Review selected authorization metadata for delegated administration.

```text
SUIM -> Users -> Users by Complex Selection Criteria -> By Authorization Values (RSUSR002).
Restrict to approved user IDs or a bounded approved user group.
Inspect one object per selection: S_USER_GRP, S_USER_AGR, S_USER_PRO,
S_USER_AUT and S_USER_SAS where supported.
Use the installed object field definitions and owner-approved activity/group/role criteria.
Record matching counts, approved pseudonymized references and relevant field restrictions.
Confirm selected role/profile metadata through display-only views if authorized.
```

**Notes:** Manual-only. Client scope. Review the combination of activity and administrative scope, not object presence alone. S_USER_SAS can replace certain assignment checks depending on configuration. If semantics or result source is unclear, record partial evidence. Do not exercise administrative privileges or alter the switch.

**References:** [Authorization objects checked in role administration (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/c6e6d078ab99452db94ed7b3b7bbcccf/ce17533e5ff4d064e10000000a114084.html), [Creating and editing user master records](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/c6e6d078ab99452db94ed7b3b7bbcccf/52671191439b11d1896f0000e8322d00.html), [Evaluating users by complex selection criteria](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/81ba904062b76e1de10000000a1550b0.html)

## SAPABAP-PRV-007 — Table Access Authorizations

Review selected metadata for generic table display and maintenance permissions.

```text
SUIM -> Users -> Users by Complex Selection Criteria -> By Authorization Values (RSUSR002).
Restrict to approved user IDs or a bounded approved user group.
Inspect one object per selection: S_TABU_DIS, S_TABU_NAM and S_TABU_CLI where supported.
Use installed field definitions and approved activity, authorization-group or table-name criteria.
Record matching counts, pseudonymized references and approved field restrictions.
```

**Notes:** Manual-only. Client scope (authorization metadata only). S_TABU_CLI concerns cross-client table maintenance; this check does not authorize reading another client or any table contents. S_TABU_DIS and S_TABU_NAM checks depend on the access path; do not assume they are universally cumulative. Do not open SE16/SE16N/SM30 to exercise access.

**References:** [SAP authorization checks](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4ca0ac7a68243b9ee10000000a42189b.html), [Table authorization checks](https://help.sap.com/docs/ABAP_PLATFORM_2020/521cd184dd2f491a9a4179edb66951c3/4ddedeeb32846524e10000000a42189b.html), [Evaluating users by complex selection criteria](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/81ba904062b76e1de10000000a1550b0.html)

## SAPABAP-PRV-008 — Development, Debugging and Program Authorizations

Review selected permissions for development, debugging and report execution.

```text
SUIM -> Users -> Users by Complex Selection Criteria -> By Authorization Values (RSUSR002).
Restrict to approved user IDs or a bounded approved user group.
Inspect one object per selection: S_DEVELOP, S_PROGRAM and S_DBG where supported.
Use installed object field definitions and approved activity, object/package or program-group criteria.
Record matching counts, pseudonymized references and relevant field restrictions.
```

**Notes:** Manual-only. Client scope. S_DBG is release-dependent (introduced in AS ABAP 7.57); S_DEVELOP remains relevant to debugger checks. Program authorization checks depend on invocation and group assignment. Do not execute reports to test access, start debugging or modify repository objects. Transport-specific permissions are deferred.

**References:** [SAP authorization checks](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4ca0ac7a68243b9ee10000000a42189b.html), [Debugger authorization handling](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ba879a6e2ea04d9bb94c7ccd7cdac446/b2dec8d61f454e68ac33b565a59bfd3b.html?locale=en-US&state=PRODUCTION&version=202310.000), [Evaluating users by complex selection criteria](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/81ba904062b76e1de10000000a1550b0.html)

## SAPABAP-PRV-009 — Authorization Default Values and Check Indicators

Inspect transaction-specific authorization check and proposal configuration.

```text
SU24 -> select an explicitly approved existing transaction/application -> Display.
For selected objects, record the check indicator and proposal/default status separately,
plus relevant configured field values and any active display filter.
Use the release-specific display option to include otherwise hidden statuses if available.
Correlate with SAPABAP-CFG-003 or existing RZ11 display evidence
for auth/no_check_in_some_cases.
```

**Notes:** Manual-only. Client / Instance scope. No Default is not the same as Do Not Check. Proposal values support role maintenance and are not user grants. Indicators interact with profile settings and application code. If explicit display is unavailable, obtain sanitized owner evidence. Do not change indicators or run SU25.

**References:** [Displaying authorization default data](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/099b69faa1834a7e9c55f7ccd835f84c.html), [Default status of authorization objects](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/fe7c166ffcdc4c75a3b67b8deb035126.html?locale=en-US), [SAP authorization checks](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4ca0ac7a68243b9ee10000000a42189b.html)

## SAPABAP-PRV-010 — Legacy Indirect Transaction Check Indicators

Inspect configured authorization indicators for selected legacy transaction-call relationships.

```text
SE97 -> use an explicit display-only path if supported by the installed release.
Inspect only owner-approved calling/called transaction pairs.
Record the displayed indicator and whether the entry is confirmed present or unavailable.
If safe display is not available, request existing sanitized owner evidence instead.
Correlate with SAPABAP-CFG-004 or existing RZ11 display evidence
for auth/check/calltransaction.
```

**Notes:** Manual-only. Client / Instance scope for the selected client and instance configuration evidence; confirm the actual configuration scope on the installed release before collection and stop if broader approval is needed. SE97 is relevant to legacy CALL TRANSACTION coding; explicit ABAP authorization-check additions and application-level checks may alter behavior. Do not execute transaction pairs or modify indicators.

**References:** [Authorization checks in own developments](https://help.sap.com/saphelp_snc700_ehp04/helpdata/en/52/67167f439b11d1896f0000e8322d00/content.htm), [CALL TRANSACTION authorization check](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/call-transaction-authority-check), [SAP authorization checks](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4ca0ac7a68243b9ee10000000a42189b.html)

## SAPABAP-PRV-011 — Assigned Versus Effective Authorization Evidence

Correlate role configuration, assignment and user master profile status without running access tests.

```text
For one approved user, inspect SU01 -> Display -> Roles and Profiles.
Record selected role assignment validity and listed profile names.
PFCG -> select the approved role -> Display -> record its generated profile name,
profile status and user comparison status where shown.
Compare the displayed records offline; record missing, stale or unresolved relationships.
Use existing sanitized owner evidence for reference-user or synchronization details if needed.
```

**Notes:** Manual-only. Client scope. This is a read-only evidence correlation, not the SAP User Comparison function. Valid role dates, generated profile status and user master profiles do not establish active authorization buffers, application-specific checks or successful access. Do not run PFUD/PFCG_TIME_DEPENDENCY, SU53 or traces, assume the user or initiate new sessions.

**References:** [User master record comparison](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/c6e6d078ab99452db94ed7b3b7bbcccf/4f4e1fdb09342893e10000000a42189b.html?version=7.31.28), [Managing authorizations](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/625e0ed136084caf92a82bcb7923a549.html), [Profiles tab](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/526711b8439b11d1896f0000e8322d00.html), [Roles tab](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/c5726ee5d803da43857584bb4daa9ddd.html)
