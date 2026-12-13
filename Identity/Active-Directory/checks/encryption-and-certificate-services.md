# Encryption and Certificate Services

[Domain script](../scripts/encryption-and-certificate-services.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

Automated checks inspect forest configuration metadata on the pinned DC only; all require -AllowForest and explicit check IDs. They do not contact CAs, retrieve certificates or initiate enrollment. Standalone CAs may not appear in directory inventory. Manual CA/PKI evidence requires separate approval of each CA or service.

This module has no default automated checks; specify an approved check ID. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`; preflight errors terminate before collection. For a denied or unavailable preflight record all affected checks as not run separately.

## AD-ENC-001 — Enterprise CA Publication Inventory

Retrieve visible enterprise enrollment service publication metadata.

```powershell
.\Identity\Active-Directory\scripts\encryption-and-certificate-services.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-ENC-001 -AllowForest
```

**Notes:** Opt-in. Forest scope. Named forest-wide inventory. Published objects can be stale; absence is not evidence that no CA exists. No CA connection.

**References:** [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject), [pKIEnrollmentService schema](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adsc/208d42e8-1932-4767-87c5-b8511991e69b)

## AD-ENC-002 — Certificate Template Inventory

Retrieve visible certificate template names and schema versions.

```powershell
.\Identity\Active-Directory\scripts\encryption-and-certificate-services.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-ENC-002 -AllowForest
```

**Notes:** Opt-in. Forest scope. Named inventory. A template object does not establish publication, enrollability or effective configuration. No certificates or security descriptors.

**References:** [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject), [pKICertificateTemplate schema](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adsc/db4b45f7-e57a-4ae1-9b8f-1b107b69d98c), [Certificate template concepts](https://learn.microsoft.com/en-us/windows-server/identity/ad-cs/certificate-template-concepts)

## AD-ENC-003 — Published Certificate Template Assignments

Retrieve directory-side template publication associations.

```powershell
.\Identity\Active-Directory\scripts\encryption-and-certificate-services.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-ENC-003 -AllowForest
```

**Notes:** Opt-in. Forest scope. Named inventory. Multi-valued attributes may be incomplete due to visibility or range limits; reconcile with existing CA evidence. No template resolution or remote CA queries.

**References:** [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject), [pKIEnrollmentService schema](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adsc/208d42e8-1932-4767-87c5-b8511991e69b), [Certificate template management](https://learn.microsoft.com/en-us/windows-server/identity/ad-cs/manage-certificate-templates)

## AD-ENC-004 — Certificate Template Enrollment and Modification Authorization

Review access to approved published templates.

```text
Use existing sanitized Certificate Templates MMC Security evidence for selected
templates. Review Read, Enroll, Autoenroll, ownership, write and security-change
rights against intended users and administrators. Correlate with AD-ENC-003
and owner-reviewed effective group membership.
```

**Notes:** Manual only. Forest scope. Separate forest approval; no ACL dump, cross-domain expansion, enrollment or access test. Direct permissions are not effective access.

**References:** [Certificate template management](https://learn.microsoft.com/en-us/windows-server/identity/ad-cs/manage-certificate-templates), [Certificate security posture assessments](https://learn.microsoft.com/en-us/defender-for-identity/security-assessment-edit-misconfigured-acl)

## AD-ENC-005 — Certificate Subject and Issuance Policy

Review issuance restrictions for approved certificate templates.

```text
Obtain existing template General, Subject Name, Extensions and Issuance
Requirements evidence. Review certificate purpose, subject identity source,
application policies/EKUs, approval and authorized signature requirements
against intended relying parties and permitted enrollment populations.
```

**Notes:** Manual only. Forest scope. No issuance or identity substitution tests. Configuration alone does not establish what a relying party accepts. Correlate with AD-AUTH-010.

**References:** [Certificate template management](https://learn.microsoft.com/en-us/windows-server/identity/ad-cs/manage-certificate-templates), [Certificate template concepts](https://learn.microsoft.com/en-us/windows-server/identity/ad-cs/certificate-template-concepts), [Certificate security posture assessments](https://learn.microsoft.com/en-us/defender-for-identity/security-assessment-edit-misconfigured-acl)

## AD-ENC-006 — CA Administration and Enrollment Authority

Review effective separation of CA administrative and issuance roles.

```text
Request existing CA Security and policy-module evidence: administrative rights,
certificate manager rights, request permissions, manager restrictions, enrollment
agent restrictions and role separation where applicable. Correlate with template
authorization and documented exceptions.
```

**Notes:** Manual only. CA host scope. No remote CA administration, approval actions, ACL changes or requests.

**References:** [CA administration and auditing](https://learn.microsoft.com/en-us/windows-server/identity/ad-cs/secure-delegate-audit-certification-authority), [Certificate template management](https://learn.microsoft.com/en-us/windows-server/identity/ad-cs/manage-certificate-templates)

## AD-ENC-007 — Certificate Enrollment Endpoint Protection

Review existing security settings for deployed enrollment interfaces.

```text
Obtain existing owner evidence for applicable RPC, Web Enrollment, CES/CEP and
NDES interfaces. Review authorized client populations, transport protection,
authentication, applicable channel-binding/Extended Protection settings and
network restrictions. Record unsupported modes and exceptions.
```

**Notes:** Manual only. CA host scope. No HTTP requests, RPC calls, enrollment, certificate retrieval or relay testing.

**References:** [Certificate security posture assessments](https://learn.microsoft.com/en-us/defender-for-identity/security-assessment-edit-misconfigured-acl), [CA administration and auditing](https://learn.microsoft.com/en-us/windows-server/identity/ad-cs/secure-delegate-audit-certification-authority)

## AD-ENC-008 — CA Key Protection and Cryptographic Lifecycle

Review cryptographic policy and key custody for approved CAs.

```text
Request existing sanitized PKI inventory and key-management evidence: CA type,
algorithm, key size, signature policy, certificate validity, provider/HSM use,
key export controls, renewal procedures and administrative custody.
```

**Notes:** Manual only. CA host scope. Do not collect key material, key containers, certificates or backup payloads. CA policy is not proof of key custody.

**References:** [CA administration and auditing](https://learn.microsoft.com/en-us/windows-server/identity/ad-cs/secure-delegate-audit-certification-authority), [Certificate template concepts](https://learn.microsoft.com/en-us/windows-server/identity/ad-cs/certificate-template-concepts)

## AD-ENC-009 — Directory PKI Trust and Revocation Evidence

Review trust publication and certificate validation dependencies.

```text
Obtain existing owner-reviewed evidence of approved root/intermediate trust,
NTAuth publication, certificate revocation publication and freshness, relying-party
validation requirements and trust change authorization. Record status and dates
without retrieving certificate blobs or endpoint URLs.
```

**Notes:** Manual only. Forest scope. Forest approval required; external or CA-side evidence separately approved. No CRL/AIA fetching or certificate validation traffic.

**References:** [CA administration and auditing](https://learn.microsoft.com/en-us/windows-server/identity/ad-cs/secure-delegate-audit-certification-authority), [Certificate security posture assessments](https://learn.microsoft.com/en-us/defender-for-identity/security-assessment-edit-misconfigured-acl)

## AD-ENC-010 — LDAP TLS and Kerberos Cryptographic Protection Evidence

Review applied cryptographic settings and compatibility for directory traffic.

```text
Use existing approved DC certificate inventory, Schannel configuration and
Kerberos policy/telemetry summaries. Review TLS protocol/cipher settings, certificate
validity and intended service identities, and observed permitted Kerberos encryption
types. Correlate with AD-AUTH-002, AD-AUTH-003 and AD-AUTH-005.
```

**Notes:** Manual only. DC scope. No handshake, ticket request, certificate dump or raw traffic capture. LDAP signing and TLS encryption are distinct controls.

**References:** [AD domain and trust firewall requirements](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/config-firewall-for-ad-domains-and-trusts), [Audit recommendations](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/audit-policy-recommendations)
