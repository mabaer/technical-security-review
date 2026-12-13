# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/security-configuration.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-CFG-001', 'AD-CFG-002', 'AD-CFG-003')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-CFG-001' = @{
        Title = 'Machine Account Creation Quota'
        Mode = 'Default'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADObject -Identity $root.defaultNamingContext -Partition $root.defaultNamingContext -Properties 'ms-DS-MachineAccountQuota' @ad |
                Select-Object 'ms-DS-MachineAccountQuota'
        }
    }
    'AD-CFG-002' = @{
        Title = 'Directory Service Heuristics'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            $dn = "CN=Directory Service,CN=Windows NT,CN=Services,$($root.configurationNamingContext)"
            ActiveDirectory\Get-ADObject -Identity $dn -Partition $root.configurationNamingContext -Properties dSHeuristics @ad |
                Select-Object dSHeuristics
        }
    }
    'AD-CFG-003' = @{
        Title = 'Directory Service LDAP Policy Assignment'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            ActiveDirectory\Get-ADObject -Identity $root.dsServiceName -Partition $root.configurationNamingContext -Properties queryPolicyObject @ad |
                Select-Object queryPolicyObject
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
