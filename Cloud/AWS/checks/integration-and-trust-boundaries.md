# Integration and Trust Boundaries

[Domain script](../scripts/integration-and-trust-boundaries.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs. Regional metadata inventories are restricted to the approved account and region. Identifiers and security configuration are sensitive. Do not follow references or retrieve operational payloads.

## AWS-INT-001 — Account-Owned Resource Share Inventory

Review resource shares created by the approved account in the selected region.

```text
python Cloud/AWS/scripts/integration-and-trust-boundaries.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-INT-001
```

Native CLI alternative (see prerequisites above; verify returned scope where applicable):

```text
aws ram get-resource-shares --resource-owner SELF --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:resourceShares[].{ResourceShareArn:resourceShareArn,OwningAccountId:owningAccountId,AllowExternalPrincipals:allowExternalPrincipals,Status:status},NextToken:NextToken}'
```

**Notes:** Opt-in. Region scope. SELF excludes received shares. AllowExternalPrincipals indicates whether external sharing is permitted, not actual external recipients. No principal or resource expansion; global shares hosted in another region require separate authorization. **Permissions:** ram:GetResourceShares. Confirm feature and scope applicability.

**References:** [AWS documentation — get-resource-shares](https://docs.aws.amazon.com/cli/latest/reference/ram/get-resource-shares.html), [AWS documentation — working-with-sharing-view-rs](https://docs.aws.amazon.com/ram/latest/userguide/working-with-sharing-view-rs.html)

## AWS-INT-002 — Resource Share Recipients and Managed Permissions

Review actual resource-sharing boundaries.

```text
Inspect existing approved RAM share recipients, resource associations, invitation status and managed permission versions; separately review received shares and organization integration. Compare with ownership and purpose.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No invite acceptance, share changes or external account lookup. Allowed external principals do not prove an external recipient exists. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — working-with-sharing](https://docs.aws.amazon.com/ram/latest/userguide/working-with-sharing.html)

## AWS-INT-003 — Cross-Account Role Trust and External Delegation

Review role trust boundaries for external integrations.

```text
Use existing sanitized trust-policy evidence for approved integration roles. Compare allowed principals, conditions such as external ID where relevant, source account constraints, role permissions and ownership with intended trust. Correlate AWS-PRV-007.
```

**Notes:** Manual-only. Account / Region scope as applicable (separate approval for wider evidence). Do not assume roles, simulate access, retrieve credential material or reveal external ID values. Trust policy alone does not establish effective access. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — id_roles_common-scenarios_third-party](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_common-scenarios_third-party.html)

## AWS-INT-004 — Cross-Account and Cross-Region Network Trust

Review network connection ownership and routing boundaries.

```text
Review approved VPC peering, transit gateway attachments and shared VPC configurations from local metadata or owner evidence. Compare route propagation, attachment ownership, acceptance status and segmentation with documented trust.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No active reachability testing, connection acceptance or other-region/account requests. Correlate AWS-NET-007. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — what-is-vpc-peering](https://docs.aws.amazon.com/vpc/latest/peering/what-is-vpc-peering.html), [AWS documentation — what-is-transit-gateway](https://docs.aws.amazon.com/vpc/latest/tgw/what-is-transit-gateway.html)

## AWS-INT-005 — PrivateLink Provider and Consumer Authorization

Review interface endpoint service trust.

```text
Inspect approved endpoint service allowed principals, acceptance requirement, endpoint connection state, private DNS ownership and endpoint policies through existing configuration evidence.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No endpoint creation or acceptance, DNS resolution tests or service connections. Correlate AWS-NET-008. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — configure-endpoint-service](https://docs.aws.amazon.com/vpc/latest/privatelink/configure-endpoint-service.html)

## AWS-INT-006 — Messaging and Event Routing Trust

Review cross-service and external event delivery.

```text
Review selected EventBridge buses/rules, SNS topics and SQS queues for resource policy principals, source-account/source-ARN conditions, delivery destinations and encryption dependencies. Compare approved routes and administrative ownership.
```

**Notes:** Manual-only. Region scope (separate approval for wider evidence). No messages, event replay, subscription confirmation or test sends. Review only sanitized policy and configuration evidence. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — eb-event-bus-perms](https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-event-bus-perms.html), [AWS documentation — sns-access-policy-use-cases](https://docs.aws.amazon.com/sns/latest/dg/sns-access-policy-use-cases.html)

## AWS-INT-007 — Service-to-Service Confused Deputy Protection

Review integration role and resource-policy conditions.

```text
Inspect approved service integrations for constrained service principals, supported source ARN/account or organization conditions and least-privilege destination access. Compare with intended resource scope and documented service-specific support.
```

**Notes:** Manual-only. Account / Region scope as applicable (separate approval for wider evidence). Conditions vary by service; absence is not automatically a finding. Do not invoke integrations or alter policies. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — confused-deputy](https://docs.aws.amazon.com/IAM/latest/UserGuide/confused-deputy.html)

## AWS-INT-008 — External Workload Federation and Delivery Trust

Review CI/CD and third-party federation boundaries.

```text
Review existing OIDC/SAML provider and role trust evidence for approved workload integrations, including audience, subject restrictions, allowed repositories/environments, ownership and permission scope. Correlate AWS-APP and AWS-SUP.
```

**Notes:** Manual-only. Account / Region scope as applicable (separate approval for wider evidence). No tokens, federation calls, external issuer access or pipeline runs. Separate organization and external-provider evidence. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — id_roles_providers_create_oidc](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_providers_create_oidc.html)

## AWS-INT-009 — Integration Lifecycle and Trust Revocation Evidence

Review ongoing governance of integrations.

```text
Review existing inventory of integration owners, approval, scope, credential custody, expiration, monitoring, revocation procedures and decommissioned connections. Reconcile with approved local resource and role metadata.
```

**Notes:** Manual-only. Account / Region scope as applicable (separate approval for wider evidence). No revocation or test execution. Missing inventory is an evidence gap, not proof that no integration exists. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion. Confirm feature and scope applicability.

**References:** [AWS documentation — best-practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
