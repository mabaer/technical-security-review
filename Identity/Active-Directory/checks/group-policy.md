# Group Policy

[Domain script](../scripts/group-policy.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

Automated checks read only directory-side metadata through AD Web Services; GroupPolicy RSAT, GPMC reports, SYSVOL and client connections are not required. Existing owner evidence covers the other components.

Run `./Identity/Active-Directory/scripts/group-policy.ps1 -Server dc01.ad.example.com -ExpectedDomain ad.example.com` from the repository root for default checks, if present. For a particular check use the invocation below. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`; preflight errors terminate before collection. For a denied or unavailable preflight record all affected checks as not run separately.

## AD-GPO-001 — Domain Group Policy Link Metadata

Retrieve directory-side domain link presence and inheritance-option metadata.

```powershell
.\Identity\Active-Directory\scripts\group-policy.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-GPO-001
```

**Notes:** Domain scope. No link targets emitted or resolved. Missing attributes may reflect absence or visibility; raw gPOptions retained. Directory-side metadata does not establish policy applicability. No SYSVOL access.

**References:** [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject), [Group Policy scope](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/group-policy/group-policy-scope)

## AD-GPO-002 — Group Policy Container Inventory

Retrieve visible directory-side GPO identifiers, status flags and version metadata.

```powershell
.\Identity\Active-Directory\scripts\group-policy.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-GPO-002
```

**Notes:** Opt-in. Domain scope. Broad named inventory. AD-side flags and versionNumber are not proof of SYSVOL consistency or applied settings. No gPCFileSysPath retrieval, GPO report or file reads.

**References:** [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject), [Group Policy scope](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/group-policy/group-policy-scope), [Get-GPO](https://learn.microsoft.com/en-us/powershell/module/grouppolicy/get-gpo)

## AD-GPO-003 — OU Group Policy Link and Inheritance Metadata

Retrieve directory-side OU link-presence and inheritance-option metadata.

```powershell
.\Identity\Active-Directory\scripts\group-policy.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-GPO-003
```

**Notes:** Opt-in. Domain scope. Broad named OU inventory. No raw link paths, link target resolution or site-level reads. Missing attributes are not evidence of no links. Enforced links, link order and effective inheritance need separate evidence.

**References:** [Get-ADOrganizationalUnit](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adorganizationalunit), [Group Policy scope](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/group-policy/group-policy-scope)

## AD-GPO-004 — Group Policy Links Order and Enforcement Evidence

Review link order and enforcement for approved domain and OU targets.

```text
Use existing sanitized GPMC Scope and Group Policy Inheritance evidence
for the approved domain/OU targets. Record linked GPO identities, link order,
enabled/enforced state and blocked inheritance. Site links require separate
forest authorization and existing owner evidence. Record unresolved links.
```

**Notes:** Manual only. Domain scope. No Get-GPInheritance execution by this module; it may follow links or contact other scope. Link metadata is not the resultant policy.

**References:** [Group Policy scope](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/group-policy/group-policy-scope), [Get-GPInheritance](https://learn.microsoft.com/en-us/powershell/module/grouppolicy/get-gpinheritance)

## AD-GPO-005 — Group Policy Security and WMI Filtering Evidence

Review security filtering and WMI filter assignment of approved GPOs.

```text
Use existing sanitized GPMC Scope/Delegation evidence for selected GPOs.
Record intended security filtering, Read and Apply Group Policy permissions,
explicit denies, WMI filter assignment and documented applicability.
Compare with approved target populations and existing resultant policy.
```

**Notes:** Manual only. Domain scope. No WMI query execution or group expansion; do not retrieve arbitrary WMI filter payloads. Filtering can affect computer and user processing differently.

**References:** [Group Policy scope](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/group-policy/group-policy-scope), [Get-GPPermission](https://learn.microsoft.com/en-us/powershell/module/grouppolicy/get-gppermission)

## AD-GPO-006 — Group Policy Editing and Link Delegation Evidence

Review who may create, edit, delete, secure and link approved GPOs.

```text
Obtain existing GPMC Delegation evidence for selected GPOs and domain/OU
link targets. Review GPO edit/delete/modify-security permissions, delegated
creation and link-management rights separately. Correlate directory-side
and SYSVOL permissions using existing owner-reviewed evidence.
```

**Notes:** Manual only. Domain scope. No GPMC changes, GPO reports, ACL sweeps or file access. GPO object rights and link-target rights are distinct; effective access depends on membership and ACL context.

**References:** [Get-GPPermission](https://learn.microsoft.com/en-us/powershell/module/grouppolicy/get-gppermission), [Delegation of control](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/delegation-control-wizard)

## AD-GPO-007 — Group Policy Resultant Policy and Replication Evidence

Review consistency of directory-side, SYSVOL and effective GPO evidence.

```text
Request existing sanitized GPMC status and Group Policy Results evidence
for approved DCs and representative clients. Compare AD and SYSVOL version
metadata, applied/denied GPOs, processing timestamp and relevant errors.
Record stale or unavailable evidence and approved exceptions.
```

**Notes:** Manual only. Domain scope. No gpupdate, remote gpresult, DFS referrals, SYSVOL traversal or replication triggers. A matching version does not prove content integrity or successful application.

**References:** [Get-GPO](https://learn.microsoft.com/en-us/powershell/module/grouppolicy/get-gpo), [Group Policy scope](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/group-policy/group-policy-scope)

## AD-GPO-008 — Directory-Backed LAPS Policy Evidence

Review configured and effective policy for directory-backed local password management.

```text
Obtain existing sanitized GPO and resultant policy evidence for approved
Windows LAPS or legacy LAPS deployments: backup directory, password age,
length/complexity, encryption and DSRM settings where supported, and policy
coverage. Correlate with directory authorization evidence in AD-ACL-008.
```

**Notes:** Manual only. Domain scope. No password retrieval, rotation or decryption. Version and schema prerequisites vary; Entra-backed settings belong to Entra ID. Do not infer password backup success from configured policy.

**References:** [Windows LAPS architecture](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-concepts-overview), [Windows LAPS policy settings](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-management-policy-settings)

## AD-GPO-009 — Group Policy Credential Exposure and Change Governance Evidence

Review existing evidence of credential-safe GPO authoring and change control.

```text
Obtain existing sanitized owner evidence of GPO change approvals, versioned
backups, review of legacy Group Policy Preferences credential exposure and
approved script/content governance. Record only finding counts, review dates,
remediation status and exceptions; never collect underlying policy payloads.
```

**Notes:** Manual only. Domain scope. No SYSVOL searches, cpassword retrieval/decryption, scripts, XML dumps or policy changes. A documented review does not prove absence of secrets.

**References:** [MS14-025 Group Policy Preferences security update](https://learn.microsoft.com/en-us/security-updates/securitybulletins/2014/ms14-025), [Get-GPO](https://learn.microsoft.com/en-us/powershell/module/grouppolicy/get-gpo)
