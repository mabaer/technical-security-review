# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read checks/logging-and-auditing.md before use.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateSet(
        'WIN-LOG-001', 'WIN-LOG-002', 'WIN-LOG-003', 'WIN-LOG-004',
        'WIN-LOG-005', 'WIN-LOG-006', 'WIN-LOG-007', 'WIN-LOG-008',
        'WIN-LOG-009', 'WIN-LOG-010', 'WIN-LOG-011'
    )]
    [string[]]$CheckId
)

function Get-TsrRegistryEvidence {
    param([string]$Path, [string[]]$Names, [switch]$AllValues)
    $key = $null
    try { $key = Get-Item -LiteralPath $Path -ErrorAction Stop }
    catch {
        if ($_.FullyQualifiedErrorId -notmatch '^PathNotFound,') { throw }
    }
    $presentNames = @()
    if ($null -ne $key) { $presentNames = @($key.GetValueNames()) }
    if ($AllValues) { $Names = $presentNames }
    if ($AllValues -and $Names.Count -eq 0) {
        [pscustomobject]@{ RegistryPath = $Path; KeyPresent = ($null -ne $key); Name = $null; Present = $false; Value = $null }
        return
    }
    foreach ($name in $Names) {
        $exists = $presentNames -contains $name
        $value = $null
        if ($exists) { $value = $key.GetValue($name, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames) }
        [pscustomobject]@{ RegistryPath = $Path; KeyPresent = ($null -ne $key); Name = $name; Present = $exists; Value = $value }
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

# Preserve per-channel errors so an inaccessible channel cannot silently disappear.
function Get-TsrLogEvidence {
    param([string[]]$Names)
    foreach ($name in $Names) {
        try {
            $log = Get-WinEvent -ListLog $name -ErrorAction Stop
            if ($null -eq $log) { throw 'No channel configuration returned.' }
            [pscustomobject]@{
                EvidenceType = 'EventChannel'; LogName = $name; EvidenceStatus = 'collected'
                IsEnabled = $log.IsEnabled; LogMode = $log.LogMode; MaximumSizeInBytes = $log.MaximumSizeInBytes
                RecordCount = $log.RecordCount; LogType = $log.LogType; Diagnostic = $null
            }
        } catch {
            $rowStatus = Get-TsrErrorStatus -Record $_
            if ($_.FullyQualifiedErrorId -match '^NoMatchingLogsFound,') { $rowStatus = 'not_supported' }
            [pscustomobject]@{
                EvidenceType = 'EventChannel'; LogName = $name; EvidenceStatus = $rowStatus
                IsEnabled = $null; LogMode = $null; MaximumSizeInBytes = $null
                RecordCount = $null; LogType = $null; Diagnostic = $_.Exception.Message
            }
        }
    }
}

$checks = [ordered]@{
    'WIN-LOG-001' = @{
        Title = 'Advanced Audit Policy'
        Mode = 'Default'
        Requires = @('auditpol.exe')
        Run = {
            $ErrorActionPreference = 'Stop'
            $lines = @(& auditpol.exe /get /category:* /r)
            $exitCode = $LASTEXITCODE
            if ($exitCode -ne 0) {
                if ($exitCode -in @(5, 1314)) { throw "TSR:access_denied: auditpol exited with code $exitCode." }
                throw "auditpol exited with code $exitCode."
            }
            if ($lines.Count -lt 2) { throw 'auditpol did not return a report with data rows.' }
            [pscustomobject]@{ Format = 'CSV'; Source = 'auditpol /get /category:* /r'; CsvText = ($lines -join "`r`n") }
        }
    }
    'WIN-LOG-002' = @{
        Title = 'Audit Policy Subcategory Override'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrRegistryEvidence -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -Names 'SCENoApplyLegacyAuditPolicy'
        }
    }
    'WIN-LOG-003' = @{
        Title = 'Core Event Log Configuration & Retention'
        Mode = 'Default'
        Requires = @('Get-WinEvent')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrLogEvidence -Names 'Security', 'System', 'Application'
        }
    }
    'WIN-LOG-004' = @{
        Title = 'Security-Relevant Operational Channels'
        Mode = 'Opt-in'
        Requires = @('Get-WinEvent')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrLogEvidence -Names @(
                'Microsoft-Windows-PowerShell/Operational',
                'PowerShellCore/Operational',
                'Windows PowerShell',
                'Microsoft-Windows-Windows Defender/Operational',
                'Microsoft-Windows-TaskScheduler/Operational',
                'Microsoft-Windows-WMI-Activity/Operational',
                'Microsoft-Windows-WinRM/Operational',
                'Microsoft-Windows-Eventlog-ForwardingPlugin/Operational',
                'ForwardedEvents',
                'Microsoft-Windows-Sysmon/Operational'
            )
        }
    }
    'WIN-LOG-005' = @{
        Title = 'PowerShell Script Block Logging'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            foreach ($path in @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging', 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging')) {
                Get-TsrRegistryEvidence -Path $path -Names 'EnableScriptBlockLogging', 'EnableScriptBlockInvocationLogging'
            }
        }
    }
    'WIN-LOG-006' = @{
        Title = 'PowerShell Module Logging'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            foreach ($path in @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging', 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging')) {
                Get-TsrRegistryEvidence -Path $path -Names 'EnableModuleLogging'
            }
            foreach ($path in @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging\ModuleNames', 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging\ModuleNames')) {
                Get-TsrRegistryEvidence -Path $path -AllValues
            }
        }
    }
    'WIN-LOG-007' = @{
        Title = 'PowerShell Transcription'
        Mode = 'Opt-in'
        Run = {
            $ErrorActionPreference = 'Stop'
            foreach ($path in @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\Transcription', 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\Transcription')) {
                Get-TsrRegistryEvidence -Path $path -Names 'EnableTranscripting', 'EnableInvocationHeader', 'OutputDirectory'
            }
        }
    }
    'WIN-LOG-008' = @{
        Title = 'Process Creation Command Line Auditing'
        Mode = 'Default'
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrRegistryEvidence -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit' -Names 'ProcessCreationIncludeCmdLine_Enabled'
        }
    }
    'WIN-LOG-009' = @{
        Title = 'Windows Event Forwarding Configuration'
        Mode = 'Opt-in'
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrRegistryEvidence -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\EventLog\EventForwarding\SubscriptionManager' -AllValues
        }
    }
    'WIN-LOG-010' = @{
        Title = 'Event Logging & Forwarding Services'
        Mode = 'Default'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-CimInstance -ClassName Win32_Service -Filter "Name='EventLog' OR Name='WinRM' OR Name='Wecsvc'" -ErrorAction Stop |
                Select-Object Name, State, StartMode
        }
    }
    'WIN-LOG-011' = @{
        Title = 'Sysmon Service & Event Channel'
        Mode = 'Default'
        Requires = @('Get-CimInstance', 'Get-WinEvent')
        Run = {
            $ErrorActionPreference = 'Stop'
            $services = @(Get-CimInstance -ClassName Win32_Service -Filter "Name='Sysmon' OR Name='Sysmon64'" -ErrorAction Stop |
                Select-Object Name, State, StartMode)
            [pscustomobject]@{ EvidenceType = 'ServiceInventory'; MatchedServices = $services; MatchCount = $services.Count; EvidenceStatus = 'collected' }
            Get-TsrLogEvidence -Names 'Microsoft-Windows-Sysmon/Operational'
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
            if ($failedRows.Count -lt $data.Count) { $status = 'partial' }
            else {
                $statuses = @($failedRows | Select-Object -ExpandProperty EvidenceStatus -Unique)
                $status = if ($statuses.Count -eq 1) { $statuses[0] } else { 'error' }
            }
            $detail = "$($failedRows.Count) channel queries failed or were unavailable; see individual diagnostics."
        }
        $missing = @($data | Where-Object { $_.PSObject.Properties['Present'] -and $_.Present -eq $false }).Count
        if ($missing -gt 0) { $detail = "$missing named or enumerated registry entries were absent; effective settings require separate interpretation." }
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
