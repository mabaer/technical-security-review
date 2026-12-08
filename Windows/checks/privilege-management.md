# Privilege Management

[Windows index](../README.md) | [Domain script](../scripts/privilege-management.ps1)

All checks are draft; runtime validation is pending. Run only on authorized systems. Use native-architecture Windows PowerShell 5.1 as the initial test baseline. Do not treat successful collection as a security verdict.

## WIN-PRV-001 — Local Administrators Group Membership

**Objective:** Review direct user and group members.

| Property | Value |
| --- | --- |
| Type | Inventory |
| Applicability | Windows client/server with local SAM (not a DC), Microsoft.PowerShell.LocalAccounts available; exact editions untested |
| Scope | Local host; direct members of built-in Administrators group |
| Execution | Windows PowerShell 5.1, native architecture; CIM and Microsoft.PowerShell.LocalAccounts |
| Privileges | Local account metadata read access; use an authorized elevated session if required by local policy |
| Operational impact | Local membership enumeration; identity resolution may contact directory services and generate audit events |
| Execution mode | Default |
| Evidence sensitivity | Privileged principal names, SIDs and sources |
| Validation | Draft — documentation reviewed; Windows runtime not tested |

### Command or procedure

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
    if ($computer.DomainRole -in 4, 5) {
        throw 'TSR:not_applicable: This check targets a local SAM on a non-domain-controller host.'
    }
    if (-not (Get-Command Get-LocalGroupMember -ErrorAction SilentlyContinue)) {
        throw 'TSR:not_supported: Get-LocalGroupMember is unavailable in this PowerShell session.'
    }
    Get-LocalGroupMember -SID ([System.Security.Principal.SecurityIdentifier]'S-1-5-32-544') -ErrorAction Stop |
        Select-Object Name, SID, ObjectClass, PrincipalSource
}
```

### Evidence and review considerations

Review direct user and group members. The well-known group SID avoids localized group names.

### Limitations and errors

Does not recursively expand nested domain groups or calculate effective privilege. Identity resolution can fail for stale SIDs or unavailable directories; errors do not establish an empty group. DCs excluded; LocalAccounts architecture limitation applies.

### References

- [get-localgroupmember](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.localaccounts/get-localgroupmember)
- [security-identifiers](https://learn.microsoft.com/en-us/windows/security/identity-protection/access-control/security-identifiers)
- [win32-computersystem](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-computersystem)

## WIN-PRV-002 — User Rights Assignments

**Objective:** One row per assigned principal; ExplicitlyEmpty identifies a present assignment with no principals.

| Property | Value |
| --- | --- |
| Type | Configuration |
| Applicability | Windows client/server with secedit; includes DCs only when explicitly selected and authorized; exact versions untested |
| Scope | Local host; merged user rights security policy |
| Execution | Windows PowerShell 5.1; secedit.exe |
| Privileges | Authorized elevated local session for security policy export |
| Operational impact | Local INF/log writes and cleanup; may generate logs; interrupted run may leave files |
| Execution mode | Opt-in |
| Evidence sensitivity | Privilege assignments and principal names/SIDs |
| Validation | Draft — documentation reviewed; Windows runtime not tested |

### Command or procedure

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $secedit = (Get-Command secedit.exe -CommandType Application -ErrorAction Stop).Source
    $temp = Join-Path ([System.IO.Path]::GetTempPath()) ('tsr-' + [guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $temp -ErrorAction Stop
    try {
        $cfg = Join-Path $temp 'policy.inf'
        $log = Join-Path $temp 'export.log'
        & $secedit /export /mergedpolicy /areas user_rights /cfg $cfg /log $log | Out-Null
        $exitCode = $LASTEXITCODE
        if ($exitCode -ne 0) { throw "secedit export failed (exit code $exitCode)." }
        if (-not (Test-Path -LiteralPath $cfg -PathType Leaf)) { throw 'secedit did not create an INF file.' }
        $lines = Get-Content -LiteralPath $cfg -ErrorAction Stop
        $section = ''
        $seenSection = $false
        $rows = @(
            foreach ($line in $lines) {
                if ($line -match '^\s*\[([^\]]+)\]\s*$') {
                    $section = $Matches[1]
                    if ($section -eq 'Privilege Rights') { $seenSection = $true }
                    continue
                }
                if ($section -eq 'Privilege Rights' -and $line -match '^\s*(Se\w+)\s*=\s*(.*?)\s*$') {
                    $right = $Matches[1]; $raw = $Matches[2]
                    if ([string]::IsNullOrWhiteSpace($raw)) {
                        [pscustomobject]@{ Right = $right; Principal = $null; ExplicitlyEmpty = $true }
                    } else {
                        foreach ($principal in ($raw -split ',')) {
                            [pscustomobject]@{ Right = $right; Principal = $principal.Trim(); ExplicitlyEmpty = $false }
                        }
                    }
                }
            }
        )
        if (-not $seenSection -or $rows.Count -eq 0) { throw 'No parsable Privilege Rights entries in export.' }
        $rows
    } finally {
        try { Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction Stop }
        catch { Write-Warning "Temporary evidence cleanup failed at $temp : $($_.Exception.Message)" }
    }
}
```

### Evidence and review considerations

One row per assigned principal; ExplicitlyEmpty identifies a present assignment with no principals. An asterisk preceding a SID is preserved from the INF. Review grants and deny rights, logon rights and sensitive privileges.

### Limitations and errors

Not a per-user effective token or group expansion; missing rights are not evidence of no assignment. An empty or missing Privilege Rights section is treated as an error. On DCs the scope is domain-controller security policy, not local SAM.

### References

- [secedit-export](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/secedit-export)
- [security-identifiers](https://learn.microsoft.com/en-us/windows/security/identity-protection/access-control/security-identifiers)

