# Backup and Recovery

[Domain script](../scripts/backup-and-recovery.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

This module has no default automated checks. Select an approved automated check ID explicitly; forest checks additionally require `-AllowForest`. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`. Preflight errors terminate before collection; record affected checks as not run. Manual procedures are evidence reviews only and require separately approved host, backup infrastructure or forest scope where stated.

## AD-BAK-001 — Active Directory Recycle Bin Feature Status

Retrieve the visible forest Recycle Bin feature and enabled scope metadata.

```powershell
.\Identity\Active-Directory\scripts\backup-and-recovery.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-BAK-001 -AllowForest
```

**Notes:** Opt-in. Forest scope. Explicit forest approval required. The documented feature GUID is independent of localized names. Interpret enabled scopes against the approved forest; an empty or unavailable scope list alone is not proof of disablement. No deleted objects are queried or restored.

**References:** [Get-ADOptionalFeature](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adoptionalfeature), [Recycle Bin optional feature](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adts/e9482178-ee53-4b6c-841d-5259d6261985)

## AD-BAK-002 — Directory Object Retention Configuration

Retrieve stored tombstone and deleted-object lifetime attributes.

```powershell
.\Identity\Active-Directory\scripts\backup-and-recovery.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-BAK-002 -AllowForest
```

**Notes:** Opt-in. Forest scope. Explicit forest approval required. Values are days. Missing values may represent documented defaults, not zero; distinguish absent/unreadable attributes and applicable platform behavior. A missing deleted-object lifetime defaults to the effective tombstone lifetime. Correlate with AD-BAK-001 and backup age; do not infer recoverability.

**References:** [Tombstone and deleted-object lifetime](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adts/1887de08-2a9e-4694-95e2-898cde411180), [Directory Service configuration object](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adts/7c60c04e-0186-46e5-9116-b68e60352857), [Determine how to recover the forest](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-determine-how-to-recover), [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject)

## AD-BAK-003 — Directory-Aware Backup Coverage

Review backup coverage for approved domains and DCs.

```text
Request existing backup-owner coverage reports. Review approved writable DC backup
coverage per domain, application-aware system state and required full-server backup
capabilities, backup frequency and documented recovery dependencies. Include the
forest-root domain only when separately authorized.
```

**Notes:** Manual only. Domain / Forest scope. No backup console connection, backup initiation or backup files. Replication and VM snapshots alone are not substitutes for directory-aware recovery evidence.

**References:** [System state backup](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/ad-forest-recovery-backing-up-system-state), [Forest recovery prerequisites](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-prerequisites), [Initial forest recovery](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/ad-forest-recovery-perform-initial-recovery)

## AD-BAK-004 — Backup Age and Recovery Objectives

Review the currency and usability window of existing directory backups.

```text
Use existing sanitized backup status reports to record the last successful usable
backup candidate, age, retention and stated RPO/RTO for each approved domain.
Compare backup age with the applicable directory backup lifetime derived from
AD-BAK-001 and AD-BAK-002 and the approved recovery strategy.
```

**Notes:** Manual only. Domain / Forest scope. When Recycle Bin is enabled, Microsoft specifies the lesser of effective deleted-object and tombstone lifetimes for backup lifetime. Otherwise use the effective tombstone lifetime. Do not equate reported success or age with integrity or a safe pre-compromise state. Forest approval required for multi-domain evidence.

**References:** [Determine how to recover the forest](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-determine-how-to-recover), [Forest recovery prerequisites](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-prerequisites)

## AD-BAK-005 — Directory Backup Storage and Administrative Isolation

Review security boundaries protecting backups containing directory data.

```text
Review existing backup-owner evidence for encryption, access restrictions, separate
administrative identities, offline or immutable copies where applicable, retention
and deletion authority. Record coverage and exceptions for approved directory backups.
Assess dependencies on the production identity service for accessing backup storage.
```

**Notes:** Manual only. Backup infrastructure scope. No backup file or recovery key retrieval, repository access or immutability tests. Backup data can contain domain credentials; treat it as highly sensitive.

**References:** [Determine how to recover the forest](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-determine-how-to-recover), [Securing domain controllers against attack](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/securing-domain-controllers-against-attack)

## AD-BAK-006 — Object and Group Policy Recovery Evidence

Review granular recovery arrangements for directory objects and Group Policy.

```text
Review approved object recovery procedures, deletion protection governance, GPO
backup coverage and existing restore evidence. Distinguish Recycle Bin recovery
from backup-based restoration; include consistency between directory GPO objects
and SYSVOL contents. Correlate with AD-BAK-001, AD-BAK-002 and AD-GPO-007.
```

**Notes:** Manual only. Domain / Forest scope. Forest approval required for forest-wide evidence. No deleted-object enumeration, restore, GPO backup creation or SYSVOL inspection. Recycle Bin does not replace full backup.

**References:** [Advanced AD DS management](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/adac/advanced-ad-ds-management-using-active-directory-administrative-center--level-200), [Forest recovery prerequisites](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-prerequisites), [SYSVOL recovery](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-authoritative-recovery-sysvol)

## AD-BAK-007 — Offline Recovery Identity and Secret Custody Evidence

Review availability of authorized recovery credentials when production identity is unavailable.

```text
Request existing evidence of controlled offline recovery credential custody,
authorized access and emergency approval. Review DSRM and domain recovery
account availability for applicable backup generations, recovery dependencies and
last verified exercise date. Correlate with AD-PRO-008.
```

**Notes:** Manual only. Domain / Forest scope. No credential values, encrypted credential blobs, decryption keys or login attempts. LAPS-backed DSRM recovery depends on appropriate directory or backup access and authorization. Forest approval required for multi-domain evidence.

**References:** [Determine how to recover the forest](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-determine-how-to-recover), [Windows LAPS architecture](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-concepts-overview)

## AD-BAK-008 — Forest Recovery Plan and Dependency Evidence

Review completeness and governance of the existing forest recovery plan.

```text
With explicit forest authorization, review the existing forest recovery plan,
including safe backup selection, recovery order, isolated recovery environment,
DNS, FSMO, SYSVOL, trusts, PKI and hybrid identity dependencies. Record ownership,
review date, decision authorities and known gaps.
```

**Notes:** Manual only. Forest scope. No recovery execution, role seizure, network isolation or external connections. Disaster recovery and security-compromise recovery may require different decisions.

**References:** [Forest recovery guide](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide), [Initial forest recovery](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/ad-forest-recovery-perform-initial-recovery), [Planning for compromise](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/planning-for-compromise)

## AD-BAK-009 — Virtualized DC Recovery and Rollback Safeguards

Review the recovery design for virtualized DCs.

```text
Obtain existing virtualization and directory-owner evidence of supported backup
and restore methods, applicable VM-Generation ID support, snapshot restrictions,
cloning governance and rollback prevention. Review documented exceptions.
```

**Notes:** Manual only. DC / Infrastructure scope. Conditional on virtualized DCs. No snapshots, rollback, cloning or hypervisor queries. Virtualization safeguards do not establish application-aware backup recoverability.

**References:** [Virtualizing domain controllers](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/virtual-dc/virtualized-domain-controllers-hyper-v), [Initial forest recovery](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/ad-forest-recovery-perform-initial-recovery)

## AD-BAK-010 — Existing Directory Restore and Forest Recovery Exercise Evidence

Review the results of prior recovery exercises.

```text
Review existing approved test summaries for object recovery, DC system-state
recovery and isolated forest recovery as applicable. Record test scope, date,
recovery duration, directory and SYSVOL verification results, dependencies,
and remediation status. Compare with approved recovery objectives.
```

**Notes:** Manual only. Domain / Forest scope. No restore, replication or recovery tests. A successful past exercise does not guarantee current recoverability. Forest-wide evidence requires separate approval.

**References:** [Forest recovery prerequisites](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-prerequisites), [Initial forest recovery](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/ad-forest-recovery-perform-initial-recovery), [SYSVOL recovery](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-authoritative-recovery-sysvol)
