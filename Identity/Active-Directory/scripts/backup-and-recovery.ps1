# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/backup-and-recovery.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-BAK-001', 'AD-BAK-002')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-BAK-001' = @{
        Title = 'Active Directory Recycle Bin Feature Status'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            ActiveDirectory\Get-ADOptionalFeature -Identity '766ddcd8-acd0-445e-f3b9-a7f9b6744f2a' @ad |
                Select-Object FeatureGUID, EnabledScopes
        }
    }
    'AD-BAK-002' = @{
        Title = 'Directory Object Retention Configuration'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            $dn = "CN=Directory Service,CN=Windows NT,CN=Services,$($root.configurationNamingContext)"
            ActiveDirectory\Get-ADObject -Identity $dn -Partition $root.configurationNamingContext -Properties tombstoneLifetime, msDS-DeletedObjectLifetime @ad |
                Select-Object tombstoneLifetime, msDS-DeletedObjectLifetime
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
