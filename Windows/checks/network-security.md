# Network Security

Local Windows network configuration and runtime observations. See the [Windows README](../README.md) for common prerequisites, evidence handling and validation. All checks are draft; runtime validation is pending.

Default collection uses native local providers without active network probes. Opt-in checks require explicit selection. Outputs can contain internal addresses, share paths or account names; keep evidence outside the repository. Some providers require authorized elevation.

Run the default checks with `./Windows/scripts/network-security.ps1` from the repository root, or select IDs using `-CheckId`. Manual-only checks are not implemented in the script.

## WIN-NET-001 — RDP Host Configuration

Retrieve local RDP enablement, configured listener port and machine policy overrides.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' -ErrorAction Stop |
    Select-Object fDenyTSConnections
Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -ErrorAction Stop |
    Select-Object PortNumber, UserAuthentication, SecurityLayer, MinEncryptionLevel
Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services' -ErrorAction Stop |
    Select-Object fDenyTSConnections, UserAuthentication, SecurityLayer, MinEncryptionLevel
```

**Notes:** A value of 1 for fDenyTSConnections denies RDP connections; 0 permits them at that configuration layer. Missing keys or values are not proof that RDP is disabled. Compare policy and local settings; this is not a reachability test. The script explicitly records missing keys and values.

**References:** [RDP policy settings](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-admx-terminalserver), [Remote Desktop configuration](https://learn.microsoft.com/en-us/troubleshoot/windows-server/remote/client-disconnected-group-policy-updates)

## WIN-NET-002 — RDP Listener Security & NLA

Retrieve RDP listener security settings and their reported policy sources.

```powershell
Get-CimInstance -Namespace 'root\CIMV2\TerminalServices' -ClassName Win32_TSGeneralSetting -ErrorAction Stop |
    Select-Object TerminalName, UserAuthenticationRequired, SecurityLayer, MinEncryptionLevel,
        PolicySourceUserAuthenticationRequired, PolicySourceSecurityLayer, PolicySourceMinEncryptionLevel
```

**Notes:** Opt-in. Authorized elevation may be required. The provider may be unavailable on some editions or roles; no listener or unsupported provider is not evidence that RDP is disabled. These settings are not negotiated session properties or a TLS handshake test.

**References:** [Win32_TSGeneralSetting](https://learn.microsoft.com/en-us/windows/win32/termserv/win32-tsgeneralsetting)

## WIN-NET-003 — SMB Server Configuration

Retrieve SMB server protocol, signing, encryption and unencrypted-access settings.

```powershell
Get-SmbServerConfiguration -ErrorAction Stop |
    Select-Object EnableSMB1Protocol, EnableSMB2Protocol, RequireSecuritySignature,
        EnableSecuritySignature, EncryptData, RejectUnencryptedAccess, Smb2DialectMin, Smb2DialectMax
```

**Notes:** EnableSMB2Protocol covers SMB 2.x and 3.x. RequireSecuritySignature is the relevant signing requirement; EnableSecuritySignature alone does not require signing for SMB 2/3. Check per-share encryption separately. Dialect bounds are version-dependent; null does not mean disabled.

**References:** [Get-SmbServerConfiguration](https://learn.microsoft.com/en-us/powershell/module/smbshare/get-smbserverconfiguration), [SMB signing](https://learn.microsoft.com/en-us/windows-server/storage/file-server/smb-signing-overview), [SMB protocol versions](https://learn.microsoft.com/en-us/windows-server/storage/file-server/troubleshoot/detect-enable-and-disable-smbv1-v2-v3)

## WIN-NET-004 — SMB Client Configuration

Retrieve outbound SMB signing, insecure guest logon, encryption and dialect settings.

```powershell
Get-SmbClientConfiguration -ErrorAction Stop |
    Select-Object RequireSecuritySignature, EnableSecuritySignature, EnableInsecureGuestLogons,
        RequireEncryption, Smb2DialectMin, Smb2DialectMax
```

**Notes:** RequireEncryption and dialect bounds may be unavailable on older Windows releases. A null value is not false. These settings describe the local client, not negotiated connections.

**References:** [Get-SmbClientConfiguration](https://learn.microsoft.com/en-us/powershell/module/smbshare/get-smbclientconfiguration), [Insecure SMB guest logons](https://learn.microsoft.com/en-us/windows-server/storage/file-server/enable-insecure-guest-logons-smb2-and-smb3)

## WIN-NET-005 — SMBv1 Feature Status

Retrieve the installed state of SMBv1 optional features, including client and server components where exposed.

```powershell
Get-WindowsOptionalFeature -Online -ErrorAction Stop |
    Where-Object FeatureName -like 'SMB1Protocol*' |
    Select-Object FeatureName, State
```

**Notes:** Manual only. Requires authorized elevation and the DISM module; may create DISM logs. No feature is enabled or disabled. Feature names vary by release; no matching entry alone does not establish protocol availability. Compare with WIN-NET-003.

**References:** [SMBv1 detection](https://learn.microsoft.com/en-us/windows-server/storage/file-server/troubleshoot/detect-enable-and-disable-smbv1-v2-v3), [Get-WindowsOptionalFeature](https://learn.microsoft.com/en-us/powershell/module/dism/get-windowsoptionalfeature)

## WIN-NET-006 — SMB Share Inventory

Retrieve shares exposed by the local SMB provider, including administrative shares and per-share encryption.

```powershell
Get-SmbShare -ErrorAction Stop |
    Select-Object Name, ScopeName, Path, Special, ShareType, EncryptData, FolderEnumerationMode
```

**Notes:** Opt-in. Share names and paths may be sensitive. On clustered systems, confirm that all locally exposed share scopes are authorized before running. Does not read file contents or evaluate access rights.

**References:** [Get-SmbShare](https://learn.microsoft.com/en-us/powershell/module/smbshare/get-smbshare)

## WIN-NET-007 — SMB Share Permissions

Retrieve share-level access control entries for shares exposed by the local SMB provider.

```powershell
Get-SmbShare -ErrorAction Stop |
    Get-SmbShareAccess -ErrorAction Stop |
    Select-Object Name, ScopeName, AccountName, AccessControlType, AccessRight
```

**Notes:** Opt-in. Account names are sensitive; confirm all locally exposed share scopes are authorized, especially on clusters. May require elevation. Share ACLs are separate from NTFS ACLs and do not resolve effective user access or nested groups.

**References:** [Get-SmbShareAccess](https://learn.microsoft.com/en-us/powershell/module/smbshare/get-smbshareaccess), [Get-SmbShare](https://learn.microsoft.com/en-us/powershell/module/smbshare/get-smbshare)

## WIN-NET-008 — Windows Firewall Profiles

Retrieve firewall profile settings from the active policy store.

```powershell
Get-NetFirewallProfile -PolicyStore ActiveStore -ErrorAction Stop |
    Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction,
        AllowInboundRules, AllowLocalFirewallRules, AllowLocalIPsecRules,
        LogAllowed, LogBlocked, LogFileName, LogMaxSizeKilobytes
```

**Notes:** ActiveStore represents the currently applicable policy stores. Compare with WIN-NET-009 to identify active connection categories. Profile settings alone do not establish which traffic is permitted or blocked.

**References:** [Get-NetFirewallProfile](https://learn.microsoft.com/en-us/powershell/module/netsecurity/get-netfirewallprofile)

## WIN-NET-009 — Network Connection Profiles

Retrieve the network category associated with each visible connection profile.

```powershell
Get-NetConnectionProfile -ErrorAction Stop |
    Select-Object InterfaceAlias, InterfaceIndex, NetworkCategory, IPv4Connectivity, IPv6Connectivity
```

**Notes:** A DomainAuthenticated category corresponds to the domain firewall profile; Public and Private map to the respective profiles. This is a local snapshot, not an external connectivity test.

**References:** [Get-NetConnectionProfile](https://learn.microsoft.com/en-us/powershell/module/netconnection/get-netconnectionprofile)

## WIN-NET-010 — Windows Firewall Rules

Retrieve a summary of enabled rules in the active firewall policy store.

```powershell
Get-NetFirewallRule -PolicyStore ActiveStore -ErrorAction Stop |
    Where-Object { $_.Enabled -eq 'True' } |
    Select-Object Name, DisplayName, Direction, Action, Profile,
        EdgeTraversalPolicy, PolicyStoreSourceType, PrimaryStatus, EnforcementStatus
```

**Notes:** Opt-in. Rule inventories may reveal internal application names and can be large. This is not a full rule evaluation: addresses, ports, programs, services and other filters are separate (WIN-NET-016). Disabled rules are excluded. Application-container network isolation rules are not exposed by this cmdlet.

**References:** [Get-NetFirewallRule](https://learn.microsoft.com/en-us/powershell/module/netsecurity/get-netfirewallrule)

## WIN-NET-011 — TCP Listening Ports

Retrieve local TCP listening endpoints for IPv4 and IPv6, including owning process IDs.

```powershell
Get-NetTCPConnection -ErrorAction Stop |
    Where-Object State -eq 'Listen' |
    Select-Object LocalAddress, LocalPort, State, OwningProcess
```

**Notes:** Local addresses and ports may be sensitive. A listening socket is not proof of network reachability. To identify a process, run Get-Process -Id with the returned PID (processes may exit or PIDs may be reused). No probe is sent.

**References:** [Get-NetTCPConnection](https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-nettcpconnection)

## WIN-NET-012 — UDP Endpoints

Retrieve locally bound UDP endpoints for IPv4 and IPv6, including owning process IDs.

```powershell
Get-NetUDPEndpoint -ErrorAction Stop |
    Select-Object LocalAddress, LocalPort, OwningProcess
```

**Notes:** UDP is connectionless; a bound endpoint does not establish reachability or active traffic. Process names can be looked up separately by PID, subject to process exit and PID reuse. Output may contain internal addresses.

**References:** [Get-NetUDPEndpoint](https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-netudpendpoint)

## WIN-NET-013 — Established TCP Connections

Retrieve currently established local TCP connections, including remote endpoint addresses and owning process IDs.

```powershell
Get-NetTCPConnection -ErrorAction Stop |
    Where-Object State -eq 'Established' |
    Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State, OwningProcess
```

**Notes:** Opt-in. Remote endpoints can reveal internal topology and external destinations. This is a point-in-time local observation; no DNS resolution or connections to peers are initiated. A connection is not proof of a particular application protocol or trust relationship.

**References:** [Get-NetTCPConnection](https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-nettcpconnection)

## WIN-NET-014 — TCP Configuration

Retrieve local TCP stack settings and templates.

```powershell
Get-NetTCPSetting -ErrorAction Stop
```

**Notes:** Manual only. Review in context of the OS version and applicable transport filters; these are primarily stack and performance settings, not security verdicts.

**References:** [Get-NetTCPSetting](https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-nettcpsetting)

## WIN-NET-015 — UDP Configuration

Retrieve local UDP stack settings.

```powershell
Get-NetUDPSetting -ErrorAction Stop
```

**Notes:** Manual only. Availability and properties vary by release. This is not a UDP exposure or firewall check.

**References:** [Get-NetUDPSetting](https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-netudpsetting)

## WIN-NET-016 — Detailed Firewall Rule Filters

Inspect address, port, application, service, interface and security filters for one explicitly selected active firewall rule.

```powershell
# Replace with the exact rule Name returned by WIN-NET-010.
$ruleName = 'REPLACE-WITH-RULE-NAME'
$rule = @(Get-NetFirewallRule -PolicyStore ActiveStore -ErrorAction Stop |
    Where-Object Name -eq $ruleName)
if ($rule.Count -ne 1) { throw 'Expected exactly one matching firewall rule.' }
$rule | Get-NetFirewallAddressFilter -ErrorAction Stop
$rule | Get-NetFirewallPortFilter -ErrorAction Stop
$rule | Get-NetFirewallApplicationFilter -ErrorAction Stop
$rule | Get-NetFirewallServiceFilter -ErrorAction Stop
$rule | Get-NetFirewallInterfaceFilter -ErrorAction Stop
$rule | Get-NetFirewallInterfaceTypeFilter -ErrorAction Stop
$rule | Get-NetFirewallSecurityFilter -ErrorAction Stop
```

**Notes:** Manual only. Rule filters can contain sensitive addresses, paths and identity restrictions. Review together with action, direction, profile, precedence and other applicable rules. No packets are sent.

**References:** [Get-NetFirewallRule](https://learn.microsoft.com/en-us/powershell/module/netsecurity/get-netfirewallrule), [Get-NetFirewallPortFilter](https://learn.microsoft.com/en-us/powershell/module/netsecurity/get-netfirewallportfilter)
