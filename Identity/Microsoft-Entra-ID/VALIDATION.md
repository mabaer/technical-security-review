# Microsoft Entra ID Validation

## Status

Implemented, static review only. Intended baseline: commercial-cloud workforce tenants, Microsoft Graph v1.0, PowerShell 7 and Microsoft.Graph.Authentication SDK v2. No native PowerShell, Graph SDK or live tenant was available for consolidation. No Graph API requests or native PowerShell tests were executed. API compatibility, licensing, response fields and operational behavior remain unverified.

## Consolidation record

Date: 2026-12-13. Inputs: latest supplied repository export (`technical-security-review-master(4).zip`), five AD delta packages (including consolidation) and three Entra ID delta packages. No independent verification of the GitHub merge. See [README.md](README.md) for all 98 checks (13 default, 17 opt-in, 68 manual-only), distributed over 12 domains with 10 domain scripts.

| Offline validation | Result |
| --- | --- |
| Repository-wide IDs: 1,053, unique and sequential within domains | Passed |
| All 98 Entra ID headings, procedure fences and reference sections | Passed |
| All 30 automated IDs, titles, modes and scopes match script metadata and documented invocations | Passed |
| Collector metadata regex tested against all 10 domain scripts with equivalent Python regex | Passed; not native PowerShell execution |
| Relative links and full check-ID references in Entra documentation | Passed |
| Static review of fixed dispatch paths, explicit selection and read-only request design | Passed; not a native syntax or semantic proof |
| All 12 domain files, 10 domain scripts and shared guard unchanged | Passed |
| Delta ZIP integrity and simulated merge | Passed |
| Native PowerShell syntax, offline test harness execution, Graph SDK and API behavior | Pending |

No routine domain-file updates were necessary. The collector adds a run-wide context check and dispatches one selected check at a time; the existing shared guard is unchanged. This design does not prove that the SDK will never contact supporting authentication infrastructure. Microsoft documents [session context](https://learn.microsoft.com/en-us/powershell/module/microsoft.graph.authentication/get-mgcontext), [request context](https://learn.microsoft.com/en-us/powershell/module/microsoft.graph.authentication/get-mgrequestcontext), [paging](https://learn.microsoft.com/en-us/graph/paging) and [throttling](https://learn.microsoft.com/en-us/graph/throttling). External references were not exhaustively rechecked.

## Reproducible offline validation (pending execution)

Run from the repository root in a fresh trusted PowerShell 7 process without Graph loaded:

```powershell
.\Identity\Microsoft-Entra-ID\collect-all.ps1 -List
.\Identity\Microsoft-Entra-ID\test-collector.ps1
```

Inventory mode parses the 10 domain scripts and shared guard, without executing them. The test harness checks the real local inventory, then uses temporary synthetic local scripts and an inert mock module, not the real SDK or live query bodies. It exercises default selection, explicit selection and deduplication, page limit forwarding, invalid/manual IDs, empty tenant, synthetic context rejection, failure and mismatched result handling, preservation of earlier results, later not-run statuses and missing module rejection. The fixture is removed in `finally`. These are dispatch tests only, not tests of the real tenant guard, Graph SDK, paging or service semantics. The harness has not been executed.

To parse all PowerShell files without execution:

```powershell
Get-ChildItem -LiteralPath .\Identity\Microsoft-Entra-ID -Recurse -Filter *.ps1 -File |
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
| Commercial cloud, workforce tenant, Graph v1.0 | Pending |
| PowerShell 7 with Graph Authentication SDK v2 | Pending |
| Delegated work/school and app-only sessions | Pending separately |
| Free, P1, P2, Governance and feature-specific licensing | Pending per check |
| Sovereign clouds, external/customer tenant types and beta endpoints | Outside initial runtime claim |

In a separately authorized non-production tenant, validate the SDK context fields, including tenant ID, environment, context scope and authentication type. Verify that wrong-tenant, changed identity and unsupported context are rejected before requests. Confirm the request retry bound and finite client timeout in the supported SDK version. Confirm all 30 API selections, response types and null semantics under least-privilege delegated and application permissions as applicable; distinguish license limitations, visibility and insufficient permissions. Validate the real helper using synthetic responses for pagination, repeated or unexpected continuation URLs, malformed response shape, page-cap failure and throttling exhaustion before live collection. Review the actual network destinations with approved lab telemetry. Validate manual portal navigation against existing evidence and current feature/licensing documentation. Do not generate sign-in events, activate roles, alter tenant policy, grant consent or access unrelated tenants merely to validate TSR.

Record tested SDK version, authorized tenant, permission model, UTC, selected IDs, observed behavior and limitations before upgrading validation status. Keep evidence and local diagnostics outside the repository. No empty result or successful read establishes control effectiveness or compliance.

## QA-FIX-03 — collection identity integrity (2026-12-14)

QA02-002: every paginated caller explicitly selects a stable identity field (`id`, or `tenantId` for partner configurations). The subscribed SKU request selects the documented unique resource `id` in addition to the existing `skuId`; `id` is used internally and not projected. See [subscribedSku](https://learn.microsoft.com/en-us/graph/api/resources/subscribedsku?view=graph-rest-1.0), [partner configuration](https://learn.microsoft.com/en-us/graph/api/resources/crosstenantaccesspolicyconfigurationpartner?view=graph-rest-1.0) and [Graph paging](https://learn.microsoft.com/en-us/graph/paging). Duplicate identities (including case variants), non-object rows and missing/non-string/blank/padded identities reject the entire inventory before any rows are returned. The existing tenant, path, repeated-continuation and page-limit guards remain. No new endpoint, permission or exported evidence field. Pagination is not an atomic snapshot; duplicates can be detected but omissions during concurrent directory changes cannot be ruled out.

The existing `test-collector.ps1` now also exercises the real paging helper with an in-process mock response function and synthetic queues: valid pages, empty pages, duplicate identities within/across pages, case variants, missing and malformed identity values, partner identity, distinct SKU resource IDs sharing the same skuId, repeated continuation and exhausted page limits. Failure cases assert no rows escaped. No SDK or live Graph requests are needed. Native PowerShell syntax/harness execution remains pending; static source inspection only.
