# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read checks/authentication.md before use.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateSet('WIN-AUTH-001', 'WIN-AUTH-002', 'WIN-AUTH-003', 'WIN-AUTH-004', 'WIN-AUTH-005', 'WIN-AUTH-006')]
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

$checks = [ordered]@{
    'WIN-AUTH-001' = @{
        Title = 'LAN Manager Authentication Level'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrRegistryEvidence -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -Names 'LmCompatibilityLevel'
        }
    }
    'WIN-AUTH-002' = @{
        Title = 'NTLM Minimum Session Security'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrRegistryEvidence -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\MSV1_0' -Names 'NtlmMinClientSec', 'NtlmMinServerSec'
        }
    }
    'WIN-AUTH-003' = @{
        Title = 'Kerberos Encryption Policy'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrRegistryEvidence -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Kerberos\Parameters' -Names 'SupportedEncryptionTypes'
        }
    }
    'WIN-AUTH-004' = @{
        Title = 'User Account Control (UAC)'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrRegistryEvidence -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Names 'EnableLUA', 'ConsentPromptBehaviorAdmin', 'ConsentPromptBehaviorUser', 'PromptOnSecureDesktop', 'FilterAdministratorToken', 'EnableInstallerDetection', 'EnableVirtualization', 'EnableSecureUIAPaths', 'EnableUIADesktopToggle'
        }
    }
    'WIN-AUTH-005' = @{
        Title = 'Credential Guard'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            try {
                $deviceGuard = @(Get-CimInstance -Namespace 'root\Microsoft\Windows\DeviceGuard' -ClassName Win32_DeviceGuard -ErrorAction Stop)
            } catch {
                if ($_.Exception -is [Microsoft.Management.Infrastructure.CimException] -and $_.Exception.StatusCode.ToString() -in @('InvalidNamespace', 'InvalidClass')) {
                    throw 'TSR:not_supported: Device Guard CIM provider or class is unavailable.'
                }
                throw
            }
            if ($deviceGuard.Count -ne 1) { throw 'Expected one Device Guard instance; runtime state could not be established.' }
            foreach ($field in @('VirtualizationBasedSecurityStatus', 'SecurityServicesConfigured', 'SecurityServicesRunning')) {
                if ($null -eq $deviceGuard[0].$field) { throw "Device Guard did not return $field; runtime/configuration evidence is incomplete." }
            }
            $deviceGuard | Select-Object VirtualizationBasedSecurityStatus, SecurityServicesConfigured, SecurityServicesRunning
        }
    }
    'WIN-AUTH-006' = @{
        Title = 'LSA Protection Configuration'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrRegistryEvidence -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -Names 'RunAsPPL'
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
        $data = @(& $check.Run)
        if ($data.Count -eq 0) { throw 'No evidence was returned.' }
        $missing = @($data | Where-Object { $_.PSObject.Properties['Present'] -and $_.Present -eq $false }).Count
        if ($missing -gt 0) {
            $detail = "$missing named registry values were absent; effective settings require separate interpretation."
        }
    } catch {
        $status = 'error'
        $detail = $_.Exception.Message
        if ($detail -match '^TSR:(not_applicable|not_supported):\s*(.*)$') {
            $status = $Matches[1]; $detail = $Matches[2]
        } elseif ($_.CategoryInfo.Category -eq 'PermissionDenied' -or $_.Exception -is [System.UnauthorizedAccessException]) {
            $status = 'access_denied'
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
