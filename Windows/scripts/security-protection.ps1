# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read checks/security-protection.md before use.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateSet(
        'WIN-PRO-002', 'WIN-PRO-003', 'WIN-PRO-004', 'WIN-PRO-005',
        'WIN-PRO-006', 'WIN-PRO-007', 'WIN-PRO-008', 'WIN-PRO-009',
        'WIN-PRO-010', 'WIN-PRO-011', 'WIN-PRO-012'
    )]
    [string[]]$CheckId
)

# Preserve missing properties and null values instead of interpreting them as disabled.
function Get-TsrProperties {
    param([object]$InputObject, [string[]]$Names)
    foreach ($name in $Names) {
        $property = $InputObject.PSObject.Properties[$name]
        $present = ($null -ne $property)
        $value = $null
        if ($present) { $value = $property.Value }
        $rowStatus = if ($present -and $null -ne $value) { 'collected' } else { 'partial' }
        [pscustomobject]@{
            EvidenceType = 'ProviderProperty'; Name = $name; Present = $present
            Value = $value; EvidenceStatus = $rowStatus
        }
    }
}

function Get-TsrErrorStatus {
    param([System.Management.Automation.ErrorRecord]$Record)
    if ($Record.Exception.Message -match '^TSR:(not_applicable|not_supported|access_denied):') { return $Matches[1] }
    if ($Record.CategoryInfo.Category -eq 'PermissionDenied' -or $Record.Exception -is [System.UnauthorizedAccessException] -or
        ($Record.Exception -is [Microsoft.Management.Infrastructure.CimException] -and $Record.Exception.StatusCode.ToString() -eq 'AccessDenied')) { return 'access_denied' }
    if ($Record.Exception -is [Microsoft.Management.Infrastructure.CimException] -and $Record.Exception.StatusCode.ToString() -in @('InvalidNamespace', 'InvalidClass', 'NotSupported')) { return 'not_supported' }
    return 'error'
}

$checks = [ordered]@{
    'WIN-PRO-002' = @{
        Title = 'Microsoft Defender Antivirus Status'
        Mode = 'Default'
        Requires = @('Get-MpComputerStatus')
        Run = {
            $ErrorActionPreference = 'Stop'
            $result = @(Get-MpComputerStatus -ErrorAction Stop)
            if ($result.Count -ne 1) { throw "Expected one local provider result; received $($result.Count)." }
            Get-TsrProperties -InputObject $result[0] -Names 'AMRunningMode', 'AMServiceEnabled', 'AntivirusEnabled', 'AntispywareEnabled', 'RealTimeProtectionEnabled', 'BehaviorMonitorEnabled', 'IoavProtectionEnabled', 'OnAccessProtectionEnabled', 'NISEnabled'
        }
    }
    'WIN-PRO-003' = @{
        Title = 'Real-Time & Behavior Monitoring Preferences'
        Mode = 'Default'
        Requires = @('Get-MpPreference')
        Run = {
            $ErrorActionPreference = 'Stop'
            $result = @(Get-MpPreference -ErrorAction Stop)
            if ($result.Count -ne 1) { throw "Expected one local provider result; received $($result.Count)." }
            Get-TsrProperties -InputObject $result[0] -Names 'DisableRealtimeMonitoring', 'DisableBehaviorMonitoring', 'DisableIOAVProtection', 'DisableOnAccessProtection', 'DisableScriptScanning', 'DisableIntrusionPreventionSystem'
        }
    }
    'WIN-PRO-004' = @{
        Title = 'Antivirus Signatures & Scan Status'
        Mode = 'Default'
        Requires = @('Get-MpComputerStatus')
        Run = {
            $ErrorActionPreference = 'Stop'
            $result = @(Get-MpComputerStatus -ErrorAction Stop)
            if ($result.Count -ne 1) { throw "Expected one local provider result; received $($result.Count)." }
            Get-TsrProperties -InputObject $result[0] -Names 'AMEngineVersion', 'AMProductVersion', 'AntivirusSignatureVersion', 'AntivirusSignatureLastUpdated', 'AntivirusSignatureAge', 'NISSignatureVersion', 'NISSignatureLastUpdated', 'QuickScanEndTime', 'FullScanEndTime'
        }
    }
    'WIN-PRO-005' = @{
        Title = 'Tamper Protection'
        Mode = 'Default'
        Requires = @('Get-MpComputerStatus')
        Run = {
            $ErrorActionPreference = 'Stop'
            $result = @(Get-MpComputerStatus -ErrorAction Stop)
            if ($result.Count -ne 1) { throw "Expected one local provider result; received $($result.Count)." }
            Get-TsrProperties -InputObject $result[0] -Names 'IsTamperProtected', 'TamperProtectionSource'
        }
    }
    'WIN-PRO-006' = @{
        Title = 'Defender Antivirus Exclusions'
        Mode = 'Opt-in'
        Requires = @('Get-MpPreference')
        Run = {
            $ErrorActionPreference = 'Stop'
            $result = @(Get-MpPreference -ErrorAction Stop)
            if ($result.Count -ne 1) { throw "Expected one local provider result; received $($result.Count)." }
            Get-TsrProperties -InputObject $result[0] -Names 'ExclusionPath', 'ExclusionExtension', 'ExclusionProcess', 'ExclusionIpAddress', 'DisableAutoExclusions'
        }
    }
    'WIN-PRO-007' = @{
        Title = 'Attack Surface Reduction Rules'
        Mode = 'Default'
        Requires = @('Get-MpPreference')
        Run = {
            $ErrorActionPreference = 'Stop'
            $result = @(Get-MpPreference -ErrorAction Stop)
            if ($result.Count -ne 1) { throw 'Expected one Defender preference result.' }
            $p = $result[0]
            $idField = $p.PSObject.Properties['AttackSurfaceReductionRules_Ids']
            $actionField = $p.PSObject.Properties['AttackSurfaceReductionRules_Actions']
            $ids = @()
            $actions = @()
            if ($null -ne $idField -and $null -ne $idField.Value) { $ids = @($idField.Value) }
            if ($null -ne $actionField -and $null -ne $actionField.Value) { $actions = @($actionField.Value) }
            $valid = ($null -ne $idField -and $null -ne $actionField -and $null -ne $idField.Value -and $null -ne $actionField.Value -and $ids.Count -eq $actions.Count -and $null -notin $ids -and $null -notin $actions)
            if (-not $valid) {
                [pscustomobject]@{ EvidenceType = 'ASRConfiguration'; EvidenceStatus = 'partial'; RuleIds = $ids; Actions = $actions; Diagnostic = 'Missing properties, null values/entries or mismatched array lengths; no pairs inferred.' }
                return
            }
            [pscustomobject]@{ EvidenceType = 'ASRConfiguration'; EvidenceStatus = 'collected'; RuleCount = $ids.Count; Diagnostic = 'Only locally reported entries; no effective policy verdict.' }
            for ($i = 0; $i -lt $ids.Count; $i++) {
                [pscustomobject]@{ EvidenceType = 'ASRRule'; EvidenceStatus = 'collected'; RuleId = $ids[$i]; Action = $actions[$i] }
            }
        }
    }
    'WIN-PRO-008' = @{
        Title = 'Controlled Folder Access'
        Mode = 'Default'
        Requires = @('Get-MpPreference')
        Run = {
            $ErrorActionPreference = 'Stop'
            $result = @(Get-MpPreference -ErrorAction Stop)
            if ($result.Count -ne 1) { throw "Expected one local provider result; received $($result.Count)." }
            Get-TsrProperties -InputObject $result[0] -Names 'EnableControlledFolderAccess'
        }
    }
    'WIN-PRO-009' = @{
        Title = 'Network Protection'
        Mode = 'Default'
        Requires = @('Get-MpPreference')
        Run = {
            $ErrorActionPreference = 'Stop'
            $result = @(Get-MpPreference -ErrorAction Stop)
            if ($result.Count -ne 1) { throw "Expected one local provider result; received $($result.Count)." }
            Get-TsrProperties -InputObject $result[0] -Names 'EnableNetworkProtection'
        }
    }
    'WIN-PRO-010' = @{
        Title = 'Cloud-Delivered Protection'
        Mode = 'Default'
        Requires = @('Get-MpPreference')
        Run = {
            $ErrorActionPreference = 'Stop'
            $result = @(Get-MpPreference -ErrorAction Stop)
            if ($result.Count -ne 1) { throw "Expected one local provider result; received $($result.Count)." }
            Get-TsrProperties -InputObject $result[0] -Names 'MAPSReporting', 'SubmitSamplesConsent', 'CloudBlockLevel', 'CloudExtendedTimeout', 'DisableBlockAtFirstSeen'
        }
    }
    'WIN-PRO-011' = @{
        Title = 'Defender for Endpoint Sensor & Onboarding'
        Mode = 'Default'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            $services = @(Get-CimInstance -ClassName Win32_Service -Filter "Name='Sense'" -ErrorAction Stop | Select-Object Name, State, StartMode)
            [pscustomobject]@{ EvidenceType = 'SenseService'; EvidenceStatus = 'collected'; MatchCount = $services.Count; Services = $services }
            $path = 'HKLM:\SOFTWARE\Microsoft\Windows Advanced Threat Protection\Status'
            $key = $null
            try { $key = Get-Item -LiteralPath $path -ErrorAction Stop }
            catch { if ($_.FullyQualifiedErrorId -notmatch '^PathNotFound,') { throw } }
            $present = ($null -ne $key -and $key.GetValueNames() -contains 'OnboardingState')
            $value = $null
            if ($present) { $value = $key.GetValue('OnboardingState') }
            $rowStatus = if ($present -and $null -ne $value) { 'collected' } else { 'partial' }
            [pscustomobject]@{ EvidenceType = 'OnboardingState'; EvidenceStatus = $rowStatus; KeyPresent = ($null -ne $key); Present = $present; Value = $value }
        }
    }
    'WIN-PRO-012' = @{
        Title = 'App Control for Business Enforcement'
        Mode = 'Default'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            $result = @(Get-CimInstance -Namespace 'root\Microsoft\Windows\DeviceGuard' -ClassName Win32_DeviceGuard -ErrorAction Stop)
            if ($result.Count -ne 1) { throw 'Expected one Device Guard provider result.' }
            Get-TsrProperties -InputObject $result[0] -Names 'CodeIntegrityPolicyEnforcementStatus', 'UsermodeCodeIntegrityPolicyEnforcementStatus'
        }
    }
}

# Explicit IDs opt in; manual-only IDs are not accepted.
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
            if (-not (Get-Command -Name $command -ErrorAction SilentlyContinue)) { throw "TSR:not_supported: Required command $command is unavailable." }
        }
        # Capture incrementally so successfully retrieved evidence survives a later error.
        & $check.Run | ForEach-Object { $data += $_ }
        if ($data.Count -eq 0) { throw 'No evidence was returned.' }
        $failedRows = @($data | Where-Object { $_.PSObject.Properties['EvidenceStatus'] -and $_.EvidenceStatus -ne 'collected' })
        if ($failedRows.Count -gt 0) {
            if ($failedRows.Count -lt $data.Count -or 'partial' -in @($failedRows | Select-Object -ExpandProperty EvidenceStatus)) { $status = 'partial' }
            else {
                $statuses = @($failedRows | Select-Object -ExpandProperty EvidenceStatus -Unique)
                $status = if ($statuses.Count -eq 1) { $statuses[0] } else { 'error' }
            }
            $detail = "$($failedRows.Count) evidence rows are incomplete or unavailable; see individual evidence."
        }

    } catch {
        $status = Get-TsrErrorStatus -Record $_
        $detail = $_.Exception.Message
        if ($data.Count -gt 0) { $detail = "Partial evidence; $status`: $detail"; $status = 'partial' }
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
