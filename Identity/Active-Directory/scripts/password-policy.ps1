# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/password-policy.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-PWD-001', 'AD-PWD-002', 'AD-PWD-003', 'AD-PWD-004', 'AD-PWD-005')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-PWD-001' = @{
        Title = 'Default Domain Password Length and Complexity'
        Mode = 'Default'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADDefaultDomainPasswordPolicy -Identity $root.defaultNamingContext @ad |
                Select-Object MinPasswordLength, ComplexityEnabled
        }
    }
    'AD-PWD-002' = @{
        Title = 'Default Domain Password History and Age'
        Mode = 'Default'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADDefaultDomainPasswordPolicy -Identity $root.defaultNamingContext @ad |
                Select-Object PasswordHistoryCount, MinPasswordAge, MaxPasswordAge
        }
    }
    'AD-PWD-003' = @{
        Title = 'Default Domain Reversible Encryption Policy'
        Mode = 'Default'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADDefaultDomainPasswordPolicy -Identity $root.defaultNamingContext @ad |
                Select-Object ReversibleEncryptionEnabled
        }
    }
    'AD-PWD-004' = @{
        Title = 'Default Domain Account Lockout Policy'
        Mode = 'Default'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADDefaultDomainPasswordPolicy -Identity $root.defaultNamingContext @ad |
                Select-Object LockoutThreshold, LockoutDuration, LockoutObservationWindow
        }
    }
    'AD-PWD-005' = @{
        Title = 'Fine-Grained Password Policy Inventory'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADFineGrainedPasswordPolicy -Filter * @ad |
                Select-Object Name, Precedence, MinPasswordLength, ComplexityEnabled, PasswordHistoryCount,
                    MinPasswordAge, MaxPasswordAge, ReversibleEncryptionEnabled, LockoutThreshold,
                    LockoutDuration, LockoutObservationWindow
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
