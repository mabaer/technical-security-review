# Network and Directory Services

[Domain script](../scripts/network-and-directory-services.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

Automated checks use only the verified DC and directory metadata. Forest topology reads require explicit approval. DNS server, host firewall, time synchronization and replication evidence are manual; do not initiate network probes, referrals, DNS zone transfers or replication.

Run `./Identity/Active-Directory/scripts/network-and-directory-services.ps1 -Server dc01.ad.example.com -ExpectedDomain ad.example.com` from the repository root for default checks. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`; preflight errors terminate before collection. For a denied or unavailable preflight record all affected checks as not run separately.

## AD-NET-001 — Selected Directory Server Readiness

Read selected DC readiness indicators from RootDSE.

```powershell
.\Identity\Active-Directory\scripts\network-and-directory-services.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-NET-001
```

**Notes:** DC scope. RootDSE readiness is not proof of healthy replication or current partner connectivity. A non-GC can legitimately report not ready for GC. Missing values are partial evidence.

**References:** [Get-ADRootDSE](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adrootdse), [Replication and topology management](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/powershell/introduction-to-active-directory-replication-and-topology-management-using-windows-powershell--level-100-)

## AD-NET-002 — Directory Site Inventory

Retrieve visible forest site identifiers.

```powershell
.\Identity\Active-Directory\scripts\network-and-directory-services.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-NET-002 -AllowForest
```

**Notes:** Opt-in. Forest scope. Named forest topology metadata. No site discovery or connections to other DCs.

**References:** [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject), [Get-ADReplicationSite](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adreplicationsite)

## AD-NET-003 — Directory Subnet Assignment Inventory

Retrieve visible subnet-to-site mapping metadata.

```powershell
.\Identity\Active-Directory\scripts\network-and-directory-services.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-NET-003 -AllowForest
```

**Notes:** Opt-in. Forest scope. Sensitive topology; explicit forest scope. No site reference resolution. Missing association may indicate visibility or configuration issues; no network enumeration.

**References:** [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject), [Get-ADReplicationSubnet](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adreplicationsubnet)

## AD-NET-004 — Directory Network Segmentation and Management Exposure

Review approved network flows to and between directory hosts.

```text
Use existing firewall and architecture evidence for approved DCs. Compare allowed
client, administration and replication flows against deployed DNS, Kerberos, LDAP/GC,
SMB, RPC and ADWS roles; include required dynamic RPC ranges and source restrictions.
```

**Notes:** Manual only. DC scope. No scans, firewall changes or port probes. Use Microsoft port documentation as applicability guidance, not a blanket allowlist.

**References:** [AD domain and trust firewall requirements](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/config-firewall-for-ad-domains-and-trusts), [Windows service ports](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/service-overview-and-network-port-requirements)

## AD-NET-005 — LDAP and Global Catalog Service Exposure

Review listener and access restrictions for directory query services.

```text
Request existing sanitized listener inventory and firewall evidence for LDAP, LDAPS,
GC and secure GC where applicable. Review allowed networks and authorized service
consumers; correlate with AD-AUTH-002, AD-AUTH-003 and AD-ENC-010.
```

**Notes:** Manual only. DC scope. No LDAP bind or TLS test. Listener presence does not establish authentication or transport protection.

**References:** [AD domain and trust firewall requirements](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/config-firewall-for-ad-domains-and-trusts), [DNS and AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/dns-and-ad-ds)

## AD-NET-006 — Directory DNS Zone and Dynamic Update Policy

Review configuration of approved directory DNS zones.

```text
Use existing DNS Manager or owner-exported zone metadata for approved DNS servers.
Record AD integration, zone type, replication scope and dynamic update mode.
Compare secure-only update requirements with documented exceptions and
owner-reviewed update authorization.
```

**Notes:** Manual only. DNS host scope. No DNS server connection, DNS record dumps or update requests. Secure updates depend on zone type and ACLs.

**References:** [DNS and AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/dns-and-ad-ds), [Dynamic DNS update](https://learn.microsoft.com/en-us/windows-server/networking/dns/dynamic-update)

## AD-NET-007 — DNS Transfer and Forwarding Restrictions

Review zone transfer and DNS forwarding boundaries.

```text
Obtain existing approved DNS server evidence for relevant zone transfer settings,
permitted secondary servers, recursion, forwarders and conditional forwarders.
Review expected client networks and ownership of delegated or external zones.
```

**Notes:** Manual only. DNS host scope. No DNS queries, transfer attempts or external lookups. A configured destination is not proof of its trustworthiness.

**References:** [DNS and AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/dns-and-ad-ds), [Dynamic DNS update](https://learn.microsoft.com/en-us/windows-server/networking/dns/dynamic-update), [AD domain and trust firewall requirements](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/config-firewall-for-ad-domains-and-trusts)

## AD-NET-008 — Directory Time Hierarchy and Synchronization Evidence

Review time-source design and existing synchronization health.

```text
Request existing Windows Time configuration/status evidence for approved DCs,
including the forest-root PDC where separately authorized. Record source type,
authoritative source governance, last successful sync, offset and exceptions.
```

**Notes:** Manual only. DC scope. No time synchronization trigger or external NTP request. Correlate with AD-SYS-004; configured source is not proof of healthy time.

**References:** [Windows Time Service](https://learn.microsoft.com/en-us/windows-server/networking/windows-time-service/how-the-windows-time-service-works), [Windows Time tools and settings](https://learn.microsoft.com/en-us/windows-server/networking/windows-time-service/windows-time-service-tools-and-settings)

## AD-NET-009 — Directory Replication and Topology Health Evidence

Review existing replication health for approved directory replicas.

```text
Request existing sanitized replication status/failure reports for approved DCs
and partitions. Review recent successful replication, failures, age, approved
site links and topology changes. Record unapproved partners as out of scope.
Correlate with AD-NET-001, AD-GPO-007 and AD-ACL-004.
```

**Notes:** Manual only. DC scope. No replication cmdlet invocation, synchronization, topology recalculation or partner connection. Existing reports may be stale.

**References:** [Replication and topology management](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/powershell/introduction-to-active-directory-replication-and-topology-management-using-windows-powershell--level-100-), [Get-ADReplicationFailure](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adreplicationfailure)
