# Privilege Management

**Scope and prerequisites:** Microsoft commercial cloud; one explicitly approved Sentinel Log Analytics workspace, identified by tenant GUID, subscription GUID and full ARM resource ID. Use existing sanitized owner evidence or authorized read-only portal views filtered to that workspace. Tenant-wide, inherited, cross-workspace or external scope requires separate approval; stop if the view cannot be safely scoped. Do not connect additional sessions, expand privileges, activate roles, resolve principals, edit, save, execute queries or playbooks, retrieve credentials or customer data. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. Empty results, denied access, unsupported metadata and missing licenses are not evidence of security. See [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles).

## SENTINEL-PRV-001 — Workspace Azure RBAC Assignments

Review Azure RBAC assignments relevant to the selected workspace.

```text
Request an existing sanitized workspace IAM role-assignment inventory. Separate direct assignments from inherited assignments; record role, principal category, assignment scope category and review status. Use approved workspace Access control (IAM) read-only views only if their full returned scope is authorized.
```

**Notes:** Manual-only. Workspace scope. Listing at a workspace can return parent-scope assignments. No automated enumeration or principal resolution; higher-scope review requires separate authorization. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles), [Microsoft Learn — role-assignments-list-rest](https://learn.microsoft.com/en-us/azure/role-based-access-control/role-assignments-list-rest)

## SENTINEL-PRV-002 — Sentinel Built-in Role Separation

Review separation of monitoring, incident response and engineering duties.

```text
Compare the approved role matrix and sanitized assignments to the Sentinel Reader, Responder and Contributor permission descriptions. Record where analyst, engineer and administrative responsibilities overlap without justification.
```

**Notes:** Manual-only. Workspace scope. Role names alone do not establish actual permissions; include applicable additional Azure and Defender roles. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles), [Microsoft Learn — compare-rbac-roles](https://learn.microsoft.com/en-us/defender-xdr/compare-rbac-roles)

## SENTINEL-PRV-003 — Privileged Inherited and Custom Roles

Review effective relevance of higher-scope and custom role permissions.

```text
Use existing authorized owner evidence for inherited Owner, Contributor, RBAC administration and custom roles relevant to the workspace. Review Actions, NotActions, DataActions and assignment scopes; record broad rights and approved exceptions.
```

**Notes:** Manual-only. Workspace scope. NotActions is not an explicit deny. Do not fetch role definitions or enumerate parent scopes automatically. Cross-reference AZURE-PRV-001 and the Azure privilege domain. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles), [Microsoft Learn — role-assignments-list-rest](https://learn.microsoft.com/en-us/azure/role-based-access-control/role-assignments-list-rest)

## SENTINEL-PRV-004 — Defender Unified RBAC Activation and Mapping

Determine which permission model applies to Sentinel in Defender.

```text
Review existing Defender permissions configuration showing whether unified RBAC is active for this workspace and how Sentinel responsibilities map to configured roles. Inspect only approved workspace-specific metadata.
```

**Notes:** Manual-only. Workspace scope. Unified RBAC does not replace every Azure role or data-plane permission. Do not activate, import or modify roles; tenant-wide roles require separate approval. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — compare-rbac-roles](https://learn.microsoft.com/en-us/defender-xdr/compare-rbac-roles), [Microsoft Learn — activate-defender-rbac](https://learn.microsoft.com/en-us/microsoft-365/security/defender/activate-defender-rbac)

## SENTINEL-PRV-005 — Defender Unified RBAC Role Assignments

Review scope and permission categories of relevant unified roles.

```text
Request sanitized evidence of role permission categories and assigned identity groups relevant to the workspace. Compare management, data and response permissions against the approved SOC role matrix.
```

**Notes:** Manual-only. Workspace scope. A role can cover multiple workloads or workspaces. Do not enumerate unrelated assignments or group membership. Effective access requires correlation with PRV-004 and ACL. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — compare-rbac-roles](https://learn.microsoft.com/en-us/defender-xdr/compare-rbac-roles), [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles)

## SENTINEL-PRV-006 — Privileged Assignment Lifecycle and PIM

Review time-bound administration and privileged access governance.

```text
Use existing Azure resource PIM and approved administrative access evidence to distinguish active, eligible and standing assignments affecting the workspace. Review activation requirements, approvals, duration and review dates where applicable.
```

**Notes:** Manual-only. Workspace scope. PIM eligibility does not establish an active grant. No activation, approval, role assumption or parent-scope discovery. Refer to the Azure and Entra privilege collections. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — pim-resource-roles-assign-roles](https://learn.microsoft.com/en-us/entra/id-governance/privileged-identity-management/pim-resource-roles-assign-roles), [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles)

## SENTINEL-PRV-007 — Playbook and Automation Administrative Boundaries

Review separation between Sentinel rule administration and playbook permissions.

```text
Review the owner’s role matrix for automation configuration, playbook operation and Logic App editing. Identify whether the Sentinel service identity has approved permissions on named playbook resource groups.
```

**Notes:** Manual-only. Workspace scope. Playbooks can reside outside the workspace. Do not open referenced resources without separate approval or execute a playbook. Detailed identity/configuration checks belong to the automation domain. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — run-playbooks](https://learn.microsoft.com/en-us/azure/sentinel/run-playbooks), [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles)

## SENTINEL-PRV-008 — Service and Nonhuman Administrative Access

Review service identities with Sentinel management permissions.

```text
Review sanitized assignments for service principals and managed identities with workspace management rights. Compare role categories, approved purpose, owner and review cadence. Correlate with the Azure and Entra workload identity reviews.
```

**Notes:** Manual-only. Workspace scope. No credential retrieval, token inspection, principal resolution or traversal of linked resources. Assignment does not establish effective access. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles), [Microsoft Learn — authenticate-playbooks-to-sentinel](https://learn.microsoft.com/en-us/azure/sentinel/automation/authenticate-playbooks-to-sentinel)

## SENTINEL-PRV-009 — Effective Privilege and Emergency Access Evidence

Correlate applicable authorization models and exceptional administrative access.

```text
Review the approved effective-access assessment and emergency access procedure. Correlate PRV-001 through PRV-008, group membership evidence, inherited assignments, applicable deny/conditional controls and unified RBAC. Record unresolved conflicts and exceptions.
```

**Notes:** Manual-only. Workspace scope. No impersonation, role activation, test writes or access simulation. Do not infer access from role names alone. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles), [Microsoft Learn — compare-rbac-roles](https://learn.microsoft.com/en-us/defender-xdr/compare-rbac-roles), [Microsoft Learn — manage-access](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/manage-access)
