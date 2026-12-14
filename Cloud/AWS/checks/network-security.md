# Network Security

[Domain script](../scripts/network-security.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs. Account-global settings require approval for the entire account; regional inventories are restricted to the selected region. Resource identifiers and key references are sensitive architecture metadata. Do not follow referenced resources into other regions or accounts.

## AWS-NET-001 — VPC Ownership and Inventory

Identify account-owned VPCs and default VPCs in the selected region.

```text
python Cloud/AWS/scripts/network-security.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-NET-001
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws ec2 describe-vpcs --filters Name=owner-id,Values=123456789012 --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:Vpcs[].{VpcId:VpcId,OwnerId:OwnerId,State:State,IsDefault:IsDefault},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Default VPC status does not establish exposure. Shared VPCs owned by another account are excluded; their participant-side controls require separately scoped evidence. **Permissions:** ec2:DescribeVpcs. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-vpcs](https://docs.aws.amazon.com/cli/latest/reference/ec2/describe-vpcs.html)

## AWS-NET-002 — Subnet Address Assignment Configuration

Review automatic public IPv4 and IPv6 address assignment settings.

```text
python Cloud/AWS/scripts/network-security.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-NET-002
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws ec2 describe-subnets --filters Name=owner-id,Values=123456789012 --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:Subnets[].{SubnetId:SubnetId,OwnerId:OwnerId,VpcId:VpcId,MapPublicIpOnLaunch:MapPublicIpOnLaunch,AssignIpv6AddressOnCreation:AssignIpv6AddressOnCreation},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Address assignment settings do not establish routes, attached interfaces or public reachability. Shared subnets owned by other accounts are excluded. **Permissions:** ec2:DescribeSubnets. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-subnets](https://docs.aws.amazon.com/cli/latest/reference/ec2/describe-subnets.html)

## AWS-NET-003 — Security Group Inventory

Identify security groups owned by the account and their VPC associations.

```text
python Cloud/AWS/scripts/network-security.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-NET-003
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws ec2 describe-security-groups --filters Name=owner-id,Values=123456789012 --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:SecurityGroups[].{GroupId:GroupId,OwnerId:OwnerId,VpcId:VpcId,GroupName:GroupName},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Group names and VPC associations are metadata only; review actual rules and associations under AWS-NET-005. Rule bodies and tags are not emitted. **Permissions:** ec2:DescribeSecurityGroups. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-security-groups](https://docs.aws.amazon.com/cli/latest/reference/ec2/describe-security-groups.html)

## AWS-NET-004 — Network ACL Inventory

Identify account-owned network ACLs and default status.

```text
python Cloud/AWS/scripts/network-security.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-NET-004
```

Native CLI alternative (see prerequisites above; verify returned ownership and regional ARN scope where applicable):

```text
aws ec2 describe-network-acls --filters Name=owner-id,Values=123456789012 --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:NetworkAcls[].{NetworkAclId:NetworkAclId,OwnerId:OwnerId,VpcId:VpcId,IsDefault:IsDefault},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. Default status is not a rule assessment; ACL entries and subnet associations are reviewed separately. **Permissions:** ec2:DescribeNetworkAcls. Confirm feature and scope applicability.

**References:** [AWS documentation — describe-network-acls](https://docs.aws.amazon.com/cli/latest/reference/ec2/describe-network-acls.html)

## AWS-NET-005 — Security Group Rule and Association Review

Assess configured ingress and egress for approved workloads.

```text
In the VPC console, select approved security groups from AWS-NET-003. Review inbound and outbound rules, IPv4/IPv6 ranges, prefix lists, security group references and existing interface associations. Compare permitted traffic and exceptions with the approved service matrix. Record only relevant rule summaries.
```

**Notes:** Manual-only. Region scope. Groups are stateful and applicable rules across attached groups combine. Do not follow references into other accounts, run connectivity tests or enumerate unrelated interfaces. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — security-group-rules](https://docs.aws.amazon.com/vpc/latest/userguide/security-group-rules.html)

## AWS-NET-006 — Network ACL Rule and Subnet Association Review

Assess subnet-level stateless traffic restrictions.

```text
For selected ACLs from AWS-NET-004, review subnet associations, numbered inbound and outbound entries, allow/deny actions and required return traffic. Compare with the network baseline and document exceptions.
```

**Notes:** Manual-only. Region scope. ACLs are stateless and evaluate rules in order; an ACL alone does not determine reachability. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — vpc-network-acls](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-network-acls.html), [AWS documentation — nacl-rules](https://docs.aws.amazon.com/vpc/latest/userguide/nacl-rules.html)

## AWS-NET-007 — Routing and Public Exposure Evidence

Review network paths and intended public exposure.

```text
Use existing VPC route table, subnet association, internet/NAT gateway, load balancer and approved interface evidence. Review IPv4/IPv6 default routes and relevant public addresses together with AWS-NET-002 and AWS-NET-005. Include selected RDS PubliclyAccessible settings and endpoint exposure.
```

**Notes:** Manual-only. Region scope. No active reachability analysis, DNS probing or traffic generation. Public address or route metadata is not proof of an accessible service. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — VPC_Route_Tables](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Route_Tables.html), [AWS documentation — UsingWithRDS](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/UsingWithRDS.html)

## AWS-NET-008 — Private Endpoints and Endpoint Policy Coverage

Review private connectivity and endpoint restrictions.

```text
In approved VPC endpoint views review endpoint type, service, state, subnet or route-table associations, private DNS and supported endpoint policies. Compare authorized services and principals to the approved architecture.
```

**Notes:** Manual-only. Region scope. An endpoint policy is not a substitute for identity or resource policies; do not contact the endpoint or provider account. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — vpc-endpoints](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-endpoints.html), [AWS documentation — vpc-endpoints-access](https://docs.aws.amazon.com/vpc/latest/privatelink/vpc-endpoints-access.html)

## AWS-NET-009 — Network Segmentation and Perimeter Protection

Assess network boundary and egress governance.

```text
Review existing network diagrams and sanitized owner evidence for approved VPC segmentation, Network Firewall, load balancer listener restrictions, DNS controls and egress inspection. Correlate with route and security group evidence. Record exceptions and ownership.
```

**Notes:** Manual-only. Region scope. No live traffic tests or access to connected networks. Cross-account connectivity governance belongs to the integration domain. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — infrastructure-security](https://docs.aws.amazon.com/vpc/latest/userguide/infrastructure-security.html), [AWS documentation — what-is-aws-network-firewall](https://docs.aws.amazon.com/network-firewall/latest/developerguide/what-is-aws-network-firewall.html)
