# Security Protection

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Landscape scope requires separate authorization. Menus and parameter availability vary by release and kernel. If a safe local display-only path is unavailable, stop and request existing sanitized owner evidence. Never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, initiate RFC calls, run tests, create jobs, install reports, enable GUI scripting or change settings. Normal local transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary configuration dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only. Application-owner and infrastructure evidence must be existing, sanitized and limited to the approved system. Do not invoke application endpoints, upload files, start security checks or run external commands.

## SAPABAP-PRO-001 — HTTP Security Session Activation

Review whether HTTP security session management is activated for the approved client.

```text
SICF_SESSIONS -> existing activation overview, only with display access
and authorization for the cross-client overview.
Record activation status for the approved client(s) only.
If the overview exceeds scope, request existing sanitized client evidence.
```

**Notes:** Manual-only. Client scope (system-level visibility required for direct overview). No Activate, Deactivate or session termination functions. Activation alone does not establish cookie protection, session expiry or application coverage.

**References:** [HTTP security session management](https://help.sap.com/saphelp_em700_ehp01/helpdata/en/bb/1bcf2122fd4a76948816b1342f20d7/content.htm), [HTTP session security protection (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/864321b9b3dd487d94c70f6a007b0397/4ec4f5f964082afee10000000a42189e.html)

## SAPABAP-PRO-002 — HTTP Session Inactivity and Legacy Recheck Policy

Inspect instance settings that govern HTTP security sessions and legacy stateful contexts.

```text
RZ11 -> display each applicable parameter separately:
http/security_session_timeout
rdisp/plugin_auto_logout
icf/user_recheck
Record current value, units and installed-release interpretation.
Correlate with SAPABAP-PRO-001 for the approved client.
```

**Notes:** Manual-only. Instance scope. The security-session inactivity timeout and plugin-context timeout are distinct; icf/user_recheck is relevant to legacy stateful communication without active security session management, subject to release documentation. Background HTTP traffic can affect inactivity. No waiting for expiry or request replay.

**References:** [HTTP security session management](https://help.sap.com/saphelp_em700_ehp01/helpdata/en/bb/1bcf2122fd4a76948816b1342f20d7/content.htm), [Configuring ABAP server session security](https://help.sap.com/docs/SAP_FIORI_OVERVIEW/9b4ee51ce91e4a9cadd5e6d43c2992ba/2601665239086d2de10000000a44176d.html), [Working with RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-PRO-003 — HTTP Cookie Protection Policy

Review the configured HttpOnly policy and correlate it with the HTTPS restriction.

```text
RZ11 -> icf/set_HTTPonly_flag_on_cookies -> Display.
Record effective value and cookie categories covered according to local
parameter documentation. Reuse login/ticket_only_by_https evidence from
SAPABAP-AUTH-005, and the session status from SAPABAP-PRO-001.
Request existing sanitized application/proxy policy evidence for any
additional cookie attributes and documented exceptions.
```

**Notes:** Manual-only. Instance / Connection scope. Numeric modes have different cookie coverage; do not assume 1 enables protection. The HTTPS ticket setting is not a universal Secure flag for every application cookie. Do not collect cookies, session identifiers, HTTP headers with secrets or create requests.

**References:** [HTTP security session management](https://help.sap.com/saphelp_em700_ehp01/helpdata/en/bb/1bcf2122fd4a76948816b1342f20d7/content.htm), [Configuring ABAP server session security](https://help.sap.com/docs/SAP_FIORI_OVERVIEW/9b4ee51ce91e4a9cadd5e6d43c2992ba/2601665239086d2de10000000a44176d.html), [Working with RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-PRO-004 — HTTP Allowlist and Clickjacking Protection

Review the existing HTTP context policy for framing, redirects and other applicable contexts.

```text
Request existing sanitized UCONCOCKPIT -> HTTP allowlist evidence,
or use a confirmed local display-only view of an initialized scenario.
Record applicable context types, mode, client scope, summarized allowed
origin categories and broad entries or approved exceptions.
For older releases, use owner evidence of the applicable HTTP_WHITELIST
configuration and framework-specific activation prerequisites.
```

**Notes:** Manual-only. System / Client scope. Context availability and legacy versus UCON mechanisms depend on release and UI framework. A logging mode or allowlist entry alone does not establish enforcement. Do not run setup, switch modes, maintain allowlists or load a framed page. No full URL patterns. RFC UCON is covered separately by SAPABAP-INT-012.

**References:** [Manage HTTP allowlists](https://help.sap.com/docs/ABAP_PLATFORM_2021/1ca554ffe75a4d44a7bb882b5454236f/1bf4b153a58644c6b6ee618e95af3b3e.html), [Configuring HTTP context types](https://help.sap.com/docs/ABAP_PLATFORM_NEW/1ca554ffe75a4d44a7bb882b5454236f/ad6340c911164f639877e2dfb51d4b49.html), [Clickjacking framing protection](https://help.sap.com/docs/ABAP_PLATFORM_NEW/a7b390faab1140c087b8926571e942b7/638a3fd68d494a27b7fd8de01af3b0e1.html)

## SAPABAP-PRO-005 — CSRF Protection Configuration Evidence

Review existing protection policy for approved state-changing HTTP application interfaces.

```text
Request existing sanitized application-owner evidence for selected
SAP Gateway/OData or other applicable HTTP interfaces.
Record framework/release, configured CSRF mechanism, any compatibility
mode or exemption, and the scope of protected operations.
Correlate existing HTTP session evidence (SAPABAP-PRO-001/002).
```

**Notes:** Manual-only. Connection scope. Token-based protections depend on framework and release; a default SAP Gateway behavior is not proof that all custom endpoints use it. No token requests, captures, state-changing calls or behavioral tests.

**References:** [CSRF protection](https://help.sap.com/doc/saphelp_nw75/7.5.5/en-US/55/74ed6c93654ee4999b4d07cdda532c/content.htm), [Configuring ABAP server session security](https://help.sap.com/docs/SAP_FIORI_OVERVIEW/9b4ee51ce91e4a9cadd5e6d43c2992ba/2601665239086d2de10000000a44176d.html)

## SAPABAP-PRO-006 — Virus Scan Provider and Group Configuration

Inspect the existing Virus Scan Interface provider topology and configured group coverage.

```text
VSCAN / VSCANGROUP -> confirmed display-only configuration views,
where available; otherwise request existing sanitized owner evidence.
Record provider type (adapter/server), configured group assignments,
activation/status indicators where shown and coverage of approved instances.
Retain only provider categories, not endpoints or connection details.
```

**Notes:** Manual-only. System / Instance scope. Configured providers and group assignments do not prove availability or engine freshness. No provider initialization, start/stop, connection checks, scans or configuration changes.

**References:** [Virus Scan Interface transaction overview](https://help.sap.com/docs/ABAP_PLATFORM_NEW/1531c8a1792f45ab95a4c49ba16dc50b/4df581db472d41c4e10000000a42189c.html?version=202310.002), [Defining virus scan providers](https://help.sap.com/docs/ABAP_PLATFORM_NEW/1531c8a1792f45ab95a4c49ba16dc50b/4e0ad757da8a001ae10000000a42189c.html), [Configuration of the Virus Scan Interface](https://help.sap.com/docs/ABAP_PLATFORM_NEW/1531c8a1792f45ab95a4c49ba16dc50b/4df581e1472d41c4e10000000a42189c.html)

## SAPABAP-PRO-007 — Virus Scan Profile Coverage

Review whether selected application file-processing workflows are assigned active scan profiles.

```text
VSCANPROFILE -> confirmed display-only profile overview/details.
Select only profiles applicable to approved applications and file flows.
Record active/default flags, reference-profile relationships, configured
steps/group coverage and relevant file-policy categories where exposed.
Request owner evidence of application-to-profile mapping if unavailable.
```

**Notes:** Manual-only. System scope. A default profile or active flag alone does not establish that all upload/download flows call it. Resolve referenced profiles using existing display evidence; avoid raw provider parameters. No profile activation, test scan or file upload.

**References:** [Virus Scan Interface transaction overview](https://help.sap.com/docs/ABAP_PLATFORM_NEW/1531c8a1792f45ab95a4c49ba16dc50b/4df581db472d41c4e10000000a42189c.html?version=202310.002), [Defining virus scan profiles](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_FOR_SOH_740/3cd5ac93e7ec4690bd804f0d23fed9da/4e0ba5960499001be10000000a42189c.html), [Configuration of the Virus Scan Interface](https://help.sap.com/docs/ABAP_PLATFORM_NEW/1531c8a1792f45ab95a4c49ba16dc50b/4df581e1472d41c4e10000000a42189c.html)

## SAPABAP-PRO-008 — Virus Scan Operational Evidence

Review existing evidence of scanner readiness, updates and failure handling.

```text
Request existing sanitized operational records from the scanner and
application owners for a defined observation period.
Record engine/signature update timestamps or vendor-equivalent freshness,
provider health, scan coverage indicators, failures and documented behavior
when scanning is unavailable for selected file flows.
```

**Notes:** Manual-only. System / Instance scope, limited to approved application infrastructure. Do not connect to a scanner or run EICAR, diagnostic scans, traces or availability tests. Absence of recorded detections is not evidence that scanning occurred.

**References:** [Configuration of the Virus Scan Interface](https://help.sap.com/docs/ABAP_PLATFORM_NEW/1531c8a1792f45ab95a4c49ba16dc50b/4df581e1472d41c4e10000000a42189c.html), [Defining virus scan profiles](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_FOR_SOH_740/3cd5ac93e7ec4690bd804f0d23fed9da/4e0ba5960499001be10000000a42189c.html)

## SAPABAP-PRO-009 — Application Server File Access Restrictions

Review logical-file policy and assigned ABAP file access restrictions without accessing files.

```text
Request existing sanitized display evidence of applicable FILE/SFIL
logical file/path definitions and SPTH policy for approved file categories.
Record path restriction categories, configured read/write limitations
and authorization-group coverage; omit physical paths.
SUIM -> Roles -> By Authorization Values, restricted to approved roles:
review S_DATASET and S_PATH in display, recording activity and scope
categories using installed object documentation.
```

**Notes:** Manual-only. System / Client scope (configuration and role assignments respectively). Logical names do not prove application validation; SPTH and authorization checks have different applicability. OS permissions are separate. No AL11 browsing, file access, function calls or path-validation tests. Assigned roles are not effective access (SAPABAP-PRV-011).

**References:** [Protecting access using logical path and file names](https://help.sap.com/docs/ABAP_PLATFORM_NEW/621bb4e3951b4a8ca633ca7ed1c0aba2/4dd528e502a06599e10000000a15822b.html), [General checks for file access](https://help.sap.com/saphelp_snc70/helpdata/en/fc/eb3d69358411d1829f0000e829fbfe/content.htm), [Physical and logical file names](https://help.sap.com/docs/ABAP_PLATFORM_NEW/7bfe8cdcfbb040dcb6702dada8c3e2f0/9e49819d5b2a440fb508772494b9a473.html)

## SAPABAP-PRO-010 — External Operating System Command Restrictions

Review the approved external command policy and its execution/maintenance authorizations.

```text
Request existing sanitized SM69 display evidence for approved command
categories; record additional-parameter allowance, check-module presence
and documented ownership, not executable paths or argument strings.
SUIM -> Roles -> By Authorization Values, restricted to approved roles:
review S_LOG_COM scope and S_RZL_ADM maintenance activity separately.
Record scope categories and broad grants only.
```

**Notes:** Manual-only. System / Client scope. Configured command definitions and assigned authorizations are not proof of effective OS access or parameter validation. No SM49 execution, command tests, OS access or maintenance functions. No full command or parameter dumps.

**References:** [Maintaining external commands (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/b17bd20044a44edb9aa7830ee52ffac3/c43a607b505211d189550000e829fbbd.html?version=7.52.latest), [Authorizations for external commands (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/b17bd20044a44edb9aa7830ee52ffac3/c43a6061505211d189550000e829fbbd.html?version=7.52.13)

## SAPABAP-PRO-011 — Custom ABAP Security Analysis Evidence

Review existing static security-analysis coverage and exception handling for approved custom code.

```text
Request existing sanitized ATC / Code Vulnerability Analyzer evidence
from the development or application security owner.
Record check variant and security-check coverage, applicable licensing,
analysis date and code/release scope, summarized findings and exemption
approval/expiry. Record configured transport-release gate where applicable.
```

**Notes:** Manual-only. System scope; a central ATC system is separate unless explicitly authorized. Review existing artifacts only; no new runs, code export, remote analysis, exemptions or gate changes. A clean result is not proof that code is secure.

**References:** [SAP Code Vulnerability Analyzer](https://help.sap.com/docs/SAP_NETWEAVER_750/1a93b7a44ac146b5ad9b6fd95c1223cc/e6f9668fa26e4680955165acb2b0fb40.html), [ATC check setup](https://help.sap.com/docs/ABAP_PLATFORM_NEW/b5670aaaa2364a29935f40b16499972d/da0a010242104ab9b5cfbe2f02c6f01e.html)
