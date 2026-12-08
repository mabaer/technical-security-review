# Password Policy & Account Lockout

[Windows prerequisites and evidence handling](../README.md) | [Domain script](../scripts/password-policy.ps1)

## WIN-PWD-001 — Local Password & Account Lockout Policy

Retrieve password length, complexity, history, age, reversible encryption and lockout settings from the non-merged security database export.

```powershell
.\Windows\scripts\password-policy.ps1 -CheckId WIN-PWD-001
```

**Notes:** Elevated session; not applicable to domain controllers. Uses secedit and temporarily writes sensitive INF/log files (cleanup is attempted; interruption may leave files). Review `CollectionStatus`, `Diagnostic` and `Evidence` (`Setting`, `Present`, `Value`); absent values are not disabled settings. This export does not prove original Local GPO settings or every account's effective policy.

**References:** [secedit export](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/secedit-export)

## WIN-PWD-002 — Merged Password & Account Lockout Policy

Retrieve password and lockout settings from the merged local/domain security policy export.

```powershell
.\Windows\scripts\password-policy.ps1 -CheckId WIN-PWD-002
```

**Notes:** Opt-in. Same elevation, temporary-file and evidence precautions as WIN-PWD-001. Not applicable to domain controllers. The merged export is not a full Resultant Set of Policy or a particular domain user's resultant password policy.

**References:** [secedit export](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/secedit-export)

## WIN-PWD-003 — Default AD Domain Password Policy

Retrieve the default password and lockout settings for an explicitly authorized AD DS domain.

```powershell
$Domain = 'ad.example.com' # Replace with the authorized DNS domain.
Get-ADDefaultDomainPasswordPolicy -Identity $Domain -Server $Domain -ErrorAction Stop |
    Select-Object DistinguishedName, ComplexityEnabled, MinPasswordLength,
        PasswordHistoryCount, MinPasswordAge, MaxPasswordAge, ReversibleEncryptionEnabled,
        LockoutThreshold, LockoutDuration, LockoutObservationWindow
```

**Notes:** Opt-in; directory query with current identity. Requires ActiveDirectory module and directory read access. Durations are TimeSpan values. Does not cover local SAM, Entra ID or each user's resultant policy; compare fine-grained policies separately.

**References:** [Get-ADDefaultDomainPasswordPolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-addefaultdomainpasswordpolicy)

## WIN-PWD-004 — Fine-Grained AD Password Policies

Retrieve visible password settings objects, precedence and assigned subjects in an explicitly authorized AD DS domain.

```powershell
$Domain = 'ad.example.com' # Replace with the authorized DNS domain.
Get-ADFineGrainedPasswordPolicy -Filter * -Server $Domain -ErrorAction Stop |
    Select-Object Name, DistinguishedName, Precedence, AppliesTo, ComplexityEnabled,
        MinPasswordLength, PasswordHistoryCount, MinPasswordAge, MaxPasswordAge,
        ReversibleEncryptionEnabled, LockoutThreshold, LockoutDuration, LockoutObservationWindow
```

**Notes:** Opt-in; requires ActiveDirectory module and directory read access. `AppliesTo` may expose subject distinguished names. Empty output is limited to visible objects; does not expand groups or calculate individual resultant policies.

**References:** [Get-ADFineGrainedPasswordPolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adfinegrainedpasswordpolicy), [Get-ADUserResultantPasswordPolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-aduserresultantpasswordpolicy)
