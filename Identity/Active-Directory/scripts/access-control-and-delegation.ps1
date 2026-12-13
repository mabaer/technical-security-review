# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/access-control-and-delegation.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-ACL-001', 'AD-ACL-002')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-ACL-001' = @{
        Title = 'Organizational Unit Inventory'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADOrganizationalUnit -Filter * -SearchBase $root.defaultNamingContext -SearchScope Subtree -Properties ProtectedFromAccidentalDeletion @ad |
                Select-Object Name, DistinguishedName, ProtectedFromAccidentalDeletion
        }
    }
    'AD-ACL-002' = @{
        Title = 'Kerberos Delegation Configuration Summary'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            $filters = [ordered]@{
                UnconstrainedFlag = '(&(objectClass=user)(userAccountControl:1.2.840.113556.1.4.803:=524288))'
                ConstrainedTargetsPresent = '(&(objectClass=user)(msDS-AllowedToDelegateTo=*))'
                ProtocolTransitionFlag = '(&(objectClass=user)(userAccountControl:1.2.840.113556.1.4.803:=16777216))'
                ResourceBasedDescriptorPresent = '(&(objectClass=user)(msDS-AllowedToActOnBehalfOfOtherIdentity=*))'
            }
            foreach ($entry in $filters.GetEnumerator()) {
                $count = (ActiveDirectory\Get-ADObject -LDAPFilter $entry.Value -SearchBase $root.defaultNamingContext -SearchScope Subtree @ad | Measure-Object).Count
                [pscustomobject]@{ ConfigurationMarker = $entry.Key; VisibleCount = $count }
            }
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
