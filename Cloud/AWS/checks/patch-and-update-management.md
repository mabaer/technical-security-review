# Patch and Update Management

[Domain script](../scripts/patch-and-update-management.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs. Regional metadata inventories are restricted to the approved account and region. Workload, registry and identity identifiers are sensitive. Do not follow references or retrieve workload payloads.

## AWS-PAT-001 — Customer-Owned Patch Baseline Inventory

Review patch baseline metadata for the selected account and region.

```text
python Cloud/AWS/scripts/patch-and-update-management.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-PAT-001
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws ssm describe-patch-baselines --filters Key=OWNER,Values=Self --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:BaselineIdentities[].{BaselineId:BaselineId,OperatingSystem:OperatingSystem,DefaultBaseline:DefaultBaseline},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Filter OWNER=Self; validate scoped ARNs or service-returned bare patch baseline IDs. DefaultBaseline does not establish actual node assignment. AWS-provided and Quick Setup generated baselines may not be represented; review separately. No scans or patch operations. **Permissions:** ssm:DescribePatchBaselines. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-patch-baselines](https://docs.aws.amazon.com/cli/latest/reference/ssm/describe-patch-baselines.html), [AWS documentation — patch-manager-predefined-and-custom-patch-baselines](https://docs.aws.amazon.com/systems-manager/latest/userguide/patch-manager-predefined-and-custom-patch-baselines.html)

## AWS-PAT-002 — Systems Manager Managed Node Coverage

Review coverage and freshness of existing managed node inventory.

```text
Compare existing Systems Manager managed node inventory and last contact/agent status to authorized EC2 and approved hybrid asset inventories. Review unmanaged and stale nodes and documented exceptions.
```

**Notes:** Manual-only. Region scope. Do not query external hosts. DescribeInstanceInformation has a 50-item maximum page size; not automated with the existing 100-item guard. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — API_DescribeInstanceInformation](https://docs.aws.amazon.com/systems-manager/latest/APIReference/API_DescribeInstanceInformation.html)

## AWS-PAT-003 — Patch Baseline Approval Rules

Review applicable patch classification and approval rules.

```text
Review selected predefined/custom baseline rules, classification, severity, automatic approval delay, rejected patches and compliance treatment. Compare to patch SLA and OS lifecycle.
```

**Notes:** Manual-only. Region scope. A compliant node is evaluated against its baseline, not all available security fixes. Do not modify baseline rules. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — patch-manager-predefined-and-custom-patch-baselines](https://docs.aws.amazon.com/systems-manager/latest/userguide/patch-manager-predefined-and-custom-patch-baselines.html)

## AWS-PAT-004 — Patch Policy and Maintenance Schedule

Review patch scheduling and assignment coverage.

```text
Review existing Quick Setup patch policies, patch groups, maintenance windows, targets, scan/install cadence, reboot settings and exception management. Separate organization-wide settings from selected account-region applicability.
```

**Notes:** Manual-only. Region scope. No policy creation, command dispatch, schedule changes or other account/region connections. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — quick-setup-patch-manager](https://docs.aws.amazon.com/systems-manager/latest/userguide/quick-setup-patch-manager.html), [AWS documentation — patch-manager](https://docs.aws.amazon.com/systems-manager/latest/userguide/patch-manager.html)

## AWS-PAT-005 — Existing Patch Compliance and Freshness

Review stored patch assessment results.

```text
Use existing Patch Manager compliance reporting for approved resources; review assessment time, baseline used, missing/failed/pending reboot counts and reporting gaps. Compare with node inventory.
```

**Notes:** Manual-only. Region scope. No new Scan or Install operation. ListComplianceSummaries supports at most 50 items, so the existing 100-item guard is not used. Compliance is baseline-relative. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — patch-manager-compliance-reports](https://docs.aws.amazon.com/systems-manager/latest/userguide/patch-manager-compliance-reports.html), [AWS documentation — API_ListComplianceSummaries](https://docs.aws.amazon.com/systems-manager/latest/APIReference/API_ListComplianceSummaries.html)

## AWS-PAT-006 — Patch Installation and Exception Evidence

Review successful installation and unresolved patch exceptions.

```text
Review sanitized existing patch execution summaries, failed installations, reboot status and exception expiry. Compare reported success with subsequent assessment evidence.
```

**Notes:** Manual-only. Region scope. No Run Command, command output retrieval, reboot or remediation. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — patch-manager-compliance-states](https://docs.aws.amazon.com/systems-manager/latest/userguide/patch-manager-compliance-states.html)

## AWS-PAT-007 — EKS Control Plane and Node Version Lifecycle

Review supported Kubernetes and node image versions.

```text
Review existing EKS version, support lifecycle, node group release and add-on versions; compare against current AWS-supported versions and owner upgrade schedules. Include separately managed worker nodes.
```

**Notes:** Manual-only. Region scope. No update, node replacement or Kubernetes API access; no hard-coded current version. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — kubernetes-versions](https://docs.aws.amazon.com/eks/latest/userguide/kubernetes-versions.html)

## AWS-PAT-008 — ECS and Lambda Runtime Lifecycle

Review runtime and managed platform update coverage.

```text
Review existing ECS container agent, Fargate platform and Lambda runtime lifecycle evidence, including runtime management mode and deprecated runtime exceptions. Compare deployed image versions and release evidence.
```

**Notes:** Manual-only. Region scope. No task execution, function invocation or runtime update. Container application dependency patches remain owner-managed. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — platform-fargate](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/platform-fargate.html), [AWS documentation — runtimes-update](https://docs.aws.amazon.com/lambda/latest/dg/runtimes-update.html)

## AWS-PAT-009 — Managed Service Maintenance and Patch Governance

Review maintenance settings and lifecycle for applicable managed services.

```text
Review existing RDS and other managed service maintenance windows, automatic minor version upgrades, supported engine versions, deferred maintenance and security fix exceptions. Correlate database-engine checks separately.
```

**Notes:** Manual-only. Region scope. No forced maintenance or upgrade operations; service-managed infrastructure does not eliminate customer patch responsibilities. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — USER_UpgradeDBInstance.Maintenance](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_UpgradeDBInstance.Maintenance.html)
