# System Information

[Domain script](../scripts/system-information.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

Run `./Identity/Active-Directory/scripts/system-information.ps1 -Server dc01.ad.example.com -ExpectedDomain ad.example.com` from the repository root for default checks, if present. For a particular check use the invocation below. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`; preflight errors terminate before collection. For a denied or unavailable preflight record all affected checks as not run separately.

## AD-SYS-001 — Directory Server Identity and Naming Context

Retrieve the identity of the explicitly selected DC and its default domain naming context.

```powershell
.\Identity\Active-Directory\scripts\system-information.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-SYS-001
```

**Notes:** DC scope. Run first. RootDSE is also checked before every domain-script invocation. Functional levels are not operating system versions or evidence of patch status.

**References:** [Get-ADRootDSE](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adrootdse)

## AD-SYS-002 — Domain Identity and Functional Level

Retrieve the selected domain name, SID and functional level.

```powershell
.\Identity\Active-Directory\scripts\system-information.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-SYS-002
```

**Notes:** Domain scope. Read from the selected DC; SID and internal names are sensitive. Domain functional level does not establish all DC versions.

**References:** [Get-ADDomain](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-addomain), [Functional levels](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/raise-domain-forest-functional-levels)

## AD-SYS-003 — Selected Domain Controller Metadata

Retrieve directory metadata for the selected DC.

```powershell
.\Identity\Active-Directory\scripts\system-information.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-SYS-003
```

**Notes:** DC scope. Directory-reported OS metadata is not a live host build or patch inventory. No remote host session or DC discovery.

**References:** [Get-ADDomainController](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-addomaincontroller)

## AD-SYS-004 — Domain Operations Master Role Holders

Retrieve the domain-level FSMO role assignments.

```powershell
.\Identity\Active-Directory\scripts\system-information.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-SYS-004
```

**Notes:** Domain scope. Role-holder names are directory metadata, not connectivity or health evidence. No connection to the named role holders.

**References:** [Get-ADDomain](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-addomain)

## AD-SYS-005 — Forest Identity and Functional Level

Retrieve forest-root naming context and functional level reported by the selected DC.

```powershell
.\Identity\Active-Directory\scripts\system-information.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-SYS-005 -AllowForest
```

**Notes:** Opt-in. Forest scope. Requires separate forest approval. Does not connect to a forest-root DC or enumerate other domains. The RootDSE preflight incidentally reads forest metadata but default checks do not emit it.

**References:** [Get-ADRootDSE](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adrootdse)

## AD-SYS-006 — Domain Controller Inventory

List visible DC objects and selected deployment metadata for the approved domain.

```powershell
.\Identity\Active-Directory\scripts\system-information.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-SYS-006
```

**Notes:** Opt-in. Domain scope. Potentially sensitive topology. Uses directory inventory through the pinned DC (not -Discover); no intentional follow-up queries to returned hosts. Results may be stale or incomplete.

**References:** [Get-ADDomainController](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-addomaincontroller)

## AD-SYS-007 — Forest Schema Version

Retrieve the schema object version from the selected DC.

```powershell
.\Identity\Active-Directory\scripts\system-information.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-SYS-007 -AllowForest
```

**Notes:** Opt-in. Forest scope. Requires forest approval. Schema version is not a complete schema extension inventory, DC OS version or patch baseline.

**References:** [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject), [Schema version attribute](https://learn.microsoft.com/en-us/windows/win32/adschema/a-objectversion)

## AD-SYS-008 — Deployment and Forest Role Context

Correlate directory metadata with the approved forest/domain inventory and forest-level role holders.

```text
Obtain existing owner inventory for the authorized forest.
Record forest and domain boundaries, forest-level FSMO assignments,
DC OS/build evidence and deployment type (including managed AD if applicable).
Compare selected-DC evidence with AD-SYS-001 through AD-SYS-007 where authorized.
```

**Notes:** Manual only. Forest scope. No discovery, new connections or health tests. Only record other domains/hosts if their scope is approved. Managed AD services are outside the initial compatibility claim.

**References:** [Get-ADDomain](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-addomain), [Get-ADForest](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adforest)
