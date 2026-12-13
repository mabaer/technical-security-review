# Access Control and Delegation

[Domain script](../scripts/access-control-and-delegation.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

This module has no default checks; use an explicitly approved opt-in ID or a manual procedure. For a particular check use the invocation below. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`; preflight errors terminate before collection. For a denied or unavailable preflight record all affected checks as not run separately.

## AD-ACL-001 — Organizational Unit Inventory

Retrieve visible organizational unit metadata for the approved domain.

```powershell
.\Identity\Active-Directory\scripts\access-control-and-delegation.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-ACL-001
```

**Notes:** Opt-in. Domain scope. Broad named inventory; accidental-deletion protection is not general ACL protection. No ACL or descendant user enumeration.

**References:** [Get-ADOrganizationalUnit](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adorganizationalunit), [Delegation of control](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/delegation-control-wizard)

## AD-ACL-002 — Kerberos Delegation Configuration Summary

Retrieve aggregate counts of visible account objects with delegation-related configuration markers.

```powershell
.\Identity\Active-Directory\scripts\access-control-and-delegation.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-ACL-002
```

**Notes:** Opt-in. Domain scope. Broad searches; aggregate only, no target SPNs or descriptor contents requested. Counts include applicable user-derived computer/service account classes, can overlap and include expected DC configuration. Zero may reflect visibility. Not proof of effective delegation.

**References:** [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject), [UserAccountControl flags](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/useraccountcontrol-manipulate-account-properties), [Delegation posture guidance](https://learn.microsoft.com/en-us/defender-for-identity/security-assessment-unconstrained-kerberos)

## AD-ACL-003 — Domain Root Authorization Evidence

Review the approved domain naming-context root security descriptor.

```text
Obtain existing sanitized owner evidence of the domain root owner, DACL
inheritance and relevant allow/deny entries. Review broad write, ownership,
DACL modification and sensitive extended-right assignments against approved
administrative roles. Record explicit versus inherited entries and scope.
```

**Notes:** Manual only. Domain scope. Do not retrieve entire directory descriptors or evaluate an unauthorized principal. ACL review requires applicable READ_CONTROL; no access test.

**References:** [Delegation of control](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/delegation-control-wizard), [Reducing the AD attack surface](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/reducing-the-active-directory-attack-surface)

## AD-ACL-004 — Directory Replication Authorization Evidence

Review authorized directory replication extended-right assignments.

```text
Use existing owner-reviewed domain root DACL evidence. Confirm assignments
of directory replication extended rights (including Replicating Directory
Changes, Replicating Directory Changes All and In Filtered Set where applicable)
against documented DC and approved synchronization service requirements.
Record minimized trustee categories and inheritance/deny limitations.
```

**Notes:** Manual only. Domain scope. No replication requests, credential extraction or testing. Presence of an ACE is not an effective-rights conclusion. Hybrid service configuration belongs to integration.

**References:** [Reducing the AD attack surface](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/reducing-the-active-directory-attack-surface), [Directory replication extended rights](https://learn.microsoft.com/en-us/windows/win32/adschema/r-ds-replication-get-changes)

## AD-ACL-005 — AdminSDHolder Authorization Evidence

Review protection of the domain AdminSDHolder object.

```text
Request existing sanitized owner evidence for CN=AdminSDHolder,CN=System
in the approved domain: owner, DACL, authorized trustees, recent approved
changes and SDProp governance. Compare with approved protected-account
administrative permissions and AD-PRV-004 candidate evidence.
```

**Notes:** Manual only. Domain scope. No SDProp execution, ACL changes or protected-account descriptor dumps. The marker alone does not identify current protected membership.

**References:** [Reducing the AD attack surface](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/reducing-the-active-directory-attack-surface), [AdminSDHolder protocol specification](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adts/dd3d29f3-8e1e-4e8c-a210-9eaef3abd628)

## AD-ACL-006 — OU and Object Delegation Evidence

Review delegated administration for representative approved directory objects.

```text
Use existing sanitized Advanced Security Settings evidence for approved OUs
and representative user/computer/group objects. Review ownership, inherited
and explicit ACEs, object-type restrictions and delegated tasks such as reset,
member administration and object creation. Compare with the approved model.
```

**Notes:** Manual only. Domain scope. No Delegation of Control wizard execution, ACL modifications or trustee resolution across domains. Effective access requires token and inheritance context.

**References:** [Delegation of control](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/delegation-control-wizard), [Reducing the AD attack surface](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/reducing-the-active-directory-attack-surface)

## AD-ACL-007 — Kerberos Delegation Assignment Evidence

Review the intended scope of selected Kerberos delegation configurations.

```text
Obtain existing sanitized owner evidence for selected approved service and
computer accounts: delegation type, permitted service categories, protocol
transition setting, resource-side authorized principal categories and business
justification. Compare against AD-ACL-002 and AD-PRV-007.
```

**Notes:** Manual only. Domain scope. No ticket requests, impersonation, raw resource-based delegation descriptors or cross-domain target resolution. Configuration does not prove actual use.

**References:** [Delegation posture guidance](https://learn.microsoft.com/en-us/defender-for-identity/security-assessment-unconstrained-kerberos), [UserAccountControl flags](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/useraccountcontrol-manipulate-account-properties)

## AD-ACL-008 — Directory-Backed LAPS Authorization Evidence

Review permissions to read, decrypt and administer directory-backed LAPS secrets.

```text
Request existing owner-reviewed OU delegation summaries covering legacy or
Windows LAPS as applicable: password-read rights, encryption principals,
expiration/reset rights, inherited extended rights and DSRM applicability.
Compare the approved access model with a small authorized sample of OUs.
```

**Notes:** Manual only. Domain scope. Never open password-revealing LAPS property dialogs, retrieve password attributes or test decryption. Policy itself is reviewed in AD-GPO-008.

**References:** [Windows LAPS architecture](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-concepts-overview), [Windows LAPS AD scenarios](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-scenarios-windows-server-active-directory)

## AD-ACL-009 — Effective Directory Access and Delegation Review

Review limitations of configured versus effective directory access.

```text
For a small approved object/principal sample obtain existing owner-reviewed
effective authorization evidence, including group membership context,
inheritance, deny ACEs, object-specific rights and unresolved trustees.
Record the source, scope, timestamp and limitations; correlate with the
relevant AD-ACL and AD-PRV checks.
```

**Notes:** Manual only. Domain scope. No active access attempts, impersonation, token acquisition or cross-domain enumeration. Existing evidence may not reflect the current token or DC state.

**References:** [Delegation of control](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/delegation-control-wizard), [Privileged accounts and groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-b--privileged-accounts-and-groups-in-active-directory)
