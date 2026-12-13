# Encryption and Information Protection

**Scope and prerequisites:** Microsoft 365 commercial cloud. Manual checks use existing sanitized owner evidence or read-only inspection in the explicitly authorized workload administration center. Independently confirm the expected tenant GUID, workload, approved region (including Multi-Geo where relevant) and resource scope before viewing settings; stop on ambiguity. Do not switch tenants or regions, establish new connections, request elevated roles, change/save settings or launch diagnostics. Use the least-privileged authorized viewer; where the product requires a write-capable role or the view is unavailable, obtain existing owner evidence rather than elevating access. Verify licensing and feature availability with the owner. Never collect actual documents, mailbox contents, chats, meeting links, recordings, credentials, access tokens or live sharing links. Use sanitized identifiers or aggregate counts, not full membership/permission exports. Record UTC, repo revision, tenant, workload, authorized scope, collection status, source and limitations; store evidence outside the repository. A missing setting, inaccessible view or empty result is not proof of security. Do not infer enforcement from configuration alone. UI navigation varies by release and tenant; do not substitute a write action for an unavailable display. Use [Microsoft Purview service description](https://learn.microsoft.com/en-us/office365/servicedescriptions/microsoft-365-service-descriptions/microsoft-365-tenantlevel-services-licensing-guidance/microsoft-purview-service-description) for feature entitlements and the authorized solution-specific read permissions. Do not collect matched content, classifiers containing real samples, case material, individual audit events, keys or detailed user activity. Where the UI exposes such data, request an existing sanitized owner summary.

All checks in this domain are manual-only. No PowerShell session guard is assumed for this workload; a Graph or Exchange session does not establish the identity of a separate workload session.

## M365-ENC-001 — Sensitivity Label Inventory and Priority

Review the approved classification labels and their configured scope.

```text
1. View Information Protection labels and record sanitized label names, ordering and content/container scope.
2. Compare the label taxonomy and intended protection classes with the organizational baseline.
3. Distinguish labels that classify content from labels that also apply protection settings.
```

**Notes:** Manual-only. Tenant scope. A label name or priority alone is not encryption or evidence of application.

**References:** [Microsoft Learn — sensitivity labels](https://learn.microsoft.com/en-us/purview/sensitivity-labels)

## M365-ENC-002 — Sensitivity Label Publication and Defaults

Review which label policies are published and their configured defaults.

```text
1. View approved label policies, priority and assigned audience categories.
2. Review default labels, mandatory labeling and downgrade/removal justification settings where supported.
3. Compare assignment and exception summaries with intended user populations and applications.
```

**Notes:** Manual-only. Tenant scope. Publication is not proof of application; no group expansion or document access.

**References:** [Microsoft Learn — create sensitivity labels](https://learn.microsoft.com/en-us/purview/create-sensitivity-labels), [Microsoft Learn — sensitivity labels](https://learn.microsoft.com/en-us/purview/sensitivity-labels)

## M365-ENC-003 — Sensitivity Label Encryption and Rights

Review configured content encryption and usage permissions.

```text
1. Inspect existing sanitized encryption settings for selected labels.
2. Record assigned versus user-defined permissions, intended recipient classes, offline access and expiration settings.
3. Compare permitted rights, external recipients and exceptions with the data classification baseline.
```

**Notes:** Manual-only. Tenant scope. No opening protected content or copying recipient lists; supported rights depend on client and content type.

**References:** [Microsoft Learn — encryption sensitivity labels](https://learn.microsoft.com/en-us/purview/encryption-sensitivity-labels)

## M365-ENC-004 — Automatic Sensitivity Labeling Coverage

Review automatic and recommended labeling configuration.

```text
1. Obtain existing client-side and service-side labeling policy settings for approved locations.
2. Record conditions by category, policy mode, intended label, scope and priority.
3. Compare existing aggregate deployment evidence with intended coverage and documented limitations.
```

**Notes:** Manual-only. Tenant scope. No simulation, scanning, classifier sample retrieval or matched-content access.

**References:** [Microsoft Learn — apply sensitivity label automatically](https://learn.microsoft.com/en-us/purview/apply-sensitivity-label-automatically), [Microsoft Learn — sensitivity labels](https://learn.microsoft.com/en-us/purview/sensitivity-labels)

## M365-ENC-005 — Container Label Protection Settings

Review sensitivity labels for Teams, groups and SharePoint sites.

```text
1. Inspect existing container-scoped label settings for privacy, external sharing and applicable access controls.
2. Compare published settings with approved workspace categories and existing assignment summaries.
3. Correlate with M365-SPO and M365-TMS controls; record gaps between container and item-level protection.
```

**Notes:** Manual-only. Tenant scope. A container label does not automatically encrypt all files or messages within it.

**References:** [Microsoft Learn — sensitivity labels teams groups sites](https://learn.microsoft.com/en-us/purview/sensitivity-labels-teams-groups-sites)

## M365-ENC-006 — Service Encryption and Customer Key Coverage

Review the approved service encryption and key management model.

```text
1. Obtain existing service encryption architecture and Customer Key policy status evidence for applicable workloads.
2. Distinguish Microsoft-managed encryption from customer-managed data encryption policies and record assignment coverage.
3. Compare the deployed model, entitlement and policy health with approved data residency and key custody requirements.
```

**Notes:** Manual-only. Tenant scope. Azure key resource configuration belongs to Azure; no keys, key vault calls or key changes.

**References:** [Microsoft Learn — microsoft 365 service encryption](https://learn.microsoft.com/en-us/purview/microsoft-365-service-encryption), [Microsoft Learn — customer key overview](https://learn.microsoft.com/en-us/purview/customer-key-overview)

## M365-ENC-007 — Customer Key Lifecycle and Recovery Evidence

Review key custody and service continuity for Customer Key deployments.

```text
1. Request existing evidence of key ownership, separation of duties and recovery safeguards.
2. Review approved rotation and revocation procedures and aggregate status of required key dependencies.
3. Compare existing recovery readiness evidence and exceptions with service continuity requirements.
```

**Notes:** Manual-only. Landscape scope; separately authorize Azure or other key administration evidence. No key retrieval, rotation, revocation or recovery tests.

**References:** [Microsoft Learn — customer key overview](https://learn.microsoft.com/en-us/purview/customer-key-overview), [Microsoft Learn — microsoft 365 service encryption](https://learn.microsoft.com/en-us/purview/microsoft-365-service-encryption)

## M365-ENC-008 — Double Key Encryption Applicability and Dependencies

Review DKE deployment where required by the classification baseline.

```text
1. Obtain existing sanitized DKE label configuration and approved application coverage evidence.
2. Review external key service ownership, authentication boundaries, availability and recovery arrangements.
3. Compare documented feature limitations and business continuity dependencies with intended content coverage.
```

**Notes:** Manual-only. Landscape scope; separately authorize external service evidence. No DKE service contact, key access or decryption tests.

**References:** [Microsoft Learn — double key encryption setup](https://learn.microsoft.com/en-us/purview/double-key-encryption-setup), [Microsoft Learn — encryption sensitivity labels](https://learn.microsoft.com/en-us/purview/encryption-sensitivity-labels)

## M365-ENC-009 — Rights Management and Privileged Recovery Governance

Review the exceptional paths to access protected content.

```text
1. Obtain existing sanitized evidence of Rights Management super user governance and approved recovery/decryption procedures.
2. Distinguish ordinary label rights from authorized recovery and service inspection capabilities.
3. Compare privileged assignments, approvals, monitoring and periodic reviews with M365-PRV evidence.
```

**Notes:** Manual-only. Tenant scope. No super user activation, decryption, content inspection or changes to Rights Management.

**References:** [Microsoft Learn — encryption sensitivity labels](https://learn.microsoft.com/en-us/purview/encryption-sensitivity-labels), [Microsoft Learn — encryption](https://learn.microsoft.com/en-us/purview/encryption)
