# Windows Technical Security Review

Status: initial modular collection (draft; runtime validation pending). The existing numbered PowerShell scripts, `Readme.txt` and `generateScript.bat` are legacy and retained during migration. Do not run legacy scripts as part of the new collection.

## Check index

| Check | Title | Mode | Reference |
| --- | --- | --- | --- |
| `WIN-PWD-001` | Local Password & Account Lockout Policy | Default | [password-policy](checks/password-policy.md) |
| `WIN-PWD-002` | Merged Password & Account Lockout Policy | Opt-in | [password-policy](checks/password-policy.md) |
| `WIN-PWD-003` | Default AD Domain Password Policy | Opt-in | [password-policy](checks/password-policy.md) |
| `WIN-PWD-004` | Fine-Grained AD Password Policies | Opt-in | [password-policy](checks/password-policy.md) |
| `WIN-ACC-001` | Local User Accounts | Default | [account-management](checks/account-management.md) |
| `WIN-ACC-002` | Built-in Administrator Account | Default | [account-management](checks/account-management.md) |
| `WIN-ACC-003` | Built-in Guest Account | Default | [account-management](checks/account-management.md) |
| `WIN-PRV-001` | Local Administrators Group Membership | Default | [privilege-management](checks/privilege-management.md) |
| `WIN-PRV-002` | User Rights Assignments | Opt-in | [privilege-management](checks/privilege-management.md) |

## Usage

Start in the repository root in an authorized native-architecture Windows PowerShell 5.1 session. Inspect the scripts and check documentation before running. Some checks need local elevation; no script requests elevation or changes execution policy. The ActiveDirectory module is only required for the explicitly selected AD checks. No external runtime or collector is required.

### Individual command

Copy the complete PowerShell block from the corresponding Markdown document. It has no dependency on another repository file. For AD checks replace the example DNS domain. The standalone command returns evidence directly; errors are visible to the caller.

### Targeted or domain collection

```powershell
# Single check
.\Windows\scripts\account-management.ps1 -CheckId WIN-ACC-002

# Default checks in a domain (no AD queries)
.\Windows\scripts\password-policy.ps1

# Multiple explicit checks, including an opt-in check
.\Windows\scripts\password-policy.ps1 -CheckId WIN-PWD-001,WIN-PWD-002

# Explicitly authorized AD domain
.\Windows\scripts\password-policy.ps1 -CheckId WIN-PWD-003,WIN-PWD-004 -Domain 'ad.example.com'

# Direct local administrators group membership and explicit opt-in user rights
.\Windows\scripts\privilege-management.ps1 -CheckId WIN-PRV-001,WIN-PRV-002
```

Each module produces one PowerShell object per attempted check, with nested Evidence, CollectionStatus, Diagnostic, timestamp, host and PowerShell version. Omitted checks are not emitted; do not infer that they ran. Opt-in checks run only by explicit ID. `collected` indicates completion, not compliance or necessarily exhaustive metadata visibility. For native failures that cannot be classified reliably, status remains `error`. Diagnostics and warnings can also be emitted to PowerShell streams. AD queries and group identity resolution may involve authorized directory traffic.

### Evidence output

```powershell
$result = @(.\Windows\scripts\password-policy.ps1)
$result | Select-Object CheckId, CollectionStatus, EvidenceCount, Diagnostic
$result[0].Evidence | Format-Table -AutoSize
```

If authorized to persist evidence, serialize the objects rather than formatted tables. Use an existing protected directory outside the repository, unique filenames, and record the repository revision and target context separately. For example:

```powershell
# Replace this with an existing access-controlled evidence directory.
$evidenceDir = 'C:\AssessmentEvidence'
$path = Join-Path $evidenceDir ('password-policy-' + [guid]::NewGuid().ToString('N') + '.json')
ConvertTo-Json -InputObject $result -Depth 10 | Set-Content -LiteralPath $path -Encoding UTF8
```

JSON is optional; the scripts themselves do not persist a report. secedit checks temporarily write an INF and log to a unique directory under the current user's temporary directory, attempt cleanup, and warn on failure. Temporary files may contain additional security configuration; interruption may leave them behind. Do not share unredacted evidence or commit it to the repository.

## Validation and migration

See [VALIDATION.md](VALIDATION.md) for the initial test plan. All checks remain drafts until exercised in a suitable lab. This first increment does not implement every legacy local group or policy check: full local group inventory, nested memberships, per-user resultant AD policy, audit policy and other Windows domains are pending. A platform-wide collector is deliberately deferred until more domains are migrated.
