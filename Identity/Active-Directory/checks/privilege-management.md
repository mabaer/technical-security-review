# Privilege Management

[Domain script](../scripts/privilege-management.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

This module has no default checks; use an explicitly approved opt-in ID or a manual procedure. For a particular check use the invocation below. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`; preflight errors terminate before collection. For a denied or unavailable preflight record all affected checks as not run separately.

## AD-PRV-001 — Security Group Inventory

Retrieve visible domain security group names and scope.

```powershell
.\Identity\Active-Directory\scripts\privilege-management.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-PRV-001
```

**Notes:** Opt-in. Domain scope. Broad named inventory. Group scope is not a measure of privilege. No membership expansion, foreign principal resolution or other domain contact.

**References:** [Get-ADGroup](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adgroup), [Privileged accounts and groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-b--privileged-accounts-and-groups-in-active-directory)

## AD-PRV-002 — Direct Domain Admins Membership

Retrieve direct membership references from the local Domain Admins group.

```powershell
.\Identity\Active-Directory\scripts\privilege-management.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-PRV-002
```

**Notes:** Opt-in. Domain scope. Sensitive membership references. RID 512 avoids localized names. Do not resolve member DNs or foreign SIDs; direct member attribute does not cover primary group membership, nested or effective access. Large-group completeness must be corroborated.

**References:** [Get-ADGroup](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adgroup), [Privileged accounts and groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-b--privileged-accounts-and-groups-in-active-directory)

## AD-PRV-003 — Direct Built-in Administrators Membership

Retrieve direct membership references from the local domain Builtin Administrators group.

```powershell
.\Identity\Active-Directory\scripts\privilege-management.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-PRV-003
```

**Notes:** Opt-in. Domain scope. Sensitive references; this is the directory Builtin group, not a member server local SAM group. No nested or foreign principal resolution. Corroborate large-group completeness and primary-group or inherited access separately.

**References:** [Get-ADGroup](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adgroup), [Privileged accounts and groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-b--privileged-accounts-and-groups-in-active-directory)

## AD-PRV-004 — Protected Account Marker Inventory

Retrieve visible accounts and groups with the adminCount marker set.

```powershell
.\Identity\Active-Directory\scripts\privilege-management.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-PRV-004
```

**Notes:** Opt-in. Domain scope. Sensitive named candidates. adminCount can persist after protected membership is removed; absence is not proof of no privilege. No SDProp trigger or descriptor collection.

**References:** [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject), [Reducing the AD attack surface](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/reducing-the-active-directory-attack-surface)

## AD-PRV-005 — Other Privileged Group Membership Evidence

Review direct membership of other approved administrative and operator groups.

```text
Use existing owner evidence for applicable built-in operator groups, key
administration groups, DNS administration and delegated administrative groups.
For Enterprise Admins and Schema Admins use separately authorized forest-root
owner evidence; do not contact another domain. Identify groups by SID where
possible and record minimized direct memberships and approved purpose.
```

**Notes:** Manual only. Domain / Forest scope as applicable. Built-in and environment-specific groups differ; do not infer privilege from names alone.

**References:** [Privileged accounts and groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-b--privileged-accounts-and-groups-in-active-directory), [Reducing the AD attack surface](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/reducing-the-active-directory-attack-surface)

## AD-PRV-006 — Nested and Primary Group Privilege Evidence

Review effective membership of selected privileged identities.

```text
For each approved identity request existing owner evidence of direct groups,
primary group, nested groups, SID history influence and relevant foreign
security principals. Record the evidence time, domain scope and unresolved
references. Compare with AD-PRV-002 and AD-PRV-003 where applicable.
```

**Notes:** Manual only. Domain scope. No recursive queries or cross-domain lookups. Membership is not a full access-token or effective permission assessment. Do not acquire another user token.

**References:** [Privileged accounts and groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-b--privileged-accounts-and-groups-in-active-directory), [Default user accounts](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-default-user-accounts)

## AD-PRV-007 — Privileged Account Delegation Protection

Review protection against delegation of selected administrative accounts.

```text
Use existing owner evidence for approved privileged accounts showing the
Account is sensitive and cannot be delegated setting, Protected Users
membership and authentication policy/silo assignments where applicable.
Correlate with AD-AUTH-008 and document approved compatibility exceptions.
```

**Notes:** Manual only. Domain scope. No service ticket requests, logons or identity changes. Protection semantics vary with protocol, account type and policy.

**References:** [Default user accounts](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-default-user-accounts), [UserAccountControl flags](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/useraccountcontrol-manipulate-account-properties)

## AD-PRV-008 — Administrative Tier Separation and Workstation Evidence

Review separation of directory administrators from lower-trust systems.

```text
Obtain the existing administrative access model, approved admin workstation
policy and sanitized effective logon-rights evidence for representative tiers.
Review separation of ordinary and privileged identities, service ownership,
management paths and exceptions. Record policy source and observation date.
```

**Notes:** Manual only. Domain scope. No endpoint connection or testing; host rights belong to Windows checks. Policy assignment alone does not establish enforcement.

**References:** [Reducing the AD attack surface](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/reducing-the-active-directory-attack-surface), [Privileged accounts and groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-b--privileged-accounts-and-groups-in-active-directory)

## AD-PRV-009 — Privileged Access Approval and Emergency Access Evidence

Review governance of standing, temporary and emergency administrative access.

```text
Inspect approved privileged access request and recertification summaries,
including emergency account ownership, access duration, review frequency,
credential custody process and monitoring coverage. Record open exceptions
and compare with the available direct membership inventory.
```

**Notes:** Manual only. Domain scope. No emergency login, role activation, password disclosure or changes. Entra PIM configuration belongs to Entra ID.

**References:** [Privileged accounts and groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-b--privileged-accounts-and-groups-in-active-directory), [Reducing the AD attack surface](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/reducing-the-active-directory-attack-surface)
