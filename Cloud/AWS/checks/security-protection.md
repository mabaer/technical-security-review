# Security Protection

[Domain script](../scripts/security-protection.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs. Regional metadata inventories are restricted to the approved account and region. Identifiers and security configuration are sensitive. Do not follow references or retrieve operational payloads.

## AWS-PRO-001 — Security Hub CSPM Subscription Configuration

Review local Security Hub CSPM subscription and control defaults.

```text
python Cloud/AWS/scripts/security-protection.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-PRO-001
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws securityhub describe-hub --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{HubArn:HubArn,SubscribedAt:SubscribedAt,AutoEnableControls:AutoEnableControls,ControlFindingGenerator:ControlFindingGenerator}'
```

**Notes:** Opt-in. Region scope. A successful DescribeHub response is subscription metadata, not proof of enabled standards, controls or workload protection. An error (including unsubscribed service) is not interpreted as disabled. Review central configuration separately. **Permissions:** securityhub:DescribeHub. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-hub](https://docs.aws.amazon.com/cli/latest/reference/securityhub/describe-hub.html)

## AWS-PRO-002 — GuardDuty Detector and Feature Configuration

Review regional detector status and enabled protection features.

```text
In the approved region’s GuardDuty settings, review detector status and applicable protection plans for malware, EKS, runtime, S3, RDS and Lambda. Compare with feature availability and inventory.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). ListDetectors has a 50-item maximum; do not use the current 100-item helper. No sample findings, scans, or member account enumeration. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — get-detector](https://docs.aws.amazon.com/cli/latest/reference/guardduty/get-detector.html), [AWS documentation — what-is-guardduty](https://docs.aws.amazon.com/guardduty/latest/ug/what-is-guardduty.html)

## AWS-PRO-003 — GuardDuty Coverage and Delegated Administration

Review effective coverage and central management.

```text
Compare existing protection coverage summaries and coverage gaps with the approved inventory. Request sanitized central configuration evidence for auto-enable, member enrollment and regional coverage, with separate approval.
```

**Notes:** Manual-only. Organization / cross-account / cross-region scope (separate approval required). No raw findings, member access or detector changes. Configured features do not establish coverage. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — guardduty_organizations](https://docs.aws.amazon.com/guardduty/latest/ug/guardduty_organizations.html)

## AWS-PRO-004 — Security Hub CSPM Standards and Control Coverage

Review enabled standards and control exceptions.

```text
Review enabled standards, control enablement, regional/central configuration and documented disabled-control exceptions. Compare assessment freshness and applicability against approved inventory.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No findings export or control evaluation trigger. Security scores are not an independent compliance verdict. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — standards-reference](https://docs.aws.amazon.com/securityhub/latest/userguide/standards-reference.html), [AWS documentation — central-configuration-intro](https://docs.aws.amazon.com/securityhub/latest/userguide/central-configuration-intro.html)

## AWS-PRO-005 — Inspector Workload Coverage

Review vulnerability management coverage.

```text
Use existing Inspector account settings and sanitized coverage summaries for EC2, ECR and Lambda as applicable. Compare eligible resources, scan mode, stale or excluded assets and remediation ownership with the inventory.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No scans, findings export or external member access. Distinguish enrolled account from successfully scanned workload. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — what-is-inspector](https://docs.aws.amazon.com/inspector/latest/user/what-is-inspector.html)

## AWS-PRO-006 — Macie Discovery and Data Classification Coverage

Review sensitive data discovery configuration.

```text
Review existing Macie status, automated discovery settings, scoped bucket coverage, exclusions and sanitized aggregate discovery evidence. Compare with approved data classification requirements.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). Do not run jobs, retrieve sample sensitive data, list objects or read findings. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — what-is-macie](https://docs.aws.amazon.com/macie/latest/user/what-is-macie.html)

## AWS-PRO-007 — IAM Access Analyzer Coverage

Review configured access analysis and scope.

```text
Review existing analyzers, zone of trust, analyzer status, supported resource types, exclusions and approved finding triage summaries. Distinguish external, internal and unused-access analysis.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No new analyzer, policy validation call, access simulation or raw findings. Organization-level analysis requires separate approval. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — what-is-access-analyzer](https://docs.aws.amazon.com/IAM/latest/UserGuide/what-is-access-analyzer.html), [AWS documentation — list-analyzers](https://docs.aws.amazon.com/cli/latest/reference/accessanalyzer/list-analyzers.html)

## AWS-PRO-008 — WAF and DDoS Protection Coverage

Review perimeter protection configuration.

```text
Inspect approved WAF web ACL associations, managed rule coverage, rule action mode, exclusions, logging and Shield protection assignments against applicable endpoints. For global CloudFront scope use separately approved evidence.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No traffic tests, rule modifications or request sample retrieval. WAF count mode does not block requests. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — waf-chapter](https://docs.aws.amazon.com/waf/latest/developerguide/waf-chapter.html), [AWS documentation — ddos-overview](https://docs.aws.amazon.com/waf/latest/developerguide/ddos-overview.html)

## AWS-PRO-009 — Security Response Automation and Exceptions

Review authorized remediation workflows.

```text
Review existing security event routing and response automation configuration, execution roles, approval gates, exception expiration and sanitized incident exercise evidence. Compare authority with the response policy.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No invocation, sample finding generation or rule changes. Cross-account automation requires separate approval. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — securityhub-cloudwatch-events](https://docs.aws.amazon.com/securityhub/latest/userguide/securityhub-cloudwatch-events.html)
