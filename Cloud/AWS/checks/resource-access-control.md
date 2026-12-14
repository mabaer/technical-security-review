# Resource Access Control

[Domain script](../scripts/resource-access-control.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs. Account-global settings require approval for the entire account; regional inventories are restricted to the selected region. Resource identifiers and key references are sensitive architecture metadata. Do not follow referenced resources into other regions or accounts.

## AWS-ACL-001 — S3 Account Block Public Access

Review account-wide S3 Block Public Access configuration.

```text
python Cloud/AWS/scripts/resource-access-control.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-ACL-001
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws s3control get-public-access-block --account-id 123456789012 --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query 'PublicAccessBlockConfiguration.{BlockPublicAcls:BlockPublicAcls,IgnorePublicAcls:IgnorePublicAcls,BlockPublicPolicy:BlockPublicPolicy,RestrictPublicBuckets:RestrictPublicBuckets}'
```

**Notes:** Opt-in. Account scope. Account-global setting requested through the selected regional endpoint; can propagate across regions. Missing configuration may return an API error; do not infer enabled or disabled from failure. Correlate with bucket/access point settings and organization controls. **Permissions:** s3:GetAccountPublicAccessBlock. Confirm feature and scope applicability.

**References:** [AWS documentation — get-public-access-block](https://docs.aws.amazon.com/cli/latest/reference/s3control/get-public-access-block.html), [AWS documentation — configuring-block-public-access-account](https://docs.aws.amazon.com/AmazonS3/latest/userguide/configuring-block-public-access-account.html)

## AWS-ACL-002 — EBS Snapshot Block Public Access

Review regional snapshot public-sharing restrictions.

```text
python Cloud/AWS/scripts/resource-access-control.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-ACL-002
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws ec2 get-snapshot-block-public-access-state --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{State:State}'
```

**Notes:** Opt-in. Region scope. Distinguish block-all-sharing, block-new-sharing and unblocked. Blocking does not remove underlying sharing permissions; private cross-account sharing is a separate control. **Permissions:** ec2:GetSnapshotBlockPublicAccessState. Confirm feature and scope applicability.

**References:** [AWS documentation — get-snapshot-block-public-access-state](https://docs.aws.amazon.com/cli/latest/reference/ec2/get-snapshot-block-public-access-state.html), [AWS documentation — block-public-access-snapshots-view](https://docs.aws.amazon.com/ebs/latest/userguide/block-public-access-snapshots-view.html)

## AWS-ACL-003 — S3 Bucket and Access Point Public Access

Review resource-level public-access controls.

```text
For approved buckets/access points verify owner and region, inspect Permissions > Block Public Access, policy status, access point network origin and relevant inherited settings. Correlate with AWS-ACL-001.
```

**Notes:** Manual-only. Region scope. Most restrictive applicable block settings matter; policy status alone does not establish effective access. Do not test anonymous access or list objects. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — access-control-block-public-access](https://docs.aws.amazon.com/AmazonS3/latest/userguide/access-control-block-public-access.html), [AWS documentation — access-points](https://docs.aws.amazon.com/AmazonS3/latest/userguide/access-points.html)

## AWS-ACL-004 — S3 Object Ownership and Resource Policies

Assess ACL usage and resource authorization.

```text
Review Object Ownership configuration and existing sanitized bucket/access point policy and ACL evidence for approved resources. Compare principals, actions, conditions and cross-account exceptions with the authorized access matrix.
```

**Notes:** Manual-only. Region scope. Bucket owner enforced disables ACLs; legacy ownership may differ. Do not fetch object ACLs, enumerate objects or follow external principals. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — about-object-ownership](https://docs.aws.amazon.com/AmazonS3/latest/userguide/about-object-ownership.html), [AWS documentation — access-management](https://docs.aws.amazon.com/AmazonS3/latest/userguide/access-management.html)

## AWS-ACL-005 — KMS Key Policies and Grants

Review key administration and cryptographic-use authorization.

```text
For approved keys from AWS-ENC-004, inspect sanitized key policy and existing grant evidence. Review separation of administrators and key users, grant creation authority, external principals and relevant service/encryption-context constraints.
```

**Notes:** Manual-only. Region scope. Policy, IAM, grants and explicit denies must be correlated; no grant creation, cryptographic operations or external account access. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — key-policies](https://docs.aws.amazon.com/kms/latest/developerguide/key-policies.html), [AWS documentation — grants](https://docs.aws.amazon.com/kms/latest/developerguide/grants.html)

## AWS-ACL-006 — Snapshot and Image Sharing Authorization

Review private and public sharing configuration for approved snapshots and images.

```text
Use existing sanitized EC2 snapshot create-volume permission and AMI launch permission evidence for named account-owned resources. Correlate with AWS-ACL-002 and approved recipient account list; review encrypted snapshot/key dependencies.
```

**Notes:** Manual-only. Region scope. Do not enumerate public or external snapshots/images, copy them or test launch permissions. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — ebs-modifying-snapshot-permissions](https://docs.aws.amazon.com/ebs/latest/userguide/ebs-modifying-snapshot-permissions.html), [AWS documentation — sharingamis-intro](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/sharingamis-intro.html)

## AWS-ACL-007 — RDS Authentication and Resource Authorization

Review managed database authentication and administrative access.

```text
Review selected RDS instance/cluster Configuration and existing owner evidence for supported IAM database authentication, master credential custody, database role mapping and RDS control-plane authority. Compare with relevant database platform checks.
```

**Notes:** Manual-only. Region scope. IAM authentication enablement is not proof of effective database access. Do not generate tokens, retrieve secrets or connect to a database. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — UsingWithRDS.IAMDBAuth](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/UsingWithRDS.IAMDBAuth.html), [AWS documentation — database-authentication](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/database-authentication.html)

## AWS-ACL-008 — Resource Policy and Private Endpoint Authorization

Review resource-side access for approved non-S3 services.

```text
Review sanitized policy evidence for selected EFS, DynamoDB, Secrets Manager and other applicable services, plus VPC endpoint policy evidence from AWS-NET-008. Review principals, actions, conditions and external exceptions.
```

**Notes:** Manual-only. Region scope. Do not retrieve secret values, policy-test requests or customer content. Not all services support the same policy types. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — access_policies](https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies.html), [AWS documentation — vpc-endpoints-access](https://docs.aws.amazon.com/vpc/latest/privatelink/vpc-endpoints-access.html)

## AWS-ACL-009 — Effective Resource Access and Delegation Evidence

Correlate relevant controls for an approved access scenario.

```text
Review existing sanitized identity policy, resource policy, boundary, session and organization-control evidence for a named principal/resource context. Include resource ownership, relevant request conditions and explicitly approved cross-account evidence. Correlate with AWS-PRV-010.
```

**Notes:** Manual-only. Region scope. Configured grants alone do not prove effective access. No simulation, role assumption, signed URL generation or access attempt. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — reference_policies_evaluation-logic](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_evaluation-logic.html)
