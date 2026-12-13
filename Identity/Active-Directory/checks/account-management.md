# Account Management

[Domain script](../scripts/account-management.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Draft targets AD DS on Windows Server 2019, 2022 and 2025; native syntax and runtime validation pending. Use a dedicated trusted native Windows PowerShell 5.1 session from a FileSystem location with RSAT ActiveDirectory installed and an existing authorized Windows identity. Supply an individually approved DC FQDN (`-Server`) and its expected DNS domain (`-ExpectedDomain`); example names below must be replaced before execution. The script uses Negotiate and the named server, verifies RootDSE hostname and default naming context before check queries, and aborts on mismatch or unavailable identity. This is a scope guard, not a cryptographic server-authentication test; normal AD management authentication and network traffic occur. Do not use a domain locator, alias, port or AD LDS instance. No automatic discovery, credential prompts, privilege escalation, policy refresh, remote host sessions or intentional target modifications. Domain and DC checks are limited to the approved domain and selected DC; forest configuration is separately authorized and requires an explicit forest check ID and `-AllowForest`. Default runs omit opt-in and manual-only checks. `-CheckId` accepts automated IDs only; explicit IDs opt in. Directory reads require applicable object/attribute access and AD Web Services; visibility and replication may be incomplete. Missing values, empty results and errors are not evidence of security. Manual checks use existing sanitized evidence or read-only display where explicitly described; no behavioral tests. Record repo revision, approved scope, UTC and collection status; protect outputs outside the repository. No passwords, hashes, tickets, private keys or arbitrary data payloads. Normal resource use and logging may occur. See the [platform README](../README.md) for the optional full collector and updated scope guard details.

Run `./Identity/Active-Directory/scripts/account-management.ps1 -Server dc01.ad.example.com -ExpectedDomain ad.example.com` from the repository root for default checks, if present. For a particular check use the invocation below. Inspect returned `Evidence`, `CollectionStatus` and `Diagnostic`; preflight errors terminate before collection. For a denied or unavailable preflight record all affected checks as not run separately.

## AD-ACC-001 — Built-in Administrator Account Status

Retrieve the enabled and expiration metadata for the domain built-in Administrator.

```powershell
.\Identity\Active-Directory\scripts\account-management.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-ACC-001
```

**Notes:** Domain scope. RID 500 identifies the account regardless of renaming. An absent expiration date can mean no expiry; the common guard reports null as partial. No logon test.

**References:** [Get-ADUser](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-aduser), [Default user accounts](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-default-user-accounts)

## AD-ACC-002 — Built-in Guest Account Status

Retrieve the enabled status of the domain built-in Guest account.

```powershell
.\Identity\Active-Directory\scripts\account-management.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-ACC-002
```

**Notes:** Domain scope. RID 501 is independent of localized names. Enabled status alone does not establish logon rights.

**References:** [Get-ADUser](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-aduser), [Default user accounts](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-default-user-accounts)

## AD-ACC-003 — User Account Lifecycle Inventory

Retrieve visible user account status and lifecycle timestamps.

```powershell
.\Identity\Active-Directory\scripts\account-management.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-ACC-003
```

**Notes:** Opt-in. Domain scope. Broad named inventory; sensitive. LastLogonDate derives from replicated lastLogonTimestamp and is approximate, not definitive inactivity. LockedOut reflects the selected DC; missing timestamps may be legitimate. Correlate with owner-approved activity evidence.

**References:** [Get-ADUser](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-aduser), [Default user accounts](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-default-user-accounts)

## AD-ACC-004 — Account Password and Preauthentication Exceptions

Review visible user account flags relevant to password and Kerberos policy exceptions.

```powershell
.\Identity\Active-Directory\scripts\account-management.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-ACC-004
```

**Notes:** Opt-in. Domain scope. Broad named inventory. Flags are configuration indicators, not proof of blank passwords, recoverable secrets or actual authentication behavior. Correlate with AD-PWD-001 through AD-PWD-007 and approved exceptions. No credential material.

**References:** [Get-ADUser](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-aduser), [UserAccountControl flags](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/useraccountcontrol-manipulate-account-properties)

## AD-ACC-005 — Computer Account Lifecycle Inventory

Retrieve visible computer account status and activity metadata.

```powershell
.\Identity\Active-Directory\scripts\account-management.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-ACC-005
```

**Notes:** Opt-in. Domain scope. Broad named inventory; no host connections. Replicated timestamps can be delayed; computer password age alone does not prove inactivity or a broken secure channel. Confirm retirement and ownership with existing asset records.

**References:** [Get-ADComputer](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adcomputer)

## AD-ACC-006 — Managed Service Account Inventory

Retrieve visible managed service account types and status.

```powershell
.\Identity\Active-Directory\scripts\account-management.ps1 `
    -Server dc01.ad.example.com -ExpectedDomain ad.example.com `
    -CheckId AD-ACC-006
```

**Notes:** Opt-in. Domain scope. Broad named inventory. Does not read managed passwords or retrieval ACLs. Standalone and group managed accounts differ; version-specific types may need separate owner evidence.

**References:** [Get-ADServiceAccount](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adserviceaccount), [Manage group managed service accounts](https://learn.microsoft.com/en-us/windows-server/security/group-managed-service-accounts/getting-started-with-group-managed-service-accounts)

## AD-ACC-007 — Traditional Service Account Governance

Review approved service-account lifecycle and ownership evidence.

```text
Obtain the existing service account register for the approved domain.
For a small approved sample record purpose, owner, account type, permitted
logon contexts, credential rotation policy and documented exceptions.
Correlate with AD-ACC-003, AD-ACC-004 and AD-ACC-006 where authorized.
```

**Notes:** Manual only. Domain scope. SPNs alone do not identify all service accounts. Do not query service hosts, retrieve passwords or test logons. Minimize account identifiers.

**References:** [Default user accounts](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-default-user-accounts), [Manage group managed service accounts](https://learn.microsoft.com/en-us/windows-server/security/group-managed-service-accounts/getting-started-with-group-managed-service-accounts)

## AD-ACC-008 — Managed Service Account Retrieval Authorization

Review which approved principals may retrieve a selected managed service account credential.

```text
Request existing sanitized owner evidence of the selected account's retrieval
or usage authorization (for gMSA, PrincipalsAllowedToRetrieveManagedPassword),
account type, intended service hosts, group ownership and review date.
Compare the approved principal set with the documented service requirements.
```

**Notes:** Manual only. Domain scope. No msDS-ManagedPassword, managed password IDs/blobs, group expansion or Test-ADServiceAccount. Retrieval authorization is not proof of actual retrieval; account types differ.

**References:** [Manage group managed service accounts](https://learn.microsoft.com/en-us/windows-server/security/group-managed-service-accounts/getting-started-with-group-managed-service-accounts), [Get-ADServiceAccount](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adserviceaccount)

## AD-ACC-009 — Joiner Mover Leaver and Emergency Account Evidence

Review whether account creation, changes, disablement and exceptional access are governed.

```text
Review existing redacted approval and periodic recertification records for a
small approved sample of new, changed, departed and emergency accounts.
Compare recorded lifecycle state with the selected DC evidence if available.
Record ownership, review date and outstanding exceptions only.
```

**Notes:** Manual only. Domain scope. No identity workflow execution or account changes. Emergency account privilege design is separately reviewed in AD-PRV-009.

**References:** [Default user accounts](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-default-user-accounts), [Privileged accounts and groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-b--privileged-accounts-and-groups-in-active-directory)
