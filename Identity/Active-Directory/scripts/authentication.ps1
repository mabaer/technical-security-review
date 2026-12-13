# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/authentication.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-AUTH-006', 'AD-AUTH-007')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-AUTH-006' = @{
        Title = 'Authentication Policy Inventory'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            ActiveDirectory\Get-ADAuthenticationPolicy -Filter * -Properties Enforce, UserTGTLifetimeMins @ad |
                Select-Object Name, Enforce, UserTGTLifetimeMins
        }
    }
    'AD-AUTH-007' = @{
        Title = 'Authentication Policy Silo Inventory'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            ActiveDirectory\Get-ADAuthenticationPolicySilo -Filter * -Properties Enforce, UserAuthenticationPolicy, ComputerAuthenticationPolicy, ServiceAuthenticationPolicy @ad |
                Select-Object Name, Enforce, UserAuthenticationPolicy, ComputerAuthenticationPolicy, ServiceAuthenticationPolicy
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
