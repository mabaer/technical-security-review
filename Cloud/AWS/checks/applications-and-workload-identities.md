# Applications and Workload Identities

[Domain script](../scripts/applications-and-workload-identities.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs. Regional metadata inventories are restricted to the approved account and region. Workload, registry and identity identifiers are sensitive. Do not follow references or retrieve workload payloads.

## AWS-APP-001 — EC2 Instance Profile Associations

Review regional instance-profile association metadata.

```text
python Cloud/AWS/scripts/applications-and-workload-identities.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-APP-001
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws ec2 describe-iam-instance-profile-associations --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:IamInstanceProfileAssociations[].{AssociationId:AssociationId,InstanceId:InstanceId,ProfileArn:IamInstanceProfile.Arn,State:State},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Validate IAM profile account and partition. Transitional associations may not be effective. A profile association does not establish role permissions. Do not query IMDS, assume roles or follow profile references. **Permissions:** ec2:DescribeIamInstanceProfileAssociations. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-iam-instance-profile-associations](https://docs.aws.amazon.com/cli/latest/reference/ec2/describe-iam-instance-profile-associations.html)

## AWS-APP-002 — EC2 Instance Role Permissions

Review approved instance profile roles and their authorization.

```text
Using existing IAM and EC2 configuration evidence, map selected associated profiles to roles; assess trust, permissions, boundaries and separation between workloads. Correlate with AWS-PRV and AWS-APP-001.
```

**Notes:** Manual-only. Region scope. No role assumption, credential retrieval or live permissions simulation. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — ec2-best-practices](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-best-practices.html), [AWS documentation — id_roles](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles.html)

## AWS-APP-003 — EKS Pod Identity and IRSA Trust

Review workload-specific identity bindings.

```text
Review existing sanitized EKS Pod Identity associations or IAM roles for service accounts (IRSA), including cluster, namespace, service account, role trust conditions and access boundaries. Review node role fallback exposure.
```

**Notes:** Manual-only. Region scope. Do not fetch service account tokens, assume roles or contact cluster endpoints. Referenced accounts require separate approval. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — pod-identities](https://docs.aws.amazon.com/eks/latest/userguide/pod-identities.html), [AWS documentation — identity-and-access-management](https://docs.aws.amazon.com/eks/latest/best-practices/identity-and-access-management.html)

## AWS-APP-004 — ECS Task and Execution Roles

Review distinction between task and execution permissions.

```text
Use sanitized task definition metadata to compare task role and execution role, service role trust, repository access, logging permissions and secrets retrieval authority. Assess separation and least privilege.
```

**Notes:** Manual-only. Region scope. Do not export full task definitions or retrieve secret values; no role assumption. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — security-iam-roles](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/security-iam-roles.html)

## AWS-APP-005 — Lambda Execution Role and Resource Policy

Review function-level authorization.

```text
For approved functions, review execution role, resource-based invocation permissions and relevant trust conditions using existing sanitized owner evidence. Correlate with API and event source access.
```

**Notes:** Manual-only. Region scope. No GetFunction code location, full configuration, environment variables, invocation or policy simulation. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — lambda-permissions](https://docs.aws.amazon.com/lambda/latest/dg/lambda-permissions.html)

## AWS-APP-006 — Lambda Function URL and API Authorization

Review access configuration of function URLs and API integrations.

```text
Review existing function URL authentication type, resource policy, API Gateway authorization mode, resource policy and approved public access exceptions. Compare configured exposure with architecture evidence.
```

**Notes:** Manual-only. Region scope. No invocation, HTTP test, API key retrieval or request/response inspection. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — urls-auth](https://docs.aws.amazon.com/lambda/latest/dg/urls-auth.html), [AWS documentation — apigateway-control-access-to-api](https://docs.aws.amazon.com/apigateway/latest/developerguide/apigateway-control-access-to-api.html)

## AWS-APP-007 — Application Secret References and Rotation

Review secret custody and runtime access.

```text
Review sanitized evidence of Secrets Manager or Parameter Store references, access policies, rotation ownership and failure monitoring; confirm applications avoid plaintext credentials in deployment configuration.
```

**Notes:** Manual-only. Region scope. Do not retrieve secret values, parameter values, environment variables or rotation payloads. Encryption/key governance belongs to AWS-ENC. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — best-practices](https://docs.aws.amazon.com/secretsmanager/latest/userguide/best-practices.html)

## AWS-APP-008 — Workload Federation and Deployment Identity

Review external workload federation and deployment identities.

```text
Review approved IAM OIDC federation configuration and role trust for deployment workloads, with issuer, audience and subject restrictions, identity lifecycle and account boundaries.
```

**Notes:** Manual-only. Region scope. No token requests, federation exchanges, external connections or role assumption. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — id_roles_providers_create_oidc](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_providers_create_oidc.html)

## AWS-APP-009 — Application Workload Identity Lifecycle

Review lifecycle of workload roles and service identities.

```text
Review owner records for creation, assignment, periodic review, inactive role retirement and exception handling for EC2, ECS, EKS, Lambda and other approved services. Compare current bindings to intended workload ownership.
```

**Notes:** Manual-only. Region scope. No deletion, privilege changes or bulk identity resolution. Effective access requires full policy context. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — best-practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
