# Active Directory Validation

## Status

Implemented, static review only. Intended baseline: AD DS on Windows Server 2019, 2022 and 2025; native Windows PowerShell 5.1 and RSAT ActiveDirectory. No native PowerShell runtime, RSAT or live directory was available in the consolidation environment. No directory connections, native syntax validation or execution of the PowerShell collector/test harness were performed. Compatibility remains unverified.

## Consolidation record

Date: 2026-12-13. Environment: Debian GNU/Linux 13, Python 3.13.5. Inputs: latest supplied repository export (`technical-security-review-master(4).zip`) and the four subsequent AD delta packages. No independently verified GitHub merge. See [README.md](README.md) for all 123 checks (13 default, 30 opt-in, 80 manual-only), distributed over 14 domains with 13 domain scripts.

| Offline validation | Result |
| --- | --- |
| Repository-wide IDs (955 actual checks, excluding templates), uniqueness and sequence | Passed |
| All 123 AD check headings, procedure fences and reference sections | Passed |
| 43 automated IDs, titles, modes and scopes match documentation, script metadata and ValidateSet | Passed |
| Collector metadata regex tested against every domain script using equivalent Python regex | Passed; not native PowerShell execution |
| 13 default checks limited to DC/domain scope; all forest checks opt-in with explicit approval documented | Passed |
| Relative documentation links and full AD/Windows check-ID references in AD documentation | Passed |
| Named-server AD read command structure and scope guard/collector dispatch ordering | Static review passed; not a native syntax or semantic proof |
| Existing domain scripts and individual check bodies unchanged | Passed |
| Delta ZIP integrity and simulated merge | Passed |
| Native PowerShell syntax, offline PowerShell collector tests, ADWS behavior and live runtime | Pending |

Scope guard correction: suppress default AD drive creation during ActiveDirectory module import, restoring the process environment variable in `finally`. This addresses unintended default-domain initialization described in [Microsoft's guidance](https://devblogs.microsoft.com/scripting/powertip-avoid-loading-the-ad-drive-with-the-active-directory-module/). Also require the AD DS capability and schema naming context during RootDSE verification. These changes are static-reviewed only; they do not prove that the underlying Windows authentication stack will never contact supporting infrastructure. The 13 domain scripts and all check bodies remain unchanged. Domain introductions replace the obsolete no-collector statement with a platform README link. No new check IDs were added.

## Reproducible offline validation (pending execution)

From repository root in a trusted native Windows PowerShell 5.1 session, with local files only:

```powershell
.\Identity\Active-Directory\collect-all.ps1 -List
.\Identity\Active-Directory\test-collector.ps1
```

The inventory operation uses the native parser on the shared guard and all 13 domain scripts, without importing RSAT or executing domain scripts. The test harness checks the real local inventory, then creates a temporary local fixture with synthetic module bodies only. It tests default selection, explicit opt-in and deduplication, manual and unknown ID rejection, forest approval, missing module rejection, and abort behavior with later checks not run. It removes its temporary files in `finally`. These tests do not exercise RootDSE, AD cmdlet parameter binding, authentication, query visibility or the real shared guard. Review the harness before executing it. No PowerShell test results are claimed here.

To parse every PowerShell file (including the collector and test harness) without executing it:

```powershell
Get-ChildItem -LiteralPath .\Identity\Active-Directory -Recurse -Filter *.ps1 -File |
    ForEach-Object {
        $tokens = $null
        $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile(
            $_.FullName, [ref]$tokens, [ref]$errors)
        [pscustomobject]@{ File = $_.FullName; ParseErrors = $errors.Count }
    }
```

## Applicability and pending native validation

| Environment | Status |
| --- | --- |
| Windows Server 2019 / AD DS | Pending |
| Windows Server 2022 / AD DS | Pending |
| Windows Server 2025 / AD DS | Pending |
| Read-only DC, multi-domain forest, AD CS, hybrid integration | Pending; separately scoped |
| Native 64-bit Windows PowerShell 5.1 with supported RSAT | Pending |
| PowerShell 7, AD LDS, managed AD services | Outside initial runtime claim |

Use a separately authorized non-production environment, dedicated least-privilege identity and synthetic or sanitized data. Verify the approved DC and expected domain independently before execution. Validate module import with default AD drive initialization disabled and the environment setting restored, then confirm RootDSE capability/identity checks and native failure behavior. Verify explicit server targeting, ADWS and actual contact boundaries using existing approved lab telemetry. Validate mismatched/unavailable identity rejection, no unintended domain queries and forest selection rejection. Review result fields, types, nulls, paging, range retrieval, permission filtering and directory replication differences for each check; exercise opt-ins only with approval. Compare manual paths with release-specific owner evidence, including CA settings, applied policy, host security, and recovery procedures. Do not trigger enrollment, logon tests, replication, policy refresh, backup or restore merely to validate TSR. Record the tested environment, version, scope, result coverage, operational effects and limitations before upgrading validation status.

No empty result, unsupported metadata, permission failure or successful collection proves absence or effectiveness of a control. Protect native diagnostics and assessment evidence outside the repository.
