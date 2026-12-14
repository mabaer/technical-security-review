# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read checks/encryption.md before use.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateSet(
        'WIN-ENC-001', 'WIN-ENC-002', 'WIN-ENC-003', 'WIN-ENC-004',
        'WIN-ENC-005', 'WIN-ENC-006', 'WIN-ENC-007', 'WIN-ENC-008',
        'WIN-ENC-009'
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

# Only read specific BitLocker provider methods. Never retrieve recovery passwords or keys.
function Get-TsrBitLockerVolumes {
    $volumes = @(Get-CimInstance -Namespace 'root/CIMV2/Security/MicrosoftVolumeEncryption' -ClassName Win32_EncryptableVolume -ErrorAction Stop)
    if ($volumes.Count -eq 0) { throw 'TSR:not_applicable: No volumes returned by the BitLocker provider; coverage is limited to this provider.' }
    $volumes
}

function Invoke-TsrBitLockerRead {
    param([object]$Volume, [string]$Method, [hashtable]$Arguments = @{})
    $result = Invoke-CimMethod -InputObject $Volume -MethodName $Method -Arguments $Arguments -ErrorAction Stop
    if ($null -eq $result.ReturnValue) { throw "$Method returned no status code." }
    if ($result.ReturnValue -ne 0) { throw ('{0} returned 0x{1:X8}.' -f $Method, [uint32]$result.ReturnValue) }
    $result
}

function Get-TsrRegistryEvidence {
    param([string]$Path, [string[]]$Names)
    $key = $null
    try { $key = Get-Item -LiteralPath $Path -ErrorAction Stop }
    catch { if ($_.FullyQualifiedErrorId -notmatch '^PathNotFound,') { throw } }
    foreach ($name in $Names) {
        $present = ($null -ne $key -and $key.GetValueNames() -contains $name)
        $value = $null
        if ($present) { $value = $key.GetValue($name) }
        [pscustomobject]@{ EvidenceType = 'RegistryValue'; Path = $Path; Name = $name; KeyPresent = ($null -ne $key); Present = $present; Value = $value; EvidenceStatus = 'collected' }
    }
}

$checks = [ordered]@{
    'WIN-ENC-001' = @{
        Title = 'BitLocker Volume & Protection Status'
        Mode = 'Default'
        Requires = @('Get-CimInstance', 'Invoke-CimMethod')
        Run = {
            $ErrorActionPreference = 'Stop'
            foreach ($volume in Get-TsrBitLockerVolumes) {
                foreach ($method in @('GetProtectionStatus', 'GetConversionStatus')) {
                    try {
                        $arguments = @{}
                        if ($method -eq 'GetConversionStatus') { $arguments = @{ PrecisionFactor = [uint32]0 } }
                        $r = Invoke-TsrBitLockerRead -Volume $volume -Method $method -Arguments $arguments
                        $names = if ($method -eq 'GetProtectionStatus') { @('ProtectionStatus') } else { @('ConversionStatus', 'EncryptionPercentage') }
                        foreach ($row in Get-TsrProperties -InputObject $r -Names $names) {
                            [pscustomobject]@{ DriveLetter = $volume.DriveLetter; VolumeId = $volume.DeviceID; Method = $method; Name = $row.Name; Value = $row.Value; EvidenceStatus = $row.EvidenceStatus }
                        }
                    } catch {
                        [pscustomobject]@{ DriveLetter = $volume.DriveLetter; VolumeId = $volume.DeviceID; Method = $method; EvidenceStatus = (Get-TsrErrorStatus -Record $_); Diagnostic = $_.Exception.Message }
                    }
                }
            }
        }
    }
    'WIN-ENC-002' = @{
        Title = 'BitLocker Encryption Methods'
        Mode = 'Default'
        Requires = @('Get-CimInstance', 'Invoke-CimMethod')
        Run = {
            $ErrorActionPreference = 'Stop'
            foreach ($volume in Get-TsrBitLockerVolumes) {
                try {
                    $r = Invoke-TsrBitLockerRead -Volume $volume -Method 'GetEncryptionMethod'
                    $row = Get-TsrProperties -InputObject $r -Names 'EncryptionMethod'
                    [pscustomobject]@{ DriveLetter = $volume.DriveLetter; VolumeId = $volume.DeviceID; EncryptionMethod = $row.Value; EvidenceStatus = $row.EvidenceStatus }
                } catch {
                    [pscustomobject]@{ DriveLetter = $volume.DriveLetter; VolumeId = $volume.DeviceID; EvidenceStatus = (Get-TsrErrorStatus -Record $_); Diagnostic = $_.Exception.Message }
                }
            }
        }
    }
    'WIN-ENC-003' = @{
        Title = 'BitLocker Key Protector Types'
        Mode = 'Opt-in'
        Requires = @('Get-CimInstance', 'Invoke-CimMethod')
        Run = {
            $ErrorActionPreference = 'Stop'
            foreach ($volume in Get-TsrBitLockerVolumes) {
                try {
                    $r = Invoke-TsrBitLockerRead -Volume $volume -Method 'GetKeyProtectors' -Arguments @{ KeyProtectorType = [uint32]0 }
                    if (-not $r.PSObject.Properties['VolumeKeyProtectorID']) { throw 'Protector list property unavailable.' }
                    $ids = @($r.VolumeKeyProtectorID | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
                    if ($ids.Count -eq 0) {
                        [pscustomobject]@{ DriveLetter = $volume.DriveLetter; VolumeId = $volume.DeviceID; ProtectorCount = 0; EvidenceStatus = 'collected' }
                    }
                    foreach ($protectorId in $ids) {
                        try {
                            $p = Invoke-TsrBitLockerRead -Volume $volume -Method 'GetKeyProtectorType' -Arguments @{ VolumeKeyProtectorID = [string]$protectorId }
                            $row = Get-TsrProperties -InputObject $p -Names 'KeyProtectorType'
                            [pscustomobject]@{ DriveLetter = $volume.DriveLetter; VolumeId = $volume.DeviceID; KeyProtectorType = $row.Value; EvidenceStatus = $row.EvidenceStatus }
                        } catch {
                            [pscustomobject]@{ DriveLetter = $volume.DriveLetter; VolumeId = $volume.DeviceID; EvidenceStatus = (Get-TsrErrorStatus -Record $_); Diagnostic = 'Protector type query failed; details omitted to avoid recording protector identifiers.' }
                        }
                    }
                } catch {
                    [pscustomobject]@{ DriveLetter = $volume.DriveLetter; VolumeId = $volume.DeviceID; EvidenceStatus = (Get-TsrErrorStatus -Record $_); Diagnostic = 'Protector enumeration failed; details omitted.' }
                }
            }
        }
    }
    'WIN-ENC-004' = @{
        Title = 'Trusted Platform Module (TPM)'
        Mode = 'Default'
        Requires = @('Get-CimInstance')
        Run = {
            $ErrorActionPreference = 'Stop'
            $items = @(Get-CimInstance -Namespace 'root/CIMV2/Security/MicrosoftTpm' -ClassName Win32_Tpm -ErrorAction Stop)
            if ($items.Count -eq 0) { throw 'TSR:not_applicable: No TPM instance returned; verify platform support and provider visibility.' }
            foreach ($item in $items) {
                Get-TsrProperties -InputObject $item -Names 'SpecVersion', 'ManufacturerId', 'ManufacturerVersion', 'IsEnabled_InitialValue', 'IsActivated_InitialValue', 'IsOwned_InitialValue'
            }
        }
    }
    'WIN-ENC-005' = @{
        Title = 'Secure Boot Status'
        Mode = 'Default'
        Requires = @('Confirm-SecureBootUEFI')
        Run = {
            $ErrorActionPreference = 'Stop'
            $enabled = Confirm-SecureBootUEFI -ErrorAction Stop
            if ($enabled -isnot [bool]) { throw 'Secure Boot provider did not return a Boolean status.' }
            [pscustomobject]@{ SecureBootEnabled = $enabled; EvidenceStatus = 'collected' }
        }
    }
    'WIN-ENC-006' = @{
        Title = 'Schannel TLS & SSL Protocol Configuration'
        Mode = 'Default'
        Requires = @('Get-Item')
        Run = {
            $ErrorActionPreference = 'Stop'
            $root = 'HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols'
            foreach ($protocol in @('SSL 2.0', 'SSL 3.0', 'TLS 1.0', 'TLS 1.1', 'TLS 1.2', 'TLS 1.3')) {
                foreach ($role in @('Client', 'Server')) {
                    Get-TsrRegistryEvidence -Path "$root\$protocol\$role" -Names 'Enabled', 'DisabledByDefault'
                }
            }
        }
    }
    'WIN-ENC-007' = @{
        Title = 'TLS Cipher Suites'
        Mode = 'Default'
        Requires = @('Get-TlsCipherSuite')
        Run = {
            $ErrorActionPreference = 'Stop'
            $suites = @(Get-TlsCipherSuite -ErrorAction Stop)
            if ($suites.Count -eq 0) { throw 'No cipher suites returned; verify provider support.' }
            for ($i = 0; $i -lt $suites.Count; $i++) {
                $s = $suites[$i]
                $status = if ([string]::IsNullOrWhiteSpace($s.Name)) { 'partial' } else { 'collected' }
                [pscustomobject]@{ Order = $i + 1; Name = $s.Name; Protocols = $s.Protocols; Cipher = $s.Cipher; CipherLength = $s.CipherLength; Exchange = $s.Exchange; EvidenceStatus = $status }
            }
        }
    }
    'WIN-ENC-008' = @{
        Title = 'FIPS Algorithm Policy'
        Mode = 'Default'
        Requires = @('Get-Item')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrRegistryEvidence -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\FIPSAlgorithmPolicy' -Names 'Enabled'
        }
    }
    'WIN-ENC-009' = @{
        Title = 'Local Machine Certificate Metadata'
        Mode = 'Opt-in'
        Requires = @('Get-ChildItem')
        Run = {
            $ErrorActionPreference = 'Stop'
            $certificates = @(Get-ChildItem -LiteralPath 'Cert:\LocalMachine\My' -ErrorAction Stop)
            [pscustomobject]@{ EvidenceType = 'StoreInventory'; Store = 'LocalMachine/My'; CertificateCount = $certificates.Count; EvidenceStatus = 'collected' }
            foreach ($cert in $certificates) {
                [pscustomobject]@{ EvidenceType = 'Certificate'; Subject = $cert.Subject; Issuer = $cert.Issuer; Thumbprint = $cert.Thumbprint; NotBefore = $cert.NotBefore; NotAfter = $cert.NotAfter; HasPrivateKey = $cert.HasPrivateKey; SignatureAlgorithmOid = $cert.SignatureAlgorithm.Value; EvidenceStatus = 'collected' }
            }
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
