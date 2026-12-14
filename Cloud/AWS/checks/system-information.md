# System Information

[Domain script](../scripts/system-information.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

Default collection: `python Cloud/AWS/scripts/system-information.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session"` (replace example values).

## AWS-SYS-001 — Current Caller Identity

Verify the existing account and exact session principal.

```text
python Cloud/AWS/scripts/system-information.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-SYS-001
```

Native CLI alternative (see prerequisites above):

```text
aws sts get-caller-identity --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Account:Account,Arn:Arn}'
```

**Notes:** Connection scope. The STS ARN is a session identity, not proof of MFA or effective permissions. Do not retain UserId in the report. **Permissions:** No grant required for sts:GetCallerIdentity. Confirm feature and scope applicability.

**References:** [AWS documentation — get-caller-identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html)

## AWS-SYS-002 — Selected Region Opt-In Status

Collect the current account’s opt-in status for the explicitly selected region.

```text
python Cloud/AWS/scripts/system-information.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-SYS-002
```

Native CLI alternative (see prerequisites above):

```text
aws account get-region-opt-status --region-name eu-central-1 --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{RegionName:RegionName,RegionOptStatus:RegionOptStatus}'
```

**Notes:** Account scope. Account-global API for the selected region only; omit AccountId to avoid delegated cross-account reads. A disabled or transitioning region may prevent STS verification; do not switch regions automatically. **Permissions:** account:GetRegionOptStatus. Confirm feature and scope applicability.

**References:** [AWS documentation — get-region-opt-status](https://docs.aws.amazon.com/cli/latest/reference/account/get-region-opt-status.html), [AWS documentation — manage-acct-regions](https://docs.aws.amazon.com/accounts/latest/reference/manage-acct-regions.html)

## AWS-SYS-003 — IAM Entity Count Summary

Record aggregate IAM entity counts without listing individual identities.

```text
python Cloud/AWS/scripts/system-information.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-SYS-003
```

Native CLI alternative (see prerequisites above):

```text
aws iam get-account-summary --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query 'SummaryMap.{Users:Users,Groups:Groups,Roles:Roles,Policies:Policies,InstanceProfiles:InstanceProfiles}'
```

**Notes:** Account scope. Counts are usage metadata, not evidence of effective access or complete workload identity coverage. **Permissions:** iam:GetAccountSummary. Confirm feature and scope applicability.

**References:** [AWS documentation — get-account-summary](https://docs.aws.amazon.com/cli/latest/reference/iam/get-account-summary.html)

## AWS-SYS-004 — Account Purpose and Ownership

Establish the approved purpose and ownership of the account.

```text
Match the approved account ID to AWS-SYS-001. Review the owner-maintained account register for environment classification, business ownership, support responsibilities and exclusions. Record only the approved scope and ownership status.
```

**Notes:** Manual-only. Account scope. Account identity is not a business ownership assertion. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — welcome](https://docs.aws.amazon.com/accounts/latest/reference/welcome.html)

## AWS-SYS-005 — Region and Service Applicability

Establish which regions and service families are in scope.

```text
Review the approved architecture and regional inventory supplied by the owner. Compare the selected region with AWS-SYS-002. Record approved regions, data residency constraints, applicable service types and excluded regions. Do not discover or connect to additional regions.
```

**Notes:** Manual-only. Account scope. Account-wide region lists and multi-region inventories are not automatically retrieved. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — manage-acct-regions](https://docs.aws.amazon.com/accounts/latest/reference/manage-acct-regions.html)

## AWS-SYS-006 — Account Membership and Landing Zone Context

Identify whether the account is standalone or governed by an organization.

```text
Request an existing sanitized record of standalone/member/management account status, intended landing zone and organizational placement. Record whether higher-level controls have been separately reviewed. Do not enumerate other accounts or traverse organizational units.
```

**Notes:** Manual-only. Account scope. Organization metadata and ancestor policy context require separate authorization. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — orgs_introduction](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_introduction.html)

## AWS-SYS-007 — Deployment and Shared Responsibility Context

Establish which customer-managed and AWS-managed controls apply.

```text
Review approved workload architecture and owner responsibility matrix. Distinguish managed services, customer-managed guests, shared services and excluded data planes. Identify service-specific evidence owners without collecting deployment payloads.
```

**Notes:** Manual-only. Account scope. A managed service does not automatically remove customer responsibility for identity, data or configuration. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — shared-responsibility-model](https://docs.aws.amazon.com/whitepapers/latest/aws-risk-and-compliance/shared-responsibility-model.html)
