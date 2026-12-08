# Privilege Management

[Windows prerequisites and evidence handling](../README.md) | [Domain script](../scripts/privilege-management.ps1)

## WIN-PRV-001 — Local Administrators Group Membership

Retrieve direct members of the local Administrators group using its language-independent well-known SID.

```powershell
Get-LocalGroupMember -SID ([System.Security.Principal.SecurityIdentifier]'S-1-5-32-544') -ErrorAction Stop |
    Select-Object Name, SID, ObjectClass, PrincipalSource
```

**Notes:** Local SAM only (not domain controllers). Does not expand nested groups or determine effective privilege. Identity resolution may contact directory services or fail; errors are not evidence of an empty group.

**References:** [Get-LocalGroupMember](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.localaccounts/get-localgroupmember), [Security identifiers](https://learn.microsoft.com/en-us/windows/security/identity-protection/access-control/security-identifiers)

## WIN-PRV-002 — User Rights Assignments

Retrieve merged user rights assignments, including explicitly empty assignments and raw principal identifiers.

```powershell
.\Windows\scripts\privilege-management.ps1 -CheckId WIN-PRV-002
```

**Notes:** Opt-in; elevated session. Uses secedit with temporary sensitive INF/log files and attempted cleanup (files may remain after interruption). Review `CollectionStatus`, `Diagnostic` and `Evidence` (`Right`, `Principal`, `ExplicitlyEmpty`). Missing rights are not necessarily unassigned; this is not a per-user effective token. Domain controllers require explicit authorization; their policy scope differs from member hosts.

**References:** [secedit export](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/secedit-export), [Security identifiers](https://learn.microsoft.com/en-us/windows/security/identity-protection/access-control/security-identifiers)
