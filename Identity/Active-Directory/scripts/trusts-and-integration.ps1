# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/trusts-and-integration.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-INT-001', 'AD-INT-002')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-INT-001' = @{
        Title = 'Local Domain Trust Inventory'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            $base = "CN=System,$($root.defaultNamingContext)"
            ActiveDirectory\Get-ADObject -LDAPFilter '(objectClass=trustedDomain)' -SearchBase $base -SearchScope OneLevel -Properties trustPartner, trustDirection, trustType @ad |
                Select-Object Name, trustPartner, trustDirection, trustType
        }
    }
    'AD-INT-002' = @{
        Title = 'Local Trust Attribute and Encryption Metadata'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            $base = "CN=System,$($root.defaultNamingContext)"
            ActiveDirectory\Get-ADObject -LDAPFilter '(objectClass=trustedDomain)' -SearchBase $base -SearchScope OneLevel -Properties trustAttributes, 'msDS-SupportedEncryptionTypes' @ad |
                Select-Object Name, trustAttributes, 'msDS-SupportedEncryptionTypes'
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
