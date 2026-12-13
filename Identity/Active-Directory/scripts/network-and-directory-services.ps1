# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/network-and-directory-services.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-NET-001', 'AD-NET-002', 'AD-NET-003')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-NET-001' = @{
        Title = 'Selected Directory Server Readiness'
        Mode = 'Default'
        Scope = 'DC'
        Run = {
            $root | Select-Object isSynchronized, isGlobalCatalogReady
        }
    }
    'AD-NET-002' = @{
        Title = 'Directory Site Inventory'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            $base = "CN=Sites,$($root.configurationNamingContext)"
            ActiveDirectory\Get-ADObject -LDAPFilter '(objectClass=site)' -SearchBase $base -SearchScope OneLevel @ad |
                Select-Object Name
        }
    }
    'AD-NET-003' = @{
        Title = 'Directory Subnet Assignment Inventory'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            $base = "CN=Subnets,CN=Sites,$($root.configurationNamingContext)"
            ActiveDirectory\Get-ADObject -LDAPFilter '(objectClass=subnet)' -SearchBase $base -SearchScope OneLevel -Properties siteObject @ad |
                Select-Object Name, siteObject
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
