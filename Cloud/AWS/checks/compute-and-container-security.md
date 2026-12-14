# Compute and Container Security

[Domain script](../scripts/compute-and-container-security.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs. Regional metadata inventories are restricted to the approved account and region. Workload, registry and identity identifiers are sensitive. Do not follow references or retrieve workload payloads.

## AWS-SVC-001 — EC2 Account-Level Instance Metadata Defaults

Review regional IMDS defaults and launch-time enforcement.

```text
python Cloud/AWS/scripts/compute-and-container-security.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-SVC-001
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws ec2 get-instance-metadata-defaults --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query 'AccountLevel.{HttpTokens:HttpTokens,HttpPutResponseHopLimit:HttpPutResponseHopLimit,HttpEndpoint:HttpEndpoint,InstanceMetadataTags:InstanceMetadataTags,ManagedBy:ManagedBy,HttpTokensEnforced:HttpTokensEnforced}'
```

**Notes:** Opt-in. Region scope. Defaults may be unset or overridden; launch enforcement and declarative policies are separate. Null or no-preference values require interpretation. Never query the metadata endpoint. Correlate with AWS-SVC-002. **Permissions:** ec2:GetInstanceMetadataDefaults. Confirm feature and scope applicability.

**References:** [AWS documentation — get-instance-metadata-defaults](https://docs.aws.amazon.com/cli/latest/reference/ec2/get-instance-metadata-defaults.html), [AWS documentation — configuring-instance-metadata-options](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/configuring-instance-metadata-options.html)

## AWS-SVC-002 — EC2 Instance Metadata Configuration

Review reported metadata settings of existing EC2 instances.

```text
python Cloud/AWS/scripts/compute-and-container-security.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-SVC-002
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws ec2 describe-instances --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:Reservations[].{ReservationId:ReservationId,OwnerId:OwnerId,Instances:Instances[].{InstanceId:InstanceId,State:State.Name,HttpTokens:MetadataOptions.HttpTokens,HttpEndpoint:MetadataOptions.HttpEndpoint,HttpPutResponseHopLimit:MetadataOptions.HttpPutResponseHopLimit,InstanceMetadataTags:MetadataOptions.InstanceMetadataTags,MetadataState:MetadataOptions.State}},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Pagination counts reservations, not instances; validate reservation ownership and unique instance IDs. Pending changes are not effective settings. Recently terminated instances may appear. No IMDS endpoint requests or guest access. Null settings are not evidence of enforcement. **Permissions:** ec2:DescribeInstances. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-instances](https://docs.aws.amazon.com/cli/latest/reference/ec2/describe-instances.html), [AWS documentation — configuring-IMDS-existing-instances](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/configuring-IMDS-existing-instances.html)

## AWS-SVC-003 — EKS Cluster Inventory

Identify Amazon EKS clusters in the authorized account and region.

```text
python Cloud/AWS/scripts/compute-and-container-security.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-SVC-003
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws eks list-clusters --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:clusters[].{ClusterName:@},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Returns names, not ARNs; rely on verified account and region context. Do not request connected external clusters using include=all. Inventory does not establish access control or cluster health. **Permissions:** eks:ListClusters. Confirm feature and scope applicability.

**References:** [AWS documentation — list-clusters](https://docs.aws.amazon.com/cli/latest/reference/eks/list-clusters.html)

## AWS-SVC-004 — ECS Cluster Inventory

Identify ECS clusters in the authorized account and region.

```text
python Cloud/AWS/scripts/compute-and-container-security.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-SVC-004
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws ecs list-clusters --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:clusterArns[].{ClusterArn:@},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Validate regional account-scoped cluster ARNs. No task definitions, environment variables, task execution or cluster contact. Inventory is not evidence of secure runtime configuration. **Permissions:** ecs:ListClusters. Confirm feature and scope applicability.

**References:** [AWS documentation — list-clusters](https://docs.aws.amazon.com/cli/latest/reference/ecs/list-clusters.html)

## AWS-SVC-005 — EKS API Endpoint and Cluster Access

Review EKS control-plane access restrictions.

```text
For selected clusters, review EKS Networking and Access configuration in the console or existing owner evidence. Compare public/private endpoint settings, public CIDR allowlists, authentication mode, access entries and existing Kubernetes authorization evidence.
```

**Notes:** Manual-only. Region scope. IAM access entries and Kubernetes RBAC may both contribute. Do not generate kubeconfig, query Kubernetes or test endpoint reachability. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — cluster-access-management](https://docs.aws.amazon.com/eks/latest/best-practices/cluster-access-management.html), [AWS documentation — identity-and-access-management](https://docs.aws.amazon.com/eks/latest/best-practices/identity-and-access-management.html)

## AWS-SVC-006 — EKS Node and Pod Isolation

Review isolation between workloads and node infrastructure.

```text
Review sanitized node group and workload security configuration: network policies and enforcement, namespace boundaries, pod security standards, privileged workload exceptions and host namespace/mount restrictions.
```

**Notes:** Manual-only. Region scope. Use existing manifests with secret values removed; no kubectl, workload execution or admission tests. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — security](https://docs.aws.amazon.com/eks/latest/best-practices/security.html)

## AWS-SVC-007 — ECS Task and Container Isolation

Review container runtime hardening.

```text
Review existing ECS task-definition security metadata for selected workloads: privileged mode, user, capabilities, read-only root filesystem, host namespace/volume access, launch type and ECS Exec authorization.
```

**Notes:** Manual-only. Region scope. Do not retrieve full task definitions, environment variables or secrets; request a sanitized field-level summary. Fargate and EC2 controls differ. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — security-tasks-containers](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/security-tasks-containers.html)

## AWS-SVC-008 — EC2 Launch Template and Host Hardening

Review approved launch configuration and host protections.

```text
Review existing launch template security settings and actual fleet configuration, including approved AMIs, metadata options, encrypted disks, instance access and host protection. Correlate with AWS-ENC and Windows/Linux reviews.
```

**Notes:** Manual-only. Region scope. Do not retrieve user data, start instances or invoke guest commands. Template defaults may differ from deployed instances. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — ec2-launch-templates](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-launch-templates.html), [AWS documentation — ec2-best-practices](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-best-practices.html)

## AWS-SVC-009 — Compute Workload Administrative Access

Review administrative access to compute services.

```text
Review existing evidence of authorized SSH/RDP, Session Manager and ECS Exec access, approval, logging and emergency access restrictions. Confirm administrative ingress is justified and correlated with AWS-NET.
```

**Notes:** Manual-only. Region scope. No interactive sessions, connection attempts, command execution or retrieval of session contents. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — ec2-best-practices](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-best-practices.html), [AWS documentation — security-tasks-containers](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/security-tasks-containers.html)
