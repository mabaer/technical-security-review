# Security Protection

[Domain script](../scripts/security-protection.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

This module has no default automated checks. Select an approved automated check ID explicitly; forest checks additionally require `-AllowForest`. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`. Preflight errors terminate before collection; record affected checks as not run. Manual procedures are evidence reviews only and require separately approved host, backup infrastructure or forest scope where stated.

## AD-PRO-001 — Domain KRBTGT Password Change Metadata

Retrieve password change time for the writable-domain Kerberos service account.

```powershell
.\Identity\Active-Directory\scripts\security-protection.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-PRO-001
```

**Notes:** Opt-in. Domain scope. RID 502 identifies the domain account independently of its name. Sensitive security metadata; no password or key material. The timestamp does not establish key history, rotation completion or replication health. RODC-specific accounts are excluded. Compare with approved lifecycle and recovery policy; no universal age threshold or reset action.

**References:** [Get-ADUser](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-aduser), [Default user accounts](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-default-user-accounts), [KRBTGT recovery guidance](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/ad-forest-recovery-resetting-the-krbtgt-password)

## AD-PRO-002 — RODC Password Replication Policy Evidence

Review whether credential caching on approved read-only domain controllers is appropriately restricted.

```text
Use existing sanitized owner evidence for each approved RODC. Record whether
allowed and denied password replication policies have been reviewed, whether
privileged principals are excluded from caching, and whether existing cached-account
review results match the approved branch-office requirements. Record exceptions only.
```

**Notes:** Manual only. DC scope. Conditional on RODC deployment (AD-SYS-006). Do not obtain cached credentials, account lists or trigger password replication. Group policy membership alone does not establish the set actually cached.

**References:** [RODC password replication policy](https://learn.microsoft.com/en-us/services-hub/microsoft-engage-center/health/remediation-steps-ad/review-the-removal-of-default-members-from-the-denied-rodc-password-replication-group), [Default user accounts](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-default-user-accounts), [Privileged accounts and groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-b--privileged-accounts-and-groups-in-active-directory)

## AD-PRO-003 — DC Workload and Service Isolation Evidence

Review whether DCs are reserved for directory-related workloads.

```text
Review the approved DC role inventory and existing host-owner software and service
inventory. Identify non-directory workloads and management agents by category;
review necessity, administrative ownership and exceptions. Compare with the DC
baseline in AD-CFG-005.
```

**Notes:** Manual only. DC scope. Do not query hosts remotely or start or stop services. Avoid duplicating Windows host inventory; collect only role-specific conclusions.

**References:** [Securing domain controllers against attack](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/securing-domain-controllers-against-attack)

## AD-PRO-004 — DC Physical and Virtualization Protection Evidence

Review physical and hypervisor control of directory hosts.

```text
Obtain existing infrastructure-owner evidence for approved physical and virtual DCs.
Review physical access, console and hypervisor administration, storage and VM file
protection, and restrictions on copying or exporting DC images. Record responsible
administrative boundary and exceptions.
```

**Notes:** Manual only. DC / Infrastructure scope. Virtualization management can confer control equivalent to DC administration. No hypervisor connections, disk access, snapshot creation or exports.

**References:** [Securing domain controllers against attack](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/securing-domain-controllers-against-attack), [Virtualizing domain controllers](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/virtual-dc/virtualized-domain-controllers-hyper-v)

## AD-PRO-005 — DC Interactive and Remote Administration Restrictions

Review DC-specific administrative logon and management path restrictions.

```text
Request existing effective policy and access-design evidence for approved DCs.
Review local and remote interactive logon rights, privileged management paths,
source workstation restrictions and documented support exceptions. Correlate with
AD-PRV-008 and AD-NET-004.
```

**Notes:** Manual only. DC scope. Do not attempt logons, open remote sessions or enumerate users beyond approved evidence. Assigned rights and effective logon authorization may differ.

**References:** [Securing domain controllers against attack](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/securing-domain-controllers-against-attack), [Secure administrative hosts](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/implementing-secure-administrative-hosts)

## AD-PRO-006 — DC Endpoint Protection Coverage

Review operational protection and exception governance for DC workloads.

```text
Use existing owner evidence for approved DCs showing endpoint security agent
health, protection and tamper settings, update status and exclusion governance.
Correlate with applicable Windows security-protection checks, taking account of
vendor-supported directory workload exclusions and documented exceptions.
```

**Notes:** Manual only. DC scope. No agent actions, cloud lookups or scans. Presence of an agent is not proof of effective protection. Do not copy exclusion paths or detection payloads unless separately necessary and authorized.

**References:** [Securing domain controllers against attack](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/securing-domain-controllers-against-attack), [Planning for compromise](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/planning-for-compromise)

## AD-PRO-007 — DC Patch and Lifecycle Protection Evidence

Review whether DC-specific update and support requirements are governed.

```text
Compare existing DC OS inventory and approved patch reports with the applicable
supported baseline, security update policy and exception register. Review rollout
coverage across approved DCs, outstanding updates and dependencies on directory
and authentication compatibility. Reuse Windows patch-management evidence.
```

**Notes:** Manual only. DC scope. No update scans, external advisory refresh, software installation or fixed latest-version claims. Domain/forest functional level does not establish host patch level.

**References:** [Securing domain controllers against attack](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/securing-domain-controllers-against-attack)

## AD-PRO-008 — Directory Services Restore Mode Account Protection

Review management and protection of the DC recovery administrator account.

```text
Obtain existing sanitized policy and custody evidence for DSRM on approved DCs.
Review unique credential management, authorized recovery access, rotation and
normal-mode logon restrictions. If Windows LAPS manages DSRM, review policy,
encryption and authorized decryption metadata plus existing success evidence.
```

**Notes:** Manual only. DC scope. No DSRM credential retrieval (including LAPS attributes), logon attempt, restart or password change. LAPS applicability depends on patch, schema and functional-level prerequisites. Offline availability belongs to AD-BAK-007.

**References:** [Windows LAPS policy settings](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-management-policy-settings), [Windows LAPS architecture](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-concepts-overview), [Determine how to recover the forest](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-determine-how-to-recover)

## AD-PRO-009 — Directory Compromise Response Readiness

Review existing identity-compromise containment and credential lifecycle plans.

```text
Review approved incident response plans and prior exercise summaries for directory
compromise. Record ownership, DC isolation decision process, privileged access
revocation and coordinated credential/key recovery planning, including KRBTGT,
trusts and managed service accounts where applicable.
```

**Notes:** Manual only. Domain / Forest scope. Forest evidence requires separate approval. No containment actions, password resets or execution of recovery procedures. Correlate with AD-LOG-008 and AD-BAK-008.

**References:** [Planning for compromise](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/planning-for-compromise), [Forest recovery guide](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide), [KRBTGT recovery guidance](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/ad-forest-recovery-resetting-the-krbtgt-password)
