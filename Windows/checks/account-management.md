# Account Management

[Windows prerequisites and evidence handling](../README.md) | [Domain script](../scripts/account-management.ps1)

## WIN-ACC-001 — Local User Accounts

Retrieve local accounts, enabled state, password and account flags, and logon timestamps.

```powershell
Get-LocalUser -ErrorAction Stop | Select-Object Name, SID, Enabled, PrincipalSource,
    PasswordRequired, PasswordLastSet, PasswordExpires, UserMayChangePassword,
    LastLogon, AccountExpires
```

**Notes:** Local SAM only (not domain controllers). PasswordRequired does not prove that a password exists or is strong; timestamps may be incomplete.

**References:** [Get-LocalUser](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.localaccounts/get-localuser)

## WIN-ACC-002 — Built-in Administrator Account

Identify the built-in local Administrator by RID 500, regardless of its name or system language.

```powershell
Get-LocalUser -ErrorAction Stop |
    Where-Object { $_.SID.Value -match '^S-1-5-21-(\d+-){2}\d+-500$' } |
    Select-Object Name, SID, Enabled, PrincipalSource, PasswordRequired,
        PasswordLastSet, PasswordExpires, UserMayChangePassword, LastLogon, AccountExpires
```

**Notes:** Local SAM only. Expect exactly one account; missing or ambiguous output is not evidence that the account is disabled. Does not test password strength or authentication.

**References:** [Get-LocalUser](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.localaccounts/get-localuser), [Security identifiers](https://learn.microsoft.com/en-us/windows/security/identity-protection/access-control/security-identifiers)

## WIN-ACC-003 — Built-in Guest Account

Identify the built-in local Guest by RID 501, regardless of its name or system language.

```powershell
Get-LocalUser -ErrorAction Stop |
    Where-Object { $_.SID.Value -match '^S-1-5-21-(\d+-){2}\d+-501$' } |
    Select-Object Name, SID, Enabled, PrincipalSource, PasswordRequired,
        PasswordLastSet, PasswordExpires, UserMayChangePassword, LastLogon, AccountExpires
```

**Notes:** Local SAM only. Expect exactly one account; missing or ambiguous output is not evidence that the account is disabled. Does not test password strength or authentication.

**References:** [Get-LocalUser](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.localaccounts/get-localuser), [Security identifiers](https://learn.microsoft.com/en-us/windows/security/identity-protection/access-control/security-identifiers)
