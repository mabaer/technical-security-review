# Windows Technical Security Review

Status: initial modular collection (draft; runtime validation pending).

## Security domains

| Domain | Commands and procedures | Optional collection script |
| --- | --- | --- |
| Password Policy & Account Lockout | [Checks](checks/password-policy.md) | [password-policy.ps1](scripts/password-policy.ps1) |
| Account Management | [Checks](checks/account-management.md) | [account-management.ps1](scripts/account-management.ps1) |
| Privilege Management | [Checks](checks/privilege-management.md) | [privilege-management.ps1](scripts/privilege-management.ps1) |

The domain documents are the check catalogue. Add new checks there using the [lightweight template](../docs/CHECK_TEMPLATE.md). Automation is optional; a documentation-only check does not need a script or an entry in this index. The scripts provide the subset currently automated.

## Usage

Start in the repository root in an authorized native-architecture Windows PowerShell 5.1 session. Inspect the scripts and check documentation before running. Some checks need local elevation; no script requests elevation or changes execution policy. The ActiveDirectory module is only required for the explicitly selected AD checks. No external runtime or collector is required.

### Common prerequisites and limitations

- Use only authorized targets and identities with the required metadata read permissions. Local elevation may be required; security policy exports require an authorized elevated session.
- Local SAM checks (`WIN-ACC-*`, `WIN-PRV-001`, `WIN-PWD-001/002` in the current collection) are not applicable to domain controllers. LocalAccounts cmdlets must be available; they are unavailable in 32-bit PowerShell on 64-bit Windows. CIM and secedit must be available where used.
- Explicit AD checks require the ActiveDirectory module, authorized directory connectivity and read permissions. Replace the example DNS domain with the authorized target. AD queries and group identity resolution may produce directory traffic; normal queries may generate audit events.
- Account names, SIDs, group memberships, timestamps and security settings are sensitive evidence. Do not commit raw evidence. Missing or empty output, access failures or restricted visibility do not establish that a control or account is absent.
- All checks are drafts unless explicitly recorded otherwise in [VALIDATION.md](VALIDATION.md). Runtime compatibility beyond the initial lab baseline is not established.

### Individual command

Copy the command from the relevant domain document. Short native commands can be run independently and intentionally omit the collection wrapper; complex checks may instead reference an exact module invocation (run from the repository root). Observe applicable prerequisites and check notes before execution. Native commands return evidence directly; module invocations also return collection status and diagnostics. Do not interpret successful collection as a security verdict.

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
