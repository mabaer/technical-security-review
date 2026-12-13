# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/group-policy.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-GPO-001', 'AD-GPO-002', 'AD-GPO-003')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-GPO-001' = @{
        Title = 'Domain Group Policy Link Metadata'
        Mode = 'Default'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADObject -Identity $root.defaultNamingContext -Partition $root.defaultNamingContext -Properties gPLink, gPOptions @ad |
                Select-Object gPOptions, @{Name='LinkAttributePresent';Expression={if ($null -eq $_.gPLink) {$null} else {-not [string]::IsNullOrWhiteSpace([string]$_.gPLink)}}}
        }
    }
    'AD-GPO-002' = @{
        Title = 'Group Policy Container Inventory'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            $policyBase = "CN=Policies,CN=System,$($root.defaultNamingContext)"
            ActiveDirectory\Get-ADObject -LDAPFilter '(objectClass=groupPolicyContainer)' -SearchBase $policyBase -SearchScope OneLevel -Properties displayName, flags, versionNumber, whenChanged @ad |
                Select-Object Name, displayName, flags, versionNumber, whenChanged
        }
    }
    'AD-GPO-003' = @{
        Title = 'OU Group Policy Link and Inheritance Metadata'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADOrganizationalUnit -Filter * -SearchBase $root.defaultNamingContext -SearchScope Subtree -Properties gPLink, gPOptions @ad |
                Select-Object DistinguishedName, gPOptions, @{Name='LinkAttributePresent';Expression={if ($null -eq $_.gPLink) {$null} else {-not [string]::IsNullOrWhiteSpace([string]$_.gPLink)}}}
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
