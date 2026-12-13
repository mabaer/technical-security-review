# Data Lifecycle and Governance

**Scope and prerequisites:** Microsoft 365 commercial cloud. Manual checks use existing sanitized owner evidence or read-only inspection in the explicitly authorized workload administration center. Independently confirm the expected tenant GUID, workload, approved region (including Multi-Geo where relevant) and resource scope before viewing settings; stop on ambiguity. Do not switch tenants or regions, establish new connections, request elevated roles, change/save settings or launch diagnostics. Use the least-privileged authorized viewer; where the product requires a write-capable role or the view is unavailable, obtain existing owner evidence rather than elevating access. Verify licensing and feature availability with the owner. Never collect actual documents, mailbox contents, chats, meeting links, recordings, credentials, access tokens or live sharing links. Use sanitized identifiers or aggregate counts, not full membership/permission exports. Record UTC, repo revision, tenant, workload, authorized scope, collection status, source and limitations; store evidence outside the repository. A missing setting, inaccessible view or empty result is not proof of security. Do not infer enforcement from configuration alone. UI navigation varies by release and tenant; do not substitute a write action for an unavailable display. Use [Microsoft Purview service description](https://learn.microsoft.com/en-us/office365/servicedescriptions/microsoft-365-service-descriptions/microsoft-365-tenantlevel-services-licensing-guidance/microsoft-purview-service-description) for feature entitlements and the authorized solution-specific read permissions. Do not collect matched content, classifiers containing real samples, case material, individual audit events, keys or detailed user activity. Where the UI exposes such data, request an existing sanitized owner summary.

All checks in this domain are manual-only. No PowerShell session guard is assumed for this workload; a Graph or Exchange session does not establish the identity of a separate workload session.

## M365-GOV-001 — Retention Policy Inventory and Distribution Status

Review intended lifecycle policies and deployment status.

```text
1. View existing Data Lifecycle Management retention policies and record retain/delete behavior, duration and distribution state.
2. Record workload categories and whether scopes are static or adaptive.
3. Compare enabled policies and distribution errors with the approved retention schedule.
```

**Notes:** Manual-only. Tenant scope. Configuration or successful distribution does not prove all items are retained.

**References:** [Microsoft Learn — retention](https://learn.microsoft.com/en-us/purview/retention), [Microsoft Learn — retention settings](https://learn.microsoft.com/en-us/purview/retention-settings)

## M365-GOV-002 — Retention Scope and Effective Policy Evidence

Review whether intended user and resource populations are covered.

```text
1. Inspect existing sanitized scope criteria, inclusions and exclusions for selected policies.
2. Obtain existing policy lookup or equivalent owner evidence for approved resource categories.
3. Compare overlaps, exceptions and applicability with the retention schedule and record unresolved scope gaps.
```

**Notes:** Manual-only. Tenant scope; individual resource evidence requires approval. No new lookup across tenants or bulk membership export.

**References:** [Microsoft Learn — retention](https://learn.microsoft.com/en-us/purview/retention), [Microsoft Learn — retention settings](https://learn.microsoft.com/en-us/purview/retention-settings), [Microsoft Learn — retention limits](https://learn.microsoft.com/en-us/purview/retention-limits)

## M365-GOV-003 — Retention Labels and Publication Coverage

Review item-level lifecycle classification and label availability.

```text
1. View approved retention label definitions, retention start triggers and end-of-period actions.
2. Review label publication and auto-application configuration using sanitized scope summaries.
3. Compare label settings and existing assignment evidence with records requirements.
```

**Notes:** Manual-only. Tenant scope. Publication does not establish item-level label assignment. No content scanning or labeling.

**References:** [Microsoft Learn — retention](https://learn.microsoft.com/en-us/purview/retention), [Microsoft Learn — manage data governance](https://learn.microsoft.com/en-us/purview/manage-data-governance)

## M365-GOV-004 — Retention Precedence and Hold Dependencies

Review interacting retention, deletion and preservation requirements.

```text
1. Obtain existing evidence of overlapping policies, labels and applicable eDiscovery hold categories.
2. Compare retain/delete conflicts using documented retention principles and approved legal requirements.
3. Record owner-confirmed unresolved precedence questions and exception handling.
```

**Notes:** Manual-only. Tenant scope. No case names, custodian records, content searches, or modification of holds. Legal applicability is owner-determined.

**References:** [Microsoft Learn — retention](https://learn.microsoft.com/en-us/purview/retention), [Microsoft Learn — retention limits](https://learn.microsoft.com/en-us/purview/retention-limits)

## M365-GOV-005 — Records and Regulatory Records Configuration

Review controls for items designated as records.

```text
1. View existing record and regulatory-record label settings where licensed and approved.
2. Compare configured restrictions on editing, deletion and label changes with records classification requirements.
3. Request existing sanitized operational evidence of records governance and approved exceptions.
```

**Notes:** Manual-only. Tenant scope. No record declaration, unlocking or item-level inspection.

**References:** [Microsoft Learn — retention](https://learn.microsoft.com/en-us/purview/retention), [Microsoft Learn — manage data governance](https://learn.microsoft.com/en-us/purview/manage-data-governance)

## M365-GOV-006 — Preservation Lock Governance

Review existing restrictions on modifying retention policies.

```text
1. Obtain existing owner evidence of Preservation Lock status for selected policies and approved business requirements.
2. Record whether the policy type supports locking and whether required governance approval exists.
3. Review documented impact of locked retention settings on lifecycle and legal obligations.
```

**Notes:** Manual-only. Tenant scope. Do not enable Preservation Lock; it imposes irreversible restrictions. No policy changes.

**References:** [Microsoft Learn — retention preservation lock](https://learn.microsoft.com/en-us/purview/retention-preservation-lock)

## M365-GOV-007 — Disposition Review and Approval Workflow

Review authorized disposition decisions at the end of retention.

```text
1. Inspect existing retention-label disposition configuration, reviewer role categories and stage definitions.
2. Compare approval separation, escalation and retention of proof of disposition with records requirements.
3. Request existing aggregate workflow evidence and approved exception handling without item details.
```

**Notes:** Manual-only. Tenant scope. No disposition decisions, content access, deletion or re-labeling.

**References:** [Microsoft Learn — disposition](https://learn.microsoft.com/en-us/purview/disposition), [Microsoft Learn — manage data governance](https://learn.microsoft.com/en-us/purview/manage-data-governance)

## M365-GOV-008 — Retention Versus Backup and Recoverability

Distinguish lifecycle preservation from recoverability requirements.

```text
1. Obtain existing workload recovery requirements and approved backup architecture summaries.
2. Compare retention, recycle/recovery windows and independent backup coverage against recovery objectives.
3. Review existing recovery exercise evidence and document unresolved gaps without initiating a restore.
```

**Notes:** Manual-only. Tenant scope; third-party backup evidence requires separately authorized scope. Retention and eDiscovery preservation do not constitute a complete backup strategy.

**References:** [Microsoft Learn — retention](https://learn.microsoft.com/en-us/purview/retention), [Microsoft Learn — manage data governance](https://learn.microsoft.com/en-us/purview/manage-data-governance)

## M365-GOV-009 — Lifecycle Change and Exception Governance

Review the operation of retention and records policy administration.

```text
1. Obtain existing change approval, policy review and exception expiration evidence for selected policy categories.
2. Compare administrative responsibilities and authorized changes with M365-PRV and M365-LOG evidence.
3. Review owner evidence of policy distribution failures, unresolved exceptions and corrective action ownership.
```

**Notes:** Manual-only. Tenant scope. Do not change retention, holds, labels, or disposition workflows; record governance evidence only.

**References:** [Microsoft Learn — manage data governance](https://learn.microsoft.com/en-us/purview/manage-data-governance), [Microsoft Learn — retention settings](https://learn.microsoft.com/en-us/purview/retention-settings)
