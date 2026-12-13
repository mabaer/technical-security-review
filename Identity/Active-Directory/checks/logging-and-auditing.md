# Logging and Auditing

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

All checks are manual only. Use existing sanitized DC, CA or monitoring-owner evidence; separately approve each host and log source. Host-local logging configuration is covered by the Windows platform. Do not query remote event logs or export event payloads.

No domain script is supplied because all checks are manual only.

## AD-LOG-001 — Domain Controller Effective Audit Policy

Review effective advanced audit policy for approved DCs.

```text
Use existing auditpol /get /category:* output or equivalent owner evidence for each approved DC.
Record success/failure settings for account logon, account management, DS access,
logon/logoff, policy change and system events. Compare with the intended baseline.
Record the effective advanced/basic policy precedence setting and timestamp.
```

**Notes:** Manual only. DC scope. Do not run commands remotely or refresh policy. Configured GPO alone is insufficient.

**References:** [Advanced audit policy](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/advanced-audit-policy-configuration), [Audit recommendations](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/audit-policy-recommendations)

## AD-LOG-002 — Directory Object Audit Coverage

Review whether selected directory objects have suitable audit SACLs.

```text
Request existing owner-reviewed SACL evidence for approved critical objects and OUs.
Record covered principal classes, success/failure, access types, attribute scope
and inheritance; correlate with effective Directory Service Access/Changes policy.
```

**Notes:** Manual only. Domain scope. No ACL sweep or security descriptor export. Audit events depend on both policy and applicable SACL.

**References:** [Audit directory service changes](https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/audit-directory-service-changes), [Identity event collection](https://learn.microsoft.com/en-us/defender-for-identity/deploy/configure-windows-event-collection)

## AD-LOG-003 — Authentication and Account Event Coverage

Review existing evidence of authentication and account-management events.

```text
Use existing bounded aggregate reports for approved DCs and time window.
Review Kerberos ticket (4768/4769), preauthentication failure (4771), credential
validation (4776), account lifecycle and privileged group change event coverage.
Record counts, last-seen timestamps and expected source population.
```

**Notes:** Manual only. DC scope. No ticket requests or account changes. Event IDs are examples, not exhaustive; missing events may reflect no activity or collection gaps.

**References:** [Advanced audit policy](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/advanced-audit-policy-configuration), [Audit recommendations](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/audit-policy-recommendations)

## AD-LOG-004 — Directory Change and Privileged Operation Events

Review existing evidence for directory changes and sensitive operations.

```text
Request sanitized aggregate evidence for directory modification (5136), creation
(5137), deletion (5141) and directory object access (4662), where applicable.
Correlate with AD-LOG-002 and approved monitoring of critical objects. Record
coverage, report window, missing sources and review ownership.
```

**Notes:** Manual only. DC scope. No raw event XML, attribute values, object names or replication activity generation.

**References:** [Event 5136](https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/event-5136), [Audit directory service changes](https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/audit-directory-service-changes), [Identity event collection](https://learn.microsoft.com/en-us/defender-for-identity/deploy/configure-windows-event-collection)

## AD-LOG-005 — Directory Service and Authentication Diagnostic Logging

Review existing directory-service and authentication diagnostic coverage.

```text
Review owner evidence of Directory Service, System and applicable NTLM/Kerberos
diagnostic channels. Record relevant LDAP signing/channel-binding event coverage,
configured diagnostic levels, recent aggregate event counts and retention.
```

**Notes:** Manual only. DC scope. No diagnostic level changes or event generation. Verbose diagnostics can contain sensitive metadata and cause overhead. Correlate with AD-AUTH-002 and AD-AUTH-003.

**References:** [Identity event collection](https://learn.microsoft.com/en-us/defender-for-identity/deploy/configure-windows-event-collection), [Advanced audit policy](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/advanced-audit-policy-configuration)

## AD-LOG-006 — Certificate Services Audit Coverage

Review CA audit settings and observed event coverage.

```text
Request existing CA audit filter and effective Certification Services audit policy
evidence for approved CAs. Review administrative changes, certificate issuance,
revocation and CA configuration event coverage using aggregate reports.
```

**Notes:** Manual only. CA host scope. Conditional on AD CS. Both CA filter and host audit policy matter. No CA contact, requests or private key access.

**References:** [CA administration and auditing](https://learn.microsoft.com/en-us/windows-server/identity/ad-cs/secure-delegate-audit-certification-authority), [Advanced audit policy](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/advanced-audit-policy-configuration)

## AD-LOG-007 — Audit Log Capacity Retention and Access

Review whether identity audit evidence is retained and protected.

```text
Obtain existing channel configuration and retention reports for approved hosts.
Record capacity, overwrite/archive policy, observed retention window, authorized
read/write/clear permissions and existing log-clear or collection-gap findings.
```

**Notes:** Manual only. DC / CA host scope. No log export, clearing, or remote channel query. Local settings belong to Windows; this check reviews identity source coverage.

**References:** [Audit recommendations](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/audit-policy-recommendations), [Windows Event Forwarding](https://learn.microsoft.com/en-us/windows/security/operating-system-security/device-management/use-windows-event-forwarding-to-assist-in-intrusion-detection)

## AD-LOG-008 — Central Identity Monitoring Coverage

Review forwarding and monitoring across the approved identity estate.

```text
Request existing source coverage and delivery-health reports for approved DCs,
CAs and identity infrastructure. Record expected vs reporting sources, event
classes, last delivery, delay, retention and monitoring ownership. Review existing
alerts for collection interruption and security-sensitive changes.
```

**Notes:** Manual only. Domain scope. No SIEM connection, raw log payload or synthetic event. Forwarding configuration is not proof of receipt.

**References:** [Windows Event Forwarding](https://learn.microsoft.com/en-us/windows/security/operating-system-security/device-management/use-windows-event-forwarding-to-assist-in-intrusion-detection), [Identity event collection](https://learn.microsoft.com/en-us/defender-for-identity/deploy/configure-windows-event-collection)
