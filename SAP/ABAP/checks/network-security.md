# Network Security

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Menus and parameter availability vary by release and kernel. If a display-only path is unavailable, stop and record the limitation; never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, run tests, create jobs, install reports, enable GUI scripting or change settings as part of these procedures. Normal transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary profile dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only. For ICM parameters, use SMICM profile-parameter display on releases where RZ11 does not expose the current ICM values (notably ABAP Platform 2025 vector parameters). Use only existing local display access; if it is unavailable or values are not exposed, request a sanitized existing owner extract. Never enter parameter change functions. For indexed parameters, use only indices from the approved configuration inventory; do not assume index 0 is exhaustive. Do not retain full parameter strings containing unrelated or sensitive data.

## SAPABAP-NET-001 — ICM Listener Inventory

Observe the ICM services configured on the approved application server.

```text
SMICM -> Goto -> Services (service display only).
Record approved service protocols, port or service number, and active state
where shown; record instance and observation time.
Record binding category (loopback, specific interface or unspecified/all)
only when visible and unambiguous. Do not retain raw host addresses.
Exit without creating, changing or deleting services.
```

**Notes:** Manual-only. Instance scope. A displayed service is not proof of external reachability or firewall enforcement. The ICM list is not a complete host socket inventory and does not cover every SAP kernel component. No port scanning, connection probing or OS enumeration.

**References:** [ICM service display](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e73bba71770e4c0ca5fb2a3c17e8e229/4937ffd2e8090c31e10000000a42189c.html?locale=en-US&state=PRODUCTION&version=202310.latest), [ICM parameter reference (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/077f95b579a0474fbef5d520be10b680/264e0677f391432fb0af513731bbf58d.html)

## SAPABAP-NET-002 — ICM Listener Binding and Access Restrictions

Inspect configured listener-level interface bindings and ACL references.

```text
Using the approved listener index inventory, display each applicable
icm/server_port_<xx> in SMICM profile parameter display or RZ11, as supported.
Record PROT, binding category from HOST, and whether ACLFILE is configured.
Request existing sanitized owner evidence of applicable ACL rule coverage,
default handling, loaded state and intended source zones.
Compare configuration with the approved service inventory.
```

**Notes:** Manual-only. Instance scope. ACL file reference or binding alone does not establish effective filtering. Interpret omitted fields according to installed-release defaults. Do not read arbitrary files, retain rule addresses or reload ACLs. If runtime policy is unavailable, record partial evidence.

**References:** [ICM server port parameters](https://help.sap.com/docs/SAP_NETWEAVER_740/683d6a1797a34730a6e005d1e8de6f22/c0fb25665548424b824cdf6efcfcca30.html), [ICM parameter reference (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/077f95b579a0474fbef5d520be10b680/264e0677f391432fb0af513731bbf58d.html), [ABAP Platform 2025 parameter changes](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/5ccabdb46ed34aeba508182724c1d248.html)

## SAPABAP-NET-003 — HTTP-to-HTTPS Redirection Policy

Inspect configured redirects for approved HTTP entry points.

```text
Using the approved configuration index list, display icm/HTTP/redirect_<xx>
in SMICM profile parameter display or RZ11, as supported.
Record source/destination protocol and approved route coverage category
(all, selected or unknown); omit host names, full URLs and query strings.
If redirection occurs upstream, request existing sanitized owner evidence.
Compare with the approved HTTP service inventory.
```

**Notes:** Manual-only. Instance / Connection scope. A redirect is not equivalent to disabling plaintext listeners, protecting the initial request or requiring HTTPS for every route. No HTTP requests, URL visits or redirect tests.

**References:** [HTTP redirect parameters](https://help.sap.com/docs/SAP_S4HANA_ON-PREMISE/0c333adb55cd4dbf8e92a5175703224c/ae96456bef5d4874992ee2036f403c04.html?locale=en-US&state=PRODUCTION&version=2023.latest), [ICM parameter reference (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/077f95b579a0474fbef5d520be10b680/264e0677f391432fb0af513731bbf58d.html), [ABAP Platform 2025 parameter changes](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/5ccabdb46ed34aeba508182724c1d248.html)

## SAPABAP-NET-004 — ICF Service Activation Status

Inspect activation state of selected approved ICF services and parent nodes.

```text
SICF -> service hierarchy -> restrict to the approved virtual host and
service paths using available selection filters; display only.
Record service alias/category, own activation status and relevant ancestor
activation status where visible. Use existing owner extracts if the view
cannot be limited to the approved services.
Do not retain unapproved paths or execute Test Service.
```

**Notes:** Manual-only. System scope. ICF activation does not prove network reachability, authenticated use or service authorization. Parent activation affects availability. Avoid full service-tree exports, activation/deactivation and service tests. Integration-specific authentication and permissions are reviewed separately.

**References:** [Active ICF services](https://help.sap.com/saphelp_snc70/helpdata/en/46/d28dfa34bb12bee10000000a1553f7/content.htm?no_cache=true), [Network security for AS ABAP (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/d0739d980ecf42ae9f3b4c19e21a4b6e/7dd560501c2ff015e10000000a44176d.html)

## SAPABAP-NET-005 — ICF Service Transport Security Requirements

Review HTTPS requirements for approved ICF services.

```text
SICF -> select the approved service or node in display mode only.
Open Service Data -> Security Requirements (where supported).
Record Standard/SSL or equivalent setting and applicable inherited setting
from approved parent nodes, if determinable without changing configuration.
If the release does not provide safe display access, request existing owner evidence.
```

**Notes:** Manual-only. System scope. Review transport requirement only; do not inspect stored logon credentials or service-user data. Standard does not prove actual plaintext traffic, and SSL does not prove proxy-to-backend encryption or authorization. Correlate with SAPABAP-ENC-009 where applicable. No service invocation.

**References:** [ICF security requirements](https://help.sap.com/saphelp_gbt10/helpdata/en/48/d1830cf6c96745e10000000a421937/content.htm?no_cache=true), [Active ICF services](https://help.sap.com/saphelp_snc70/helpdata/en/46/d28dfa34bb12bee10000000a1553f7/content.htm?no_cache=true)

## SAPABAP-NET-006 — Message Server Port Separation

Review separation of internal application-server traffic and external message-server access.

```text
RZ11 -> display each parameter separately, where available:
rdisp/msserv
rdisp/msserv_internal
Record current value or configured service category and instance.
Request existing approved message-server/ASCS runtime and profile evidence
for actual internal/external listeners and any HTTP(S) listener configuration
(ms/server_port_<xx>, where applicable). Record protocol and port only.
```

**Notes:** Manual-only. System / Instance scope. Application-server profile values alone do not prove the actual message-server listener state; central services require separate approved evidence. A dedicated internal port is not a firewall. Do not switch instances, open message-server admin functions or probe ports.

**References:** [Message server security settings](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/621bb4e3951b4a8ca633ca7ed1c0aba2/47c56a6938fb2d65e10000000a42189c.html?q=Message+server&version=7.52.8), [Message server parameters](https://help.sap.com/saphelp_snc700_ehp04/helpdata/en/47/c259ba6dcb2fe2e10000000a42189d/content.htm?no_cache=true), [Working with RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)

## SAPABAP-NET-007 — Message Server Access Control Evidence

Review configured message-server ACLs and registration/administration access restrictions.

```text
Request existing sanitized runtime/profile evidence from the approved
message-server owner for applicable settings:
ms/acl_info
ms/acl_file_int
ms/acl_file_ext
ms/acl_file_admin
Record presence, applicable port/function, loaded state and summarized
rule coverage by approved source category; include secure internal
communication evidence and documented exceptions where relevant.
```

**Notes:** Manual-only. System scope. Owner-evidence-only. ACL purposes and availability differ by release and port type; do not assume all four are present. Registration restrictions, network access and admin access are distinct. File path presence is not proof of enforcement. Do not read raw ACLs, register clients, access remote admin interfaces or reload files.

**References:** [Message server security settings](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/621bb4e3951b4a8ca633ca7ed1c0aba2/47c56a6938fb2d65e10000000a42189c.html?q=Message+server&version=7.52.8), [Message server parameters](https://help.sap.com/saphelp_snc700_ehp04/helpdata/en/47/c259ba6dcb2fe2e10000000a42189d/content.htm?no_cache=true)

## SAPABAP-NET-008 — ICM Web Administration Exposure Policy

Inspect configured web-based administration access restrictions.

```text
Using the approved configuration index inventory, display
icm/HTTP/admin_<xx> in SMICM parameter display or RZ11, as supported.
Record whether configured; summarize PORT, HOST, CLIENTHOST, ALLOWPUB
and AUTHFILE presence where available, without retaining paths or addresses.
Request existing owner evidence of permitted administrative source zones
and upstream access restrictions.
```

**Notes:** Manual-only. Instance scope. Interpret defaults with installed-release documentation. Public monitor access and authenticated administration are distinct. A credential-file reference does not prove authentication enforcement. Do not open admin URLs, read authentication files or test anonymous access. Web Dispatcher administration is only included through separately authorized owner evidence.

**References:** [ICM HTTP administration parameters](https://help.sap.com/docs/PRODUCT_ID/0c333adb55cd4dbf8e92a5175703224c/304760abf053427fbc748c1d850d8211.html), [ICM parameter reference (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/077f95b579a0474fbef5d520be10b680/264e0677f391432fb0af513731bbf58d.html), [ABAP Platform 2025 parameter changes](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/5ccabdb46ed34aeba508182724c1d248.html)

## SAPABAP-NET-009 — Network Segmentation and Perimeter Control Evidence

Review approved network boundaries protecting AS ABAP services.

```text
Request existing sanitized network diagrams and approved firewall,
SAProuter and Web Dispatcher/reverse-proxy policy evidence where applicable.
Record permitted source/destination zone categories, service purpose,
management-plane restrictions, inbound/outbound policy and exceptions.
Compare with approved ICM, message-server and other owner-supplied
service inventory; record missing coverage and evidence dates.
```

**Notes:** Manual-only. System / Connection scope. Landscape-wide coverage requires separate authorization. SAProuter and proxy filtering supplement rather than replace network controls. A diagram or policy is not proof of runtime enforcement. Do not collect raw route strings, passwords, IP ranges or complete rulesets; no external connections, firewall changes or network scans. Gateway-specific ACLs are deferred to RFC and Integration Security.

**References:** [Network and communication security](https://help.sap.com/docs/PRODUCT_ID/621bb4e3951b4a8ca633ca7ed1c0aba2/492f0050d5ac612fe10000000a44176d.html), [SAProuter security boundary](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e245703406684d8a81812f4c6334eb2f/487612ed5ca5055ee10000000a42189b.html), [Network security for AS ABAP (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/d0739d980ecf42ae9f3b4c19e21a4b6e/7dd560501c2ff015e10000000a44176d.html)
