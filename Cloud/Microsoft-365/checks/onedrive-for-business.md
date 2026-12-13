# OneDrive for Business

**Scope and prerequisites:** Microsoft 365 commercial cloud. Manual checks use existing sanitized owner evidence or read-only inspection in the explicitly authorized workload administration center. Independently confirm the expected tenant GUID, workload, approved region (including Multi-Geo where relevant) and resource scope before viewing settings; stop on ambiguity. Do not switch tenants or regions, establish new connections, request elevated roles, change/save settings or launch diagnostics. Use the least-privileged authorized viewer; where the product requires a write-capable role or the view is unavailable, obtain existing owner evidence rather than elevating access. Verify licensing and feature availability with the owner. Never collect actual documents, mailbox contents, chats, meeting links, recordings, credentials, access tokens or live sharing links. Use sanitized identifiers or aggregate counts, not full membership/permission exports. Record UTC, repo revision, tenant, workload, authorized scope, collection status, source and limitations; store evidence outside the repository. A missing setting, inaccessible view or empty result is not proof of security. Do not infer enforcement from configuration alone. UI navigation varies by release and tenant; do not substitute a write action for an unavailable display.

All checks in this domain are manual-only. No PowerShell session guard is assumed for this workload; a Graph or Exchange session does not establish the identity of a separate workload session.

## M365-ODB-001 — OneDrive External Sharing Ceiling

Review the OneDrive-specific organization sharing limit.

```text
1. In the approved SharePoint admin center, view Policies > Sharing and record the OneDrive external sharing setting.
2. Compare with the SharePoint ceiling and approved policy for personal work storage.
3. Review owner evidence of approved geography-specific applicability where relevant.
```

**Notes:** Manual-only. Tenant scope. OneDrive cannot be more permissive than the SharePoint organization sharing setting; this does not establish individual OneDrive permissions.

**References:** [Microsoft Learn — SharePoint and OneDrive sharing settings](https://learn.microsoft.com/en-us/sharepoint/turn-external-sharing-on-or-off)

## M365-ODB-002 — OneDrive Link Defaults and Expiration

Review link defaults and anonymous-link lifetime for OneDrive.

```text
1. View the applicable sharing link defaults, permissions and Anyone-link expiration settings for OneDrive using existing approved configuration evidence.
2. Distinguish shared tenant defaults from OneDrive-specific settings and approved per-resource overrides.
3. Compare with the approved personal storage sharing baseline; reuse M365-SPO-002 and M365-SPO-003 for shared configuration evidence.
```

**Notes:** Manual-only. Tenant scope. Do not produce links or access files; defaults do not prove that more permissive allowed links are unused.

**References:** [Microsoft Learn — SharePoint and OneDrive sharing settings](https://learn.microsoft.com/en-us/sharepoint/turn-external-sharing-on-or-off), [Microsoft Learn — Unauthenticated sharing](https://learn.microsoft.com/en-us/microsoft-365/solutions/best-practices-anonymous-sharing), [Microsoft Learn — Site sharing settings](https://learn.microsoft.com/en-us/sharepoint/change-external-sharing-site)

## M365-ODB-003 — OneDrive Access Restrictions

Review organization and individual OneDrive access restriction policies.

```text
1. Request existing evidence of organization-level access restriction by security group and any approved individual OneDrive site access policy.
2. Compare group references, exception ownership and licensed applicability with the approved population.
3. Distinguish access eligibility from sharing permission and record missing evidence separately.
```

**Notes:** Manual-only. Tenant scope. Tenant scope; individual policy examples require separately approved resource scope. No group expansion or test access. SharePoint Advanced Management prerequisites can apply.

**References:** [Microsoft Learn — OneDrive access restriction](https://learn.microsoft.com/en-us/sharepoint/limit-access), [Microsoft Learn — Individual OneDrive access restriction](https://learn.microsoft.com/en-us/sharepoint/onedrive-site-access-restriction)

## M365-ODB-004 — OneDrive Sync Boundary

Review sync restrictions for managed devices and approved organizations.

```text
1. View SharePoint admin center sync settings or existing owner evidence of domain-joined computer restrictions.
2. Review existing endpoint policy evidence for tenant allow/block lists and personal account sync controls where deployed.
3. Compare with Entra device-based access policy; distinguish domain-joined controls from Entra-only device scenarios.
```

**Notes:** Manual-only. Tenant scope. Tenant and endpoint evidence correlation only; endpoint configuration is outside direct Microsoft 365 collection. Do not start a sync or install a client.

**References:** [Microsoft Learn — Domain-joined sync restrictions](https://learn.microsoft.com/en-us/sharepoint/allow-syncing-only-on-specific-domains), [Microsoft Learn — OneDrive sync policies](https://learn.microsoft.com/en-us/sharepoint/use-group-policy)

## M365-ODB-005 — OneDrive Unmanaged Access and Download Restrictions

Review access to an approved OneDrive from unmanaged devices.

```text
1. Reuse M365-SPO-007 for organization policy and request sanitized evidence of the approved OneDrive-specific access or download restriction.
2. Review the configured block or web-only mode, exemptions and any app-only limitations.
3. Compare with the applicable Entra policy and existing assignment evidence.
```

**Notes:** Manual-only. Resource scope. Resource scope. Do not open the personal site, download, print or sync. Feature entitlement and policy precedence matter.

**References:** [Microsoft Learn — Unmanaged device access](https://learn.microsoft.com/en-us/sharepoint/control-access-from-unmanaged-devices), [Microsoft Learn — Block download policy](https://learn.microsoft.com/en-us/sharepoint/block-download-from-sites)

## M365-ODB-006 — Deleted User OneDrive Retention

Review retention duration after account deletion.

```text
1. View the retention setting for deleted users in the SharePoint admin center or obtain existing evidence.
2. Compare duration with offboarding, legal hold and records obligations; record any documented precedence of Purview retention.
3. Review existing owner evidence for lifecycle handling without accessing deleted-user content.
```

**Notes:** Manual-only. Tenant scope. Account deletion and license removal are different lifecycle events. Retention does not establish backup or recoverability; detailed Purview retention belongs to GOV.

**References:** [Microsoft Learn — Retention for deleted users](https://learn.microsoft.com/en-us/sharepoint/set-retention), [Microsoft Learn — OneDrive retention and deletion](https://learn.microsoft.com/en-us/sharepoint/retention-and-deletion)

## M365-ODB-007 — Offboarding Access Delegation

Review access delegation when a OneDrive owner leaves.

```text
1. Obtain existing user-profile administration evidence for access delegation and fallback secondary owner handling.
2. Review manager/secondary-owner approval, access duration and revocation evidence for an approved offboarding case.
3. Record missing owner mapping and exception handling without collecting personal identifiers beyond the approved case.
```

**Notes:** Manual-only. Tenant scope. No ownership changes, manager reassignment or access to a former employee’s files. Use sanitized evidence only.

**References:** [Microsoft Learn — OneDrive retention and deletion](https://learn.microsoft.com/en-us/sharepoint/retention-and-deletion), [Microsoft Learn — Manage user profiles](https://learn.microsoft.com/en-us/sharepoint/manage-user-profiles)

## M365-ODB-008 — Personal Site Administration and Provisioning Governance

Review provisioning eligibility and privileged access to personal sites.

```text
1. Obtain existing evidence of who may create OneDrive sites and the process for assigning additional site collection administrators.
2. For one explicitly approved resource, review a sanitized owner/admin role summary and time-limited support access evidence.
3. Compare provisioning, exception approvals and removal of temporary access with the approved baseline.
```

**Notes:** Manual-only. Tenant scope. Tenant scope with separately approved resource evidence. Do not grant yourself access or enumerate users/personal sites.

**References:** [Microsoft Learn — Manage user profiles](https://learn.microsoft.com/en-us/sharepoint/manage-user-profiles)

