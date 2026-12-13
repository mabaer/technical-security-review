# Active Directory Security Review

Configuration and observational evidence for authorized AD DS reviews. Intended baseline: Windows Server 2019, 2022 and 2025, using native Windows PowerShell 5.1 and RSAT ActiveDirectory. **Implemented; static review only. Native PowerShell syntax, offline PowerShell tests and live AD validation pending.** See [VALIDATION.md](VALIDATION.md). AD LDS, managed directory services and older server releases are outside the initial compatibility claim. Windows host configuration and Microsoft Entra ID are separate review targets.

## Security domains

| Domain | Documentation | ID prefix | Default | Opt-in | Manual |
| --- | --- | --- | ---: | ---: | ---: |
| System Information | [Checks](checks/system-information.md) | `AD-SYS` | 4 | 3 | 1 |
| Security Configuration | [Checks](checks/security-configuration.md) | `AD-CFG` | 1 | 2 | 3 |
| Authentication | [Checks](checks/authentication.md) | `AD-AUTH` | 0 | 2 | 8 |
| Password Policy | [Checks](checks/password-policy.md) | `AD-PWD` | 4 | 1 | 4 |
| Account Management | [Checks](checks/account-management.md) | `AD-ACC` | 2 | 4 | 3 |
| Privilege Management | [Checks](checks/privilege-management.md) | `AD-PRV` | 0 | 4 | 5 |
| Access Control and Delegation | [Checks](checks/access-control-and-delegation.md) | `AD-ACL` | 0 | 2 | 7 |
| Group Policy | [Checks](checks/group-policy.md) | `AD-GPO` | 1 | 2 | 6 |
| Logging and Auditing | [Checks](checks/logging-and-auditing.md) | `AD-LOG` | 0 | 0 | 8 |
| Encryption and Certificate Services | [Checks](checks/encryption-and-certificate-services.md) | `AD-ENC` | 0 | 3 | 7 |
| Network and Directory Services | [Checks](checks/network-and-directory-services.md) | `AD-NET` | 1 | 2 | 6 |
| Trusts and Integration | [Checks](checks/trusts-and-integration.md) | `AD-INT` | 0 | 2 | 6 |
| Security Protection | [Checks](checks/security-protection.md) | `AD-PRO` | 0 | 1 | 8 |
| Backup and Recovery | [Checks](checks/backup-and-recovery.md) | `AD-BAK` | 0 | 2 | 8 |
| **Total** | **123 documented** | **43 automated** | **13** | **30** | **80** |

## Scope and prerequisites

| Scope | Meaning |
| --- | --- |
| DC | Individually approved DC FQDN; metadata through ADWS, not host-local configuration. |
| Domain | Approved domain naming context as viewed through that DC. Domain-wide inventory requires approval for all visible rows. |
| Forest | Separately approved configuration or schema metadata through that DC. Does not authorize queries to every forest domain or host. |
| OU / Object / GPO | Individually approved directory objects or policy targets; use targeted manual evidence for narrower scope. |
| Host / CA / Infrastructure | Separately approved DC, CA, DNS, backup or infrastructure owner evidence; no automated host sessions. |
| Trust / Integration | Approved local trust metadata or separately authorized integration evidence; no automatic partner contact. |

Use a trusted local repository revision and dedicated native 64-bit Windows PowerShell 5.1 session (prefer `powershell.exe -NoProfile`) from a FileSystem location. Install RSAT separately from an approved source; no automated installation, policy changes or elevation. Use an existing authorized Windows identity and an explicitly approved DC with AD Web Services available. Directory reads depend on applicable object and attribute permissions. Domain Admin membership is not a prerequisite; never grant broader privileges simply to fill collection gaps. Use sanitized owner evidence when narrower permissions or scope prevent collection.

The shared [scope guard](scripts/_common.ps1) requires an individual DC FQDN and expected DNS domain, uses Negotiate with the named server, and verifies RootDSE hostname, default naming context, required naming contexts and AD DS capability. It temporarily disables default AD drive creation during module import, restoring the process environment setting afterward. This reduces implicit domain discovery during import; actual ADWS, DNS, Windows authentication and module behavior remain subject to native validation. The guard is not a cryptographic server identity test. Verify the approved endpoint independently before use. Do not supply aliases, domain locators, addresses with ports or AD LDS endpoints. Use no pre-initialized AD provider drive or untrusted session profiles. Normal authentication, network traffic, directory read load and logging may occur. No automatic domain traversal, remote host sessions, credential prompts, policy refresh, enrollment, recovery operations or intentional target modification.

Forest-wide checks require explicit check-ID selection and `-AllowForest`, even when the configuration partition is visible on the selected DC. The RootDSE identity request incidentally reads forest metadata but default checks do not emit forest inventory. No default query is forest-scoped. Domain-wide counts and inventory can be expensive in large environments; inspect each opt-in check and arrange an appropriate collection window. If only a subset is authorized, do not run the broader query.

## Individual checks

Use the fenced procedure in the selected domain file. Automated procedures invoke a native domain script with a specific ID; they are independently usable with the shared guard and do not require the full collector. Manual checks use existing sanitized evidence or explicitly documented display procedures. Logging and Auditing has no domain script because all its checks are manual-only. Some other domain scripts contain only opt-ins and require `-CheckId`.

From repository root, replacing example values with the approved target:

```powershell
.\Identity\Active-Directory\scripts\system-information.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com -CheckId AD-SYS-001
```

## Optional full collector

[`collect-all.ps1`](collect-all.ps1) orchestrates the 13 existing domain scripts in a fixed local order. It reads their check metadata, parses the local PowerShell source without executing it, validates the complete selection and delegates to the original check bodies. No duplicate query implementation, external module beyond RSAT or separate runtime registry is required. Review the trusted source and check notes before use. Metadata discovery is a structural consistency guard, not a security sandbox for modified scripts.

List automated IDs locally (no RSAT or target connection needed):

```powershell
.\Identity\Active-Directory\collect-all.ps1 -List
```

Run only the 13 default checks:

```powershell
.\Identity\Active-Directory\collect-all.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com
```

Run exactly the explicitly selected IDs (including opt-ins if approved):

```powershell
.\Identity\Active-Directory\collect-all.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-SYS-001,AD-SYS-005 -AllowForest
```

`-CheckId` replaces the default set; it does not add to it. There is no implicit all-opt-ins switch. `-AllowForest` alone does not select forest checks. Unknown or manual-only IDs, missing modules, invalid metadata and unapproved forest selection fail before domain-script execution. Each module repeats RootDSE verification before its selected checks; no follow-up connection to a different DC or shared remote session is created by the collector. Source files are trusted and must not change during execution. Per-check query failures are returned by the module; the collector continues after ordinary per-check status records. A terminating module failure or unexpected result metadata stops subsequent modules: the affected batch is reported as `error` (evidence not confirmed) and subsequent selected checks as `not_run`, followed by a terminating error. Previously emitted records remain valid collection records. Pre-collection rejection may emit no records; record selected checks as not run separately.

## Evidence and interpretation

Output is a PowerShell object per selected check with `CheckId`, `Title`, `Mode`, `Scope`, `CollectionStatus`, `CollectedAtUtc`, `Server`, `ExpectedDomain`, `PowerShellVersion`, `EvidenceCount`, `Evidence` and `Diagnostic`. No automatic evidence files, uploads or verdicts. Use an approved protected output destination outside the repository; for nested evidence, retain objects or use an appropriate structured serialization such as CLIXML with restricted access. Record repository revision and approved scope separately. Treat directory names, SIDs, group memberships, topology and configuration as confidential. No passwords, hashes, tickets, private keys, credential blobs or arbitrary customer content should be collected. Do not share raw diagnostic errors or transcripts outside the assessment boundary.

`collected` denotes returned evidence, not completeness or a security pass. `partial` covers no visible rows, absent values or partial query failure. `access_denied`, `not_supported`, `error` and `not_run` describe collection limitations, not control status. Directory permissions, replication lag, attribute defaults, paging and large multivalued attributes may affect even successfully returned evidence. Validate coverage and interpret absent attributes using the applicable platform defaults. Do not infer effective privileges from direct grants or effective host policy from GPO metadata alone.

Suggested review order: establish identity and baseline; compare authentication and password policy with effective DC evidence; correlate account, privilege, delegation and GPO evidence; assess PKI, logging, directory services and trust boundaries; finish with DC protection and recovery readiness. Cross-reference the [Windows collection](../../Windows/README.md) for host-local audit policy, services, patching and host configuration; assess cloud-side identity and synchronization controls separately. No automatic transition between platforms.

## References

- [ActiveDirectory PowerShell module](https://learn.microsoft.com/en-us/powershell/module/activedirectory/)
- [Get-ADRootDSE](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adrootdse)
- [AD DS capability OID](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adts/5030ad4b-6bc6-4929-b2ab-67733269c025)
- [Microsoft guidance on avoiding default AD drive initialization](https://devblogs.microsoft.com/scripting/powertip-avoid-loading-the-ad-drive-with-the-active-directory-module/)
- [PowerShell scope rules](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_scopes?view=powershell-5.1)
