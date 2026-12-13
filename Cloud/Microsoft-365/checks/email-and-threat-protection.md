# Email and Threat Protection

[Domain script](../scripts/email-and-threat-protection.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft 365 commercial cloud; automated checks in this domain use Exchange Online REST PowerShell (ExchangeOnlineManagement v3, PowerShell 7 version supported by the installed module). Use a dedicated trusted process with exactly one caller-established, authorized, unprefixed Exchange Online connection to the approved tenant; no delegated partner, Security & Compliance, remote PowerShell or other Exchange sessions. Verify the approved tenant GUID independently and replace the example GUID. The script checks connection tenant, endpoint, state and identity and binds imported commands to the session module before reads; this is a context guard, not token or effective-access validation. Do not change context concurrently, switch tenants, connect, consent, activate roles or install modules during collection. Use least-privileged Exchange RBAC entries for each named cmdlet; View-Only Configuration / View-Only Organization Management are candidates, not a guarantee of cmdlet availability. Confirm roles, scopes and licensing with the owner using Microsoft's feature permissions and cmdlet permission guidance. Default runs only default checks; explicit `-CheckId` selects named automated checks, including approved opt-in checks. No intended target changes, message access, recipient enumeration, secrets, active tests or external follow-up. Exchange SDK handles service pagination and retries; no custom retries or completeness guarantee. Where supported, ResultSize is capped at 1000; a returned count of 1000 or more or a service warning aborts the check without releasing its rows. Policy inventories may require multiple management requests; use only approved scope, review protected local diagnostics and stop if collection exceeds the agreed time/resource budget. Commands retrieve configuration objects in process and emit selected metadata only; do not enable HTTP/debug tracing or record raw objects. Empty output, null values, denied access, warnings and unsupported features are not evidence of security. Manual checks require existing sanitized owner evidence or authorized read-only portal inspection; do not edit or save. Record UTC, repo revision, tenant, workload, scope, status and limitations; protect evidence outside the repository. See [connection metadata](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-connectioninformation), [Exchange feature permissions](https://learn.microsoft.com/en-us/exchange/permissions-exo/feature-permissions) and [cmdlet permission guidance](https://learn.microsoft.com/en-us/powershell/exchange/find-exchange-cmdlet-permissions).

This domain has no default automated checks. Select an individually approved automated check ID using the invocation below.

## M365-PRO-001 — Inbound Anti-Spam Policy Configuration

Review selected configured anti-spam and phishing disposition settings.

```powershell
.\Cloud\Microsoft-365\scripts\email-and-threat-protection.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-PRO-001
```

**Notes:** Opt-in. Tenant scope. No sender/domain allowlists or recipient assignments emitted. Correlate policy priority, presets and assignments before interpreting coverage. **Permissions:** Exchange read RBAC entry for `Get-HostedContentFilterPolicy`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — anti-spam-policies-configure](https://learn.microsoft.com/en-us/defender-office-365/anti-spam-policies-configure), [Microsoft Learn — set-hostedcontentfilterpolicy](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/set-hostedcontentfilterpolicy), [Microsoft Learn — how-policies-and-protections-are-combined](https://learn.microsoft.com/en-us/defender-office-365/how-policies-and-protections-are-combined)

## M365-PRO-002 — Anti-Malware Policy Configuration

Review configured common attachment filtering and file-type disposition.

```powershell
.\Cloud\Microsoft-365\scripts\email-and-threat-protection.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-PRO-002
```

**Notes:** Opt-in. Tenant scope. File-type list and policy targeting are omitted. Feature or property absence must not be interpreted as disabled protection. **Permissions:** Exchange read RBAC entry for `Get-MalwareFilterPolicy`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — anti-malware-policies-configure](https://learn.microsoft.com/en-us/defender-office-365/anti-malware-policies-configure), [Microsoft Learn — how-policies-and-protections-are-combined](https://learn.microsoft.com/en-us/defender-office-365/how-policies-and-protections-are-combined)

## M365-PRO-003 — Anti-Phishing Policy Configuration

Review configured spoof and mailbox intelligence protection settings.

```powershell
.\Cloud\Microsoft-365\scripts\email-and-threat-protection.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-PRO-003
```

**Notes:** Opt-in. Tenant scope. Mailbox intelligence and impersonation features depend on Defender licensing. No target identities or domains emitted. Settings alone do not prove enforcement. **Permissions:** Exchange read RBAC entry for `Get-AntiPhishPolicy`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — get-antiphishpolicy](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-antiphishpolicy), [Microsoft Learn — set-antiphishpolicy](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/set-antiphishpolicy), [Microsoft Learn — how-policies-and-protections-are-combined](https://learn.microsoft.com/en-us/defender-office-365/how-policies-and-protections-are-combined)

## M365-PRO-004 — Safe Links Policy Configuration

Review selected Safe Links protection and click-through settings.

```powershell
.\Cloud\Microsoft-365\scripts\email-and-threat-protection.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-PRO-004
```

**Notes:** Opt-in. Tenant scope. Defender for Office 365 Plan 1 or higher as applicable. No excluded URLs or targeted recipients emitted. Built-in and preset policy applicability requires separate review. **Permissions:** Exchange read RBAC entry for `Get-SafeLinksPolicy`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — safe-links-policies-configure](https://learn.microsoft.com/en-us/defender-office-365/safe-links-policies-configure), [Microsoft Learn — how-policies-and-protections-are-combined](https://learn.microsoft.com/en-us/defender-office-365/how-policies-and-protections-are-combined)

## M365-PRO-005 — Safe Attachments Policy Configuration

Review configured Safe Attachments enablement and disposition.

```powershell
.\Cloud\Microsoft-365\scripts\email-and-threat-protection.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-PRO-005
```

**Notes:** Opt-in. Tenant scope. Defender for Office 365 Plan 1 or higher as applicable. Do not infer rule state from policy Enable alone. No redirect addresses or attachment content emitted. **Permissions:** Exchange read RBAC entry for `Get-SafeAttachmentPolicy`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — set-safeattachmentpolicy](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/set-safeattachmentpolicy), [Microsoft Learn — safe-attachments-policies-configure](https://learn.microsoft.com/en-us/defender-office-365/safe-attachments-policies-configure), [Microsoft Learn — how-policies-and-protections-are-combined](https://learn.microsoft.com/en-us/defender-office-365/how-policies-and-protections-are-combined)

## M365-PRO-006 — DKIM Signing Configuration

Review configured DKIM signing status for mail domains.

```powershell
.\Cloud\Microsoft-365\scripts\email-and-threat-protection.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -CheckId M365-PRO-006
```

**Notes:** Opt-in. Tenant scope. Domain identifiers are sensitive. This is local configuration evidence, not proof of DNS publication, key validity or successful signing; no external DNS lookups. **Permissions:** Exchange read RBAC entry for `Get-DkimSigningConfig`; confirm actual role and scope with owner. Licensing: Exchange Online and applicable feature entitlement; missing permissions or features are not disabled settings.

**References:** [Microsoft Learn — get-dkimsigningconfig](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/get-dkimsigningconfig), [Microsoft Learn — email-authentication-dkim-configure](https://learn.microsoft.com/en-us/defender-office-365/email-authentication-dkim-configure)

## M365-PRO-007 — Preset and Custom Threat Policy Assignment

Determine how existing threat policy assignments and precedence affect coverage.

```text
1. In Defender, view Email & collaboration > Policies & rules > Threat policies, including preset security policies.
2. Review Standard, Strict, Built-in and custom policy coverage, rule state, priority and exceptions using existing sanitized assignment summaries.
3. Compare approved user populations and applicable licenses without expanding groups.
```

**Notes:** Manual-only. Tenant scope. Read-only Defender policy access or owner evidence. Policy objects alone do not prove applicability. Do not enable presets, edit rules or export user lists.

**References:** [Microsoft Learn — preset-security-policies](https://learn.microsoft.com/en-us/defender-office-365/preset-security-policies), [Microsoft Learn — how-policies-and-protections-are-combined](https://learn.microsoft.com/en-us/defender-office-365/how-policies-and-protections-are-combined)

## M365-PRO-008 — SPF DKIM and DMARC Publication Evidence

Review existing authoritative DNS and email authentication evidence.

```text
1. Obtain existing sanitized DNS records or owner reports for approved sending and parked domains.
2. Review SPF authorization, DKIM publication and DMARC alignment, policy and percentage where applicable.
3. Compare with approved sender inventory and PRO-006.
```

**Notes:** Manual-only. Tenant scope. No live DNS queries, third-party lookups, message transmission or header export. DNS configuration does not prove message-level authentication success.

**References:** [Microsoft Learn — email-authentication-about](https://learn.microsoft.com/en-us/defender-office-365/email-authentication-about), [Microsoft Learn — email-authentication-dmarc-configure](https://learn.microsoft.com/en-us/defender-office-365/email-authentication-dmarc-configure)

## M365-PRO-009 — Threat Protection Allow and Bypass Governance

Review approval and lifecycle of filtering exceptions.

```text
1. Obtain sanitized configuration summaries for Tenant Allow/Block List, spoof overrides, connection filter allowlists and custom policy exclusions.
2. Correlate with EXO-008 mail flow rule evidence and review scope, reason, expiry and approval.
3. Record counts and exception categories, not domains, URLs, senders or file hashes.
```

**Notes:** Manual-only. Tenant scope. Read-only Defender policy access or owner evidence. Do not submit messages, create allow entries or test bypass behavior.

**References:** [Microsoft Learn — tenant-allow-block-list-email-spoof-configure](https://learn.microsoft.com/en-us/defender-office-365/tenant-allow-block-list-email-spoof-configure), [Microsoft Learn — create-safe-sender-lists-in-office-365](https://learn.microsoft.com/en-us/defender-office-365/create-safe-sender-lists-in-office-365)

## M365-PRO-010 — Quarantine Policy and Release Authorization

Review quarantine notification and release controls.

```text
1. In Defender threat policies, inspect existing quarantine policy definitions using read-only access.
2. Review recipient actions, release request workflow, administrator release authority and relevant policy associations.
3. Compare the policy with the dispositions in PRO-001 through PRO-005.
```

**Notes:** Manual-only. Tenant scope. Do not open quarantine message lists, release messages or access message contents. Role and feature support may vary.

**References:** [Microsoft Learn — quarantine-policies](https://learn.microsoft.com/en-us/defender-office-365/quarantine-policies)

## M365-PRO-011 — Impersonation and Spoof Protection Coverage

Review effective targeting and exceptions for impersonation controls.

```text
1. Request existing sanitized anti-phishing rule assignment and protected population summaries.
2. Review coverage of approved high-risk identities and domains, mailbox intelligence and spoof policy exceptions.
3. Confirm associated quarantine disposition and documented exception review.
```

**Notes:** Manual-only. Tenant scope. Defender licensing and read-only access as applicable. Do not collect protected user names, trusted sender lists or attempt impersonation.

**References:** [Microsoft Learn — anti-phishing-policies-mdo-configure](https://learn.microsoft.com/en-us/defender-office-365/anti-phishing-policies-mdo-configure), [Microsoft Learn — anti-phishing-protection-spoofing-about](https://learn.microsoft.com/en-us/defender-office-365/anti-phishing-protection-spoofing-about)

## M365-PRO-012 — Operational Email Protection Evidence

Review existing aggregate evidence of threat protection operation.

```text
1. Obtain existing sanitized Defender reports for an approved time interval showing policy coverage, detections and known collection gaps.
2. Compare with the configuration inventory and documented response workflow.
3. Record date range, coverage and limitations, not individual messages or user activity.
```

**Notes:** Manual-only. Tenant scope. Owner evidence only; reporting and investigation features vary by plan. No raw alerts, message trace, simulated phishing or new report generation.

**References:** [Microsoft Learn — mdo-deployment-guide](https://learn.microsoft.com/en-us/defender-office-365/mdo-deployment-guide)
