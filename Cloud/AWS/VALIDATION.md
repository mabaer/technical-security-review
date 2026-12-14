# AWS Validation

Status: implemented, static review and offline synthetic tests completed; native AWS CLI and live AWS validation pending. This is a configuration evidence collection, not a certification or compliance verdict.

## Consolidation results

| Validation | Result |
| --- | --- |
| 16 domain files / 141 checks | Passed static inventory review |
| 5 default / 30 opt-in / 106 manual-only | Passed; automated IDs, titles, modes and scopes match documentation |
| Python syntax | Passed with local Python 3.13.5 |
| Offline unit/integration tests | 44 passed (35 existing, 9 collector tests) |
| Native AWS CLI argument, JMESPath and response behavior | Pending |
| Live AWS account, service and permissions validation | Pending |
| Official external reference availability | Not exhaustively rechecked |

The baseline was reconstructed from the latest supplied repository export and subsequent Microsoft 365, Azure and AWS delta packages. All 16 AWS check files, 15 domain scripts, shared helper and existing tests are unchanged. GitHub merge state was not independently verified. No AWS calls or real credentials were used for validation.

## Reproducible offline validation

From the repository root with Python 3.10+:

```sh
python -B -m unittest discover -s Cloud/AWS/tests -v
python -B Cloud/AWS/collect-all.py --list
```

The existing tests use mocked subprocess responses for identity and credential isolation, pagination, account/region ownership, field handling and collection termination. The new `tests/test_collector.py` verifies all documented classifications and automated metadata, missing/duplicate module rejection, offline listing, invalid/manual/duplicate selection rejection, default dispatch across modules using one session, explicit opt-in dispatch, preservation of earlier evidence and stopping after an error, and wrong-account rejection before other operations. These tests exercise the real Python runner and guard with synthetic CLI responses, not the native CLI or AWS service semantics.

## Compatibility and native validation plan

| Environment or feature | Intended coverage | Validation |
| --- | --- | --- |
| Python 3.10+ on trusted Windows/Linux/macOS hosts | Standard-library collector | Local Linux/Python 3.13.5 offline only; other runtimes pending |
| AWS CLI v2 | JSON output, projections and standard AWS endpoints | Pending |
| Commercial AWS account, non-root temporary credentials | One account and explicit region per run | Pending |
| IAM and Account Management | Account-global settings | Pending |
| Regional resource and security services | Applicable local resources and metadata | Pending |
| Organizations, cross-account or data-plane evidence | Separately approved manual review | Pending |
| GovCloud, China and other partitions | Outside initial scope | Not claimed |

In a dedicated authorized test account, record CLI/Python versions, repository revision, approved scope, service availability and permission boundaries. First run the offline tests. Establish temporary credentials independently, verify approved identity and region, and run the README default example. Review each opt-in individually against documented IAM actions and approved scope. Confirm native API options, JMESPath projections, required/optional fields, returned ownership and regional ARN shapes, and CLI resume-token behavior for each paginated operation. Compare evidence to existing console or owner records. Specifically validate page sizes and result aggregation (including EC2 reservations), pagination limits, regional/global routing, unavailable services, missing password policies, and incomplete or access-denied responses. Test failures and throttling using approved evidence or synthetic fixtures, not intentional service overload. Do not grant roles, switch accounts, query secrets, read customer content, initiate scans, run workloads or execute recovery/patch actions. Record unsupported or untested cases explicitly; successful synthetic tests do not establish live compatibility.
