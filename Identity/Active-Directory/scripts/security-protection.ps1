# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/security-protection.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-PRO-001')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-PRO-001' = @{
        Title = 'Domain KRBTGT Password Change Metadata'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            $domain = ActiveDirectory\Get-ADDomain -Identity $root.defaultNamingContext @ad
            ActiveDirectory\Get-ADUser -Identity ("{0}-502" -f $domain.DomainSID.Value) -Partition $root.defaultNamingContext -Properties PasswordLastSet @ad |
                Select-Object PasswordLastSet
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
