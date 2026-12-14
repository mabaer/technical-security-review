# Data Protection and Storage

[Domain script](../scripts/data-protection-and-storage.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs. Account-global settings require approval for the entire account; regional inventories are restricted to the selected region. Resource identifiers and key references are sensitive architecture metadata. Do not follow referenced resources into other regions or accounts.

## AWS-DAT-001 — RDS Instance Deletion Protection and Retention

Review deletion protection and configured backup retention at instance scope.

```text
python Cloud/AWS/scripts/data-protection-and-storage.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-DAT-001
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws rds describe-db-instances --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:DBInstances[].{DBInstanceArn:DBInstanceArn,Engine:Engine,DBClusterIdentifier:DBClusterIdentifier,DeletionProtection:DeletionProtection,BackupRetentionPeriod:BackupRetentionPeriod},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Null fields are unavailable or not applicable, not false. Cluster-backed instances may inherit retention and deletion controls; correlate with AWS-DAT-002. Compatible non-RDS engines may appear. Configured retention is not recovery evidence. **Permissions:** rds:DescribeDbInstances. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-db-instances](https://docs.aws.amazon.com/cli/latest/reference/rds/describe-db-instances.html)

## AWS-DAT-002 — RDS Cluster Deletion Protection and Retention

Review cluster-level deletion protection and backup retention metadata.

```text
python Cloud/AWS/scripts/data-protection-and-storage.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-DAT-002
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws rds describe-db-clusters --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:DBClusters[].{DBClusterArn:DBClusterArn,Engine:Engine,DeletionProtection:DeletionProtection,BackupRetentionPeriod:BackupRetentionPeriod},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Classify by engine; nullable controls require applicability review. No backup or snapshot retrieval. Retention and deletion protection are not immutability or recoverability. **Permissions:** rds:DescribeDbClusters. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-db-clusters](https://docs.aws.amazon.com/cli/latest/reference/rds/describe-db-clusters.html)

## AWS-DAT-003 — S3 Bucket Versioning

Review versioning status for approved general purpose buckets.

```text
Verify owner and region; in S3 Properties review Bucket Versioning status, applicable MFA Delete evidence and ownership of configuration changes. Review documented exceptions.
```

**Notes:** Manual-only. Region scope. Versioning can be suspended; previous versions may still exist and can be deleted by authorized principals. Do not list versions or objects. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — Versioning](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Versioning.html), [AWS documentation — versioning-workflows](https://docs.aws.amazon.com/AmazonS3/latest/userguide/versioning-workflows.html)

## AWS-DAT-004 — S3 Object Lock and Retention

Review immutable storage configuration and bypass restrictions.

```text
For named buckets, review Properties > Object Lock and default retention mode/period; correlate with existing sanitized evidence of object-version retention coverage and governance bypass permissions.
```

**Notes:** Manual-only. Region scope. Bucket defaults do not prove every version is protected. Governance and compliance modes differ. No object inspection or retention changes. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — object-lock](https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lock.html), [AWS documentation — object-lock-managing](https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lock-managing.html)

## AWS-DAT-005 — S3 Lifecycle and Deletion Governance

Review retention and expiry configuration against policy.

```text
In S3 Management, review existing lifecycle rules for approved buckets: filters, current/noncurrent version expiration, transitions and incomplete multipart cleanup. Compare with data classification and retention requirements; minimize recorded filter values.
```

**Notes:** Manual-only. Region scope. Do not enumerate matching objects. Lifecycle expiry differs from legal preservation, Object Lock and backup. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — object-lifecycle-mgmt](https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lifecycle-mgmt.html)

## AWS-DAT-006 — Storage Replication and Data Residency

Review approved replication destinations and resilience boundaries.

```text
Review existing S3 replication configuration, RDS replication architecture and other relevant storage replication evidence. Check destination region/account, ownership, encryption and retention requirements. Request sanitized evidence for external destinations separately.
```

**Notes:** Manual-only. Region scope. Configured replication is not successful replication or independent backup. Do not follow destinations into other regions/accounts. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — replication](https://docs.aws.amazon.com/AmazonS3/latest/userguide/replication.html), [AWS documentation — USER_ReadRepl](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReadRepl.html)

## AWS-DAT-007 — Block and File Storage Deletion Controls

Review deletion behavior and administrative protection of approved block/file storage.

```text
Use existing EC2 volume attachment configuration, EFS lifecycle and file system protection evidence. Review delete-on-termination settings, deletion authority, resource ownership and critical-data exceptions.
```

**Notes:** Manual-only. Region scope. Do not mount volumes, enumerate file contents or inspect instance user data. Backup coverage is assessed separately. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — ebs-volumes](https://docs.aws.amazon.com/ebs/latest/userguide/ebs-volumes.html), [AWS documentation — lifecycle-management-efs](https://docs.aws.amazon.com/efs/latest/ug/lifecycle-management-efs.html)

## AWS-DAT-008 — Managed Data Service Retention and Protection

Review data protection configuration for applicable non-RDS data services.

```text
For approved DynamoDB, EFS and other data services, use existing configuration evidence to review deletion protection, point-in-time recovery settings, retention, availability and documented exceptions where supported.
```

**Notes:** Manual-only. Region scope. Feature availability varies. Configured recovery options are not evidence of recoverability; no table scans or record retrieval. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — PointInTimeRecovery](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/PointInTimeRecovery.html)

## AWS-DAT-009 — Data Classification and Storage Boundary Governance

Assess whether storage configuration matches data sensitivity.

```text
Review owner-maintained data classification, resource ownership, approved locations and deletion/retention exceptions. Correlate with encryption, access control and storage evidence; use sanitized classification summaries only.
```

**Notes:** Manual-only. Region scope. Do not access customer records, run discovery jobs or inspect object names. Actual backup and restore evidence belongs to Backup and Recovery. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — data-protection](https://docs.aws.amazon.com/AmazonS3/latest/userguide/data-protection.html), [AWS documentation — UsingWithRDS](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/UsingWithRDS.html)
