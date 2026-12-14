# Security Protection

[Domain script](../scripts/security-protection.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Azure commercial cloud; supported PowerShell 7 and Az.Accounts, loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant and subscription. Use independently approved GUIDs (replace the examples). No context switch, auto-login, consent, role activation, registration, installation or management-group/tenant traversal. Do not change context concurrently or use debug/HTTP tracing. The helper validates AzureCloud, ARM endpoint, active tenant/subscription and account/context continuity before and after reads, and verifies the subscription identity using ARM before any remote check. This is not token or effective-access validation. All remote automated checks additionally require `Microsoft.Resources/subscriptions/read`; use the per-check read actions below and a least-privilege role at the approved scope (Reader covers many, not all cases). No data-plane permissions are required. ARG inventories are permission-filtered, eventually consistent and limited to supported types, not authoritative completeness evidence. Queries use a fixed subscription and local resource ID filter; no automatic follow-up of referenced IDs. The native Resource Graph query POST is read-only; other calls use GET. Graph pages are limited to 500 records, default 20 pages (`-MaxPages` up to 100); missing pagination metadata, inconsistent totals, duplicate IDs, out-of-scope rows or incomplete results stop the check without returning a successful partial inventory. No extra TSR retries; the caller owns SDK timeout/retry settings, and should stop on throttling or errors and reschedule within the service's limits. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views in approved scopes; higher scopes require separate approval. Do not edit, save, activate, scan, test, export credentials, retrieve data-plane content or publish evidence. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence), [Resource Graph pagination](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/paging-results) and [throttling guidance](https://learn.microsoft.com/en-us/azure/governance/resource-graph/concepts/guidance-for-throttled-requests).

Review Defender for Cloud configuration and existing protection coverage. A configured plan is not evidence that every workload is monitored. No scans, recommendations refresh, or alert payload retrieval. This module has no default automated checks. Explicitly select an approved automated check ID or use the manual procedures below. Resource IDs and configuration metadata may be sensitive; authorize subscription-wide inventory explicitly. Missing ARG properties may be null or absent; verify service-specific defaults through approved owner evidence.

## AZURE-PRO-001 — Subscription Defender for Cloud Plan Configuration

Review subscription-level Defender pricing tiers and subplans.

```powershell
.\Cloud\Azure\scripts\security-protection.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -CheckId AZURE-PRO-001
```

**Notes:** Opt-in. Subscription scope. Only subscription-level plan records, not resource-level overrides. Null subplans can be legitimate; verify applicability. Plan selection may affect billing and feature coverage; never enable a plan during review. **Permissions:** Microsoft.Security/pricings/read at approved scope plus Resource Graph query access where required. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — resource-graph-samples](https://learn.microsoft.com/en-us/azure/defender-for-cloud/resource-graph-samples), [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/defenderforcloud/pricings/get?view=rest-defenderforcloud-2024-01-01), [Microsoft Learn — supported-tables-resources](https://learn.microsoft.com/en-us/azure/governance/resource-graph/reference/supported-tables-resources)

## AZURE-PRO-002 — Effective Defender Plan and Extension Coverage

Review protection coverage and overrides by workload.

```text
In Defender for Cloud > Environment settings, inspect approved subscription plan settings in read-only mode; obtain existing coverage summaries for resource-level overrides and enabled plan extensions. Compare relevant workload types to plan and feature requirements.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not toggle plans or extensions, register resources or enable auto-provisioning. Subscription pricing metadata in AZURE-PRO-001 does not establish coverage; check licensing, regional availability and exclusions. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/defenderforcloud/pricings/get?view=rest-defenderforcloud-2024-01-01), [Microsoft Learn — permissions](https://learn.microsoft.com/en-us/azure/defender-for-cloud/permissions)

## AZURE-PRO-003 — Security Posture Recommendation and Exemption Evidence

Review security findings, exceptions and coverage gaps.

```text
Use existing sanitized Defender recommendation summaries for the approved subscription; compare expected resource coverage, assessment age, unresolved high-priority categories and exemption expiry. Correlate with Azure Policy exemptions (AZURE-GOV-002 and AZURE-GOV-005).
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No refresh, remediation, raw findings, attack-path details or resource traversal. Secure score and recommendation counts are indicators, not compliance verdicts. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — review-security-recommendations](https://learn.microsoft.com/en-us/azure/defender-for-cloud/review-security-recommendations), [Microsoft Learn — exempt-resource](https://learn.microsoft.com/en-us/azure/defender-for-cloud/exempt-resource)

## AZURE-PRO-004 — Agentless Scanning Configuration and Exclusions

Review approved agentless scanning coverage.

```text
Request existing configuration and coverage summaries for supported workloads, enabled scanning features, exclusion scope and encrypted disk limitations. Check approved exceptions and operational ownership.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not enable scans, snapshot disks, grant Key Vault permissions or inspect files. Plan and extension licensing apply. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — enable-agentless-scanning-vms](https://learn.microsoft.com/en-us/azure/defender-for-cloud/enable-agentless-scanning-vms), [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/defenderforcloud/pricings/get?view=rest-defenderforcloud-2024-01-01)

## AZURE-PRO-005 — Endpoint Protection Integration Evidence

Review deployment and operational coverage of supported endpoint protection.

```text
Obtain existing aggregate Defender for Servers/endpoint protection onboarding, sensor health and coverage summaries for approved Azure machines. Compare with inventory and approved exclusions.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No guest access, sensor deployment, sample execution or endpoint events. Guest-local protection belongs to Windows/Linux; configuration is not proof of healthy sensors. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — endpoint-protection-recommendations-technical](https://learn.microsoft.com/en-us/azure/defender-for-cloud/endpoint-protection-recommendations-technical), [Microsoft Learn — permissions](https://learn.microsoft.com/en-us/azure/defender-for-cloud/permissions)

## AZURE-PRO-006 — Storage and Database Threat Protection Coverage

Review applicability and existing operational coverage for managed data services.

```text
Review approved Defender plan and resource override evidence for storage and database services. Obtain sanitized coverage, extension and exception summaries including malware scanning configuration where applicable.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No sample uploads, file access, database connections or malware scans. Distinguish selected plan, supported resource type and operational protection. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/defenderforcloud/pricings/get?view=rest-defenderforcloud-2024-01-01), [Microsoft Learn — permissions](https://learn.microsoft.com/en-us/azure/defender-for-cloud/permissions), [Microsoft Learn — review-security-recommendations](https://learn.microsoft.com/en-us/azure/defender-for-cloud/review-security-recommendations)

## AZURE-PRO-007 — Security Alert Notification Configuration

Review notification routing and ownership for security alerts.

```text
In approved Defender environment settings, review existing email notification configuration and sanitized routing evidence: severity thresholds, roles/recipient classes, responsible team and approved escalation path.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not send test alerts or disclose personal addresses. Notification settings do not prove delivery. No alert payload inspection. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — configure-email-notifications](https://learn.microsoft.com/en-us/azure/defender-for-cloud/configure-email-notifications)

## AZURE-PRO-008 — Defender Continuous Export and Response Integration

Review approved security telemetry routing and incident handoff.

```text
Review existing continuous export configuration and owner evidence for selected event types, severity filters, destination ownership and recent successful ingestion. Confirm response ownership and exceptions.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. No raw alerts, recommendation exports, test events or connections to destinations. External scope requires separate approval. Correlate AZURE-LOG-007. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — benefits-of-continuous-export](https://learn.microsoft.com/en-us/azure/defender-for-cloud/benefits-of-continuous-export), [Microsoft Learn — permissions](https://learn.microsoft.com/en-us/azure/defender-for-cloud/permissions)

## AZURE-PRO-009 — Security Automation and Remediation Governance

Review authorization and change controls for automated security response.

```text
Obtain existing workflow automation inventory and sanitized approval evidence: trigger classes, action categories, identity privilege boundaries, exclusions, change control and human escalation. Review against AZURE-APP-007.
```

**Notes:** Manual-only. Resource or subscription scope as applicable. Do not execute workflows, open webhook secrets, refresh findings or run remediation. Assess permitted behavior using owner evidence, not simulation. **Permissions:** Existing sanitized owner evidence or read-only portal access to the named configuration; no role expansion. Data-plane evidence, if applicable, requires separate approval and is supplied by the owner. Confirm licensing, resource visibility and feature applicability.

**References:** [Microsoft Learn — permissions](https://learn.microsoft.com/en-us/azure/defender-for-cloud/permissions), [Microsoft Learn — benefits-of-continuous-export](https://learn.microsoft.com/en-us/azure/defender-for-cloud/benefits-of-continuous-export)
