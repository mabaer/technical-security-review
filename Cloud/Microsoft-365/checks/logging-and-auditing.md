# Logging and Auditing

[Domain script](../scripts/logging-and-auditing.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Automated scope and prerequisites:** Microsoft 365 commercial cloud; automated checks in this domain use Exchange Online REST PowerShell (ExchangeOnlineManagement v3, PowerShell 7 version supported by the installed module). Use a dedicated trusted process with exactly one caller-established, authorized, unprefixed Exchange Online connection to the approved tenant; no delegated partner, Security & Compliance, remote PowerShell or other Exchange sessions. Verify the approved tenant GUID independently and replace the example GUID. The script checks connection tenant, endpoint, state and identity and binds imported commands to the session module before reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, connect, consent, activate roles or install modules during collection. Use least-privileged Exchange RBAC entries for each named cmdlet; View-Only Configuration / View-Only Organization Management are candidates, not a guarantee of cmdlet availability. Confirm roles, scopes and licensing with the owner using Microsoft's feature permissions and cmdlet permission guidance. Default runs only default checks; explicit `-CheckId` selects named automated checks, including approved opt-in checks. No intended target changes, message access, recipient enumeration, secrets, active tests or external follow-up. Exchange SDK handles service pagination and retries; no custom retries or completeness guarantee. Where supported, ResultSize is capped at 1000; a returned count of 1000 or more or a service warning aborts the check without releasing its rows. Policy inventories may require multiple management requests; use only approved scope, review protected local diagnostics and stop if collection exceeds the agreed time/resource budget. Commands retrieve configuration objects in process and emit selected metadata only; do not enable HTTP/debug tracing or record raw objects. Empty output, null values, denied access, warnings and unsupported features are not evidence of security. Manual checks require existing sanitized owner evidence or authorized read-only portal inspection; do not edit or save. Record UTC, repo revision, tenant, workload, scope, status and limitations; protect evidence outside the repository. See [connection metadata](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-connectioninformation), [Exchange feature permissions](https://learn.microsoft.com/en-us/exchange/permissions-exo/feature-permissions) and [cmdlet permission guidance](https://learn.microsoft.com/en-us/powershell/exchange/find-exchange-cmdlet-permissions).

**Scope and prerequisites:** Microsoft 365 commercial cloud. Manual checks use existing sanitized owner evidence or read-only inspection in the explicitly authorized workload administration center. Independently confirm the expected tenant GUID, workload, approved region (including Multi-Geo where relevant) and resource scope before viewing settings; stop on ambiguity. Do not switch tenants or regions, establish new connections, request elevated roles, change/save settings or launch diagnostics. Use the least-privileged authorized viewer; where the product requires a write-capable role or the view is unavailable, obtain existing owner evidence rather than elevating access. Verify licensing and feature availability with the owner. Never collect actual documents, mailbox contents, chats, meeting links, recordings, credentials, access tokens or live sharing links. Use sanitized identifiers or aggregate counts, not full membership/permission exports. Record UTC, repo revision, tenant, workload, authorized scope, collection status, source and limitations; store evidence outside the repository. A missing setting, inaccessible view or empty result is not proof of security. Do not infer enforcement from configuration alone. UI navigation varies by release and tenant; do not substitute a write action for an unavailable display. Use [Microsoft Purview service description](https://learn.microsoft.com/en-us/office365/servicedescriptions/microsoft-365-service-descriptions/microsoft-365-tenantlevel-services-licensing-guidance/microsoft-purview-service-description) for feature entitlements and the authorized solution-specific read permissions. Do not collect matched content, classifiers containing real samples, case material, individual audit events, keys or detailed user activity. Where the UI exposes such data, request an existing sanitized owner summary.

Run `.\Cloud\Microsoft-365\scripts\logging-and-auditing.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001` for default checks. For an individual check use the invocation below.

## M365-LOG-001 — Unified Audit Log Ingestion Configuration

Inspect whether unified audit log ingestion is enabled using the authorized Exchange Online session.

```powershell
.\Cloud\Microsoft-365\scripts\logging-and-auditing.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-LOG-001
```

**Notes:** Tenant scope. Default. Collect only `UnifiedAuditLogIngestionEnabled`. Use Exchange Online PowerShell, not Security & Compliance PowerShell, where Microsoft documents this property as always false. A true value is configuration evidence, not proof of recording, retention, or full workload coverage. A null or unavailable value is not false. **Permissions:** Exchange read RBAC entry for `Get-AdminAuditLogConfig`; confirm the View-Only Audit Logs role or equivalent authorized read access with the owner. Licensing: applicable Microsoft Purview Audit and Exchange Online entitlement. Do not search audit records.

**References:** [Microsoft Learn — Get-AdminAuditLogConfig](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-adminauditlogconfig), [Microsoft Learn — turn auditing on or off](https://learn.microsoft.com/en-us/purview/audit-log-enable-disable)

## M365-LOG-002 — Audit Licensing and Workload Coverage

Identify expected audit functionality for the approved workloads.

```text
1. Obtain the existing license and workload applicability summary, distinguishing Audit Standard and Premium.
2. Compare available event categories and retention capabilities with the required monitoring baseline.
3. Record license-dependent gaps and workload-specific logging dependencies, including Entra logging as separate evidence.
```

**Notes:** Manual-only. Tenant scope. A subscription alone does not establish licensing or coverage for every actor.

**References:** [Microsoft Learn — audit solutions overview](https://learn.microsoft.com/en-us/purview/audit-solutions-overview), [Microsoft Learn — audit premium setup](https://learn.microsoft.com/en-us/purview/audit-premium-setup), [Microsoft Learn — audit log activities](https://learn.microsoft.com/en-us/purview/audit-log-activities)

## M365-LOG-003 — Audit Retention Policy Configuration

Review configured retention for unified audit records.

```text
1. View existing Audit retention policies and record applicable record types, durations and priority using sanitized scope categories.
2. Compare custom policy precedence and licensed default retention against investigation requirements.
3. Request existing evidence of retention for approved actor categories where needed.
```

**Notes:** Manual-only. Tenant scope. Premium and longer retention add-ons may be required; no event searches or retention changes.

**References:** [Microsoft Learn — audit log retention policies](https://learn.microsoft.com/en-us/purview/audit-log-retention-policies), [Microsoft Learn — audit solutions overview](https://learn.microsoft.com/en-us/purview/audit-solutions-overview)

## M365-LOG-004 — Mailbox and Workload Audit Coverage

Correlate unified ingestion with workload-specific audit configuration.

```text
1. Review M365-EXO-004 and existing mailbox audit action and bypass summaries for approved mailbox categories.
2. Compare existing SharePoint, OneDrive, Teams and administrative event coverage with the monitoring baseline.
3. Record unsupported event types and approved audit exceptions without collecting actor identities.
```

**Notes:** Manual-only. Tenant scope. Unified audit ingestion does not prove all mailbox actions or workloads are audited.

**References:** [Microsoft Learn — audit log activities](https://learn.microsoft.com/en-us/purview/audit-log-activities), [Microsoft Learn — audit solutions overview](https://learn.microsoft.com/en-us/purview/audit-solutions-overview)

## M365-LOG-005 — Audit Administration and Access Separation

Review permissions to administer and read audit data.

```text
1. Obtain existing sanitized Audit Logs and View-Only Audit Logs role assignment evidence and relevant Purview administrative scopes.
2. Distinguish ability to search audit records from ability to change audit settings and retention.
3. Compare role ownership, access reviews and evidence access controls with M365-PRV privilege evidence.
```

**Notes:** Manual-only. Tenant scope. Do not grant roles, open search results or export audit data.

**References:** [Microsoft Learn — audit log enable disable](https://learn.microsoft.com/en-us/purview/audit-log-enable-disable), [Microsoft Learn — audit premium setup](https://learn.microsoft.com/en-us/purview/audit-premium-setup)

## M365-LOG-006 — Existing Audit Recording Evidence

Assess whether expected audit event categories have been recorded.

```text
1. Request an existing sanitized summary of event counts and time coverage for an agreed interval and approved workload categories.
2. Compare coverage, known latency, missing categories and service incidents with the expected logging baseline.
3. Record whether evidence demonstrates actual recording, or only configuration.
```

**Notes:** Manual-only. Tenant scope. No Search-UnifiedAuditLog, audit search jobs or access to individual event records; absence of events may reflect inactivity or delay.

**References:** [Microsoft Learn — audit solutions overview](https://learn.microsoft.com/en-us/purview/audit-solutions-overview), [Microsoft Learn — audit log activities](https://learn.microsoft.com/en-us/purview/audit-log-activities)

## M365-LOG-007 — Central Audit Collection and Continuity

Review forwarding and collector health for Microsoft 365 audit data.

```text
1. Obtain existing architecture and authorized subscription metadata for the Office 365 Management Activity API or approved ingestion mechanism.
2. Review owner evidence of collection freshness, coverage, backlogs, retry handling and gaps for approved feeds.
3. Compare access permissions, retention and incident ownership with the monitoring baseline.
```

**Notes:** Manual-only. Landscape scope; separately approve external collection destinations. No API calls, subscription changes, or SIEM data access.

**References:** [Microsoft Learn — Management Activity API](https://learn.microsoft.com/en-us/office/office-365-management-api/office-365-management-activity-api-reference), [Microsoft Learn — audit solutions overview](https://learn.microsoft.com/en-us/purview/audit-solutions-overview)

## M365-LOG-008 — Audit Evidence Protection and Retention Operations

Review protection of collected audit evidence.

```text
1. Obtain existing evidence of restricted audit storage, export authorization and retention/deletion controls.
2. Review separation of audit administrators from monitored administrators and existing change monitoring.
3. Compare protected storage and evidence handling with investigation and privacy requirements.
```

**Notes:** Manual-only. Tenant scope for Purview; external storage needs separately approved scope. No raw export or modification of retention.

**References:** [Microsoft Learn — audit solutions overview](https://learn.microsoft.com/en-us/purview/audit-solutions-overview), [Microsoft Learn — audit log retention policies](https://learn.microsoft.com/en-us/purview/audit-log-retention-policies)
