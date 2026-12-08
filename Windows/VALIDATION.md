# Initial Windows validation plan

Status: draft; no Windows/AD runtime tests performed. Start in disposable, authorized lab environments. Native-architecture Windows PowerShell 5.1 is the initial baseline; PowerShell 7 and additional Windows editions/versions are not claimed as supported yet.

| Test | Expected evidence or behavior |
| --- | --- |
| Windows workgroup host, elevated: PWD-001 | Password/lockout fields match independently inspected settings where exposed; absent keys explicit. |
| Domain-joined member host: PWD-001 and PWD-002 | Distinct export modes; compare against known policy and document provenance limitations. |
| Non-elevated security export | Explicit error/access_denied when blocked; no invented settings. |
| ACC-001 through ACC-003 with renamed built-ins and non-English OS | Correct local identities by SID; no assumptions about names. |
| PRV-001 with direct local and domain group members | Direct membership only; identity resolution failure reported. |
| PRV-002, populated and explicitly empty assignments | Correct raw principals and explicit empties; absent section not considered secure. |
| Domain controller: local SAM checks | not_applicable; PRV-002 only on explicit authorization. |
| Default PWD script on a domain member | No AD password policy queries; only PWD-001 executes. |
| Explicit PWD-003 / PWD-004 with authorized AD domain | Domain default and visible PSOs; compare with AD administration tools. |
| AD module missing or domain omitted / inaccessible | Explicit not_supported or error; no implicit alternate domain query. |
| 32-bit PowerShell on 64-bit host | LocalAccounts unavailable is not_supported; document other architecture behavior. |
| Failed or interrupted secedit; cleanup failure | Error/warning visible; inspect temporary paths; no configured values fabricated. |
| Structured evidence output | Preserve nested rows, no format objects in JSON; missing values distinguishable. |
| Each Markdown command vs corresponding module check | Same collection logic; equivalent evidence for unchanged target, with module adding metadata. |

Record OS build, domain role, PowerShell version/architecture, module versions, check ID, repository revision, privileges, expected/observed data, exit/errors and test date. Do not use production settings as test fixtures. Do not commit raw evidence.

## Static checks

Review script syntax using the PowerShell parser before running on Windows. The following parses files without executing them:

```powershell
Get-ChildItem .\Windows\scripts\*.ps1 | ForEach-Object {
    $tokens = $null; $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count -gt 0) { $errors | ForEach-Object { Write-Error $_.Message } }
}
```

No parser execution was possible in the authoring environment. Static source inspection and Markdown/script parity checks do not replace runtime validation.
