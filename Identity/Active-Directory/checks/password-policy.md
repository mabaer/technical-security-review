# Password Policy

[Domain script](../scripts/password-policy.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

Run `./Identity/Active-Directory/scripts/password-policy.ps1 -Server dc01.ad.example.com -ExpectedDomain ad.example.com` from the repository root for default checks, if present. For a particular check use the invocation below. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`; preflight errors terminate before collection. For a denied or unavailable preflight record all affected checks as not run separately.

## AD-PWD-001 — Default Domain Password Length and Complexity

Retrieve the domain default minimum password length and complexity settings.

```powershell
.\Identity\Active-Directory\scripts\password-policy.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-PWD-001
```

**Notes:** Domain scope. Default domain policy as represented on the selected DC; not the resultant policy for all users. WIN-PWD-003 provides a related Windows-side targeted check.

**References:** [Get-ADDefaultDomainPasswordPolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-addefaultdomainpasswordpolicy)

## AD-PWD-002 — Default Domain Password History and Age

Retrieve password history and minimum/maximum password ages.

```powershell
.\Identity\Active-Directory\scripts\password-policy.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-PWD-002
```

**Notes:** Domain scope. Preserve native TimeSpan values; interpret zero and special values according to Microsoft documentation. Does not establish per-account expiration or fine-grained policy.

**References:** [Get-ADDefaultDomainPasswordPolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-addefaultdomainpasswordpolicy)

## AD-PWD-003 — Default Domain Reversible Encryption Policy

Retrieve the domain default reversible password encryption setting.

```powershell
.\Identity\Active-Directory\scripts\password-policy.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-PWD-003
```

**Notes:** Domain scope. No password material is read. Account-specific and fine-grained policy exceptions require separate review.

**References:** [Get-ADDefaultDomainPasswordPolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-addefaultdomainpasswordpolicy), [Store passwords using reversible encryption](https://learn.microsoft.com/en-us/windows/security/threat-protection/security-policy-settings/store-passwords-using-reversible-encryption)

## AD-PWD-004 — Default Domain Account Lockout Policy

Retrieve default lockout threshold, duration and observation window.

```powershell
.\Identity\Active-Directory\scripts\password-policy.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-PWD-004
```

**Notes:** Domain scope. Native TimeSpan values; interpret threshold zero and duration zero according to policy semantics. Do not test account lockout or infer individual user settings.

**References:** [Get-ADDefaultDomainPasswordPolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-addefaultdomainpasswordpolicy)

## AD-PWD-005 — Fine-Grained Password Policy Inventory

Retrieve visible password settings object names, precedence and selected policy values.

```powershell
.\Identity\Active-Directory\scripts\password-policy.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-PWD-005
```

**Notes:** Opt-in. Domain scope. Names and policy values are sensitive. AppliesTo is not emitted (the cmdlet may retrieve standard object properties internally). No subject expansion or effective policy calculation. WIN-PWD-004 is a related Windows-side targeted check with subject output.

**References:** [Get-ADFineGrainedPasswordPolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adfinegrainedpasswordpolicy), [Fine-grained password policies](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/adac/fine-grained-password-policies)

## AD-PWD-006 — Fine-Grained Policy Subject Assignment Evidence

Review direct subject assignment for a specifically approved password settings object.

```text
In Active Directory Administrative Center, use the authorized domain and
approved DC (verify context before viewing). Navigate to System >
Password Settings Container, open the selected PSO for inspection, and
review Directly Applies To without saving. If safe display is unavailable,
request existing owner evidence instead.
```

**Notes:** Manual only. Domain scope. PSOs target users or global security groups, not OUs directly. Do not expand groups or follow cross-domain references. Record minimized subject identifiers and precedence only.

**References:** [Fine-grained password policies](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/adac/fine-grained-password-policies), [Get-ADFineGrainedPasswordPolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adfinegrainedpasswordpolicy)

## AD-PWD-007 — Resultant Password Policy for an Approved User

Inspect the resultant policy for an individually authorized domain account.

```text
Use existing AD Administrative Center evidence for the selected user:
View resultant password settings, or request the owner's existing output
of Get-ADUserResultantPasswordPolicy from the approved DC.
Compare the returned PSO with AD-PWD-005 and the domain default.
If no PSO applies, corroborate the default policy and visibility separately.
```

**Notes:** Manual only. Domain scope. No bulk user iteration, password reading or authentication attempts. A missing result or denied access is not proof the default applies. Do not confuse resultant PSO with computer RSoP.

**References:** [Get-ADUserResultantPasswordPolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-aduserresultantpasswordpolicy), [Fine-grained password policies](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/adac/fine-grained-password-policies)

## AD-PWD-008 — Extended Password Length Policy Compatibility

Review whether configured minimum length settings can be enforced across approved DC versions.

```text
Review existing effective DC evidence for Minimum password length,
Relax minimum password length limits and Minimum password length audit,
where supported. Record DC versions, policy values and documented compatibility
limitations; correlate with AD-PWD-001 and AD-PWD-005.
```

**Notes:** Manual only. Domain / DC scope. Availability depends on DC version and updates. Audit policy is not enforcement. No password changes or test passwords.

**References:** [Password policy](https://learn.microsoft.com/en-us/windows/security/threat-protection/security-policy-settings/password-policy), [Minimum password length and audit policy](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-devicelock)

## AD-PWD-009 — Additional Password Filter and Banned Password Evidence

Review approved supplemental domain password filtering controls.

```text
Obtain existing owner evidence for installed password filter components,
configuration coverage across approved writable DCs, enforcement/audit mode,
update and operational status, and documented exceptions. For Entra Password
Protection for AD DS, record on-premises agent/proxy evidence only.
```

**Notes:** Manual only. Domain / DC scope. No password strings, banned-password list dumps, DLL loading, or password-change tests. Entra tenant-side settings belong to Entra ID; a registered component alone does not prove enforcement.

**References:** [Password filters](https://learn.microsoft.com/en-us/windows/win32/secmgmt/password-filters), [Entra Password Protection for AD DS](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-password-ban-bad-on-premises)
