# Trusts and Integration

[Domain script](../scripts/trusts-and-integration.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

Automated checks retrieve only local-domain trusted-domain-object metadata through the approved DC. They neither contact trust partners nor retrieve authentication secrets. All partner-side, federation and synchronization evidence requires separately authorized owner evidence.

This module has no default automated checks; specify an approved check ID. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`; preflight errors terminate before collection. For a denied or unavailable preflight record all affected checks as not run separately.

## AD-INT-001 — Local Domain Trust Inventory

Retrieve visible local trusted-domain-object relationship metadata.

```powershell
.\Identity\Active-Directory\scripts\trusts-and-integration.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-INT-001
```

**Notes:** Opt-in. Domain scope. Sensitive named relationship metadata. Direction is relative to the local domain; raw values are retained. No partner resolution, trust verification or authentication data.

**References:** [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject), [Trusted domain object schema](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adsc/8dccfa3a-9f60-4691-919b-7851ea6c83a9), [Trust object data model](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-lsad/0228f75e-9725-479c-b4cd-1cacd667343c)

## AD-INT-002 — Local Trust Attribute and Encryption Metadata

Retrieve configured trust flags and supported encryption-type metadata.

```powershell
.\Identity\Active-Directory\scripts\trusts-and-integration.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-INT-002
```

**Notes:** Opt-in. Domain scope. Sensitive configuration; interpret raw flags using trust type, direction, OS and documented defaults. Missing or zero encryption mask is not proof of an effective algorithm. No authentication material.

**References:** [Trusted domain object schema](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adsc/8dccfa3a-9f60-4691-919b-7851ea6c83a9), [Trust object data model](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-lsad/0228f75e-9725-479c-b4cd-1cacd667343c), [Trust attributes](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adts/e9a2d23c-c31e-4a6f-88a0-6646fdb51a3c)

## AD-INT-003 — Trust Direction and Transitivity Governance

Review expected trust boundaries against local trust metadata.

```text
Compare AD-INT-001 and AD-INT-002 with the approved trust inventory. Record
trust purpose, owner, direction relative to local domain, type, transitivity,
permitted populations, review date and retirement criteria. Where approved,
compare existing evidence from the other side.
```

**Notes:** Manual only. Domain scope. No trust creation, verification or partner connection. One-sided metadata does not establish partner state.

**References:** [Trust object data model](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-lsad/0228f75e-9725-479c-b4cd-1cacd667343c), [Trust attributes](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adts/e9a2d23c-c31e-4a6f-88a0-6646fdb51a3c)

## AD-INT-004 — SID Filtering and Cross-Trust Identity Restrictions

Review trust-boundary SID filtering and migration exceptions.

```text
Use existing owner-reviewed trust configuration evidence and AD-INT-002 flags.
Review applicable SID filtering/quarantine, SID history exceptions and claims
transformation in context of the trust type and direction. Record exception
expiry and existing approval evidence.
```

**Notes:** Manual only. Domain scope. No token construction, SID history modification, trust testing or cross-domain lookup. Do not infer security from a single flag.

**References:** [SID filtering and claims transformation](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-pac/55fc19f2-55ba-4251-8a6a-103dd7c66280), [Trust attributes](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-adts/e9a2d23c-c31e-4a6f-88a0-6646fdb51a3c), [Trust configuration options](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/netdom-trust)

## AD-INT-005 — Selective Authentication and Resource Authorization

Review permitted cross-trust authentication and resource access.

```text
Use existing trust-side authentication-mode evidence and owner-reviewed Allowed
to Authenticate permissions for approved resources, where selective authentication
applies. Compare intended external identities, resource scope and existing effective
access evidence; record forest-wide/domain-wide authentication exceptions.
```

**Notes:** Manual only. Domain scope. No authentication attempts or foreign group expansion. Selective authentication is distinct from resource authorization.

**References:** [Trust configuration options](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/netdom-trust), [AD security groups](https://learn.microsoft.com/en-us/windows/security/identity-protection/access-control/active-directory-security-groups)

## AD-INT-006 — Trust Secure Channel and Credential Lifecycle Evidence

Review existing operational and lifecycle evidence for approved trusts.

```text
Request existing sanitized trust health, last successful maintenance and trust
credential lifecycle evidence. Review ownership, supported encryption, patch
compatibility and documented exceptions; correlate with AD-INT-002.
```

**Notes:** Manual only. Domain scope. No secure-channel verification/reset, password retrieval, partner contact or replication. Existing health evidence is time-limited.

**References:** [Trust object data model](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-lsad/0228f75e-9725-479c-b4cd-1cacd667343c), [Trust configuration options](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/netdom-trust)

## AD-INT-007 — Hybrid Directory Synchronization Boundary

Review on-premises identity synchronization privileges and scope.

```text
Request existing sanitized owner evidence of approved synchronization servers,
connector identities, source OUs/domains, required directory permissions and
writeback scope. Review service-account protection and existing change/health
reports; correlate with AD-ACL-004 and AD-ACC-007.
```

**Notes:** Manual only. Domain scope. Conditional on hybrid integration. Connector hosts require separate approval; cloud-side policy belongs to Entra ID. No sync runs, connector queries or credential export.

**References:** [Entra security operations guide](https://learn.microsoft.com/en-us/entra/architecture/security-operations-introduction), [AD security groups](https://learn.microsoft.com/en-us/windows/security/identity-protection/access-control/active-directory-security-groups)

## AD-INT-008 — Federation and External Directory Integration Evidence

Review on-premises federation and external directory trust dependencies.

```text
Obtain existing owner evidence for approved AD FS or other directory integration:
service identity, delegation, trust/issuer lifecycle, relying-party scope, signing
key custody, privileged administration and monitoring. Review documented exceptions.
```

**Notes:** Manual only. Domain scope. Conditional. Separate approval for integration hosts and cloud endpoints; no federation metadata retrieval, token generation, private key access or authentication tests.

**References:** [AD FS security best practices](https://learn.microsoft.com/en-us/windows-server/identity/ad-fs/deployment/best-practices-securing-ad-fs), [Entra security operations guide](https://learn.microsoft.com/en-us/entra/architecture/security-operations-introduction)
