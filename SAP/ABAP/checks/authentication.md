# Authentication

**Scope and prerequisites:** Draft procedures for classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises systems (including SAP S/4HANA). Private-edition deployments are conditional on customer access and contractual scope; public cloud, AS Java and SAP HANA database administration are not covered. No SAP runtime validation has been performed. Use an existing authorized SAP GUI session and display-only permissions. Verify the approved SID, client, instance and role before collection. System-wide metadata can extend beyond the current client; collect it only with explicit system-level authorization. Menus and parameter availability vary by release and kernel. If a display-only path is unavailable, stop and record the limitation; never elevate permissions or switch to edit mode. Do not start another session, log on to another client/instance, run tests, create jobs, install reports, enable GUI scripting or change settings as part of these procedures. Normal transaction processing and logging may occur. Record the check ID, UTC collection time, repository revision, scope, context and collection status. Retain only the named evidence fields in approved storage outside the repository; redact unnecessary identities and infrastructure identifiers. No full-screen exports, arbitrary profile dumps, credentials, hashes, tokens or private keys. Missing fields or denied access are not evidence of a secure configuration. All checks in this module are manual-only.

## SAPABAP-AUTH-001 — Automatic SAP* Emergency User Configuration

Inspect the profile control governing the special automatic SAP* identity.

```text
RZ11 -> display each parameter separately:
login/no_automatic_user_sapstar
Record current values, units (where applicable), availability and instance.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. A value of 1 disables the automatic mechanism; 0 permits it subject to the absence of the SAP* user master in the relevant client. The configured SAP* account is a separate identity to review in User Management. Correlate with existing approved client-specific account evidence; do not delete, unlock, activate or try to log on as SAP*. An unavailable parameter is not a secure result.

**References:** [SAP logon and password profile parameters (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/f7dd32926c1c4fcf889a4303d833a22b/4ac3f18f8c352470e10000000a42189c.html), [Securing SAP* against misuse](https://help.sap.com/saphelp_gbt10/helpdata/en/4f/3eb3f249aa2eb5e10000000a42189c/content.htm?no_cache=true)

## SAPABAP-AUTH-002 — Password Logon Availability and Exceptions

Review the instance defaults for accepting password-based logons.

```text
RZ11 -> display each parameter separately:
login/disable_password_logon
login/password_logon_usergroup
Record current values, units (where applicable), availability and instance.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. Interpret the group exception and disable mode together using installed-release documentation. Assigned security policies may replace applicable profile controls; see SAPABAP-PWD-008 and -009. Record only the approved group identifier, not group membership or credentials. This does not prove that SSO is enforced for every protocol.

**References:** [SAP logon and password profile parameters (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/f7dd32926c1c4fcf889a4303d833a22b/4ac3f18f8c352470e10000000a42189c.html), [Parameters replaced by security policies](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e815bb97839a4d83be6c4fca48ee5777/fb856430315d4769ac045e03d0670300.html)

## SAPABAP-AUTH-003 — Failed Logon Session Termination

Inspect the threshold for ending a logon session after unsuccessful password attempts.

```text
RZ11 -> display each parameter separately:
login/fails_to_session_end
Record current values, units (where applicable), availability and instance.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. This is distinct from an account lock threshold (SAPABAP-PWD-005). Do not generate failed attempts or infer actual lock state from this setting.

**References:** [SAP logon and password profile parameters (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/f7dd32926c1c4fcf889a4303d833a22b/4ac3f18f8c352470e10000000a42189c.html)

## SAPABAP-AUTH-004 — Multiple SAP GUI Logon Policy

Review restrictions and exceptions for simultaneous dialog logons.

```text
RZ11 -> display each parameter separately:
login/disable_multi_gui_login
login/multi_login_users
Record the disable setting and whether an exception list is nonempty.
Do not record exception-list contents. Record instance and availability.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. Applies to the documented dialog logon behavior, not all HTTP, RFC or background sessions. A nonempty exception list does not show which exceptions are justified. Request minimized owner evidence if necessary.

**References:** [SAP logon and password profile parameters (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/f7dd32926c1c4fcf889a4303d833a22b/4ac3f18f8c352470e10000000a42189c.html)

## SAPABAP-AUTH-005 — SSO Ticket Issuance and Acceptance Policy

Review the configuration of SAP logon and assertion tickets.

```text
RZ11 -> display each parameter separately:
login/accept_sso2_ticket
login/create_sso2_ticket
login/ticket_expiration_time
login/ticket_only_by_https
Record current values, units (where applicable), availability and instance.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. Interpret issuance modes separately: logon tickets and assertion tickets have different semantics. HTTPS restriction and expiration do not independently establish trust validation, secure cookie behavior, or actual ticket use. Do not issue, capture or replay a ticket.

**References:** [SSO ticket parameters](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e815bb97839a4d83be6c4fca48ee5777/09adc1073ccf4a838d4d241c49384955.html), [SAP logon and password profile parameters (7.52)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/f7dd32926c1c4fcf889a4303d833a22b/4ac3f18f8c352470e10000000a42189c.html)

## SAPABAP-AUTH-006 — SNC Logon Authentication Policy

Inspect SNC activation and acceptance of GUI connections without SNC authentication.

```text
RZ11 -> display each parameter separately:
snc/enable
snc/accept_insecure_gui
Record current values, units (where applicable), availability and instance.
Exit without selecting Change Value.
```

**Notes:** Manual-only. Instance scope. SNC authentication and encryption enforcement are distinct; assess snc/only_encrypted_gui and data protection levels in Encryption/Network Security. Password logon and user-specific SNC settings also matter. Do not inspect SNC identities or launch a new connection.

**References:** [SNC activation](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e73bba71770e4c0ca5fb2a3c17e8e229/59e74eec7c394322869c752947412bb2.html?version=202310.000), [SNC GUI logon policy](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e73bba71770e4c0ca5fb2a3c17e8e229/73a4ff9663cb4914b7abb738db27e62c.html?version=202310.000), [SNC encryption enforcement](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e73bba71770e4c0ca5fb2a3c17e8e229/dcfc76d5dd204cd29969cd52ceac4d7d.html)

## SAPABAP-AUTH-007 — SAML 2.0 Trust and Authentication Policy

Review the configured SAML service provider and identity provider trust for the approved client.

```text
Use existing approved, sanitized SAML2 configuration evidence from the owner.
If an authorized SAML2 display session already exists, inspect Local Provider
and Trusted Providers without switching to edit mode.
Record provider enabled state, trusted provider count, signature requirements,
assertion encryption policy, identity mapping category and authentication context policy
where shown. Do not retain provider URLs, assertions, certificates or identifiers.
```

**Notes:** Manual-only. Client scope. SAML2 may open a browser session. Do not launch it as part of this procedure; use existing display evidence or record unavailable. Do not enable a provider, import metadata, contact the IdP, run a test logon or export trust material. Configured authentication contexts do not independently prove IdP MFA or enforcement.

**References:** [SAML identity provider trust](https://help.sap.com/docs/PRODUCT_ID/e815bb97839a4d83be6c4fca48ee5777/4ab6e4323fec6d83e10000000a42189c.html), [Service provider general settings](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e815bb97839a4d83be6c4fca48ee5777/9810136afbd94e19b94873f3f8b65832.html)

## SAPABAP-AUTH-008 — Certificate Authentication and Mapping Indicators

Inspect rule-based certificate mapping configuration and existing mapping evidence.

```text
RZ11 -> display each parameter separately:
login/certificate_mapping_rulebased
Record current values, units (where applicable), availability and instance.
Exit without selecting Change Value.
For the approved client, use existing CERTRULE display evidence or open
CERTRULE only if its display-only mode is available.
Record mapping rule presence, mapping categories and owner-approved scope.
Do not capture certificate subjects, issuers, user identifiers or rule expressions.
```

**Notes:** Manual-only. Instance / Client scope. A mapping rule is not proof of certificate trust or successful authentication. Review certificate trust and endpoint authentication separately. Do not import certificates, change rules or execute mapping tests.

**References:** [Certificate mapping configuration and CERTRULE display](https://help.sap.com/docs/PRODUCT_ID/00f68c2e08b941f081002fd3691d86a7/80140fff3260494fb8eb45ca4c2d744a.html?locale=en-US), [Working with RZ11](https://help.sap.com/docs/ABAP_PLATFORM_NEW/e067931e0b0a4b2089f4db327879cd55/f0dfd1664ea548bfa5633f5a74eb61e3.html)
