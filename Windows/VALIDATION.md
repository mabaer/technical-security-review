# Windows Validation

**Status: Draft.** The twelve domain modules and platform collector have not been executed in a Windows lab. Check IDs, modes, script interfaces and result fields were inspected statically for this consolidation. The repository maintainer reported that all 13 Windows PowerShell files passed native syntax validation on 9 December 2026; the exact parser version and lab environment were not recorded here. Runtime tests remain pending. A successful parse does not establish correctness or compatibility.

This is a living validation plan, not a per-check certification matrix. Test modified or newly introduced behavior and record relevant exceptions. Documentation-only additions may be verified independently.

## 1. Lab baseline

Start with authorized, disposable Windows systems. Do not change production settings to create test cases. Use known, synthetic accounts and fixtures; compare against independently inspected settings and restore or discard the lab afterwards.

| Environment | Purpose | Status |
| --- | --- | --- |
| Windows client, workgroup, native Windows PowerShell 5.1 | Initial default-collection baseline | Pending |
| Windows Server member, native Windows PowerShell 5.1 | Server features and provider differences | Pending |
| AD-joined member and authorized test domain/DC | GPO, directory queries, role applicability | Pending |
| Non-English Windows installation | SID-based identities and localized reports | Pending |
| Standard user vs authorized elevated session | Access and visibility differences | Pending |
| PowerShell 7, native architecture | Compatibility and serialization | Pending |

Record exact OS edition/build, role, shell version and bitness, permissions, relevant feature/module versions and repository revision. Do not treat successful tests in one environment as evidence for another.

## 2. Syntax and interface checks

From the repository root, parse the collector and all domain scripts without executing them:

```powershell
$files = @(Get-Item -LiteralPath '.\Windows\collect-all.ps1' -ErrorAction Stop) +
         @(Get-ChildItem -LiteralPath '.\Windows\scripts' -Filter '*.ps1' -File -ErrorAction Stop)
$issues = @(
    foreach ($file in $files) {
        $tokens = $null
        $parseErrors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile(
            $file.FullName, [ref]$tokens, [ref]$parseErrors)
        foreach ($issue in $parseErrors) {
            [pscustomobject]@{
                File = $file.FullName
                Line = $issue.Extent.StartLineNumber
                Message = $issue.Message
            }
        }
    }
)
if ($issues.Count) { $issues | Format-Table -AutoSize; throw 'PowerShell parse errors detected.' }
'PowerShell syntax check passed.'
```

Run under both 5.1 and 7 when available. Before runtime testing, verify that:

- Automated IDs match their module's `ValidateSet` and check map; all automated IDs have corresponding documented checks. IDs are unique across the catalogue.
- Opt-in and manual-only designations match behavior. Default execution does not invoke opt-ins.
- Check parameters and documentation examples agree. Commands are independently usable or explicitly reference a script invocation.
- Results retain their documented fields and statuses. Warnings and error messages do not contaminate the success stream.
- No unintended writes, configuration changes, secret collection, external uploads or broad filesystem traversal are introduced.

## 3. Collector validation

Use authorized disposable systems or a **separate copy with synthetic stub domain scripts** to exercise orchestration without querying real configuration. The stubs must have the same parameter contract and emit the normal result objects; do not replace scripts in the distributed repository.

| Test | Expected behavior |
| --- | --- |
| Run with no arguments | Only current default IDs from eleven domains; filesystem skipped with a warning. No AD policy queries or opt-ins. |
| Default run with `-Path 'C:\ProgramData'` | Adds filesystem defaults FS-001 and FS-003 for the specified object, never FS-002. |
| `-Module authentication,network-security` | Default IDs only from AUTH and NET. |
| `-CheckId WIN-PWD-001,WIN-AUTH-004,WIN-LOG-001` | Exactly these three IDs; no other checks. |
| Repeat an ID or module name | No duplicate executions/results. |
| Explicit opt-in (e.g. NET-010) | Executes only when requested. |
| Manual ID (AUTH-007), unknown ID, unknown domain/module | Reject before any collection; no fallback to defaults. |
| `-Module` and `-CheckId` together | Parameter binding rejects the combination. |
| AD ID without `-Domain`, or `-Domain` without AD selection | Reject before collection; no inferred directory target. |
| Authorized AD ID with domain | Forwards the explicit domain only to the password-policy module. |
| Explicit FS selection without `-Path`, or path supplied for unrelated selection | Reject before collection. |
| FS-002 with explicit path and `-MaxChildren 1` | Forwards the requested bound; child enumeration remains non-recursive. |
| `-MaxChildren` outside 1–500, or supplied without FS-002 | Reject; do not silently broaden scope. |
| Selected script missing | Preflight error, no collection. |
| A module throws after returning some evidence | Previously emitted rows preserved; module error reported; subsequent selected modules continue. |
| Stub returns zero default results, omits an individual default ID or omits an explicit ID | Error reported for missing IDs; no synthetic success or automatic retry. |
| Stub emits unexpected opt-in/default ID, duplicate ID, invalid status or arbitrary success output | Reject the invalid output, report module error; continue with next module. |
| Start from a different working directory | Scripts resolve relative to collector, not working directory. |
| 32-bit process on 64-bit Windows / non-Windows host | Reject before collection. |
| Add a default ID to an existing stub's ValidateSet, check map and implementation | Offline inventory reports it and collector verifies its result without a separate default-ID registry. |

For this consolidation snapshot, static inventory contains 119 documented checks, 86 automated checks, 61 defaults (59 without a filesystem path) and 25 opt-ins. These are baseline counts, not fixed limits. Recalculate expected IDs from the current module maps whenever checks are added. Compare actual IDs, not just totals; failures that return structured error results still count as attempted checks. QA-FIX-01 adds verification of every expected default or explicit result ID and validates the collection status vocabulary; native execution of the correction remains pending.

Example smoke test (authorized lab only):

```powershell
$collectionErrors = @()
$results = @(.\Windows\collect-all.ps1 -CheckId WIN-SYS-001,WIN-AUTH-004 `
    -ErrorVariable +collectionErrors)
$expected = 'WIN-AUTH-004','WIN-SYS-001'
if (@(Compare-Object ($expected | Sort-Object) ($results.CheckId | Sort-Object)).Count -or $collectionErrors.Count) {
    throw 'Unexpected selection or orchestration errors.'
}
$results | Select-Object CheckId, CollectionStatus, EvidenceCount, Diagnostic
```

This tests selection, not the security or correctness of the returned evidence. Review all individual statuses, diagnostics and warnings.

## 4. Domain validation scenarios

| Domain | Representative runtime tests |
| --- | --- |
| Password Policy | Compare local and merged exports with independently inspected policy. Test absent fields, non-elevated execution, secedit failure and cleanup. For explicit AD checks, compare default policy and visible fine-grained policies against directory administration tools. |
| Account Management | Verify built-in administrator and guest accounts by RID on renamed/non-English systems; test disabled accounts and domain-controller exclusion. |
| Privilege Management | Compare direct local administrators membership; test unresolved identities and opt-in user-rights exports including explicitly empty assignments. Verify cleanup. |
| Authentication | Compare named registry values, including absent versus zero. Confirm configured versus running Credential Guard with independent system information. Test unavailable providers and restricted permissions. |
| Network Security | Compare RDP/SMB settings and active firewall profiles/rules with native management interfaces; verify IPv4/IPv6 endpoints and share ACLs. Confirm opt-in connection/share data is excluded by default. No active probes. |
| Logging & Auditing | Compare audit policy and native localized CSV, event log settings, PowerShell policy scopes and forwarding settings. Test denied event channels and absent Sysmon. Do not collect event payloads/transcripts. |
| Security Protection | Compare Defender status versus preferences, passive mode, unavailable providers, ASR ID/action pairing and local MDE status. Verify exclusions are opt-in and hidden exclusions are not interpreted as absent. Compare application-control enforcement separately from policy inventory. |
| Encryption | Verify BitLocker volume/protection state, encryption method and protector types, including suspended protection. Confirm no recovery material. Compare TPM/Secure Boot, Schannel absent versus configured values and cipher list; test unsupported firmware/provider and certificate metadata. |
| Services & Features | Compare service inventory, startup mode and optional feature state. Inspect task principal, run level and autorun names only when selected. Confirm no automated action arguments or full command lines are returned. |
| Patch Management | Compare CBS hotfix inventory and local update policy, update source selection and restart indicators. Verify no active update scan/download or policy change. |
| File System Security | Use a known test directory, file, denied ACL, junction/reparse point, network path and more children than the cap. Compare owner/group/DACL SDDL and inheritance. Verify path restrictions, partial status on truncation and no file-content access or recursion. |
| System Information | Compare OS/build, domain role, uptime, runtime/architecture, registry software views, process inventory and inactivity policies. Test unavailable devices and missing policies; verify `Win32_Product` is not used. |

For each domain, test a representative default and opt-in check where applicable. Exercise negative paths (unsupported provider, insufficient privileges, missing registry data or interrupted collection). Validate manual procedures independently where relevant. Check the domain notes for additional limitations.

## 5. Evidence and operational impact

- Compare actual collected values with independent known lab configuration; distinguish configured, effective and observed state.
- Confirm result IDs, timestamp, host, PowerShell version, diagnostic and evidence count; verify nested evidence survives JSON serialization at the chosen depth. Inspect all statuses and record module-level errors separately.
- Verify collection creates no intended security configuration changes, automatic uploads, credential material exports or unexpected network requests. Account for explicitly authorized AD queries, identity resolution, native management effects and documented temporary secedit files.
- Record significant resource usage or warnings; do not equate no target changes with zero operational impact.
- Protect evidence outside the repository. Use synthetic or redacted fixtures for shared tests. Inspect and remove any residual sensitive temporary files in accordance with the lab procedure.

## 6. Record results

Use a compact record per test or tested group of checks. Update this document with relevant compatibility observations or link a sanitized test report. Keep raw evidence separate.

| Field | Value |
| --- | --- |
| Test date / tester | |
| Repository revision | |
| OS edition, build, role | |
| PowerShell edition, version, architecture | |
| Relevant privileges / provider versions | |
| Selected checks and scope | |
| Expected vs observed behavior | |
| Result / limitations / follow-up | Pending / Pass / Fail / Blocked |

Use validation labels from the design principles: `draft`, `static_reviewed`, `tested` (with environment/date) or `deprecated`. Do not promote all Windows checks to tested based on a single successful collector run. Treat a passing test as evidence of the tested behavior, not a security assessment verdict.

## QA-FIX-01 — result completeness (2026-12-14)

Addresses QA01-002. Each domain now exposes `-ListChecks` (offline metadata from its existing check map, separate parameter set; filesystem listing does not require `-Path`). The central collector checks the complete selected-module inventory against `CheckId` ValidateSet metadata before invoking any collection. Default invocations expect exactly the default subset; explicit invocations expect exactly the requested IDs. Unexpected IDs, duplicates, unknown statuses and missing IDs generate orchestration errors; valid prior results and later modules are preserved. Structured `error`/`partial`/unsupported results are still attempted results, not successes or compliance conclusions. As before, consumers must check the error stream as well as result objects.

Static comparison against the supplied archive verified unchanged check maps and Run blocks, 86 IDs (61 default, 25 opt-in), and unchanged direct selection logic. PowerShell was unavailable: neither the changed scripts nor the new harness have been parsed or executed natively in this environment. On authorized Windows with native 5.1 and 7, run `Windows/test-collector.ps1` to parse scripts, inspect offline production inventories and execute synthetic tests in a temporary stub-only directory. Then run the authorized lab scenarios above. No README updates or new permissions are included.
