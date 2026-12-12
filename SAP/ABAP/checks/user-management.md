# User Management

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Menus and parameter availability vary by release and kernel. If a display-only path is unavailable, stop and record the limitation; never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, run tests, create jobs, install reports, enable GUI scripting or change settings as part of these procedures. Normal transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary profile dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only. Use only narrowly filtered standard read-only report executions in the approved client; confirm report scope and selection before executing. If selection cannot be bounded, use existing sanitized owner evidence. Do not select change, mass maintenance, comparison, generation, export or follow-on execution functions. Treat authorization and account metadata as sensitive.

## SAPABAP-ACC-001 — User Master Inventory

Identify user master records within a defined review population.

```text
SUIM -> Users -> Users by Complex Selection Criteria (RSUSR002).
Select By User ID or the combined selection screen.
Enter the approved exact user IDs or a bounded user group where supported.
Execute only the selected read-only report; record selection and result count,
pseudonymized account references and user type if displayed.
```

**Notes:** Manual-only. Client scope. A selected population is not the full client inventory. If a client-wide count is needed, request an existing approved aggregate or separately authorize the broader read-only collection. Do not retain names, contact details or unrelated columns.

**References:** [SAP User Information System (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/c6e6d078ab99452db94ed7b3b7bbcccf/52671261439b11d1896f0000e8322d00.html), [Evaluating users by complex selection criteria](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/81ba904062b76e1de10000000a1550b0.html)

## SAPABAP-ACC-002 — User Types and Account Purpose

Review whether selected accounts have a type appropriate to their documented purpose.

```text
SU01 -> enter one approved user -> Display -> Logon Data.
Record pseudonymized account reference and displayed user type:
A (Dialog), B (System), C (Communication), S (Service), L (Reference).
Compare with existing owner-approved account purpose and expected access channel.
Record missing ownership or unexplained differences.
```

**Notes:** Manual-only. Client scope. User type controls aspects of logon and credential handling, not the complete authorization set. Service users can support shared dialog access; reference users cannot log on. Do not attempt logon or change the type.

**References:** [Logon Data tab](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4b04325ec2ad2b5ce10000000a42189c.html), [SAP user types](https://help.sap.com/saphelp_snc700_ehp01/helpdata/en/3d/3272396ace5534e10000000a11405a/content.htm), [Technical user attributes](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/c548fea2a3784ab39a1ba5b1d69ccdcf.html)

## SAPABAP-ACC-003 — Account Validity and Lock Status

Inspect selected account lifetime and current reported lock state.

```text
SU01 -> enter one approved user -> Display -> Logon Data.
Record validity start/end and the displayed lock status/reason if available.
If lock information is not shown, use SUIM -> Users -> By Logon Date
and Password Change (RSUSR200), restricted to the same approved user ID.
Record administrator and failed-logon lock indicators separately if shown.
```

**Notes:** Manual-only. Client scope. Interpret dates against the system date and time context. Expiration, administrative locks, failed-logon locks and password deactivation are distinct; a lock is not proof of terminated sessions or disabled access through every channel. Do not select Lock/Unlock.

**References:** [Logon Data tab](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4b04325ec2ad2b5ce10000000a42189c.html), [Evaluating users by logon date and password change](https://help.sap.com/docs/ABAP_PLATFORM_2020/c6e6d078ab99452db94ed7b3b7bbcccf/4f4f8a64246c28a3e10000000a42189e.html)

## SAPABAP-ACC-004 — Inactive Account Candidates

Review reported last-logon information against an approved inactivity threshold.

```text
SUIM -> Users -> By Logon Date and Password Change (RSUSR200).
Restrict to approved user IDs or a bounded approved population.
Use the agreed last-logon cutoff and user types where supported.
Record the cutoff, result count, pseudonymized references, reported last-logon
values and lock indicators; distinguish missing dates from old dates.
```

**Notes:** Manual-only. Client scope. SAP documents that the last-logon column can reflect the lock time after failed logons. Technical, reference and SSO accounts may require different activity evidence; do not conclude inactivity solely from this report. Use owner evidence for unsupported or ambiguous fields.

**References:** [Evaluating users by logon date and password change](https://help.sap.com/docs/ABAP_PLATFORM_2020/c6e6d078ab99452db94ed7b3b7bbcccf/4f4f8a64246c28a3e10000000a42189e.html), [SAP user types](https://help.sap.com/saphelp_snc700_ehp01/helpdata/en/3d/3272396ace5534e10000000a11405a/content.htm)

## SAPABAP-ACC-005 — Configured SAP* Account Status

Review the explicitly maintained SAP* user master in the approved client.

```text
SU01 -> enter SAP* -> Display.
Record whether the user master is confirmed present, reported user type,
validity, lock state and approved ownership or emergency-use evidence.
Correlate with the current-instance setting in SAPABAP-AUTH-001
or obtain its RZ11 display evidence (login/no_automatic_user_sapstar).
```

**Notes:** Manual-only. Client / Instance scope. An existing SAP* user master and the automatic SAP* mechanism are distinct. A denied or ambiguous lookup is not confirmed absence. Do not delete the record, try credentials or trigger the automatic mechanism.

**References:** [Protecting special users](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/4f40d6d6ed6a2eb3e10000000a42189c.html?version=202210.latest), [Securing SAP* against misuse](https://help.sap.com/saphelp_gbt10/helpdata/en/4f/3eb3f249aa2eb5e10000000a42189c/content.htm?no_cache=true)

## SAPABAP-ACC-006 — Other Standard Account Status

Inspect applicable SAP-delivered accounts without testing their credentials.

```text
SU01 -> Display each applicable approved standard account separately:
DDIC, EARLYWATCH, SAPCPIC, TMSADM.
Record confirmed presence, user type, validity, lock state and owner-approved purpose.
Request existing sanitized evidence of standard-password review where applicable;
record status/date only, without collecting credentials or executing a password check.
```

**Notes:** Manual-only. Client scope. Installation history, release and client purpose affect account applicability. DDIC and TMSADM can have legitimate operational dependencies; do not assume all accounts should be absent or locked. Do not run RSUSR003 (which can expose sensitive standard-password information); use previously sanitized owner evidence only. TMSADM communication configuration is reserved for Transport Management.

**References:** [Protecting special users](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c6e6d078ab99452db94ed7b3b7bbcccf/4f40d6d6ed6a2eb3e10000000a42189c.html?version=202210.latest), [Securing DDIC against misuse](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4f3eaa7349aa2eb5e10000000a42189c.html), [Authorization objects checked in role administration (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/c6e6d078ab99452db94ed7b3b7bbcccf/ce17533e5ff4d064e10000000a114084.html)

## SAPABAP-ACC-007 — Administrative User Group Assignment

Inspect the user group relevant to delegated user administration.

```text
SU01 -> enter one approved user -> Display -> Logon Data.
Record the displayed user group for authorization checking (if available).
Compare with the approved user-group assignment policy and account purpose.
Distinguish a confirmed blank value from a field that is not visible.
```

**Notes:** Manual-only. Client scope. Do not confuse the authorization-relevant group with general grouping/classification on other tabs. Group assignment alone does not establish delegated administrative access; inspect the corresponding authorization metadata in Authorization Management.

**References:** [Logon Data tab](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4b04325ec2ad2b5ce10000000a42189c.html), [Creating and editing user master records](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/c6e6d078ab99452db94ed7b3b7bbcccf/52671191439b11d1896f0000e8322d00.html), [Authorization objects checked in role administration (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/c6e6d078ab99452db94ed7b3b7bbcccf/ce17533e5ff4d064e10000000a114084.html)

## SAPABAP-ACC-008 — Account Lifecycle and Exceptional Access Evidence

Review ownership and lifecycle controls for selected technical, shared and emergency accounts.

```text
Use existing approved account inventory and lifecycle review evidence.
For each selected account, record pseudonymized reference, purpose, owner role,
last review date, approved expiry/exception status and deprovisioning status if relevant.
For emergency access, record the presence of time limits and documented approval/review.
Compare with SU01 Display -> Logon Data validity and type if locally available.
```

**Notes:** Manual-only. Client scope. Owner evidence is not runtime verification. Do not collect tickets with secrets, personal details, emergency credentials or session content; do not activate emergency access. Record gaps rather than treating missing documentation as proof that controls are absent.

**References:** [Logon Data tab](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/4b04325ec2ad2b5ce10000000a42189c.html), [Technical user attributes](https://help.sap.com/docs/ABAP_PLATFORM_NEW/ad77b44570314f6d8c3a8a807273084c/c548fea2a3784ab39a1ba5b1d69ccdcf.html), [Creating and editing user master records](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/c6e6d078ab99452db94ed7b3b7bbcccf/52671191439b11d1896f0000e8322d00.html)
