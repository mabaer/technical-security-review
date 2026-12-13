# Security Configuration

[Domain script](../scripts/security-configuration.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

Run `./Identity/Active-Directory/scripts/security-configuration.ps1 -Server dc01.ad.example.com -ExpectedDomain ad.example.com` from the repository root for default checks, if present. For a particular check use the invocation below. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`; preflight errors terminate before collection. For a denied or unavailable preflight record all affected checks as not run separately.

## AD-CFG-001 — Machine Account Creation Quota

Retrieve the domain machine-account quota attribute.

```powershell
.\Identity\Active-Directory\scripts\security-configuration.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-CFG-001
```

**Notes:** Domain scope. The quota is not a complete domain-join authorization decision; delegated creation rights and the workstation-join user right must be reviewed separately. Missing value is unknown.

**References:** [Machine account quota](https://learn.microsoft.com/en-us/windows/win32/adschema/a-ms-ds-machineaccountquota), [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject)

## AD-CFG-002 — Directory Service Heuristics

Read the forest-wide dSHeuristics value from the Directory Service configuration object.

```powershell
.\Identity\Active-Directory\scripts\security-configuration.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-CFG-002 -AllowForest
```

**Notes:** Opt-in. Forest scope. Requires forest approval. Interpret positions, omitted characters and release-dependent defaults using the protocol specification. A missing value does not establish effective settings; do not infer anonymous access from this alone.

**References:** [dSHeuristics](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adts/e5899be4-862e-496f-9a38-33950617d2c5), [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject)

## AD-CFG-003 — Directory Service LDAP Policy Assignment

Retrieve the selected DC NTDS Settings object LDAP query-policy reference.

```powershell
.\Identity\Active-Directory\scripts\security-configuration.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-CFG-003 -AllowForest
```

**Notes:** Opt-in. Forest scope. Forest configuration scope restricted to the selected DC object. This is a reference, not effective LDAP limits; absent reference may cause default or site-level policy to apply. Do not follow references outside scope.

**References:** [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject), [LDAP administration limits](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adts/3f0137a1-63df-400c-bf97-e1040f055a99)

## AD-CFG-004 — Domain Join Authorization Evidence

Review domain-join policy and approved provisioning arrangements without creating or joining computers.

```text
Review existing effective DC policy evidence for:
Computer Configuration > Windows Settings > Security Settings >
Local Policies > User Rights Assignment > Add workstations to domain.
Correlate with AD-CFG-001 and owner evidence of delegated computer creation rights.
Record policy source, applicable DCs, approved exceptions and review date.
```

**Notes:** Manual only. Domain / DC scope. The user right and directory ACLs have different semantics. Do not attempt a join or enumerate unrelated OU ACLs. Detailed delegated rights will be covered in Access Control & Delegation.

**References:** [Add workstations to domain](https://learn.microsoft.com/en-us/windows/security/threat-protection/security-policy-settings/add-workstations-to-domain), [Machine account quota](https://learn.microsoft.com/en-us/windows/win32/adschema/a-ms-ds-machineaccountquota)

## AD-CFG-005 — Domain Controller Security Baseline Evidence

Compare the selected DC configuration against an approved, version-appropriate baseline.

```text
Obtain the approved DC baseline, existing applied-policy report and exception register.
Record baseline revision, selected DC OS version, applicability, exceptions,
and unresolved configuration deviations. Use the Windows collection separately
for authorized host-local configuration checks.
```

**Notes:** Manual only. DC scope. Do not import baselines, refresh policy, run remediation or initiate remote host collection. Baseline alignment is not a compliance verdict.

**References:** [Security Compliance Toolkit](https://learn.microsoft.com/en-us/windows/security/threat-protection/security-compliance-toolkit-10)

## AD-CFG-006 — Configuration Consistency and Replication Evidence

Review whether security-relevant directory settings have converged on separately approved DCs.

```text
Compare existing timestamped evidence for the same domain settings from
individually approved DCs. Obtain existing replication-health summaries and
change/replication timestamps from the owner. Record discrepancies and coverage gaps.
```

**Notes:** Manual only. Domain / DC scope. No replication triggers, forced synchronization, automatic DC iteration or network tests. A single replica does not establish convergence.

**References:** [AD replication concepts](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/replication/active-directory-replication-concepts)
