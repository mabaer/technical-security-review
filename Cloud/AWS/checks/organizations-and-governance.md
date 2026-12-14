# Organizations and Governance

**Scope and prerequisites:** AWS commercial partition. Use existing sanitized owner evidence or read-only console views in an explicitly authorized account and, for organization checks, separately approved organization scope. Verify account and principal with AWS-SYS-001 before correlating local evidence; use independently verified owner scope for higher-level evidence. No cross-account connections, role assumption, privilege expansion, modifications or active tests. Do not disclose credentials, personal contact details, arbitrary customer content or full sensitive policies. Record UTC, repository revision, approved scope, collection status and limitations. Empty, inaccessible or unsupported evidence is not a security verdict.

## AWS-GOV-001 — Organization Hierarchy and Account Placement

Review the authorized account’s intended placement and inherited governance.

```text
Review an existing sanitized hierarchy record for the approved account, parent OU, organization root and account purpose. Confirm management/member account designation and governance ownership. Record only relevant ancestors and approved scope.
```

**Notes:** Manual-only. Organization scope. Organization scope; separate authorization. No automatic account or OU discovery. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — orgs_introduction](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_introduction.html)

## AWS-GOV-002 — Service Control Policy Coverage

Review applicable service control policies along the approved account hierarchy.

```text
Obtain authorized owner evidence of effective SCP attachments at the root, OU ancestors and selected member account. Review policy scope, conditions, explicit denies, allow-list coverage and documented exceptions. Do not attach, detach, edit or test policies.
```

**Notes:** Manual-only. Organization scope. SCPs limit maximum permissions, do not grant them, and do not restrict the management account. Service-linked role exceptions apply. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — orgs_manage_policies_scps](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_scps.html)

## AWS-GOV-003 — Resource Control Policy Coverage

Review resource-centric organization guardrails.

```text
Review existing RCP attachments and relevant resource/service applicability for the authorized account. Compare intended cross-account and external principal restrictions with the applicable policy conditions. Record unsupported services and exceptions; do not test resource access.
```

**Notes:** Manual-only. Organization scope. RCP applicability is service-specific; management-account resources and other documented exceptions are excluded. RCPs are not grants. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — orgs_manage_policies_rcps](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_rcps.html)

## AWS-GOV-004 — Management Account and Delegated Administration

Review separation of organizational administrative functions.

```text
Review approved management account workload restrictions, delegated administrator assignments, admin role governance, emergency access and monitoring responsibilities. Do not enumerate delegated accounts or enter other account consoles without separate authorization.
```

**Notes:** Manual-only. Organization scope. Management account exceptions require special handling; delegation does not itself prove least privilege. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — orgs_introduction](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_introduction.html), [AWS documentation — org-management](https://docs.aws.amazon.com/prescriptive-guidance/latest/security-reference-architecture/org-management.html)

## AWS-GOV-005 — Trusted Service Access and Organization Integrations

Review enabled organization service integrations and their purpose.

```text
Request existing owner evidence of trusted access, delegated administration, authorized service purposes, scope and offboarding process. Compare approved services with the organization security architecture. Do not enable/disable trusted access or contact integrated services.
```

**Notes:** Manual-only. Organization scope. Trusted access may enable service-managed roles and organization-level access; service-specific behavior varies. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — orgs_integrate_services](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_integrate_services.html)

## AWS-GOV-006 — Centralized Root Access Governance

Review centralized member-account root credential management.

```text
Inspect existing owner evidence for enabled centralized root capabilities, member credential removal coverage, approved root-task delegation and emergency procedures. Correlate with AWS-CFG-001 for the selected account. Record only coverage and exceptions.
```

**Notes:** Manual-only. Organization scope. Centralized root sessions and credential removal are distinct capabilities. Do not use AssumeRoot or access member root credentials. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — id_root-enable-root-access](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_root-enable-root-access.html), [AWS documentation — id_root-user-privileged-task](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_root-user-privileged-task.html)

## AWS-GOV-007 — IAM Identity Center Permission Sets and Assignments

Review governance of account access delivered by IAM Identity Center.

```text
Obtain existing sanitized evidence for permission sets, relevant group/user assignments to the approved account, session durations, delegated management and provisioning status. Review high-impact permission sets, lifecycle and exceptions. Do not list external directory users or provision assignments.
```

**Notes:** Manual-only. Organization scope. Organization or separately scoped Identity Center instance and home region; no automatic connection. Permission sets and provisioning state differ from active sessions. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — permissionsetsconcept](https://docs.aws.amazon.com/singlesignon/latest/userguide/permissionsetsconcept.html), [AWS documentation — identity-center-and-iam-roles](https://docs.aws.amazon.com/singlesignon/latest/userguide/identity-center-and-iam-roles.html)

## AWS-GOV-008 — Landing Zone and Control Tower Guardrails

Review landing-zone controls and drift evidence if applicable.

```text
Review approved landing-zone version, enrolled account/OU status, applicable controls, existing drift or failure evidence and exemptions. Record coverage and last review. Do not enroll accounts, reset a landing zone or trigger drift checks.
```

**Notes:** Manual-only. Organization scope. Preventive, detective and proactive controls differ. Existing drift status is not comprehensive assurance. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — what-is-control-tower](https://docs.aws.amazon.com/controltower/latest/userguide/what-is-control-tower.html), [AWS documentation — services-that-can-integrate-CTower](https://docs.aws.amazon.com/organizations/latest/userguide/services-that-can-integrate-CTower.html)

## AWS-GOV-009 — Region Restriction and Governance Exceptions

Review region restrictions and exception ownership.

```text
Review owner evidence of approved region list, applicable region-deny policies, global-service exceptions and exception expiry. Compare to AWS-SYS-002; do not change enabled regions or attempt requests in denied regions.
```

**Notes:** Manual-only. Organization scope. Account region opt-in status is not the same as authorization to use services in that region. Global services may require documented policy exceptions. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — manage-acct-regions](https://docs.aws.amazon.com/accounts/latest/reference/manage-acct-regions.html), [AWS documentation — orgs_manage_policies_scps](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_scps.html)
