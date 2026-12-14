# Supply Chain and Component Integrity

[Domain script](../scripts/supply-chain-and-component-integrity.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs. Regional metadata inventories are restricted to the approved account and region. Workload, registry and identity identifiers are sensitive. Do not follow references or retrieve workload payloads.

## AWS-SUP-001 — ECR Repository Integrity Configuration

Review private repository tag mutability and encryption metadata.

```text
python Cloud/AWS/scripts/supply-chain-and-component-integrity.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-SUP-001
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws ecr describe-repositories --registry-id 123456789012 --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:repositories[].{RepositoryArn:repositoryArn,RegistryId:registryId,ImageTagMutability:imageTagMutability,EncryptionType:encryptionConfiguration.encryptionType,ScanOnPush:imageScanningConfiguration.scanOnPush},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Explicitly bind registry to the approved account and validate ARNs. Mutability exclusions are not collected; review separately. Repository scanOnPush is not effective registry scanning coverage. No image metadata or content retrieval. **Permissions:** ecr:DescribeRepositories. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-repositories](https://docs.aws.amazon.com/cli/latest/reference/ecr/describe-repositories.html), [AWS documentation — image-tag-mutability](https://docs.aws.amazon.com/AmazonECR/latest/userguide/image-tag-mutability.html)

## AWS-SUP-002 — ECR Registry Scanning Configuration

Review registry scanning type and configured rule frequencies.

```text
python Cloud/AWS/scripts/supply-chain-and-component-integrity.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-SUP-002
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws ecr get-registry-scanning-configuration --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{RegistryId:registryId,ScanType:scanningConfiguration.scanType,ScanFrequencies:scanningConfiguration.rules[].scanFrequency}'
```

**Notes:** Opt-in. Region scope. Validate registry account ID. Filters are intentionally omitted; review applicability and current scan coverage manually. Enabled scanning is not evidence of completed scans or remediation. **Permissions:** ecr:GetRegistryScanningConfiguration. Confirm feature and scope applicability.

**References:** [AWS documentation — get-registry-scanning-configuration](https://docs.aws.amazon.com/cli/latest/reference/ecr/get-registry-scanning-configuration.html), [AWS documentation — image-scanning](https://docs.aws.amazon.com/AmazonECR/latest/userguide/image-scanning.html)

## AWS-SUP-003 — Approved AMI and Base Image Provenance

Review provenance and release approval of deployed base images.

```text
Review sanitized owner inventory of approved AMIs and container base images, publisher trust, version/digest pinning, build process, review and refresh cadence. Compare deployed identifiers against approved records.
```

**Notes:** Manual-only. Region scope. No image launch, image pull, package download or cross-account discovery. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — ec2-best-practices](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-best-practices.html), [AWS documentation — image-signing](https://docs.aws.amazon.com/AmazonECR/latest/userguide/image-signing.html)

## AWS-SUP-004 — Container Artifact Signing and Verification

Review artifact authenticity controls.

```text
Review existing ECR/AWS Signer signing configuration, trusted signer identity, signature verification policy at deployment, exceptions and existing verification records. Distinguish signature presence from enforcement.
```

**Notes:** Manual-only. Region scope. No signing, verification against live registries, image pull or private key retrieval. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — image-signing](https://docs.aws.amazon.com/AmazonECR/latest/userguide/image-signing.html)

## AWS-SUP-005 — Lambda Code Signing and Deployment Integrity

Review deployment-time code integrity controls.

```text
For approved ZIP-based functions, review existing code signing configuration, trusted signing profiles, warning/enforcement behavior and exceptions. For image-based functions, review separate container provenance and verification evidence.
```

**Notes:** Manual-only. Region scope. Code signing does not verify each invocation or existing code retroactively. No download of function packages or signing actions. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — configuration-codesigning](https://docs.aws.amazon.com/lambda/latest/dg/configuration-codesigning.html)

## AWS-SUP-006 — Registry Policy and Image Lifecycle

Review controlled publication and retention of artifacts.

```text
Review sanitized ECR repository/registry policy, tag mutability exclusions, replication boundaries and lifecycle policies; assess restrictions on image publication and deletion.
```

**Notes:** Manual-only. Region scope. No policy modifications, image listing, lifecycle previews or remote registry contact. Referenced external registries require separate approval. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — image-tag-mutability](https://docs.aws.amazon.com/AmazonECR/latest/userguide/image-tag-mutability.html), [AWS documentation — LifecyclePolicies](https://docs.aws.amazon.com/AmazonECR/latest/userguide/LifecyclePolicies.html)

## AWS-SUP-007 — Vulnerability Scan Coverage and Remediation Evidence

Review existing image and component assessment coverage.

```text
Review sanitized scan coverage, rule filters, assessment timestamps, severity summaries and remediation exceptions for approved repositories and workloads. Correlate AWS-SUP-002 with existing Inspector/ECR evidence.
```

**Notes:** Manual-only. Region scope. Do not start scans or retrieve full findings or image content. A clean result does not establish coverage. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — image-scanning](https://docs.aws.amazon.com/AmazonECR/latest/userguide/image-scanning.html)

## AWS-SUP-008 — Deployment Pipeline and Infrastructure as Code Integrity

Review pipeline trust and deployment approval.

```text
Review existing pipeline identity and permissions, protected source references, dependency integrity, approval gates, IaC review and drift governance. Confirm production deployment scope and separation of duties.
```

**Notes:** Manual-only. Region scope. No source repository access, pipeline execution, drift detection or template dumps; do not collect build secrets. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — security](https://docs.aws.amazon.com/codepipeline/latest/userguide/security.html), [AWS documentation — best-practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)

## AWS-SUP-009 — Dependency and Component Lifecycle Governance

Review third-party dependency and component release governance.

```text
Review approved component inventory, SBOM availability, provenance, update and vulnerability handling, exception expiry and reproducible release evidence. Correlate with AWS-PAT.
```

**Notes:** Manual-only. Region scope. Use existing sanitized evidence; no package download, build execution or vulnerability scan. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — image-scanning](https://docs.aws.amazon.com/AmazonECR/latest/userguide/image-scanning.html), [AWS documentation — ec2-best-practices](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-best-practices.html)
