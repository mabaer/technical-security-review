# Identity and Privilege Management

[Domain script](../scripts/privilege-management.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

This domain has only opt-in automation; explicitly select approved check IDs.

## AWS-PRV-001 — IAM User Inventory

Inventory IAM user identity metadata and password use timestamps.

```text
python Cloud/AWS/scripts/privilege-management.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-PRV-001
```

Native CLI alternative (see prerequisites above):

```text
aws iam list-users --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:Users[].{Arn:Arn,UserName:UserName,CreateDate:CreateDate,PasswordLastUsed:PasswordLastUsed},NextToken:NextToken}'
```

**Notes:** Opt-in. Account scope. PasswordLastUsed may be null for several reasons and is not proof of inactivity or no password. No access key or MFA serial inventories. **Permissions:** iam:ListUsers. Confirm feature and scope applicability.

**References:** [AWS documentation — list-users](https://docs.aws.amazon.com/cli/latest/reference/iam/list-users.html)

## AWS-PRV-002 — IAM Role Inventory

Inventory role identity and maximum session duration metadata.

```text
python Cloud/AWS/scripts/privilege-management.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-PRV-002
```

Native CLI alternative (see prerequisites above):

```text
aws iam list-roles --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:Roles[].{Arn:Arn,RoleName:RoleName,CreateDate:CreateDate,MaxSessionDuration:MaxSessionDuration},NextToken:NextToken}'
```

**Notes:** Opt-in. Account scope. ListRoles does not return permissions boundaries or last-used attributes; trust documents returned by the service are not emitted. Maximum duration is not effective session duration. **Permissions:** iam:ListRoles. Confirm feature and scope applicability.

**References:** [AWS documentation — list-roles](https://docs.aws.amazon.com/cli/latest/reference/iam/list-roles.html)

## AWS-PRV-003 — IAM Group Inventory

Inventory IAM groups without enumerating group membership.

```text
python Cloud/AWS/scripts/privilege-management.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-PRV-003
```

Native CLI alternative (see prerequisites above):

```text
aws iam list-groups --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:Groups[].{Arn:Arn,GroupName:GroupName,CreateDate:CreateDate},NextToken:NextToken}'
```

**Notes:** Opt-in. Account scope. Group names expose architecture; this is not membership or effective privilege evidence. **Permissions:** iam:ListGroups. Confirm feature and scope applicability.

**References:** [AWS documentation — list-groups](https://docs.aws.amazon.com/cli/latest/reference/iam/list-groups.html)

## AWS-PRV-004 — Customer-Managed IAM Policy Inventory

Inventory metadata for customer-managed policies in the approved account.

```text
python Cloud/AWS/scripts/privilege-management.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-PRV-004
```

Native CLI alternative (see prerequisites above):

```text
aws iam list-policies --scope Local --page-size 100 --max-items 100 --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query '{Rows:Policies[].{Arn:Arn,PolicyName:PolicyName,DefaultVersionId:DefaultVersionId,AttachmentCount:AttachmentCount,PermissionsBoundaryUsageCount:PermissionsBoundaryUsageCount,UpdateDate:UpdateDate},NextToken:NextToken}'
```

**Notes:** Opt-in. Account scope. AttachmentCount does not describe privileges or all effective assignments. Excludes AWS-managed policies and inline policy content. **Permissions:** iam:ListPolicies. Confirm feature and scope applicability.

**References:** [AWS documentation — list-policies](https://docs.aws.amazon.com/cli/latest/reference/iam/list-policies.html)

## AWS-PRV-005 — Privileged Policy Assignments and Administrative Access

Identify approved high-impact permission assignments and delegation paths.

```text
Using IAM read-only views or existing owner evidence, review direct and group-based attached/inline policies for selected administrative principals. Compare current default policy versions and relevant conditions with approved tasks; include permission-management and role-passing authority. Do not export unrestricted authorization detail or execute any permission tests.
```

**Notes:** Manual-only. Account scope. Policy names alone are not evidence of permissions. Restrict review to approved identities. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — access_policies](https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies.html), [AWS documentation — best-practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)

## AWS-PRV-006 — Permissions Boundary and Session Policy Restrictions

Review maximum permissions and session restrictions for approved principals.

```text
Review named IAM user/role summary and permissions boundary in the authorized account; correlate with existing session-policy evidence and applicable organization controls. Record policy references and relevant limitations. Do not request a new role session or simulate policies.
```

**Notes:** Manual-only. Account scope. ListUsers and ListRoles omit boundary information. A boundary is not itself a grant; resource policies and session principals can alter evaluation. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — access_policies_boundaries](https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies_boundaries.html), [AWS documentation — reference_policies_evaluation-logic](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_evaluation-logic.html)

## AWS-PRV-007 — Role Trust and Delegation Restrictions

Review who is permitted to assume selected privileged roles.

```text
Inspect existing sanitized role trust evidence for approved roles. Review trusted principals, applicable conditions, third-party and service trust restrictions, and role administration ownership. Keep external identifiers minimized. Do not assume roles or contact other accounts.
```

**Notes:** Manual-only. Account scope. Trust policy permits assumption under conditions; it does not establish successful assumption or resulting access. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — id_roles](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles.html), [AWS documentation — reference_policies_elements_principal](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_elements_principal.html)

## AWS-PRV-008 — Human Identity Federation and MFA Coverage

Assess human access patterns and enforcement of MFA.

```text
Request existing identity-provider and IAM owner evidence for approved human identities: federation, MFA enforcement, emergency exceptions, session duration and periodic access review. For IAM users, inspect sanitized credential status metadata only. Do not generate credential reports, download keys or perform login attempts.
```

**Notes:** Manual-only. Account scope. MFA registration is not equivalent to enforcement. The collector does not enumerate MFA devices or credentials. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — best-practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html), [AWS documentation — permissionsetsconcept](https://docs.aws.amazon.com/singlesignon/latest/userguide/permissionsetsconcept.html)

## AWS-PRV-009 — IAM User and Workload Credential Lifecycle

Assess lifecycle controls for approved IAM identities.

```text
Review existing owner evidence for IAM user and workload identity purpose, ownership, last-use/rotation summaries, long-lived credential exceptions and offboarding. Correlate with AWS-PRV-001 through AWS-PRV-004. Do not create credential reports, deactivate keys or generate new access-analysis jobs.
```

**Notes:** Manual-only. Account scope. Historical last-use information may be incomplete; do not collect access key IDs, secrets or session tokens. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — best-practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)

## AWS-PRV-010 — Assigned Versus Effective Permissions

Correlate the policy types affecting selected principal and resource contexts.

```text
For an approved principal/resource scenario, use existing sanitized evidence of identity and resource policies, explicit denies, boundaries, session policies, applicable SCPs/RCPs and request conditions. Record gaps and evaluation limitations. Do not invoke policy simulation, assume identities or issue access test requests.
```

**Notes:** Manual-only. Account scope. No policy inventory or isolated policy document proves effective access. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — reference_policies_evaluation-logic](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_evaluation-logic.html), [AWS documentation — orgs_manage_policies_scps](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_scps.html), [AWS documentation — orgs_manage_policies_rcps](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_rcps.html)
