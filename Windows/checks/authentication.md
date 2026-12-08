# Authentication

Local host configuration and runtime observations. See the [Windows README](../README.md) for common prerequisites, evidence handling and validation. Registry commands below show selected values; an empty field or a missing key must be interpreted using platform defaults and policy context. The collection script explicitly records missing keys and values.

## WIN-AUTH-001 — LAN Manager Authentication Level

Retrieve the locally stored LAN Manager authentication policy.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -ErrorAction Stop |
    Select-Object LmCompatibilityLevel
```

**Notes:** An absent value is not proof of disabled NTLM; defaults depend on the OS and policy. This does not observe negotiated authentication.

**References:** [LAN Manager authentication level](https://learn.microsoft.com/en-us/windows/security/threat-protection/security-policy-settings/network-security-lan-manager-authentication-level)

## WIN-AUTH-002 — NTLM Minimum Session Security

Retrieve minimum NTLM SSP session security flags for clients and servers.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\MSV1_0' -ErrorAction Stop |
    Select-Object NtlmMinClientSec, NtlmMinServerSec
```

**Notes:** Values are bitmasks; review the NTLMv2 session security and 128-bit encryption flags using the reference. This does not establish protocol usage or negotiated session properties.

**References:** [LocalPoliciesSecurityOptions](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-localpoliciessecurityoptions)

## WIN-AUTH-003 — Kerberos Encryption Policy

Retrieve the machine policy bitmask for allowed Kerberos encryption types.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Kerberos\Parameters' -ErrorAction Stop |
    Select-Object SupportedEncryptionTypes
```

**Notes:** Missing policy does not imply all encryption types are allowed. Account encryption attributes, KDC configuration, OS updates and ticket negotiation are separate. The legacy LSA Kerberos Parameters registry setting is no longer honored beginning with Windows Server 2025.

**References:** [Kerberos overview](https://learn.microsoft.com/en-us/windows-server/security/kerberos/kerberos-authentication-overview), [Kerberos encryption usage](https://learn.microsoft.com/en-us/windows-server/security/kerberos/detect-remediate-rc4-kerberos)

## WIN-AUTH-004 — User Account Control (UAC)

Retrieve UAC enablement, elevation prompt behavior and related settings.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -ErrorAction Stop |
    Select-Object EnableLUA, ConsentPromptBehaviorAdmin, ConsentPromptBehaviorUser,
        PromptOnSecureDesktop, FilterAdministratorToken, EnableInstallerDetection,
        EnableVirtualization, EnableSecureUIAPaths, EnableUIADesktopToggle
```

**Notes:** These are local registry settings, not an elevation test. UAC is not a security boundary; consider restart requirements and policy context.

**References:** [UAC settings and configuration](https://learn.microsoft.com/en-us/windows/security/application-security/application-control/user-account-control/settings-and-configuration)

## WIN-AUTH-005 — Credential Guard

Retrieve configured and running virtualization-based security services from the local Device Guard CIM provider.

```powershell
Get-CimInstance -Namespace 'root\Microsoft\Windows\DeviceGuard' -ClassName Win32_DeviceGuard -ErrorAction Stop |
    Select-Object VirtualizationBasedSecurityStatus, SecurityServicesConfigured, SecurityServicesRunning
```

**Notes:** The value 1 in SecurityServicesConfigured or SecurityServicesRunning identifies Credential Guard in the respective array. Do not equate configured with running. Provider availability varies by platform; authorized elevation may be required. No AD queries.

**References:** [Credential Guard configuration and verification](https://learn.microsoft.com/en-us/windows/security/identity-protection/credential-guard/configure)

## WIN-AUTH-006 — LSA Protection Configuration

Retrieve the locally stored RunAsPPL registry value.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -ErrorAction Stop |
    Select-Object RunAsPPL
```

**Notes:** This is configuration evidence only; automatic enablement, UEFI lock, policy and reboot state may affect runtime behavior. To corroborate, inspect System log events from WinInit (ID 12) for the current boot, following the reference. Missing registry value or missing event is not evidence that protection is disabled.

**References:** [Configure added LSA protection](https://learn.microsoft.com/en-us/windows-server/security/credentials-protection-and-management/configuring-additional-lsa-protection)

## WIN-AUTH-007 — NTLM Restriction Policies

Inspect incoming/outgoing NTLM restrictions, auditing and exceptions on the selected host.

```text
secpol.msc
Local Policies > Security Options
Network security: Restrict NTLM: Incoming NTLM traffic
Network security: Restrict NTLM: Outgoing NTLM traffic to remote servers
Network security: Restrict NTLM: Audit Incoming NTLM Traffic
Network security: Restrict NTLM: Add remote server exceptions for NTLM authentication
```

**Notes:** Manual only. Inspect without editing. GUI availability and rights vary; on a managed host check applicable policy provenance separately. Domain-wide DC restrictions are outside this local check. Exception names can be sensitive.

**References:** [Outgoing NTLM traffic](https://learn.microsoft.com/en-us/windows/security/threat-protection/security-policy-settings/network-security-restrict-ntlm-outgoing-ntlm-traffic-to-remote-servers), [Incoming NTLM traffic](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-10/security/threat-protection/security-policy-settings/network-security-restrict-ntlm-incoming-ntlm-traffic), [LocalPoliciesSecurityOptions](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-localpoliciessecurityoptions)
