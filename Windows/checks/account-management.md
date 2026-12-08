# Account Management

[Windows index](../README.md) | [Domain script](../scripts/account-management.ps1)

All checks are draft; runtime validation is pending. Run only on authorized systems. Use native-architecture Windows PowerShell 5.1 as the initial test baseline. Do not treat successful collection as a security verdict.

## WIN-ACC-001 — Local User Accounts

**Objective:** Review enabled state, password requirement, expiry and last logon.

| Property | Value |
| --- | --- |
| Type | Inventory |
| Applicability | Windows client/server with local SAM (not a DC), Microsoft.PowerShell.LocalAccounts available; exact editions untested |
| Scope | Local host; local account store |
| Execution | Windows PowerShell 5.1, native architecture; CIM and Microsoft.PowerShell.LocalAccounts |
| Privileges | Local account metadata read access; use an authorized elevated session if required by local policy |
| Operational impact | Local read operations; may generate audit events |
| Execution mode | Default |
| Evidence sensitivity | Account names, SIDs, password/account timestamps |
| Validation | Draft — documentation reviewed; Windows runtime not tested |

### Command or procedure

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
    if ($computer.DomainRole -in 4, 5) {
        throw 'TSR:not_applicable: This check targets a local SAM on a non-domain-controller host.'
    }
    if (-not (Get-Command Get-LocalUser -ErrorAction SilentlyContinue)) {
        throw 'TSR:not_supported: Get-LocalUser is unavailable in this PowerShell session.'
    }
    Get-LocalUser -ErrorAction Stop | Select-Object Name, SID, Enabled, PrincipalSource, PasswordRequired, PasswordLastSet, PasswordExpires, UserMayChangePassword, LastLogon, AccountExpires
}
```

### Evidence and review considerations

Review enabled state, password requirement, expiry and last logon. PasswordRequired is an account flag, not proof of actual password strength or whether a password exists.

### Limitations and errors

No domain-user inventory, password hashes, or credential material. LastLogon and timestamps may be unavailable or incomplete. LocalAccounts is unavailable in 32-bit PowerShell on 64-bit Windows.

### References

- [get-localuser](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.localaccounts/get-localuser)
- [win32-computersystem](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-computersystem)

## WIN-ACC-002 — Built-in Administrator Account

**Objective:** Identify the account by local account SID ending in RID 500, independent of localized or renamed account names.

| Property | Value |
| --- | --- |
| Type | Configuration |
| Applicability | Windows client/server with local SAM (not a DC), Microsoft.PowerShell.LocalAccounts available; exact editions untested |
| Scope | Local host; built-in local account |
| Execution | Windows PowerShell 5.1, native architecture; CIM and Microsoft.PowerShell.LocalAccounts |
| Privileges | Local account metadata read access; use an authorized elevated session if required by local policy |
| Operational impact | Local read operations; may generate audit events |
| Execution mode | Default |
| Evidence sensitivity | Account name, SID and status |
| Validation | Draft — documentation reviewed; Windows runtime not tested |

### Command or procedure

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
    if ($computer.DomainRole -in 4, 5) {
        throw 'TSR:not_applicable: This check targets a local SAM on a non-domain-controller host.'
    }
    if (-not (Get-Command Get-LocalUser -ErrorAction SilentlyContinue)) {
        throw 'TSR:not_supported: Get-LocalUser is unavailable in this PowerShell session.'
    }
    $account = @(Get-LocalUser -ErrorAction Stop | Where-Object { $_.SID.Value -match '^S-1-5-21-(\d+-){2}\d+-500$' })
    if ($account.Count -ne 1) { throw 'Expected exactly one local built-in account with RID 500; cannot establish identity.' }
    $account | Select-Object Name, SID, Enabled, PrincipalSource, PasswordRequired, PasswordLastSet, PasswordExpires, UserMayChangePassword, LastLogon, AccountExpires
}
```

### Evidence and review considerations

Identify the account by local account SID ending in RID 500, independent of localized or renamed account names. Review current name, enabled state and password/account flags.

### Limitations and errors

Does not test authentication or prove password quality; not applicable to DCs. Missing account evidence is an error, not evidence that the account is disabled. LocalAccounts architecture limitation applies.

### References

- [get-localuser](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.localaccounts/get-localuser)
- [security-identifiers](https://learn.microsoft.com/en-us/windows/security/identity-protection/access-control/security-identifiers)
- [win32-computersystem](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-computersystem)

## WIN-ACC-003 — Built-in Guest Account

**Objective:** Identify the account by local account SID ending in RID 501, independent of localized or renamed account names.

| Property | Value |
| --- | --- |
| Type | Configuration |
| Applicability | Windows client/server with local SAM (not a DC), Microsoft.PowerShell.LocalAccounts available; exact editions untested |
| Scope | Local host; built-in local account |
| Execution | Windows PowerShell 5.1, native architecture; CIM and Microsoft.PowerShell.LocalAccounts |
| Privileges | Local account metadata read access; use an authorized elevated session if required by local policy |
| Operational impact | Local read operations; may generate audit events |
| Execution mode | Default |
| Evidence sensitivity | Account name, SID and status |
| Validation | Draft — documentation reviewed; Windows runtime not tested |

### Command or procedure

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
    if ($computer.DomainRole -in 4, 5) {
        throw 'TSR:not_applicable: This check targets a local SAM on a non-domain-controller host.'
    }
    if (-not (Get-Command Get-LocalUser -ErrorAction SilentlyContinue)) {
        throw 'TSR:not_supported: Get-LocalUser is unavailable in this PowerShell session.'
    }
    $account = @(Get-LocalUser -ErrorAction Stop | Where-Object { $_.SID.Value -match '^S-1-5-21-(\d+-){2}\d+-501$' })
    if ($account.Count -ne 1) { throw 'Expected exactly one local built-in account with RID 501; cannot establish identity.' }
    $account | Select-Object Name, SID, Enabled, PrincipalSource, PasswordRequired, PasswordLastSet, PasswordExpires, UserMayChangePassword, LastLogon, AccountExpires
}
```

### Evidence and review considerations

Identify the account by local account SID ending in RID 501, independent of localized or renamed account names. Review current name, enabled state and password/account flags.

### Limitations and errors

Does not test authentication or prove password quality; not applicable to DCs. Missing account evidence is an error, not evidence that the account is disabled. LocalAccounts architecture limitation applies.

### References

- [get-localuser](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.localaccounts/get-localuser)
- [security-identifiers](https://learn.microsoft.com/en-us/windows/security/identity-protection/access-control/security-identifiers)
- [win32-computersystem](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-computersystem)

