# SharePoint Online

**Scope and prerequisites:** Microsoft 365 commercial cloud. Manual checks use existing sanitized owner evidence or read-only inspection in the explicitly authorized workload administration center. Independently confirm the expected tenant GUID, workload, approved region (including Multi-Geo where relevant) and resource scope before viewing settings; stop on ambiguity. Do not switch tenants or regions, establish new connections, request elevated roles, change/save settings or launch diagnostics. Use the least-privileged authorized viewer; where the product requires a write-capable role or the view is unavailable, obtain existing owner evidence rather than elevating access. Verify licensing and feature availability with the owner. Never collect actual documents, mailbox contents, chats, meeting links, recordings, credentials, access tokens or live sharing links. Use sanitized identifiers or aggregate counts, not full membership/permission exports. Record UTC, repo revision, tenant, workload, authorized scope, collection status, source and limitations; store evidence outside the repository. A missing setting, inaccessible view or empty result is not proof of security. Do not infer enforcement from configuration alone. UI navigation varies by release and tenant; do not substitute a write action for an unavailable display.

All checks in this domain are manual-only. No PowerShell session guard is assumed for this workload; a Graph or Exchange session does not establish the identity of a separate workload session.

## M365-SPO-001 — Organization Sharing Boundary

Review the maximum external sharing level for SharePoint.

```text
1. In the approved SharePoint admin center, view Policies > Sharing and record the SharePoint external sharing level.
2. Compare the selected level with the approved collaboration baseline and identify whether anonymous links, new guests or only existing guests are permitted.
3. Correlate with Entra external collaboration settings and the narrower site policy in M365-SPO-006.
```

**Notes:** Manual-only. Tenant scope. The organization setting is a ceiling, not an inventory of actual shares; do not change sharing levels. OneDrive has its own ceiling (M365-ODB-001).

**References:** [Microsoft Learn — SharePoint and OneDrive sharing settings](https://learn.microsoft.com/en-us/sharepoint/turn-external-sharing-on-or-off), [Microsoft Learn — Site sharing settings](https://learn.microsoft.com/en-us/sharepoint/change-external-sharing-site)

## M365-SPO-002 — Default Sharing Link and Permission

Review the link type and permission presented by default.

```text
1. View the default file and folder link type and default view/edit permission in the approved sharing policy.
2. Compare with data classification and the approved collaboration baseline; distinguish existing-access links from links that grant new access.
3. Review approved site overrides using M365-SPO-006.
```

**Notes:** Manual-only. Tenant scope. A default is not an enforcement boundary; users may select other allowed link types. Do not generate or copy sharing URLs.

**References:** [Microsoft Learn — SharePoint and OneDrive sharing settings](https://learn.microsoft.com/en-us/sharepoint/turn-external-sharing-on-or-off), [Microsoft Learn — Site sharing settings](https://learn.microsoft.com/en-us/sharepoint/change-external-sharing-site), [Microsoft Learn — Unauthenticated sharing](https://learn.microsoft.com/en-us/microsoft-365/solutions/best-practices-anonymous-sharing)

## M365-SPO-003 — Anonymous Link Expiration and Permissions

Review constraints applied to Anyone links.

```text
1. View organization-level Anyone-link expiration and allowed file/folder permissions, where exposed.
2. Compare expiration and view/edit restrictions with the approved exception policy; note sites with separately approved overrides.
3. Use existing aggregate owner evidence to distinguish configured limits from previously issued links.
```

**Notes:** Manual-only. Tenant scope. Not applicable only where anonymous sharing is prohibited for the assessed scope; existing links and policy transitions require separate evidence. Never open a link to test access.

**References:** [Microsoft Learn — SharePoint and OneDrive sharing settings](https://learn.microsoft.com/en-us/sharepoint/turn-external-sharing-on-or-off), [Microsoft Learn — Unauthenticated sharing](https://learn.microsoft.com/en-us/microsoft-365/solutions/best-practices-anonymous-sharing)

## M365-SPO-004 — External Sharing Domain and Sharer Restrictions

Review organization controls over external recipients and who may share.

```text
1. View allowed/blocked sharing domain settings and any restriction of external sharing to approved security groups.
2. Record the restriction mode, number of approved groups/domains and ownership of exceptions; retain identifiers only if necessary.
3. Compare with Entra guest invitation restrictions and approved site-level domain rules.
```

**Notes:** Manual-only. Tenant scope. Domain restrictions do not authenticate anonymous link recipients. Group eligibility is distinct from membership and effective sharing rights. Do not enumerate group members.

**References:** [Microsoft Learn — Sharing domain restrictions](https://learn.microsoft.com/en-us/sharepoint/restricted-domains-sharing), [Microsoft Learn — External sharing security groups](https://learn.microsoft.com/en-us/sharepoint/manage-security-groups), [Microsoft Learn — SharePoint and OneDrive sharing settings](https://learn.microsoft.com/en-us/sharepoint/turn-external-sharing-on-or-off)

## M365-SPO-005 — Guest Expiration and Reauthentication Policy

Review time limits for guest access and verification where supported.

```text
1. View external guest access expiration and verification-code reauthentication settings in the sharing policy.
2. Compare periods and applicable identity types with the approved guest lifecycle baseline.
3. Review existing owner evidence for site-specific expiration overrides and renewal governance.
```

**Notes:** Manual-only. Tenant scope. Guest expiration is not equivalent to deleting the Entra guest account or revoking every grant. Verification settings apply only to the relevant sharing mechanism.

**References:** [Microsoft Learn — SharePoint and OneDrive sharing settings](https://learn.microsoft.com/en-us/sharepoint/turn-external-sharing-on-or-off), [Microsoft Learn — Site sharing settings](https://learn.microsoft.com/en-us/sharepoint/change-external-sharing-site)

## M365-SPO-006 — Selected Site Sharing Overrides

Review resource-specific sharing settings for one approved site.

```text
1. In the approved SharePoint admin center, select only the preapproved site from Active sites and view its sharing settings without saving.
2. Record external sharing level, applicable link defaults, expiration and domain overrides; compare with the organization ceiling.
3. Compare with the site classification and approved exception record; use existing owner evidence for Multi-Geo or settings not visible in the selected region.
```

**Notes:** Manual-only. Resource scope. Resource scope. Do not enumerate all sites, visit site content or copy live sharing links. Effective sharing is also affected by identity, group and item permissions.

**References:** [Microsoft Learn — Site sharing settings](https://learn.microsoft.com/en-us/sharepoint/change-external-sharing-site), [Microsoft Learn — Sharing domain restrictions](https://learn.microsoft.com/en-us/sharepoint/restricted-domains-sharing)

## M365-SPO-007 — Unmanaged Device and Session Restrictions

Review SharePoint workload access controls for unmanaged devices.

```text
1. View Policies > Access control and the unmanaged device setting for the approved tenant.
2. Review existing evidence of any selected site override and the applicable Entra Conditional Access policy; distinguish block from limited web access.
3. Review approved client limitations and exceptions; record whether evidence of actual policy assignment exists.
```

**Notes:** Manual-only. Tenant scope. Do not change the setting (which can create or modify Conditional Access), initiate sign-ins or download files. Licensing and client support affect enforcement.

**References:** [Microsoft Learn — Unmanaged device access](https://learn.microsoft.com/en-us/sharepoint/control-access-from-unmanaged-devices)

## M365-SPO-008 — Restricted Site Access and Download Policy

Review enhanced access controls on approved sensitive sites.

```text
1. Obtain existing site-level restricted access and block-download configuration evidence for one approved sensitive site.
2. Review allowed access-group references, download exemptions and delegated policy administration; compare with the approved classification.
3. Correlate with ordinary site permissions and any label-driven settings; note applicability and licensing separately.
```

**Notes:** Manual-only. Resource scope. Resource scope. Restricted access is an additional gate, not a grant. Block-download policies have exclusions, including certain app-only access. No membership enumeration or document tests.

**References:** [Microsoft Learn — Restricted site access](https://learn.microsoft.com/en-us/sharepoint/restricted-access-control), [Microsoft Learn — Block download policy](https://learn.microsoft.com/en-us/sharepoint/block-download-from-sites)

## M365-SPO-009 — Site Ownership and Permission Governance

Review control of site-level permissions and existing sharing exceptions.

```text
1. Request a sanitized permission summary for one approved site, including owners, site administrators, groups and approved unique-permission exceptions.
2. Review inheritance boundaries and whether group-connected or channel-connected sites have separate owners or permission rules.
3. Compare owner accountability, guest access and review cadence against the approved site classification.
```

**Notes:** Manual-only. Resource scope. Resource scope. Use owner evidence rather than opening documents, recursively expanding permissions or collecting sharing URLs. Sharing configuration alone cannot establish effective item access.

**References:** [Microsoft Learn — Site sharing settings](https://learn.microsoft.com/en-us/sharepoint/change-external-sharing-site), [Microsoft Learn — Restricted site access](https://learn.microsoft.com/en-us/sharepoint/restricted-access-control), [Microsoft Learn — Teams shared channels](https://learn.microsoft.com/en-us/microsoftteams/shared-channels)

