# Legacy collection review

Source: uploaded `technical-security-review-master.zip`, revision `0f35e7189eb2cdc715e867040ca745295e8e2aee` (2026-12-07). Static inspection only; no Windows/SQL execution or compatibility tests performed. Decisions below are proposed migration actions, not risk ratings or proof of behavior.

## Windows inventory (34 numbered sections)

| Existing ID | Existing file/topic | Decision | Migration notes |
| --- | --- | --- | --- |
| 00_01 | General / execution policy | Keep | Output policy scopes as objects; execution policy is not a security boundary. |
| 00_02 | General / whoami | Update | Preserve native text or structured alternative; may include identity and privileges. |
| 00_03 | General / PowerShell version | Keep | Explicit version/edition properties. |
| 01_01 | Network / RDP | Update | Query precise paths; add enablement, NLA and effective policy separately. |
| 01_02 | Network / SMB shares | Update | Separate inventory/share ACL; NTFS ACL and effective access are separate. |
| 01_03 | Network / established connections | Update | Runtime snapshot, sensitive addresses, opt-in where appropriate. |
| 01_04 | Network / netstat parser | Replace | Native TCP/UDP cmdlets; parser filters some IPv6 addresses and does not provide user as promised. Preserve attribution if retaining derived code. |
| 01_05 | Network / TCP UDP settings | Keep | Separate settings and applicable version. |
| 02_01 | System / OS and computer | Update | CIM, explicit relevant fields. |
| 02_02 | System / domain | Update | Environment variables reflect session; use machine domain membership separately. Avoid duplicate full ComputerInfo dump. |
| 02_03 | System / Administrator | Replace | Current command lists group membership, not built-in account rename; use well-known SID/RID with local-role applicability. |
| 02_04 | System / Guest | Replace | Identify built-in guest by RID 501 where applicable; generic disabled-user listing is not a guest check. |
| 02_05 | System / storage | Update | Get-PSDrive includes provider drives; use scoped disk/volume inventory and separate encryption. |
| 03_01 | Local users | Update | Use local accounts/CIM as applicable; select relevant fields. |
| 03_02 | Local groups/members | Update | One row per membership; avoid flattening members into one ambiguous string. Handle unresolved identities and locale. |
| 03_03 | User rights | Update | secedit export as INF, not CSV; document policy scope and verify exit status. Assignments are not effective privileges of each user. |
| 04_01 | File ACLs | Replace | Whole system drive recursion is expensive and may traverse unexpected paths; use explicit bounded paths, opt-in recursion. |
| 04_02 | Processes | Update | Select fields; omit raw command lines by default; runtime identity requires separate supported query. |
| 04_03 | Services | Update | Distinguish all vs running; select configuration/status/account; consider sensitive path arguments. |
| 04_04 | Scheduled tasks | Update | Select task identity/settings/status; export nested details explicitly if needed; avoid arguments by default. |
| 04_05 | Autostart services | Update | Merge with service inventory or filter as separate targeted check; does not cover all autostart mechanisms. |
| 05_01 | OS patches | Update | CIM/Get-HotFix with CBS coverage caveat; not a full patch compliance assessment. |
| 05_02 | Installed applications | Update | Include 32-bit and 64-bit machine uninstall registry views; declare per-user/MSIX exclusions. Do not use Win32_Product. |
| 05_03 | Patches last 90 days | Update | Add date filter as optional view of patch inventory; three calendar months are not 90 days. |
| 06_01 | AD password policy | Update | Move to AD domain scope; document dependency; add local account policy and applicable fine-grained policy checks separately. |
| 06_02 | Audit policies | Update | Use auditpol /get /category:* /r for native CSV report where supported; capture exit status; distinguish effective audit policy. |
| 07_01 | Antivirus | Replace | Separate Defender status/configuration and applicable client Security Center inventory; do not assume server coverage or absence of protection. |
| 07_02 | Firewall | Update | Explicit policy store and profile scope; add effective rules as separate bounded check. |
| 08_01 | Screensaver | Replace | Review user-specific policy and machine inactivity lock separately; current desktop inventory does not establish protection. |
| 08_02 | System resume | Replace | AD lockout policy is unrelated; use applicable power/lock settings; move account lockout to PWD. Format-List before Export-Csv is invalid for desired evidence. |
| 08_03 | PATH | Update | Distinguish machine/user/process scope; review relevant directory ACL separately; native text or structured entries. |
| 08_04 | Secure Boot | Update | Confirm-SecureBootUEFI for enabled state; keep policy details separately; distinguish unsupported BIOS and access denied. |
| 08_05 | Connected devices | Keep | Opt-in if not needed; select device classes and fields; present devices do not establish device-control policy. |
| 08_06 | Expiring certificates | Update | Document machine My store and time window; other stores separately; no private key export. |

## Cross-cutting collector changes

- Remove global SilentlyContinue; handle per-check failures and native exit codes.
- Use explicit output root and Join-Path; the current relative New-Item can differ from the script-relative export destination. Make unique run directories, verify creation and avoid blocking Read-Host or terminating the caller.
- Replace batch concatenation (which deletes an existing generated script) with optional orchestration of independent domain modules. No implicit dependency on outputDir/PSScriptRoot for individual commands.
- Use explicit output columns and correct file formats; preserve native text and INF. Export CSV without formatting objects or implicit nested-object stringification.
- Replace deprecated WMI cmdlets with CIM where appropriate. Record OS/client/server, architecture, PowerShell and module compatibility.
- Never treat empty output or a suppressed error as evidence of absent controls.
- Existing netstat parser cites third-party inspiration. Review provenance and licensing before retaining derived code; replace rather than copy it into new modules if uncertain.

## MSSQL inventory

| File | Actual content | Proposed action |
| --- | --- | --- |
| 00_general.ps1 | Local Windows PowerShell execution policy and output setup | Replace with SQL-native connection/context documentation and instance metadata. |
| 01_database_information.ps1 | Empty | Add SQL instance/database metadata and configuration. |
| 02_user_information.ps1 | Empty | Add server/database principal and role inventory. |
| 03_permissions.ps1 | Empty | Add explicit role and permission evidence; scope metadata visibility. |
| 04_policies.ps1 | Empty | Add login policy flags and relevant security settings. |
| 05_misc.ps1 | Completion prompt only | Remove prompt; implement documented topics separately. |
| generateScript.bat | Concatenates files and deletes existing generated script | Retire when replacement is available. |
| Readme.txt | Planned checks, not implemented | Preserve as backlog; replace with accurate coverage index. |

No existing T-SQL query or SQL connection implementation was found. Proposed first domains: version and configuration, authentication and principals, role memberships and permissions, database trust/ownership and chaining, encryption, audit, linked servers and SQL Agent. Do not query password hashes or credential secrets. Distinguish SQL login policy flags from actual Windows password-policy parameters; distinguish observed connection encryption from server enforcement configuration.

## Windows first-wave additions

1. Local and effective password/account lockout policies (local policy export; domain policy and fine-grained policies separately when applicable).
2. Built-in Administrator/Guest identification and local privileged group membership, user-right assignments and UAC.
3. RDP/NLA, SMB signing/encryption and protocol settings, firewall effective profiles.
4. Audit policy, event log configuration, forwarding settings, PowerShell logging.
5. BitLocker status, Secure Boot, Defender configuration/status; avoid recovery keys and tokens.
6. Scoped file ACLs, service/task settings and installed software/patch inventory.

## References used for static review

- [Microsoft: PowerShell 5.1 and 7.x differences](https://learn.microsoft.com/en-us/powershell/scripting/whats-new/differences-from-windows-powershell)
- [Microsoft: secedit export](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/secedit-export)
- [Microsoft: Win32_QuickFixEngineering](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-quickfixengineering)
- [Microsoft: Get-LocalGroupMember](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.localaccounts/get-localgroupmember)
- [Microsoft: Confirm-SecureBootUEFI](https://learn.microsoft.com/en-us/powershell/module/secureboot/confirm-securebootuefi)
