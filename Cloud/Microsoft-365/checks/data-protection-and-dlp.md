# Data Protection and DLP

**Scope and prerequisites:** Microsoft 365 commercial cloud. Manual checks use existing sanitized owner evidence or read-only inspection in the explicitly authorized workload administration center. Independently confirm the expected tenant GUID, workload, approved region (including Multi-Geo where relevant) and resource scope before viewing settings; stop on ambiguity. Do not switch tenants or regions, establish new connections, request elevated roles, change/save settings or launch diagnostics. Use the least-privileged authorized viewer; where the product requires a write-capable role or the view is unavailable, obtain existing owner evidence rather than elevating access. Verify licensing and feature availability with the owner. Never collect actual documents, mailbox contents, chats, meeting links, recordings, credentials, access tokens or live sharing links. Use sanitized identifiers or aggregate counts, not full membership/permission exports. Record UTC, repo revision, tenant, workload, authorized scope, collection status, source and limitations; store evidence outside the repository. A missing setting, inaccessible view or empty result is not proof of security. Do not infer enforcement from configuration alone. UI navigation varies by release and tenant; do not substitute a write action for an unavailable display. Use [Microsoft Purview service description](https://learn.microsoft.com/en-us/office365/servicedescriptions/microsoft-365-service-descriptions/microsoft-365-tenantlevel-services-licensing-guidance/microsoft-purview-service-description) for feature entitlements and the authorized solution-specific read permissions. Do not collect matched content, classifiers containing real samples, case material, individual audit events, keys or detailed user activity. Where the UI exposes such data, request an existing sanitized owner summary.

All checks in this domain are manual-only. No PowerShell session guard is assumed for this workload; a Graph or Exchange session does not establish the identity of a separate workload session.

## M365-DAT-001 — DLP Policy Inventory and Enforcement Mode

Identify deployed DLP policies and whether they enforce restrictions.

```text
1. View the Data Loss Prevention policies inventory in the approved Purview solution.
2. Record sanitized policy identifiers, enabled state, simulation mode and priority.
3. Compare intended enforcement with policy deployment status; identify approved simulation-only policies.
```

**Notes:** Manual-only. Tenant scope. Simulation with policy tips is not enforcement; do not start simulation or enable policies.

**References:** [Microsoft Learn — dlp policy reference](https://learn.microsoft.com/en-us/purview/dlp-policy-reference), [Microsoft Learn — dlp simulation mode learn](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn)

## M365-DAT-002 — DLP Workload Scope and Exclusions

Review coverage of approved Microsoft 365 data locations.

```text
1. View existing policy location settings for Exchange, SharePoint, OneDrive and Teams as applicable.
2. Record included and excluded location categories and administrative unit boundaries without enumerating users or sites.
3. Compare each intended workload and approved exception with the data protection baseline.
```

**Notes:** Manual-only. Tenant scope. Scope and capabilities vary by location and license; configured inclusion is not proof of effective coverage.

**References:** [Microsoft Learn — dlp policy reference](https://learn.microsoft.com/en-us/purview/dlp-policy-reference), [Microsoft Learn — dlp create deploy policy](https://learn.microsoft.com/en-us/purview/dlp-create-deploy-policy)

## M365-DAT-003 — DLP Classification Conditions

Review rule conditions used to identify protected information.

```text
1. For approved policies, inspect existing sanitized rule configuration for sensitive information types, labels and classifiers.
2. Record confidence thresholds, instance counts and relevant condition combinations without copying classifier samples.
3. Compare classification criteria with the approved data classification scheme and known false-negative limitations.
```

**Notes:** Manual-only. Tenant scope. No sample submissions, classification jobs or inspection of matched items.

**References:** [Microsoft Learn — dlp policy reference](https://learn.microsoft.com/en-us/purview/dlp-policy-reference), [Microsoft Learn — dlp create deploy policy](https://learn.microsoft.com/en-us/purview/dlp-create-deploy-policy)

## M365-DAT-004 — DLP Actions and Override Controls

Assess how matching activity is restricted.

```text
1. Review configured actions for external sharing, access or transmission in each applicable workload.
2. Record audit, block, block-with-override and notification settings where supported.
3. Compare override justification and approved exception procedures with the intended protection level.
```

**Notes:** Manual-only. Tenant scope. Action support differs by location; no attempts to bypass or trigger a rule.

**References:** [Microsoft Learn — dlp policy reference](https://learn.microsoft.com/en-us/purview/dlp-policy-reference), [Microsoft Learn — dlp create deploy policy](https://learn.microsoft.com/en-us/purview/dlp-create-deploy-policy)

## M365-DAT-005 — DLP Rule Priority and Policy Exceptions

Review overlapping rules and exceptions.

```text
1. Request existing sanitized rule priority and exception evidence for approved policies.
2. Compare overlapping conditions, policy modes and action precedence with intended protection.
3. Record conflicts, broad exceptions and owner review dates; identify cases needing existing effective-policy evidence.
```

**Notes:** Manual-only. Tenant scope. Rule ordering alone does not determine all effective actions across workloads.

**References:** [Microsoft Learn — dlp policy reference](https://learn.microsoft.com/en-us/purview/dlp-policy-reference)

## M365-DAT-006 — DLP Notifications and Alert Configuration

Review configured notification and escalation paths.

```text
1. View policy notification, policy tip and alert configuration without opening matched items.
2. Record severity, threshold categories, enabled state and approved notification destination types.
3. Compare escalation coverage and override review responsibilities with the incident response baseline.
```

**Notes:** Manual-only. Tenant scope. Alerts configured in simulation or enforcement do not demonstrate delivery or analyst response.

**References:** [Microsoft Learn — dlp policy reference](https://learn.microsoft.com/en-us/purview/dlp-policy-reference), [Microsoft Learn — dlp simulation mode learn](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn)

## M365-DAT-007 — DLP Operational Coverage Evidence

Review existing evidence of policy deployment and outcomes.

```text
1. Obtain sanitized aggregate policy deployment and match summaries for an agreed prior interval.
2. Distinguish simulation results, enforced actions, overrides, policy errors and unmonitored locations where reported.
3. Compare known gaps with documented remediation ownership and review dates.
```

**Notes:** Manual-only. Tenant scope. Do not access Activity Explorer item details, raw alerts or content; no new tests or reports containing personal data.

**References:** [Microsoft Learn — dlp simulation mode learn](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn), [Microsoft Learn — dlp create deploy policy](https://learn.microsoft.com/en-us/purview/dlp-create-deploy-policy)

## M365-DAT-008 — Endpoint DLP Policy Boundary

Review Purview endpoint protection settings where explicitly in scope.

```text
1. Confirm approved device classes and existing onboarding coverage summaries from the owner.
2. View applicable DLP device policies and central endpoint settings for restricted activities, applications and service domains.
3. Compare allowed exceptions, offline limitations and existing enforcement evidence with the endpoint baseline.
```

**Notes:** Manual-only. Tenant scope. Purview configuration only; Intune and endpoint host configuration are outside this review. No device connections or file transfer tests.

**References:** [Microsoft Learn — endpoint dlp learn about](https://learn.microsoft.com/en-us/purview/endpoint-dlp-learn-about), [Microsoft Learn — dlp configure endpoint settings](https://learn.microsoft.com/en-us/purview/dlp-configure-endpoint-settings)

## M365-DAT-009 — DLP Administration and Change Governance

Review control ownership and restricted administration.

```text
1. Obtain existing role and administrative-unit scope evidence for DLP configuration administrators.
2. Compare approval and change review arrangements with M365-PRV workload privilege evidence.
3. Review documented exception expiration and existing policy change review records.
```

**Notes:** Manual-only. Tenant scope. No new role grants or policy exports; limited visibility cannot establish all tenant policies.

**References:** [Microsoft Learn — dlp policy reference](https://learn.microsoft.com/en-us/purview/dlp-policy-reference)
