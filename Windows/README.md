# Windows Technical Security Review

A modular collection of read-only security configuration and observation checks for authorized Windows assessments. Use individual commands, domain scripts or the platform-wide collector according to the required scope. The collection provides evidence, not compliance verdicts or remediation.

**Status:** Implemented for v0.1.0 preview; latest PowerShell corrections await native syntax and regression testing; Windows runtime validation pending. See [VALIDATION.md](VALIDATION.md).

## Security domains

| Domain | Commands and procedures | Collection script |
| --- | --- | --- |
| System Information | [Checks](checks/system-information.md) | [Script](scripts/system-information.ps1) |
| Password Policy | [Checks](checks/password-policy.md) | [Script](scripts/password-policy.ps1) |
| Account Management | [Checks](checks/account-management.md) | [Script](scripts/account-management.ps1) |
| Privilege Management | [Checks](checks/privilege-management.md) | [Script](scripts/privilege-management.ps1) |
| Authentication | [Checks](checks/authentication.md) | [Script](scripts/authentication.ps1) |
| Network Security | [Checks](checks/network-security.md) | [Script](scripts/network-security.ps1) |
| Logging & Auditing | [Checks](checks/logging-and-auditing.md) | [Script](scripts/logging-and-auditing.ps1) |
| Security Protection | [Checks](checks/security-protection.md) | [Script](scripts/security-protection.ps1) |
| Encryption | [Checks](checks/encryption.md) | [Script](scripts/encryption.ps1) |
| Services & Features | [Checks](checks/services-and-features.md) | [Script](scripts/services-and-features.ps1) |
| Patch Management | [Checks](checks/patch-management.md) | [Script](scripts/patch-management.ps1) |
| File System Security | [Checks](checks/file-system-security.md) | [Script](scripts/file-system-security.ps1) |

## Prerequisites and responsible use

- Use only authorized targets and approved assessment scopes. Review the [security policy](../SECURITY.md) and the relevant check documents before running code.
- Initial validation baseline: native-architecture Windows PowerShell 5.1 (64-bit on 64-bit Windows). PowerShell 7, Windows editions, builds and server roles may differ; compatibility has not yet been established by runtime tests.
- Use the necessary read permissions; some checks require authorized local elevation. No script requests elevation or changes execution policy. The ActiveDirectory module is required only for explicitly selected directory password-policy checks. Other native cmdlets and providers depend on Windows edition and features.
- Local SAM checks (WIN-ACC-*, WIN-PRV-001, WIN-PWD-001/002) do not apply to domain controllers. Domain-controller and directory assessments require separate authorization.
- Default checks have no intended target configuration changes. Native management calls may generate audit events or update access metadata; identity resolution may contact directory infrastructure. Explicit AD checks query the specified domain. There is no automatic upload, remote scan, patch scan or remediation.
- Password-policy exports and user-rights exports use `secedit` and temporarily write sensitive INF/log files in a unique directory under the user's temporary directory. Cleanup is attempted; interrupted runs or cleanup failures can leave files behind.
- Run from a trusted local copy of the complete Windows directory. Review scripts before execution, especially after updating them. Do not bypass organizational execution controls.

## Usage

Examples assume the current directory is the repository root (or the parent of the extracted `Windows` directory).

### 1. Individual checks

Copy the command from the relevant domain document or run the documented manual procedure. Simple commands return native evidence; complex checks may instead refer to an exact script invocation. No collector is required for standalone commands.

### 2. Domain scripts

```powershell
# All default checks in one domain
.\Windows\scripts\authentication.ps1

# A single check
.\Windows\scripts\account-management.ps1 -CheckId WIN-ACC-002

# Multiple checks, including explicit opt-ins
.\Windows\scripts\network-security.ps1 -CheckId WIN-NET-008,WIN-NET-010
```

### 3. Platform-wide collector

[`collect-all.ps1`](collect-all.ps1) orchestrates the twelve domain scripts without duplicating their collection logic. It resolves scripts relative to its own location and runs them sequentially.

```powershell
# All default checks; skips File System Security without an explicit path
.\Windows\collect-all.ps1

# Default checks from selected domains only
.\Windows\collect-all.ps1 -Module authentication,network-security

# Only selected automated checks, across domains if needed
.\Windows\collect-all.ps1 -CheckId WIN-PWD-001,WIN-AUTH-004,WIN-LOG-001

# All defaults, including filesystem metadata for this explicit target
.\Windows\collect-all.ps1 -Path 'C:\ProgramData'

# Explicit opt-in child ACL collection (non-recursive)
.\Windows\collect-all.ps1 -CheckId WIN-FS-002 -Path 'C:\ProgramData' -MaxChildren 50

# Explicitly authorized AD policy collection
.\Windows\collect-all.ps1 -CheckId WIN-PWD-003,WIN-PWD-004 -Domain 'ad.example.com'
```

| Parameter | Behavior |
| --- | --- |
| No selection | Default checks in all domains; filesystem skipped if no `-Path`. |
| `-Module` | Default checks in named domains. Use the script basename without `.ps1`. |
| `-CheckId` | Only the specified automated IDs; explicitly selects opt-in checks. Cannot be combined with `-Module`. |
| `-Domain` | Required for WIN-PWD-003/004; rejected otherwise. |
| `-Path` | One explicit absolute local drive-letter path for filesystem checks. Required for explicit filesystem selection; rejected if filesystem is not selected. |
| `-MaxChildren` | Only with explicit WIN-FS-002. Default 100; allowed range 1–500. |

Manual-only checks are never automated by the collector. No blanket opt-in option is provided. Filesystem validation remains in the domain script: use a known stable path on a fixed local drive, not a network share, reparse point, alias or actively changing directory tree. Path checks are not a security boundary against concurrent changes.

The collector validates selected modules, IDs and required scope parameters before execution. If a selected module is missing or an ID is unknown/manual-only, it stops before collection. The collector discovers each module’s default and opt-in inventory through its offline `-ListChecks` switch, then verifies expected IDs and statuses for both default and explicit selection. Missing, duplicate, unexpected or malformed results are reported on the error stream; other selected modules continue. Review returned IDs, errors and warnings; a partial run is not a complete assessment.

## Evidence and collection status

Automated checks emit one PowerShell object per attempted check, normally with these fields:

| Field | Meaning |
| --- | --- |
| `CheckId`, `Title` | Stable check identity and description |
| `CollectionStatus` | Evidence collection result |
| `CollectedAtUtc`, `Host`, `PowerShellVersion` | Execution context |
| `EvidenceCount`, `Evidence` | Number of evidence rows and nested evidence |
| `Diagnostic` | Collection limitations or errors, if available |

Some checks include additional fields (e.g. `DirectoryDomain` for password policy). Evidence schemas are check-specific; the collector preserves them unchanged.

| Status | Meaning |
| --- | --- |
| `collected` | Collection completed; not a security pass or proof of exhaustive visibility. |
| `partial` | Incomplete or partially available evidence. |
| `not_applicable` | Check does not apply to the target or specified scope. |
| `not_supported` | Required platform capability or interface is unavailable. |
| `access_denied` | Required access was denied. |
| `not_run` | Reserved for intentionally unexecuted checks; omitted checks are normally not emitted. |
| `error` | Collection failed or the failure could not be classified reliably. |

Missing registry values, empty lists and access limitations must not be interpreted as disabled controls or proof of absence. Distinguish intended policy, effective configuration and observed runtime state. Read check-specific notes.

### Review and export

```powershell
$collectionErrors = @()
$results = @(.\Windows\collect-all.ps1 -ErrorVariable +collectionErrors)
$results | Select-Object CheckId, CollectionStatus, EvidenceCount, Diagnostic
$results | Group-Object CollectionStatus | Select-Object Name, Count
$collectionErrors
```

Inspect warnings as well, including skipped filesystem collection and temporary-file cleanup failures. Do not merge error/warning streams into the structured evidence.

If authorized to persist evidence, write the original objects (not formatted tables) to an existing protected directory outside the repository. Example:

```powershell
$evidenceDir = 'C:\AssessmentEvidence' # existing access-controlled directory
$file = Join-Path $evidenceDir ('windows-' + [guid]::NewGuid().ToString('N') + '.json')
ConvertTo-Json -InputObject $results -Depth 20 |
    Set-Content -LiteralPath $file -Encoding UTF8
```

Verify the exported structure and record the repository revision, target, selected scope, relevant errors and execution context with the evidence. The collector does not automatically write reports. Output may contain identities, internal paths, system names, network metadata, security settings and other sensitive information. Never commit raw evidence or share it unredacted. Opt-in selection does not imply that data is safe to disclose.

## Maintenance

Documentation first, automation optional. Add checks in the relevant domain document using the [lightweight template](../docs/CHECK_TEMPLATE.md) and the [design principles](../docs/DESIGN_PRINCIPLES.md). Use a new, stable ID; do not reuse retired IDs. A manual-only addition requires no script or index change. When automating a check, extend the corresponding domain script's `CheckId` ValidateSet and check map, specify its mode and preserve the result contract. New checks in an existing module do not require a collector edit. Register a new domain explicitly in the collector's allowlist and update the domain index. Revalidate changed behavior and document the test environment in [VALIDATION.md](VALIDATION.md).

See the repository [MIT license](../LICENSE) for license and warranty terms. Use at your own risk, subject to applicable law.

## Regression tests

Run the [offline harness](test-collector.ps1) from the repository root: `.\Windows\test-collector.ps1`. Harness supplied; native PowerShell execution remains pending for the release baseline. See [VALIDATION.md](VALIDATION.md) for the recorded scope and limitations.
