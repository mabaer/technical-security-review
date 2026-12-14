# SPDX-License-Identifier: MIT
# Draft: runtime validation pending. Read checks/file-system-security.md before use.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateSet('WIN-FS-001', 'WIN-FS-002', 'WIN-FS-003')]
    [string[]]$CheckId,
    [Parameter(ParameterSetName = 'Collect')]
    [string]$Path,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateRange(1,500)]
    [int]$MaxChildren = 100
)

function Get-TsrErrorStatus {
    param([System.Management.Automation.ErrorRecord]$Record)
    if ($Record.Exception.Message -match '^TSR:(not_applicable|not_supported|access_denied):') { return $Matches[1] }
    if ($Record.CategoryInfo.Category -eq 'PermissionDenied' -or $Record.Exception -is [System.UnauthorizedAccessException] -or
        ($Record.Exception -is [Microsoft.Management.Infrastructure.CimException] -and $Record.Exception.StatusCode.ToString() -eq 'AccessDenied')) { return 'access_denied' }
    if ($Record.Exception -is [Microsoft.Management.Infrastructure.CimException] -and $Record.Exception.StatusCode.ToString() -in @('InvalidNamespace', 'InvalidClass', 'NotSupported')) { return 'not_supported' }
    return 'error'
}


# Restrict automated collection to explicit, absolute drive-letter paths.
# Reject reparse points at each path component before querying ACLs.
function Get-TsrLocalItem {
    param([string]$LiteralPath)
    if ($LiteralPath -notmatch '^[A-Za-z]:\\' -or $LiteralPath.Substring(2) -match '[:/*?"<>|]' -or $LiteralPath -match '[\x00-\x1f]') {
        throw 'TSR:not_applicable: Specify an absolute local drive-letter path, without wildcards or alternate data streams.'
    }
    $root = $LiteralPath.Substring(0,3)
    $drive = [System.IO.DriveInfo]::new($root)
    if ($drive.DriveType -ne [System.IO.DriveType]::Fixed) { throw 'TSR:not_applicable: Only fixed local drives are supported.' }
    # Use the filesystem provider explicitly, independent of custom PSDrive mappings.
    $current = $root
    $item = Get-Item -LiteralPath ("Microsoft.PowerShell.Core\FileSystem::$current") -Force -ErrorAction Stop
    if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { throw 'TSR:not_applicable: Reparse points are excluded.' }
    $parts = @($LiteralPath.Substring(3).TrimEnd('\') -split '\\' | Where-Object { $_ -ne '' })
    foreach ($part in $parts) {
        if ($part -in @('.','..') -or $part -match '[. ]$' -or $part -match '^(CON|PRN|AUX|NUL|COM[0-9\u00b9\u00b2\u00b3]|LPT[0-9\u00b9\u00b2\u00b3])(?:\.|$)') { throw 'TSR:not_applicable: Ambiguous or reserved path components are excluded.' }
        $current = [System.IO.Path]::Combine($current,$part)
        $item = Get-Item -LiteralPath ("Microsoft.PowerShell.Core\FileSystem::$current") -Force -ErrorAction Stop
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { throw 'TSR:not_applicable: Reparse points are excluded.' }
    }
    return $item
}
function Get-TsrFileAcl {
    param([string]$LiteralPath)
    $item = Get-TsrLocalItem -LiteralPath $LiteralPath
    $acl = Get-Acl -LiteralPath ("Microsoft.PowerShell.Core\FileSystem::$($item.FullName)") -ErrorAction Stop
    $sidType = [System.Security.Principal.SecurityIdentifier]
    $rules = @($acl.GetAccessRules($true,$true,$sidType) | ForEach-Object {
        [pscustomobject]@{
            SID = $_.IdentityReference.Value; Rights = [string]$_.FileSystemRights
            AccessMask = [int]$_.FileSystemRights; AccessControlType = [string]$_.AccessControlType
            IsInherited = $_.IsInherited; InheritanceFlags = [string]$_.InheritanceFlags
            PropagationFlags = [string]$_.PropagationFlags
        }
    })
    [pscustomobject]@{
        Path = $item.FullName; IsDirectory = $item.PSIsContainer
        OwnerSID = $acl.GetOwner($sidType).Value; GroupSID = $acl.GetGroup($sidType).Value
        InheritanceProtected = $acl.AreAccessRulesProtected; Canonical = $acl.AreAccessRulesCanonical
        SddlOwnerGroupDacl = $acl.GetSecurityDescriptorSddlForm([System.Security.AccessControl.AccessControlSections]'Owner, Group, Access')
        AccessRules = $rules; EvidenceStatus = 'collected'
    }
}

$checks = [ordered]@{
    'WIN-FS-001' = @{
        Title = 'File & Directory Ownership and DACL'
        Mode = 'Default'
        Requires = @('Get-Item', 'Get-Acl')
        Run = {
            $ErrorActionPreference = 'Stop'
            Get-TsrFileAcl -LiteralPath $Path
        }
    }
    'WIN-FS-002' = @{
        Title = 'Immediate Child Object Permissions'
        Mode = 'Opt-in'
        Requires = @('Get-Item', 'Get-Acl')
        Run = {
            $ErrorActionPreference = 'Stop'
            $parent = Get-TsrLocalItem -LiteralPath $Path
            if (-not $parent.PSIsContainer) { throw 'TSR:not_applicable: Child enumeration requires a directory.' }
            $count = 0
            $truncated = $false
            $enumerator = [System.IO.Directory]::EnumerateFileSystemEntries($parent.FullName).GetEnumerator()
            try {
                while ($enumerator.MoveNext()) {
                    if ($count -ge $MaxChildren) { $truncated = $true; break }
                    $count++
                    $child = $enumerator.Current
                    try { Get-TsrFileAcl -LiteralPath $child }
                    catch {
                        [pscustomobject]@{ Path = $child; EvidenceStatus = (Get-TsrErrorStatus -Record $_); Diagnostic = $_.Exception.Message }
                    }
                }
            } finally { $enumerator.Dispose() }
            [pscustomobject]@{ Path = $parent.FullName; Kind = 'EnumerationSummary'; ChildrenVisited = $count; MaxChildren = $MaxChildren; Truncated = $truncated; EvidenceStatus = $(if ($truncated) {'partial'} else {'collected'}) }
        }
    }
    'WIN-FS-003' = @{
        Title = 'File & Directory Attributes'
        Mode = 'Default'
        Requires = @('Get-Item')
        Run = {
            $ErrorActionPreference = 'Stop'
            $item = Get-TsrLocalItem -LiteralPath $Path
            [pscustomobject]@{
                Path = $item.FullName; IsDirectory = $item.PSIsContainer; Attributes = [string]$item.Attributes
                Encrypted = [bool]($item.Attributes -band [System.IO.FileAttributes]::Encrypted)
                Compressed = [bool]($item.Attributes -band [System.IO.FileAttributes]::Compressed)
                ReadOnly = [bool]($item.Attributes -band [System.IO.FileAttributes]::ReadOnly)
                EvidenceStatus = 'collected'
            }
        }
    }
}

# Offline metadata only; do not invoke any Run block or scope lookup.
if ($PSCmdlet.ParameterSetName -eq 'List') {
    if (-not $ListChecks) { throw 'Use -ListChecks without a false value.' }
    foreach ($id in $checks.Keys) {
        [pscustomobject]@{ CheckId = $id; Title = $checks[$id].Title; Mode = $checks[$id].Mode }
    }
    return
}

if ([string]::IsNullOrWhiteSpace($Path)) { throw 'An explicit local -Path is required; no collection was performed.' }

# Explicit IDs opt in; manual-only IDs are not accepted.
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
