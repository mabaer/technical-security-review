# Microsoft Teams

**Scope and prerequisites:** Microsoft 365 commercial cloud. Manual checks use existing sanitized owner evidence or read-only inspection in the explicitly authorized workload administration center. Independently confirm the expected tenant GUID, workload, approved region (including Multi-Geo where relevant) and resource scope before viewing settings; stop on ambiguity. Do not switch tenants or regions, establish new connections, request elevated roles, change/save settings or launch diagnostics. Use the least-privileged authorized viewer; where the product requires a write-capable role or the view is unavailable, obtain existing owner evidence rather than elevating access. Verify licensing and feature availability with the owner. Never collect actual documents, mailbox contents, chats, meeting links, recordings, credentials, access tokens or live sharing links. Use sanitized identifiers or aggregate counts, not full membership/permission exports. Record UTC, repo revision, tenant, workload, authorized scope, collection status, source and limitations; store evidence outside the repository. A missing setting, inaccessible view or empty result is not proof of security. Do not infer enforcement from configuration alone. UI navigation varies by release and tenant; do not substitute a write action for an unavailable display.

All checks in this domain are manual-only. No PowerShell session guard is assumed for this workload; a Graph or Exchange session does not establish the identity of a separate workload session.

## M365-TMS-001 — External Federation Policy

Review Teams external chat and meeting federation settings.

```text
1. View external access settings in the approved Teams admin center.
2. Record organization trust mode, allowed/blocked domain handling and consumer/unmanaged account settings where applicable.
3. Review approved user/group external access policy overrides and compare with authorized collaboration requirements.
```

**Notes:** Manual-only. Tenant scope. Federation is distinct from guest access, shared channels and anonymous join. No external chat or tenant contact.

**References:** [Microsoft Learn — Teams external access](https://learn.microsoft.com/en-us/microsoftteams/trusted-organizations-external-meetings-chat), [Microsoft Learn — Teams settings and policies reference](https://learn.microsoft.com/en-us/microsoftteams/settings-policies-reference)

## M365-TMS-002 — Guest Access Policy

Review Teams guest capabilities.

```text
1. View guest access settings in the approved Teams admin center.
2. Compare enabled calling, meeting and messaging capabilities with the approved guest baseline.
3. Correlate with Entra guest lifecycle and SharePoint external sharing; record dependencies that are not verified.
```

**Notes:** Manual-only. Tenant scope. A tenant toggle is not proof of actual guest membership or access to team files. No invitations or guest sign-ins.

**References:** [Microsoft Learn — Teams guest access](https://learn.microsoft.com/en-us/microsoftteams/guest-access), [Microsoft Learn — Teams settings and policies reference](https://learn.microsoft.com/en-us/microsoftteams/settings-policies-reference)

## M365-TMS-003 — Shared Channel External Collaboration

Review policy for external shared-channel participation.

```text
1. View applicable Teams policies for creating shared channels, inviting external users and joining external shared channels.
2. Correlate approved partner settings with Entra B2B direct connect inbound/outbound policy and approved SharePoint site controls.
3. Record approved exceptions and existing channel owner evidence without enumerating channel participants.
```

**Notes:** Manual-only. Tenant scope. Cross-tenant policy evidence only; no connection to partner tenants or channels. Shared channels do not use ordinary guest accounts.

**References:** [Microsoft Learn — Teams shared channels](https://learn.microsoft.com/en-us/microsoftteams/shared-channels), [Microsoft Learn — Teams settings and policies reference](https://learn.microsoft.com/en-us/microsoftteams/settings-policies-reference)

## M365-TMS-004 — Anonymous Meeting Participation

Review anonymous meeting and event entry policy.

```text
1. View organization-level anonymous join settings and applicable meeting/event policy controls for approved organizer populations.
2. Record unverified join and email-verification requirements where available, including policy exceptions.
3. Compare with external access and guest settings; note organizer policy precedence.
```

**Notes:** Manual-only. Tenant scope. Do not create or join meetings to test behavior. Verification options and organizer policy depend on feature availability.

**References:** [Microsoft Learn — Anonymous meeting access](https://learn.microsoft.com/en-us/microsoftteams/anonymous-users-in-meetings)

## M365-TMS-005 — Meeting Lobby and Presentation Permissions

Review meeting admission and participant privilege defaults.

```text
1. View relevant meeting policies for lobby bypass, admission and anonymous/dial-in meeting start.
2. Review presenter defaults and restrictions on external participants taking control or sharing content where exposed.
3. Compare policy assignments with approved sensitive-meeting profiles and organizer override constraints.
```

**Notes:** Manual-only. Tenant scope. Defaults may be editable by organizers; use existing evidence of locked settings or meeting templates when applicable. No meeting links or calls.

**References:** [Microsoft Learn — Meeting lobby options](https://learn.microsoft.com/en-us/microsoftteams/who-can-bypass-meeting-lobby), [Microsoft Learn — Teams settings and policies reference](https://learn.microsoft.com/en-us/microsoftteams/settings-policies-reference)

## M365-TMS-006 — External Meeting Join and Chat Restrictions

Review joining and chatting in meetings hosted outside the organization.

```text
1. View applicable external meeting join and external meeting chat policies.
2. Compare allowed external organizer types, trusted domains and untrusted-organization chat restrictions against the approved baseline.
3. Note limitations for anonymous participation and guests signed into another tenant.
```

**Notes:** Manual-only. Tenant scope. Policies for signed-in users do not necessarily block anonymous participation. No external meeting tests or message retrieval.

**References:** [Microsoft Learn — External meeting join](https://learn.microsoft.com/en-us/microsoftteams/external-meeting-join), [Microsoft Learn — Teams settings and policies reference](https://learn.microsoft.com/en-us/microsoftteams/settings-policies-reference)

## M365-TMS-007 — Recording and Transcription Governance

Review who may record or transcribe meetings and events.

```text
1. View relevant meeting recording and transcription policies and participant agreement requirements where supported.
2. Review recording expiration and owner evidence of access restrictions on the resulting OneDrive/SharePoint files.
3. Distinguish meeting policies from calling policies and Purview retention or eDiscovery requirements.
```

**Notes:** Manual-only. Tenant scope. No recordings, transcripts or meeting content; policy configuration is not proof that existing artifacts have appropriate permissions.

**References:** [Microsoft Learn — Meeting recording policies](https://learn.microsoft.com/en-us/microsoftteams/meeting-recording), [Microsoft Learn — Recording and transcription overview](https://learn.microsoft.com/en-us/microsoftteams/recording-transcription-overview)

## M365-TMS-008 — Application Availability and Consent Boundaries

Review which Teams apps and agents are permitted.

```text
1. View Teams apps > Manage apps and identify whether app-centric management, unified app management or legacy app permission policies apply.
2. Review approved app availability, third-party restrictions and selected user/group assignments; compare with integrated app and Entra consent evidence.
3. Record exceptions, ownership and current migration state without opening or installing apps.
```

**Notes:** Manual-only. Tenant scope. Availability is distinct from OAuth consent and effective data permissions. Review the applicable management model rather than assuming legacy policies are active.

**References:** [Microsoft Learn — App-centric management](https://learn.microsoft.com/en-us/microsoftteams/app-centric-management), [Microsoft Learn — Teams settings and policies reference](https://learn.microsoft.com/en-us/microsoftteams/settings-policies-reference)

## M365-TMS-009 — Custom Application and Setup Policy

Review custom app upload, installation and setup policy governance.

```text
1. View approved app setup policies and relevant custom app upload controls.
2. Compare allowed publishers, upload eligibility, pinned/installed app assignments and exception approvals with the baseline.
3. Correlate with M365-TMS-008 and Entra application governance.
```

**Notes:** Manual-only. Tenant scope. Pinning, installation and availability are different controls. Do not upload, sideload, pin or install anything.

**References:** [Microsoft Learn — App setup policies](https://learn.microsoft.com/en-us/microsoftteams/teams-app-setup-policies), [Microsoft Learn — App-centric management](https://learn.microsoft.com/en-us/microsoftteams/app-centric-management)

## M365-TMS-010 — Effective Teams Policy Assignment Evidence

Review policy precedence for approved representative accounts.

```text
1. Obtain existing sanitized assignment evidence for approved representative user categories and relevant policy types.
2. Compare direct assignments, group assignment ranks and Global defaults; review conflicting or pending assignments.
3. Correlate the resultant policy with the configuration collected in this domain and record unsupported policy types.
```

**Notes:** Manual-only. Resource scope. Resource scope. Use existing evidence rather than enumerating all users/groups or triggering policy changes; assignment does not establish runtime enforcement.

**References:** [Microsoft Learn — Teams policy assignment precedence](https://learn.microsoft.com/en-us/microsoftteams/policy-assignment-overview)

