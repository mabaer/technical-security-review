# Encryption and Key Management

[Domain script](../scripts/encryption-and-key-management.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs. Account-global settings require approval for the entire account; regional inventories are restricted to the selected region. Resource identifiers and key references are sensitive architecture metadata. Do not follow referenced resources into other regions or accounts.

## AWS-ENC-001 — EBS Default Encryption Configuration

Review encryption-by-default in the selected region.

```text
python Cloud/AWS/scripts/encryption-and-key-management.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-ENC-001
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws ec2 get-ebs-encryption-by-default --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{EbsEncryptionByDefault:EbsEncryptionByDefault}'
```

**Notes:** Opt-in. Region scope. Applies to new EBS volumes and applicable snapshot copies; does not retrofit existing volumes. See AWS-ENC-003. **Permissions:** ec2:GetEbsEncryptionByDefault. Confirm feature and scope applicability.

**References:** [AWS documentation — get-ebs-encryption-by-default](https://docs.aws.amazon.com/cli/latest/reference/ec2/get-ebs-encryption-by-default.html), [AWS documentation — encryption-by-default](https://docs.aws.amazon.com/ebs/latest/userguide/encryption-by-default.html)

## AWS-ENC-002 — EBS Default KMS Key Reference

Identify the regional default EBS encryption key.

```text
python Cloud/AWS/scripts/encryption-and-key-management.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-ENC-002
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws ec2 get-ebs-default-kms-key-id --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{KmsKeyId:KmsKeyId}'
```

**Notes:** Opt-in. Region scope. A key reference is not proof of key availability, rotation or access restrictions. No key material or follow-up calls to referenced keys. **Permissions:** ec2:GetEbsDefaultKmsKeyId. Confirm feature and scope applicability.

**References:** [AWS documentation — get-ebs-default-kms-key-id](https://docs.aws.amazon.com/cli/latest/reference/ec2/get-ebs-default-kms-key-id.html), [AWS documentation — encryption-by-default](https://docs.aws.amazon.com/ebs/latest/userguide/encryption-by-default.html)

## AWS-ENC-003 — EBS Volume Encryption Inventory

Review existing EBS volume encryption metadata.

```text
python Cloud/AWS/scripts/encryption-and-key-management.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-ENC-003
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws ec2 describe-volumes --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:Volumes[].{VolumeId:VolumeId,Encrypted:Encrypted,KmsKeyId:KmsKeyId,State:State},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. KmsKeyId can be absent on unencrypted volumes. No attachment details, tags or volume contents. Do not infer guest-level encryption. **Permissions:** ec2:DescribeVolumes. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-volumes](https://docs.aws.amazon.com/cli/latest/reference/ec2/describe-volumes.html), [AWS documentation — ebs-encryption](https://docs.aws.amazon.com/ebs/latest/userguide/ebs-encryption.html)

## AWS-ENC-004 — KMS Key Identifier Inventory

Inventory KMS key identifiers in the authorized account and region.

```text
python Cloud/AWS/scripts/encryption-and-key-management.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-ENC-004
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws kms list-keys --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:Keys[].{KeyId:KeyId,KeyArn:KeyArn},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Key IDs and ARNs only; no key material, policies, grants or lifecycle metadata. Includes applicable AWS-managed and customer-managed keys; see AWS-ENC-007. **Permissions:** kms:ListKeys. Confirm feature and scope applicability.

**References:** [AWS documentation — list-keys](https://docs.aws.amazon.com/cli/latest/reference/kms/list-keys.html)

## AWS-ENC-005 — RDS Instance Storage Encryption

Review reported storage encryption and KMS references for regional RDS instance metadata.

```text
python Cloud/AWS/scripts/encryption-and-key-management.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-ENC-005
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws rds describe-db-instances --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:DBInstances[].{DBInstanceArn:DBInstanceArn,Engine:Engine,DBClusterIdentifier:DBClusterIdentifier,StorageEncrypted:StorageEncrypted,KmsKeyId:KmsKeyId},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Cluster-backed engines may manage encryption at cluster scope; correlate with owner evidence. The API can also include compatible DocumentDB/Neptune instances; classify by engine and do not infer RDS applicability. No database connection. **Permissions:** rds:DescribeDbInstances. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-db-instances](https://docs.aws.amazon.com/cli/latest/reference/rds/describe-db-instances.html), [AWS documentation — Overview.Encryption](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Overview.Encryption.html)

## AWS-ENC-006 — S3 Default Encryption and Transport Requirements

Review encryption defaults and transport protection for named buckets.

```text
In the S3 console, verify the approved bucket owner and region, then review Properties > Default encryption, key type and bucket-key setting where relevant. In Permissions review existing sanitized transport-enforcement policy conditions. Record applicable algorithm and key ownership only.
```

**Notes:** Manual-only. Region scope. Default encryption is not proof of the algorithm for every existing object. Do not list objects, retrieve encryption headers or contact external key owners. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — UsingServerSideEncryption](https://docs.aws.amazon.com/AmazonS3/latest/userguide/UsingServerSideEncryption.html), [AWS documentation — security-best-practices](https://docs.aws.amazon.com/AmazonS3/latest/userguide/security-best-practices.html)

## AWS-ENC-007 — KMS Key Lifecycle and Rotation

Assess key state, origin, rotation and deletion protection.

```text
For approved keys from AWS-ENC-004, review read-only KMS key detail and rotation views or owner evidence: key manager, usage, spec, origin, state, rotation eligibility, configured period and pending deletion. Review external key store dependencies and rotation exceptions where applicable.
```

**Notes:** Manual-only. Region scope. Automatic rotation is not available for every key type; rotation does not re-encrypt old data. Do not rotate, disable, schedule deletion or export key material. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — rotate-keys](https://docs.aws.amazon.com/kms/latest/developerguide/rotate-keys.html), [AWS documentation — finding-keys](https://docs.aws.amazon.com/kms/latest/developerguide/finding-keys.html)

## AWS-ENC-008 — RDS Cluster Encryption and TLS Enforcement

Assess cluster-level encryption and database transport configuration.

```text
Review approved RDS/Aurora cluster Configuration, encryption and parameter-group evidence. Verify storage encryption/key references and engine-specific TLS enforcement settings; request existing client certificate verification evidence. Correlate with AWS-ENC-005.
```

**Notes:** Manual-only. Region scope. Parameter values and pending changes may differ from effective state. Do not connect to databases, retrieve credentials or perform TLS handshakes. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — Overview.Encryption](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Overview.Encryption.html), [AWS documentation — UsingWithRDS.SSL](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/UsingWithRDS.SSL.html)

## AWS-ENC-009 — Cryptographic Key Custody and Service Coverage

Review encryption coverage for remaining approved services.

```text
Request existing service configuration and key-owner evidence for relevant EFS, DynamoDB, messaging, load balancer and other managed services. Review at-rest and in-transit requirements, approved keys, certificate renewal and recovery dependencies.
```

**Notes:** Manual-only. Region scope. Separate service-managed from customer-managed key controls and document unsupported features. Key authorization is covered by AWS-ACL-005. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — overview](https://docs.aws.amazon.com/kms/latest/developerguide/overview.html), [AWS documentation — control-access](https://docs.aws.amazon.com/kms/latest/developerguide/control-access.html)
