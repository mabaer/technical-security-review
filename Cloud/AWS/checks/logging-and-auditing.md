# Logging and Auditing

[Domain script](../scripts/logging-and-auditing.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs. Regional metadata inventories are restricted to the approved account and region. Identifiers and security configuration are sensitive. Do not follow references or retrieve operational payloads.

## AWS-LOG-001 — Local CloudTrail Configuration Inventory

Review locally owned, non-organization trails with the selected home region.

```text
python Cloud/AWS/scripts/logging-and-auditing.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-LOG-001
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws cloudtrail describe-trails --no-include-shadow-trails --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:trailList[].{IsOrganizationTrail:IsOrganizationTrail,TrailARN:TrailARN,HomeRegion:HomeRegion,IsMultiRegionTrail:IsMultiRegionTrail,IncludeGlobalServiceEvents:IncludeGlobalServiceEvents,LogFileValidationEnabled:LogFileValidationEnabled,KmsKeyId:KmsKeyId}}'
```

**Notes:** Opt-in. Region scope. Excludes shadow trails in the request and filters organization trails locally before emitting evidence; native CLI alternatives may include organization rows, so omit them and stop if classification is missing. This is not complete logging coverage for the region. Global event and multi-region flags are configuration, not delivery evidence. Null KmsKeyId does not establish unencrypted storage. Review actual delivery under AWS-LOG-002. **Permissions:** cloudtrail:DescribeTrails. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-trails](https://docs.aws.amazon.com/cli/latest/reference/cloudtrail/describe-trails.html)

## AWS-LOG-002 — CloudTrail Delivery and Validation Status

Review whether approved trails actually deliver audit records.

```text
In CloudTrail, inspect existing status for individually approved trails, including logging state, last delivery time, digest delivery and delivery errors. Correlate with the logging owner’s existing evidence. For shadow or organization trails use separately authorized owner evidence.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). Do not start logging, validate log files, retrieve events or follow cross-region trails. Status timestamps are not proof of continuous coverage. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — get-trail-status](https://docs.aws.amazon.com/cli/latest/reference/cloudtrail/get-trail-status.html), [AWS documentation — cloudtrail-log-file-validation-intro](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/cloudtrail-log-file-validation-intro.html)

## AWS-LOG-003 — CloudTrail Event Selector Coverage

Review management and selected data event coverage.

```text
Inspect existing event selectors or advanced event selectors for an approved trail. Compare read/write management event coverage, excluded event sources and approved high-value data resources against the logging policy.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No selector changes or event queries. Data events can incur charges; distinguish a configured selector from actual delivery. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — logging-management-events-with-cloudtrail](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/logging-management-events-with-cloudtrail.html), [AWS documentation — logging-data-events-with-cloudtrail](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/logging-data-events-with-cloudtrail.html)

## AWS-LOG-004 — Organization and Multi-Region Trail Coverage

Review centrally managed audit boundaries.

```text
Request an existing sanitized matrix of organization and multi-region trails, member accounts, home regions, exclusions and central destinations. Compare the selected account and region against that matrix.
```

**Notes:** Manual-only. Organization / cross-account / cross-region scope (separate approval required). Organization and other-region evidence requires separate approval. Local trail absence does not prove logging is disabled. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — cloudtrail-create-and-update-an-organizational-trail-by-using-the-aws-cli](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/cloudtrail-create-and-update-an-organizational-trail-by-using-the-aws-cli.html)

## AWS-LOG-005 — CloudWatch Logs Retention and Protection

Review retention and access controls for selected log groups.

```text
In CloudWatch Logs configuration, inspect approved groups for retention, log class, KMS association and data protection policy status. Compare access and retention with requirements and forwarding destinations.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). DescribeLogGroups uses a maximum service page size of 50; do not use the 100-item helper. No log streams, messages or queries; never expand linked accounts. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-log-groups](https://docs.aws.amazon.com/cli/latest/reference/logs/describe-log-groups.html), [AWS documentation — Working-with-log-groups-and-streams](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/Working-with-log-groups-and-streams.html)

## AWS-LOG-006 — AWS Config Recording and Delivery Coverage

Review configuration change recording.

```text
Review existing recorder settings and recorder status, recording strategy, resource exclusions, recording frequency and delivery-channel health. Separate customer-managed from service-linked recorders and compare resource types with approved inventory.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). Do not start recorders, trigger evaluations or query resource configuration history. A running recorder does not establish complete coverage. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-configuration-recorders](https://docs.aws.amazon.com/cli/latest/reference/configservice/describe-configuration-recorders.html), [AWS documentation — describe-configuration-recorder-status](https://docs.aws.amazon.com/cli/latest/reference/configservice/describe-configuration-recorder-status.html)

## AWS-LOG-007 — Workload and Network Log Coverage

Review logging across critical services.

```text
Compare existing configuration evidence for VPC flow logs, load balancer access logs, DNS query logging, EKS control plane logging and approved application services against the asset inventory. Check enabled categories and approved sinks.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). Use configuration or sanitized summaries only; no payloads or active traffic generation. Feature availability varies. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — flow-logs](https://docs.aws.amazon.com/vpc/latest/userguide/flow-logs.html), [AWS documentation — control-plane-logs](https://docs.aws.amazon.com/eks/latest/userguide/control-plane-logs.html)

## AWS-LOG-008 — Central Audit Storage and Administrative Isolation

Review protection of centralized audit evidence.

```text
Request existing evidence of audit bucket or log-group policy, write and deletion permissions, encryption key custody, retention or immutability, and separation of workload and logging administration. Review central account evidence only with approval.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No bucket content listing, log retrieval or external account access. Correlate with AWS-ACL-004 and AWS-ENC-006 where applicable. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — best-practices-security](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/best-practices-security.html)

## AWS-LOG-009 — Monitoring and Delivery Failure Evidence

Review existing alert and ingestion assurance.

```text
Review configured alarms or event rules for audit configuration changes, delivery failures and missing telemetry; compare existing sanitized monitoring summaries and incident ownership against coverage expectations.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No test messages, alarm changes or event replay. A configured alarm does not prove ingestion or response. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — monitor-cloudtrail-log-files-with-cloudwatch-logs](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/monitor-cloudtrail-log-files-with-cloudwatch-logs.html)
