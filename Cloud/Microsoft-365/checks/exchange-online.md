# Exchange Online

[Domain script](../scripts/exchange-online.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft 365 commercial cloud; automated checks in this domain use Exchange Online REST PowerShell (ExchangeOnlineManagement v3, PowerShell 7 version supported by the installed module). Use a dedicated trusted process with exactly one caller-established, authorized, unprefixed Exchange Online connection to the approved tenant; no delegated partner, Security & Compliance, remote PowerShell or other Exchange sessions. Verify the approved tenant GUID independently and replace the example GUID. The script checks connection tenant, endpoint, state and identity and binds imported commands to the session module before reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, connect, consent, activate roles or install modules during collection. Use least-privileged Exchange RBAC entries for each named cmdlet; View-Only Configuration / View-Only Organization Management are candidates, not a guarantee of cmdlet availability. Confirm roles, scopes and licensing with the owner using Microsoft's feature permissions and cmdlet permission guidance. Default runs only default checks; explicit `-CheckId` selects named automated checks, including approved opt-in checks. No intended target changes, message access, recipient enumeration, secrets, active tests or external follow-up. Exchange SDK handles service pagination and retries; no custom retries or completeness guarantee. Where supported, ResultSize is capped at 1000; a returned count of 1000 or more or a service warning aborts the check without releasing its rows. Policy inventories may require multiple management requests; use only approved scope, review protected local diagnostics and stop if collection exceeds the agreed time/resource budget. Commands retrieve configuration objects in process and emit selected metadata only; do not enable HTTP/debug tracing or record raw objects. Empty output, null values, denied access, warnings and unsupported features are not evidence of security. Manual checks require existing sanitized owner evidence or authorized read-only portal inspection; do not edit or save. Record UTC, repo revision, tenant, workload, scope, status and limitations; protect evidence outside the repository. See [connection metadata](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-connectioninformation), [Exchange feature permissions](https://learn.microsoft.com/en-us/exchange/permissions-exo/feature-permissions) and [cmdlet permission guidance](https://learn.microsoft.com/en-us/powershell/exchange/find-exchange-cmdlet-permissions).

Run `.\Cloud\Microsoft-365\scripts\exchange-online.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001` for default checks. For an individual check use the invocation below.

## M365-EXO-001 — Organization SMTP AUTH Configuration

Inspect the organization-wide authenticated SMTP submission setting.

```powershell
.\Cloud\Microsoft-365\scripts\exchange-online.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-EXO-001
```

**Notes:** Tenant scope. Mailbox-specific settings can override the organization setting. This flag does not establish which authentication protocols the service accepts or which clients actually connect. **Permissions:** Exchange read RBAC entry for `Get-TransportConfig`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — authenticated-client-smtp-submission](https://learn.microsoft.com/en-us/exchange/clients-and-mobile-in-exchange-online/authenticated-client-smtp-submission)

## M365-EXO-002 — Remote Domain Forwarding Policy

Inspect configured forwarding restrictions for remote domains.

```powershell
.\Cloud\Microsoft-365\scripts\exchange-online.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-EXO-002
```

**Notes:** Opt-in. Tenant scope. Domain names can expose business relationships. Evaluate together with outbound spam policy and mailbox/rule settings; this is not effective forwarding evidence. **Permissions:** Exchange read RBAC entry for `Get-RemoteDomain`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — set-remotedomain](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/set-remotedomain)

## M365-EXO-003 — Outbound Spam Automatic Forwarding Policy

Inspect the forwarding mode configured in outbound spam policies.

```powershell
.\Cloud\Microsoft-365\scripts\exchange-online.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-EXO-003
```

**Notes:** Opt-in. Tenant scope. Policy values require correlation with assigned rules and service interpretation of Automatic; do not infer recipient coverage from policy objects. **Permissions:** Exchange read RBAC entry for `Get-HostedOutboundSpamFilterPolicy`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — get-hostedoutboundspamfilterpolicy](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-hostedoutboundspamfilterpolicy), [Microsoft Learn — set-hostedoutboundspamfilterpolicy](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/set-hostedoutboundspamfilterpolicy)

## M365-EXO-004 — Organization Mailbox Auditing Configuration

Inspect the organization-level mailbox auditing switch.

```powershell
.\Cloud\Microsoft-365\scripts\exchange-online.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-EXO-004
```

**Notes:** Tenant scope. False indicates organization auditing on by default. Per-user audit bypass, audited actions, supported mailbox types and actual recorded events require separate evidence. Purview unified audit logging is a separate control. **Permissions:** Exchange read RBAC entry for `Get-OrganizationConfig`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — audit-mailboxes](https://learn.microsoft.com/en-us/purview/audit-mailboxes)

## M365-EXO-005 — Mailbox SMTP AUTH and Client Protocol Exceptions

Review approved mailbox-level overrides of client access configuration.

```text
1. Use existing sanitized Exchange owner evidence for explicitly approved mailbox identities from Get-CASMailbox.
2. Compare SmtpClientAuthenticationDisabled, POP/IMAP and applicable client access flags with the organization baseline.
3. Record null SMTP values as inheritance, not an enabled or disabled result.
```

**Notes:** Manual-only. Resource scope. Resource scope. Get-CASMailbox requires recipient read RBAC. No bulk recipient enumeration or login tests. Use only approved mailbox metadata.

**References:** [Microsoft Learn — authenticated-client-smtp-submission](https://learn.microsoft.com/en-us/exchange/clients-and-mobile-in-exchange-online/authenticated-client-smtp-submission), [Microsoft Learn — get-casmailbox](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-casmailbox)

## M365-EXO-006 — Mailbox and Inbox Rule Forwarding Evidence

Review mailbox-level and inbox-rule forwarding within approved mailboxes.

```text
1. Request existing sanitized owner evidence for mailbox forwarding status and inbox-rule forwarding/redirect actions for approved mailboxes.
2. Compare intended destination category (internal/external), owner approval and rule state with EXO-002 and EXO-003.
3. Record only counts and approved exceptions, not addresses or rule text.
```

**Notes:** Manual-only. Resource scope. Resource scope. No automated Get-InboxRule, mailbox content inspection, message sending or forwarding tests. Owner evidence must distinguish mailbox forwarding from inbox-rule actions.

**References:** [Microsoft Learn — configure-email-forwarding](https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/manage-user-mailboxes/configure-email-forwarding), [Microsoft Learn — get-inboxrule](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-inboxrule)

## M365-EXO-007 — Mailbox Delegation and Send Permissions

Inspect the assignment and ownership of mailbox delegation.

```text
1. For approved mailboxes, review existing sanitized Full Access, Send As and Send on Behalf assignment evidence.
2. Identify direct versus group-based assignments, inherited entries and approved shared mailbox access.
3. Ask the owner for existing effective membership evidence where required.
```

**Notes:** Manual-only. Resource scope. Resource scope. Recipient/permission read RBAC or owner evidence. No mailbox access, impersonation, group expansion across tenants or message sending.

**References:** [Microsoft Learn — manage-permissions-for-recipients](https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/manage-permissions-for-recipients)

## M365-EXO-008 — Mail Flow Rule Governance

Review configured transport rule order, mode and security-relevant actions.

```text
1. In the approved Exchange admin center, view Mail flow > Rules or obtain sanitized rule metadata.
2. Inspect state, priority, mode, exceptions and actions affecting filtering, redirection or external delivery.
3. Correlate with approved business purpose and expiry/review dates.
```

**Notes:** Manual-only. Tenant scope. Use read-only mail flow configuration access. Do not export full rule predicates, regular expressions, recipient addresses or message content. Do not run rule tests.

**References:** [Microsoft Learn — manage-mail-flow-rules](https://learn.microsoft.com/en-us/exchange/security-and-compliance/mail-flow-rules/manage-mail-flow-rules)

## M365-EXO-009 — Connector Authentication and Transport Policy

Review mail flow connectors and their approved trust boundaries.

```text
1. View Mail flow > Connectors in the approved Exchange admin center or request sanitized owner evidence.
2. Record direction, enabled state, TLS requirements and whether certificate or address restrictions are configured.
3. Compare with approved hybrid/gateway architecture and existing operational evidence.
```

**Notes:** Manual-only. Tenant scope. Do not retain internal endpoints, certificate private material or full address lists. No connector validation, remote connections or SMTP tests.

**References:** [Microsoft Learn — use-connectors-to-configure-mail-flow](https://learn.microsoft.com/en-us/exchange/mail-flow-best-practices/use-connectors-to-configure-mail-flow)

## M365-EXO-010 — Mailbox Auditing Exceptions and Action Coverage

Review whether mailbox auditing has exceptions or incomplete action coverage.

```text
1. Request existing sanitized mailbox audit bypass and audited-action configuration for approved identities and mailbox types.
2. Compare owner, delegate and admin action coverage with EXO-004 and the relevant service support matrix.
3. Record exception authorization and known gaps; refer actual event and retention evidence to the LOG domain.
```

**Notes:** Manual-only. Resource scope. Resource scope. AuditEnabled alone is not reliable proof of effective auditing. No raw audit searches, message content or mailbox enumeration.

**References:** [Microsoft Learn — audit-mailboxes](https://learn.microsoft.com/en-us/purview/audit-mailboxes)
