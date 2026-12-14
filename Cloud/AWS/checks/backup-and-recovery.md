# Backup and Recovery

[Domain script](../scripts/backup-and-recovery.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs. Regional metadata inventories are restricted to the approved account and region. Identifiers and security configuration are sensitive. Do not follow references or retrieve operational payloads.

## AWS-BAK-001 — Backup Vault Protection Metadata

Review vault metadata, lock and retention settings in the approved account and region.

```text
python Cloud/AWS/scripts/backup-and-recovery.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-BAK-001
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws backup list-backup-vaults --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:BackupVaultList[].{BackupVaultArn:BackupVaultArn,VaultType:VaultType,VaultState:VaultState,Locked:Locked,LockDate:LockDate,MinRetentionDays:MinRetentionDays,MaxRetentionDays:MaxRetentionDays,NumberOfRecoveryPoints:NumberOfRecoveryPoints,EncryptionKeyArn:EncryptionKeyArn},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Optional lock, encryption and retention fields may be absent; do not infer a secure or insecure state from null. Reject any returned vault outside the account/region rather than follow shared vaults. Locked does not alone establish compliance-mode immutability; review lock date and mode under AWS-BAK-005. Recovery point count is not recoverability. **Permissions:** backup:ListBackupVaults. Confirm feature and scope applicability.

**References:** [AWS documentation — list-backup-vaults](https://docs.aws.amazon.com/cli/latest/reference/backup/list-backup-vaults.html), [AWS documentation — vault-lock](https://docs.aws.amazon.com/aws-backup/latest/devguide/vault-lock.html)

## AWS-BAK-002 — Active Backup Plan Inventory

Review active backup plan metadata and last execution timestamp.

```text
python Cloud/AWS/scripts/backup-and-recovery.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-BAK-002
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws backup list-backup-plans --no-include-deleted --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:BackupPlansList[].{BackupPlanArn:BackupPlanArn,BackupPlanId:BackupPlanId,VersionId:VersionId,LastExecutionDate:LastExecutionDate},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Deleted plans excluded. LastExecutionDate may be null; execution is not successful completion or complete resource assignment. Review AWS-BAK-003 and AWS-BAK-004. **Permissions:** backup:ListBackupPlans. Confirm feature and scope applicability.

**References:** [AWS documentation — list-backup-plans](https://docs.aws.amazon.com/cli/latest/reference/backup/list-backup-plans.html)

## AWS-BAK-003 — Backup Plan Rules and Resource Coverage

Review backup schedule and assignment coverage.

```text
Inspect approved backup plan rules, selections, tag conditions, exclusions, backup windows, retention and copy rules. Compare resolved assignment coverage with the existing asset inventory and RPO.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No backup plan changes, backup starts or cross-account lookup. Organization policies require separately authorized evidence. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — about-backup-plans](https://docs.aws.amazon.com/aws-backup/latest/devguide/about-backup-plans.html)

## AWS-BAK-004 — Backup Job and Recovery Point Freshness

Review successful backup and recovery point evidence.

```text
Use existing sanitized backup job and recovery point summaries for approved resources. Compare completion state, most recent usable point, failures and lifecycle status with RPO and retention.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No full recovery point catalog export, backup execution or restore. A successful job is not proof of usable recovery. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — monitoring](https://docs.aws.amazon.com/aws-backup/latest/devguide/monitoring.html)

## AWS-BAK-005 — Vault Lock and Administrative Separation

Review immutable backup protection.

```text
Inspect approved vault lock mode, effective lock date, minimum and maximum retention, vault access policy and administrative deletion rights. Review separation of backup and workload roles, and logically air-gapped vault or restore access settings where applicable.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). Governance and compliance modes differ; confirm whether grace period has expired. Do not lock or unlock a vault, share a vault or alter retention. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — vault-lock](https://docs.aws.amazon.com/aws-backup/latest/devguide/vault-lock.html), [AWS documentation — logicallyairgappedvault](https://docs.aws.amazon.com/aws-backup/latest/devguide/logicallyairgappedvault.html)

## AWS-BAK-006 — Backup Encryption and Key Recovery Dependencies

Review encryption and recovery authority.

```text
Review existing vault and recovery-point encryption evidence, source-service encryption behavior, key policies, deletion protection and approved recovery key access. Compare with AWS-ENC checks.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No KMS decryption, key material, recovery point payloads or key changes. Vault key alone does not establish encryption for every resource type. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — encryption](https://docs.aws.amazon.com/aws-backup/latest/devguide/encryption.html)

## AWS-BAK-007 — Cross-Account and Cross-Region Backup Isolation

Review independent backup copies and trust boundaries.

```text
Request existing sanitized copy policy and destination evidence showing approved accounts/regions, vault policy, key dependencies, copy status and retention. Review ability of source administrators to affect destination backups.
```

**Notes:** Manual-only. Organization / cross-account / cross-region scope (separate approval required). Separate authorization for external destinations; no follow-up calls, copies or role assumption. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — create-cross-account-backup](https://docs.aws.amazon.com/aws-backup/latest/devguide/create-cross-account-backup.html), [AWS documentation — cross-region-backup](https://docs.aws.amazon.com/aws-backup/latest/devguide/cross-region-backup.html)

## AWS-BAK-008 — Service-Native Recovery and Dependency Coverage

Review recovery outside AWS Backup.

```text
Compare RDS automated backups, EBS snapshots, S3 versioning/replication and other approved service-native protection with the recovery plan. Review dependent IAM, networking, DNS, secrets and deployment definitions through existing evidence.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). Replication and redundancy are not substitutes for independent backups. Do not retrieve snapshots, objects or secret values. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — whatisbackup](https://docs.aws.amazon.com/aws-backup/latest/devguide/whatisbackup.html)

## AWS-BAK-009 — Restore Testing and Recovery Readiness

Review existing recovery exercise evidence.

```text
Inspect sanitized restore-test summaries, recovery duration, integrity validation, application dependency checks, isolated recovery environment and corrective action tracking. Compare achieved RTO/RPO to requirements.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No restore, restore-test plan execution or workload startup. A backup count does not prove recoverability. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — restore-testing](https://docs.aws.amazon.com/aws-backup/latest/devguide/restore-testing.html)
