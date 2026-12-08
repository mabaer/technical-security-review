# Password Policy & Account Lockout

[Windows index](../README.md) | [Domain script](../scripts/password-policy.ps1)

All checks are draft; runtime validation is pending. Run only on authorized systems. Use native-architecture Windows PowerShell 5.1 as the initial test baseline. Do not treat successful collection as a security verdict.

## WIN-PWD-001 — Local Password & Account Lockout Policy

**Objective:** Each row contains Setting, Present, and the raw INF Value (string).

| Property | Value |
| --- | --- |
| Type | Configuration |
| Applicability | Windows client/server, non-domain-controller role; secedit available. Exact edition/version support not tested. |
| Scope | Local host; system security database export without /mergedpolicy |
| Execution | Windows PowerShell 5.1 (native architecture); CIM and secedit.exe |
| Privileges | Authorized elevated local session for security policy export; CIM read access |
| Operational impact | Local security database export; creates a unique temporary INF/log directory and attempts cleanup in finally. No configuration apply/import. May generate logs; interrupted execution or cleanup failure may leave sensitive files. |
| Execution mode | Default |
| Evidence sensitivity | Internal security settings; temporary export may include additional security policy data |
| Validation | Draft — documentation reviewed; Windows runtime not tested |

### Command or procedure

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
    if ($computer.DomainRole -in 4, 5) {
        throw 'TSR:not_applicable: This check targets a local SAM on a non-domain-controller host.'
    }
    $secedit = (Get-Command secedit.exe -CommandType Application -ErrorAction Stop).Source
    $temp = Join-Path ([System.IO.Path]::GetTempPath()) ('tsr-' + [guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $temp -ErrorAction Stop
    try {
        $cfg = Join-Path $temp 'policy.inf'
        $log = Join-Path $temp 'export.log'
        & $secedit /export /areas securitypolicy /cfg $cfg /log $log | Out-Null
        $exitCode = $LASTEXITCODE
        if ($exitCode -ne 0) { throw "secedit export failed (exit code $exitCode)." }
        if (-not (Test-Path -LiteralPath $cfg -PathType Leaf)) { throw 'secedit did not create an INF file.' }
        $lines = Get-Content -LiteralPath $cfg -ErrorAction Stop
        $values = @{}
        $section = ''
        foreach ($line in $lines) {
            if ($line -match '^\s*\[([^\]]+)\]\s*$') { $section = $Matches[1]; continue }
            if ($section -eq 'System Access' -and $line -match '^\s*([^=]+?)\s*=\s*(.*?)\s*$') {
                $values[$Matches[1].Trim()] = $Matches[2]
            }
        }
        $keys = @('MinimumPasswordLength', 'PasswordComplexity', 'PasswordHistorySize',
            'MinimumPasswordAge', 'MaximumPasswordAge', 'ClearTextPassword',
            'LockoutBadCount', 'ResetLockoutCount', 'LockoutDuration')
        foreach ($key in $keys) {
            [pscustomobject]@{
                Setting = $key
                Present = $values.ContainsKey($key)
                Value = $values[$key]
            }
        }
    } finally {
        try { Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction Stop }
        catch { Write-Warning "Temporary evidence cleanup failed at $temp : $($_.Exception.Message)" }
    }
}
```

### Evidence and review considerations

Each row contains Setting, Present, and the raw INF Value (string). Review minimum length, complexity, history, age, reversible encryption and lockout thresholds/durations. A missing key is not zero or disabled; the module reports partial (or error if all keys are missing). Interpret units and special values against the Windows policy documentation.

### Limitations and errors

This is a non-merged security database export, not proof of the original Local GPO settings or of effective policy for every account. Compare the merged export and policy provenance separately. DCs are excluded. Export failures are reported; no fallback to assumed defaults.

### References

- [secedit-export](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/secedit-export)
- [win32-computersystem](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-computersystem)

## WIN-PWD-002 — Merged Password & Account Lockout Policy

**Objective:** Each row contains Setting, Present, and the raw INF Value (string).

| Property | Value |
| --- | --- |
| Type | Configuration |
| Applicability | Windows client/server, non-domain-controller role; secedit available. Exact edition/version support not tested. |
| Scope | Local host; merged domain and local policy security settings |
| Execution | Windows PowerShell 5.1 (native architecture); CIM and secedit.exe |
| Privileges | Authorized elevated local session for security policy export; CIM read access |
| Operational impact | Local security database export; creates a unique temporary INF/log directory and attempts cleanup in finally. No configuration apply/import. May generate logs; interrupted execution or cleanup failure may leave sensitive files. |
| Execution mode | Opt-in |
| Evidence sensitivity | Internal security settings; temporary export may include additional security policy data |
| Validation | Draft — documentation reviewed; Windows runtime not tested |

### Command or procedure

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
    if ($computer.DomainRole -in 4, 5) {
        throw 'TSR:not_applicable: This check targets a local SAM on a non-domain-controller host.'
    }
    $secedit = (Get-Command secedit.exe -CommandType Application -ErrorAction Stop).Source
    $temp = Join-Path ([System.IO.Path]::GetTempPath()) ('tsr-' + [guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $temp -ErrorAction Stop
    try {
        $cfg = Join-Path $temp 'policy.inf'
        $log = Join-Path $temp 'export.log'
        & $secedit /export /mergedpolicy /areas securitypolicy /cfg $cfg /log $log | Out-Null
        $exitCode = $LASTEXITCODE
        if ($exitCode -ne 0) { throw "secedit export failed (exit code $exitCode)." }
        if (-not (Test-Path -LiteralPath $cfg -PathType Leaf)) { throw 'secedit did not create an INF file.' }
        $lines = Get-Content -LiteralPath $cfg -ErrorAction Stop
        $values = @{}
        $section = ''
        foreach ($line in $lines) {
            if ($line -match '^\s*\[([^\]]+)\]\s*$') { $section = $Matches[1]; continue }
            if ($section -eq 'System Access' -and $line -match '^\s*([^=]+?)\s*=\s*(.*?)\s*$') {
                $values[$Matches[1].Trim()] = $Matches[2]
            }
        }
        $keys = @('MinimumPasswordLength', 'PasswordComplexity', 'PasswordHistorySize',
            'MinimumPasswordAge', 'MaximumPasswordAge', 'ClearTextPassword',
            'LockoutBadCount', 'ResetLockoutCount', 'LockoutDuration')
        foreach ($key in $keys) {
            [pscustomobject]@{
                Setting = $key
                Present = $values.ContainsKey($key)
                Value = $values[$key]
            }
        }
    } finally {
        try { Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction Stop }
        catch { Write-Warning "Temporary evidence cleanup failed at $temp : $($_.Exception.Message)" }
    }
}
```

### Evidence and review considerations

Each row contains Setting, Present, and the raw INF Value (string). Review minimum length, complexity, history, age, reversible encryption and lockout thresholds/durations. A missing key is not zero or disabled; the module reports partial (or error if all keys are missing). Interpret units and special values against the Windows policy documentation.

### Limitations and errors

/mergedpolicy merges domain and local policy security settings. It is not a full Resultant Set of Policy, and does not establish a domain user’s resultant password policy or actual authentication behavior. DCs are excluded.

### References

- [secedit-export](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/secedit-export)
- [win32-computersystem](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-computersystem)

## WIN-PWD-003 — Default AD Domain Password Policy

**Objective:** Review the domain default settings; duration properties are TimeSpan values.

| Property | Value |
| --- | --- |
| Type | Configuration |
| Applicability | AD DS; ActiveDirectory PowerShell module installed and authorized directory connectivity; not Entra ID |
| Scope | Explicitly selected AD DS domain |
| Execution | Windows PowerShell 5.1; specify authorized DNS domain; native AD cmdlet |
| Privileges | Directory read permission; no domain-admin role required by design; actual ACLs apply |
| Operational impact | Authorized directory query using current identity; may generate network/authentication/audit events |
| Execution mode | Opt-in |
| Evidence sensitivity | Domain name and password policy configuration |
| Validation | Draft — documentation reviewed; Windows runtime not tested |

### Command or procedure

Replace the example DNS domain with the explicitly authorized target.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $Domain = 'ad.example.com'
    if ([string]::IsNullOrWhiteSpace($Domain)) { throw 'Specify an explicitly authorized AD DNS domain using -Domain (or set $Domain in the standalone command).' }
    if (-not (Get-Command Get-ADDefaultDomainPasswordPolicy -ErrorAction SilentlyContinue)) {
        throw 'TSR:not_supported: Get-ADDefaultDomainPasswordPolicy is unavailable in this PowerShell session.'
    }
    Get-ADDefaultDomainPasswordPolicy -Identity $Domain -Server $Domain -ErrorAction Stop |
        Select-Object DistinguishedName, ComplexityEnabled, MinPasswordLength, PasswordHistoryCount, MinPasswordAge, MaxPasswordAge, ReversibleEncryptionEnabled, LockoutThreshold, LockoutDuration, LockoutObservationWindow
}
```

### Evidence and review considerations

Review the domain default settings; duration properties are TimeSpan values. Compare with applicable fine-grained policies.

### Limitations and errors

Does not describe the policy of every user, local SAM accounts, Entra ID or external identity providers. Visibility depends on permissions and directory availability.

### References

- [get-addefaultdomainpasswordpolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-addefaultdomainpasswordpolicy)

## WIN-PWD-004 — Fine-Grained AD Password Policies

**Objective:** Review precedence, policy settings and visible assigned subjects.

| Property | Value |
| --- | --- |
| Type | Inventory |
| Applicability | AD DS supporting fine-grained policies; ActiveDirectory module and authorized directory connectivity |
| Scope | Password settings objects in explicitly selected AD DS domain |
| Execution | Windows PowerShell 5.1; specify authorized DNS domain; native AD cmdlet |
| Privileges | Directory read permission for password settings objects and relevant attributes |
| Operational impact | Authorized directory query using current identity; may generate network/authentication/audit events |
| Execution mode | Opt-in |
| Evidence sensitivity | Policy names, distinguished names and assignment targets (AppliesTo) |
| Validation | Draft — documentation reviewed; Windows runtime not tested |

### Command or procedure

Replace the example DNS domain with the explicitly authorized target.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $Domain = 'ad.example.com'
    if ([string]::IsNullOrWhiteSpace($Domain)) { throw 'Specify an explicitly authorized AD DNS domain using -Domain (or set $Domain in the standalone command).' }
    if (-not (Get-Command Get-ADFineGrainedPasswordPolicy -ErrorAction SilentlyContinue)) {
        throw 'TSR:not_supported: Get-ADFineGrainedPasswordPolicy is unavailable in this PowerShell session.'
    }
    Get-ADFineGrainedPasswordPolicy -Filter * -Server $Domain -ErrorAction Stop |
        Select-Object Name, DistinguishedName, Precedence, AppliesTo, ComplexityEnabled, MinPasswordLength, PasswordHistoryCount, MinPasswordAge, MaxPasswordAge, ReversibleEncryptionEnabled, LockoutThreshold, LockoutDuration, LockoutObservationWindow
}
```

### Evidence and review considerations

Review precedence, policy settings and visible assigned subjects. AppliesTo is a collection of distinguished names. Empty results mean no objects were returned to this identity.

### Limitations and errors

Does not expand group membership or compute a particular user’s resultant policy. For a separately authorized user-specific follow-up, see Get-ADUserResultantPasswordPolicy. Directory ACLs may limit visibility.

### References

- [get-adfinegrainedpasswordpolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adfinegrainedpasswordpolicy)
- [get-aduserresultantpasswordpolicy](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-aduserresultantpasswordpolicy)

