# Authentication

[Domain script](../scripts/authentication.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

This module has no default checks; use an explicitly approved opt-in ID or a manual procedure. For a particular check use the invocation below. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`; preflight errors terminate before collection. For a denied or unavailable preflight record all affected checks as not run separately.

## AD-AUTH-001 — Domain Kerberos Ticket Policy

Inspect the effective domain Kerberos ticket policy.

```text
Use existing domain policy and DC resultant-policy evidence for:
Computer Configuration > Windows Settings > Security Settings >
Account Policies > Kerberos Policy.
Record Enforce user logon restrictions, maximum service/user ticket lifetimes,
maximum renewal lifetime and maximum clock synchronization tolerance.
```

**Notes:** Manual only. Domain / DC scope. Domain Kerberos policy is enforced by KDCs; individual authentication policies and Protected Users may alter behavior. Do not request or renew tickets to test settings.

**References:** [Kerberos policy](https://learn.microsoft.com/en-us/windows/win32/secauthn/kerberos-policy), [Kerberos overview](https://learn.microsoft.com/en-us/windows-server/security/kerberos/kerberos-authentication-overview)

## AD-AUTH-002 — LDAP Server Signing Requirements

Inspect the effective LDAP signing policy on an approved DC.

```text
Review existing DC resultant-policy evidence for Security Options:
Domain controller: LDAP server signing requirements.
For Server 2025, also inspect LDAP server signing requirements enforcement.
Record DC version, deployment/upgrade context, applied values and policy source.
```

**Notes:** Manual only. DC scope. Server 2025 new-deployment defaults and upgraded installations differ; its enforcement policy is separate. No LDAP binds, unsigned bind attempts or policy changes. Client settings and TLS are distinct.

**References:** [LDAP signing](https://learn.microsoft.com/en-us/windows-server/identity/manage-ldap-signing-group-policy), [LDAP signing overview](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/ldap-signing)

## AD-AUTH-003 — LDAP Channel Binding Requirements

Inspect the effective LDAP server channel binding policy.

```text
Review existing DC resultant-policy evidence for Security Options:
Domain controller: LDAP server channel binding token requirements.
Record effective value, version and policy source; corroborate with approved
existing summarized channel-binding events if available.
```

**Notes:** Manual only. DC scope. Channel binding is distinct from signing and applies to supported TLS-protected authentication. No bind tests, event generation or raw event exports.

**References:** [LDAP channel binding](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/ldap-channel-binding)

## AD-AUTH-004 — Domain NTLM Restrictions and Exceptions

Inspect domain-wide NTLM restrictions and related auditing.

```text
Review existing DC resultant-policy evidence for Security Options:
Network security: Restrict NTLM: NTLM authentication in this domain.
Network security: Restrict NTLM: Audit NTLM authentication in this domain.
Network security: Restrict NTLM: Add server exceptions in this domain.
Record effective modes and an approved minimized exception summary.
```

**Notes:** Manual only. Domain / DC scope. Configured restrictions are not actual NTLM usage. Host incoming/outgoing restrictions are separately covered by WIN-AUTH-007. No authentication attempts.

**References:** [Restrict NTLM in this domain](https://learn.microsoft.com/en-us/windows/security/threat-protection/security-policy-settings/network-security-restrict-ntlm-ntlm-authentication-in-this-domain)

## AD-AUTH-005 — Kerberos Encryption Policy and Compatibility

Inspect KDC and domain policy for Kerberos encryption types.

```text
Obtain existing DC resultant-policy evidence for Security Options:
Network security: Configure encryption types allowed for Kerberos.
Correlate with approved existing KDC encryption policy and account-encryption
compatibility evidence; record version and policy provenance.
```

**Notes:** Manual only. Domain / DC scope. Do not infer negotiated encryption from policy or account flags alone. Server 2025 no longer honors the legacy LSA Kerberos SupportedEncryptionTypes registry setting. See WIN-AUTH-003 for host-local policy. No ticket extraction or requests.

**References:** [Kerberos overview](https://learn.microsoft.com/en-us/windows-server/security/kerberos/kerberos-authentication-overview), [Kerberos RC4 detection and remediation](https://learn.microsoft.com/en-us/windows-server/security/kerberos/detect-remediate-rc4-kerberos)

## AD-AUTH-006 — Authentication Policy Inventory

Retrieve visible authentication policy names, enforcement state and user TGT lifetime.

```powershell
.\Identity\Active-Directory\scripts\authentication.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-AUTH-006 -AllowForest
```

**Notes:** Opt-in. Forest scope. Authentication policies are stored in the forest configuration partition. Requires forest approval. No conditions/SDDL or individual account assignments are emitted. Policy existence or Enforce alone does not establish applicability.

**References:** [Get-ADAuthenticationPolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adauthenticationpolicy), [Authentication policies and silos](https://learn.microsoft.com/en-us/windows-server/security/credentials-protection-and-management/authentication-policies-and-authentication-policy-silos)

## AD-AUTH-007 — Authentication Policy Silo Inventory

Retrieve visible silo names, enforcement state and associated policy references.

```powershell
.\Identity\Active-Directory\scripts\authentication.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-AUTH-007 -AllowForest
```

**Notes:** Opt-in. Forest scope. Forest approval required; names and references are sensitive. Does not emit silo membership or evaluate access conditions. Does not follow policy references.

**References:** [Get-ADAuthenticationPolicySilo](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adauthenticationpolicysilo), [Authentication policies and silos](https://learn.microsoft.com/en-us/windows-server/security/credentials-protection-and-management/authentication-policies-and-authentication-policy-silos)

## AD-AUTH-008 — Authentication Policy and Protected Account Coverage

Review effective authentication restrictions for a small approved account sample.

```text
Request existing sanitized owner evidence of the assigned authentication
policy/silo, enforcement mode, Protected Users membership and account type.
Correlate with AD-AUTH-006 and AD-AUTH-007 where forest scope is authorized.
Record policy applicability and known exceptions for each approved sample.
```

**Notes:** Manual only. Domain / Forest scope. Protected Users behavior depends on account type, OS and functional level. Do not expand group membership across domains, authenticate as the account, request tickets or inspect credentials.

**References:** [Authentication policies and silos](https://learn.microsoft.com/en-us/windows-server/security/credentials-protection-and-management/authentication-policies-and-authentication-policy-silos), [Protected Users security group](https://learn.microsoft.com/en-us/windows-server/security/credentials-protection-and-management/protected-users-security-group)

## AD-AUTH-009 — Kerberos Armoring and Claims Policy

Inspect existing Kerberos FAST/armoring and claims policy evidence.

```text
Review existing resultant-policy evidence under Administrative Templates >
System > KDC and System > Kerberos for KDC support and client support for
claims, compound authentication and Kerberos armoring.
Record configured/enforced options, supported clients and DC version.
```

**Notes:** Manual only. Domain / DC scope. Client evidence requires separately approved endpoints. Configuration is not proof of actual armored sessions. No ticket requests or authentication testing.

**References:** [Authentication policies and silos](https://learn.microsoft.com/en-us/windows-server/security/credentials-protection-and-management/authentication-policies-and-authentication-policy-silos), [Protected accounts configuration](https://learn.microsoft.com/en-us/windows-server/security/windows-authentication/how-to-configure-protected-accounts)

## AD-AUTH-010 — Certificate-Based Domain Authentication Evidence

Review existing PKINIT and certificate mapping enforcement evidence.

```text
Obtain existing DC policy/configuration evidence for certificate mapping
and strong certificate binding; record relevant updates, supported authentication
flows and approved exceptions. Correlate with the AD CS configuration review
when applicable.
```

**Notes:** Manual only. DC / Domain scope. No enrollment, certificate logon, mapping changes, private key access or certificate dumps. Certificate issuance and template authorization belong to Encryption & Certificate Services.

**References:** [Certificate-based authentication changes on DCs](https://support.microsoft.com/en-us/servicing/os/windows-server/2022/05/kb5014754-certificate-based-authentication-changes-on-windows-domain-controllers), [Kerberos overview](https://learn.microsoft.com/en-us/windows-server/security/kerberos/kerberos-authentication-overview)
