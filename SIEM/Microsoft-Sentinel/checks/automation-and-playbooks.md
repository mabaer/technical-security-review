# Automation and Playbooks

[Domain script](../scripts/automation-and-playbooks.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft commercial cloud; supported PowerShell 7 and Az.Accounts loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant, subscription and Sentinel Log Analytics workspace. Independently verify the GUIDs and full ARM workspace resource ID. The shared helper checks AzureCloud, commercial ARM endpoint, active tenant/subscription/account context and returned resource identities; this is SDK context validation, not independent token validation. No login, context switching, role activation, module installation, concurrent context changes or HTTP/debug tracing. Automated collection is opt-in only: explicitly select the approved check ID. Fixed workspace-bound ARM GETs require workspace read and the named collection read permission. The API can return full configuration objects in process, including sensitive definitions; approve that access separately, never export raw objects, and use manual owner evidence instead if access is not approved. Only selected metadata is emitted. Pagination is bounded; unsupported continuation shapes and mismatched resource identities fail closed. No extra TSR retries; the caller owns SDK timeout/retry behavior and should stop on throttling or errors. No linked resource traversal, raw logs, operational KQL, rule or playbook execution, modifications or credential retrieval. Manual evidence must be sanitized and limited to the approved workspace; higher, cross-workspace, tenant-wide or external scopes require separate approval. Prefer the Defender portal for Sentinel configuration. Record repository revision, UTC, scope, status and limitations; protect evidence outside the repository. Empty output, null metadata, access denial and unsupported features are not proof of security. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence) and [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles).

There are no default checks in this domain. Use the explicit invocation below for the approved automated check.

## SENTINEL-APP-001 — Automation Rule Configuration Inventory

Read selected metadata of workspace automation rules.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\automation-and-playbooks.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-APP-001
```

**Notes:** Workspace scope. Opt-in. Returns resource names, enabled state, order and trigger type/timing where supplied. Full rules can include sensitive conditions, action settings and linked playbook references in the in-process response; do not run if this access is not approved. No conditions, action payloads or linked resource IDs are emitted. **Permissions:** Microsoft.OperationalInsights/workspaces/read and Microsoft.SecurityInsights/automationRules/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — list](https://learn.microsoft.com/en-us/rest/api/securityinsights/automation-rules/list?view=rest-securityinsights-2025-09-01), [Microsoft Learn — create-manage-use-automation-rules](https://learn.microsoft.com/en-us/azure/sentinel/create-manage-use-automation-rules)

## SENTINEL-APP-002 — Automation Trigger and Condition Boundaries

Review when configured automation can run.

```text
Review sanitized trigger and condition summaries for approved alert or incident types, update triggers, exclusions and scope restrictions. Confirm owners and intended effects.
```

**Notes:** Manual-only. Workspace scope. Do not retrieve raw matching values, incidents or alerts. Rule presence is not proof of correct execution. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — create-manage-use-automation-rules](https://learn.microsoft.com/en-us/azure/sentinel/create-manage-use-automation-rules)

## SENTINEL-APP-003 — Automation Order and Expiration

Review sequencing and expiration of response automation.

```text
Compare configured ordering, enabled status and expiration with the approved response design. Review documented inter-rule dependencies, temporary exceptions and conflict handling.
```

**Notes:** Manual-only. Workspace scope. Order alone does not establish absence of conflicts or loops. No rule execution or incident modification. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — create-manage-use-automation-rules](https://learn.microsoft.com/en-us/azure/sentinel/create-manage-use-automation-rules), [Microsoft Learn — list](https://learn.microsoft.com/en-us/rest/api/securityinsights/automation-rules/list?view=rest-securityinsights-2025-09-01)

## SENTINEL-APP-004 — Automation Action Authorization

Review governance of automated response effects.

```text
Request approved action summaries distinguishing case management, notifications, external actions and containment. Review authorization, escalation and human approval requirements for high-impact actions.
```

**Notes:** Manual-only. Workspace scope. Do not retrieve action payloads, execute or test actions, or modify incidents. Review actual effects only through separately authorized evidence. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — create-manage-use-automation-rules](https://learn.microsoft.com/en-us/azure/sentinel/create-manage-use-automation-rules), [Microsoft Learn — create-playbooks](https://learn.microsoft.com/en-us/azure/sentinel/automation/create-playbooks)

## SENTINEL-APP-005 — Playbook Inventory and Trust Boundaries

Review ownership and scope of playbooks linked to the workspace.

```text
Request a sanitized inventory of approved playbook references, owning subscription/resource group, intended actions, endpoints and business owners; review external dependencies against the authorized scope.
```

**Notes:** Manual-only. Workspace scope. Do not resolve linked resource IDs or list Logic Apps outside the workspace. Additional resource scopes require independent approval. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — create-playbooks](https://learn.microsoft.com/en-us/azure/sentinel/automation/create-playbooks), [Microsoft Learn — run-playbooks](https://learn.microsoft.com/en-us/azure/sentinel/automation/run-playbooks)

## SENTINEL-APP-006 — Playbook Execution Permissions

Review who and what can execute or modify response playbooks.

```text
Review existing RBAC evidence for authorized analysts, Sentinel service permissions and Logic Apps administrators in the approved playbook scope. Compare against PRV-007.
```

**Notes:** Manual-only. Workspace scope. Separate resource-group approval is required for direct RBAC review. Do not assign roles or trigger playbooks. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — run-playbooks](https://learn.microsoft.com/en-us/azure/sentinel/automation/run-playbooks), [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles)

## SENTINEL-APP-007 — Playbook Identities and Connection Security

Review execution identity and API connection governance.

```text
Request sanitized owner evidence of identity types, connector authorization, permission scope, credential custody, rotation and review cadence for relevant playbooks.
```

**Notes:** Manual-only. Workspace scope. Do not retrieve connection objects, secrets, access tokens, workflow inputs or outputs. No identity traversal. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — create-playbooks](https://learn.microsoft.com/en-us/azure/sentinel/automation/create-playbooks), [Microsoft Learn — roles](https://learn.microsoft.com/en-us/azure/sentinel/roles), [Microsoft Learn — run-playbooks](https://learn.microsoft.com/en-us/azure/sentinel/automation/run-playbooks)

## SENTINEL-APP-008 — Playbook Data Handling and Failure Controls

Review safeguards around automated processing of security data.

```text
Review existing design and approval evidence for allowed destinations, sensitive field minimization, retry and failure handling, duplicate-action safeguards and operational escalation.
```

**Notes:** Manual-only. Workspace scope. Do not inspect run history or payloads. Runtime behavior is not established by design metadata alone. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — create-playbooks](https://learn.microsoft.com/en-us/azure/sentinel/automation/create-playbooks), [Microsoft Learn — run-playbooks](https://learn.microsoft.com/en-us/azure/sentinel/automation/run-playbooks), [Microsoft Learn — health-audit](https://learn.microsoft.com/en-us/azure/sentinel/health-audit)

## SENTINEL-APP-009 — Automation Change and Emergency Disablement

Review lifecycle and recovery governance for response automation.

```text
Review existing change approvals, version control, test summaries, rollback procedures and authorized emergency-disable process for automation rules and playbooks. Compare against SUP deployment governance.
```

**Notes:** Manual-only. Workspace scope. Do not disable, enable, redeploy or execute automation during assessment. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — detection-lifecycle-management-recommendations](https://learn.microsoft.com/en-us/azure/sentinel/detection-lifecycle-management-recommendations), [Microsoft Learn — ci-cd](https://learn.microsoft.com/en-us/azure/sentinel/ci-cd), [Microsoft Learn — create-manage-use-automation-rules](https://learn.microsoft.com/en-us/azure/sentinel/create-manage-use-automation-rules)
