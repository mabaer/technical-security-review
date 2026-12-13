# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/privilege-management.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-PRV-001', 'AD-PRV-002', 'AD-PRV-003', 'AD-PRV-004')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-PRV-001' = @{
        Title = 'Security Group Inventory'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADGroup -Filter 'GroupCategory -eq "Security"' -SearchBase $root.defaultNamingContext -SearchScope Subtree @ad |
                Select-Object Name, SID, GroupScope, GroupCategory
        }
    }
    'AD-PRV-002' = @{
        Title = 'Direct Domain Admins Membership'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            $domain = ActiveDirectory\Get-ADDomain -Identity $root.defaultNamingContext @ad
            ActiveDirectory\Get-ADGroup -Identity ("{0}-512" -f $domain.DomainSID.Value) -Partition $root.defaultNamingContext -Properties member @ad |
                Select-Object SID, GroupScope, @{Name='DirectMemberReferences';Expression={$_.member}}
        }
    }
    'AD-PRV-003' = @{
        Title = 'Direct Built-in Administrators Membership'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADGroup -Identity 'S-1-5-32-544' -Partition $root.defaultNamingContext -Properties member @ad |
                Select-Object SID, GroupScope, @{Name='DirectMemberReferences';Expression={$_.member}}
        }
    }
    'AD-PRV-004' = @{
        Title = 'Protected Account Marker Inventory'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADObject -LDAPFilter '(&(adminCount=1)(|(objectClass=user)(objectClass=group)))' -SearchBase $root.defaultNamingContext -SearchScope Subtree -Properties adminCount, sAMAccountName @ad |
                Select-Object sAMAccountName, ObjectClass, adminCount
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
