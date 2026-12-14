# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read checks/network-security.md before use.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateSet(
        'WIN-NET-001', 'WIN-NET-002', 'WIN-NET-003', 'WIN-NET-004',
        'WIN-NET-006', 'WIN-NET-007', 'WIN-NET-008', 'WIN-NET-009',
        'WIN-NET-010', 'WIN-NET-011', 'WIN-NET-012', 'WIN-NET-013'
    )]
    [string[]]$CheckId
)

# Read named registry values only. Missing values are evidence of absence at
# this location, not evidence that the underlying control is disabled.
function Get-TsrRegistryEvidence {
    param([string]$Path, [string[]]$Names)
    $key = $null
    try {
        $key = Get-Item -LiteralPath $Path -ErrorAction Stop
    } catch {
        if ($_.FullyQualifiedErrorId -notmatch '^PathNotFound,') { throw }
    }
    $presentNames = @()
    if ($null -ne $key) { $presentNames = @($key.GetValueNames()) }
    foreach ($name in $Names) {
        $exists = $presentNames -contains $name
        $value = $null
        if ($exists) {
            $value = $key.GetValue($name, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
        }
        [pscustomobject]@{
            RegistryPath = $Path
            Name = $name
            KeyPresent = ($null -ne $key)
            Present = $exists
            Value = $value
        }
    }
}

# Each automated check returns evidence only; no formatting or file writes.
$checks = [ordered]@{
    'WIN-NET-001' = @{
        Title = 'RDP Host Configuration'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrRegistryEvidence -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' -Names 'fDenyTSConnections'
            Get-TsrRegistryEvidence -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Names 'PortNumber', 'UserAuthentication', 'SecurityLayer', 'MinEncryptionLevel'
            Get-TsrRegistryEvidence -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services' -Names 'fDenyTSConnections', 'UserAuthentication', 'SecurityLayer', 'MinEncryptionLevel'
        }
    }
    'WIN-NET-002' = @{
        Title = 'RDP Listener Security & NLA'
        Mode = 'Opt-in'
        Requires = @('Get-CimInstance')
        AllowEmpty = $true
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-CimInstance -Namespace 'root\CIMV2\TerminalServices' -ClassName Win32_TSGeneralSetting -ErrorAction Stop |
                Select-Object TerminalName, UserAuthenticationRequired, SecurityLayer, MinEncryptionLevel,
                    PolicySourceUserAuthenticationRequired, PolicySourceSecurityLayer, PolicySourceMinEncryptionLevel
        }
    }
    'WIN-NET-003' = @{
        Title = 'SMB Server Configuration'
        Mode = 'Default'
        Requires = @('Get-SmbServerConfiguration')
        OptionalFields = @('Smb2DialectMin', 'Smb2DialectMax')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-SmbServerConfiguration -ErrorAction Stop |
                Select-Object EnableSMB1Protocol, EnableSMB2Protocol, RequireSecuritySignature,
                    EnableSecuritySignature, EncryptData, RejectUnencryptedAccess, Smb2DialectMin, Smb2DialectMax
        }
    }
    'WIN-NET-004' = @{
        Title = 'SMB Client Configuration'
        Mode = 'Default'
        Requires = @('Get-SmbClientConfiguration')
        OptionalFields = @('RequireEncryption', 'Smb2DialectMin', 'Smb2DialectMax')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-SmbClientConfiguration -ErrorAction Stop |
                Select-Object RequireSecuritySignature, EnableSecuritySignature, EnableInsecureGuestLogons,
                    RequireEncryption, Smb2DialectMin, Smb2DialectMax
        }
    }
    'WIN-NET-006' = @{
        Title = 'SMB Share Inventory'
        Mode = 'Opt-in'
        Requires = @('Get-SmbShare')
        AllowEmpty = $true
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-SmbShare -ErrorAction Stop |
                Select-Object Name, ScopeName, Path, Special, ShareType, EncryptData, FolderEnumerationMode
        }
    }
    'WIN-NET-007' = @{
        Title = 'SMB Share Permissions'
        Mode = 'Opt-in'
        Requires = @('Get-SmbShare', 'Get-SmbShareAccess')
        AllowEmpty = $true
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-SmbShare -ErrorAction Stop |
                Get-SmbShareAccess -ErrorAction Stop |
                Select-Object Name, ScopeName, AccountName, AccessControlType, AccessRight
        }
    }
    'WIN-NET-008' = @{
        Title = 'Windows Firewall Profiles'
        Mode = 'Default'
        Requires = @('Get-NetFirewallProfile')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-NetFirewallProfile -PolicyStore ActiveStore -ErrorAction Stop |
                Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction,
                    AllowInboundRules, AllowLocalFirewallRules, AllowLocalIPsecRules,
                    LogAllowed, LogBlocked, LogFileName, LogMaxSizeKilobytes
        }
    }
    'WIN-NET-009' = @{
        Title = 'Network Connection Profiles'
        Mode = 'Default'
        Requires = @('Get-NetConnectionProfile')
        AllowEmpty = $true
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-NetConnectionProfile -ErrorAction Stop |
                Select-Object InterfaceAlias, InterfaceIndex, NetworkCategory, IPv4Connectivity, IPv6Connectivity
        }
    }
    'WIN-NET-010' = @{
        Title = 'Windows Firewall Rules'
        Mode = 'Opt-in'
        Requires = @('Get-NetFirewallRule')
        AllowEmpty = $true
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-NetFirewallRule -PolicyStore ActiveStore -ErrorAction Stop |
                Where-Object { $_.Enabled -eq 'True' } |
                Select-Object Name, DisplayName, Direction, Action, Profile,
                    EdgeTraversalPolicy, PolicyStoreSourceType, PrimaryStatus, EnforcementStatus
        }
    }
    'WIN-NET-011' = @{
        Title = 'TCP Listening Ports'
        Mode = 'Default'
        Requires = @('Get-NetTCPConnection')
        AllowEmpty = $true
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-NetTCPConnection -ErrorAction Stop |
                Where-Object State -eq 'Listen' |
                Select-Object LocalAddress, LocalPort, State, OwningProcess
        }
    }
    'WIN-NET-012' = @{
        Title = 'UDP Endpoints'
        Mode = 'Default'
        Requires = @('Get-NetUDPEndpoint')
        AllowEmpty = $true
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-NetUDPEndpoint -ErrorAction Stop |
                Select-Object LocalAddress, LocalPort, OwningProcess
        }
    }
    'WIN-NET-013' = @{
        Title = 'Established TCP Connections'
        Mode = 'Opt-in'
        Requires = @('Get-NetTCPConnection')
        AllowEmpty = $true
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-NetTCPConnection -ErrorAction Stop |
                Where-Object State -eq 'Established' |
                Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State, OwningProcess
        }
    }
}

# Without -CheckId, execute only default checks. An explicit ID is an opt-in.
# Offline metadata only; do not invoke any Run block or scope lookup.
if ($PSCmdlet.ParameterSetName -eq 'List') {
    if (-not $ListChecks) { throw 'Use -ListChecks without a false value.' }
    foreach ($id in $checks.Keys) {
        [pscustomobject]@{ CheckId = $id; Title = $checks[$id].Title; Mode = $checks[$id].Mode }
    }
    return
}

$selected = if ($CheckId) { @($CheckId | Select-Object -Unique) } else { @($checks.Keys | Where-Object { $checks[$_].Mode -eq 'Default' }) }
foreach ($id in $selected) {
    $check = $checks[$id]
    $data = @()
    $status = 'collected'
    $detail = $null
    try {
        if ($env:OS -ne 'Windows_NT') { throw 'TSR:not_supported: Windows is required.' }
        foreach ($command in $check.Requires) {
            if (-not (Get-Command -Name $command -ErrorAction SilentlyContinue)) {
                throw "TSR:not_supported: Required command $command is unavailable."
            }
        }
        $data = @(& $check.Run)
        if ($data.Count -eq 0) {
            if (-not $check.AllowEmpty) { throw 'No evidence was returned.' }
            $detail = 'Query completed without matching objects; verify provider visibility and applicability.'
        } else {
            $missing = @($data | Where-Object { $_.PSObject.Properties['Present'] -and $_.Present -eq $false }).Count
            if ($missing -gt 0) {
                $detail = "$missing named registry values were absent; effective settings require separate interpretation."
            }
            if ($check.OptionalFields) {
                $unavailable = @(foreach ($field in $check.OptionalFields) {
                    if (@($data | Where-Object { $null -eq $_.$field }).Count -gt 0) { $field }
                })
                if ($unavailable.Count -gt 0) {
                    $status = 'partial'
                    $detail = 'Version-dependent fields not returned or null: ' + ($unavailable -join ', ') + '. Null does not mean disabled.'
                }
            }
        }
    } catch {
        $status = 'error'
        $detail = $_.Exception.Message
        if ($detail -match '^TSR:(not_applicable|not_supported):\s*(.*)$') {
            $status = $Matches[1]; $detail = $Matches[2]
        } elseif ($_.CategoryInfo.Category -eq 'PermissionDenied' -or $_.Exception -is [System.UnauthorizedAccessException] -or
            ($_.Exception -is [Microsoft.Management.Infrastructure.CimException] -and $_.Exception.StatusCode.ToString() -eq 'AccessDenied')) {
            $status = 'access_denied'
        } elseif ($_.Exception -is [Microsoft.Management.Infrastructure.CimException] -and $_.Exception.StatusCode.ToString() -in @('InvalidNamespace', 'InvalidClass', 'NotSupported')) {
            $status = 'not_supported'
        }
    }
    [pscustomobject]@{
        CheckId = $id
        Title = $check.Title
        CollectionStatus = $status
        CollectedAtUtc = [DateTime]::UtcNow.ToString('o')
        Host = $env:COMPUTERNAME
        PowerShellVersion = $PSVersionTable.PSVersion.ToString()
        EvidenceCount = $data.Count
        Evidence = $data
        Diagnostic = $detail
    }
}
