# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/account-management.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-ACC-001', 'AD-ACC-002', 'AD-ACC-003', 'AD-ACC-004', 'AD-ACC-005', 'AD-ACC-006')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-ACC-001' = @{
        Title = 'Built-in Administrator Account Status'
        Mode = 'Default'
        Scope = 'Domain'
        Run = {
            $domain = ActiveDirectory\Get-ADDomain -Identity $root.defaultNamingContext @ad
            ActiveDirectory\Get-ADUser -Identity ("{0}-500" -f $domain.DomainSID.Value) -Partition $root.defaultNamingContext -Properties AccountExpirationDate @ad |
                Select-Object Enabled, AccountExpirationDate
        }
    }
    'AD-ACC-002' = @{
        Title = 'Built-in Guest Account Status'
        Mode = 'Default'
        Scope = 'Domain'
        Run = {
            $domain = ActiveDirectory\Get-ADDomain -Identity $root.defaultNamingContext @ad
            ActiveDirectory\Get-ADUser -Identity ("{0}-501" -f $domain.DomainSID.Value) -Partition $root.defaultNamingContext @ad |
                Select-Object Enabled
        }
    }
    'AD-ACC-003' = @{
        Title = 'User Account Lifecycle Inventory'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADUser -Filter * -SearchBase $root.defaultNamingContext -SearchScope Subtree -Properties AccountExpirationDate, LastLogonDate, PasswordLastSet, whenCreated, LockedOut @ad |
                Select-Object SamAccountName, Enabled, LockedOut, AccountExpirationDate, LastLogonDate, PasswordLastSet, whenCreated
        }
    }
    'AD-ACC-004' = @{
        Title = 'Account Password and Preauthentication Exceptions'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADUser -Filter * -SearchBase $root.defaultNamingContext -SearchScope Subtree -Properties PasswordNeverExpires, PasswordNotRequired, DoesNotRequirePreAuth, AllowReversiblePasswordEncryption @ad |
                Select-Object SamAccountName, Enabled, PasswordNeverExpires, PasswordNotRequired, DoesNotRequirePreAuth, AllowReversiblePasswordEncryption
        }
    }
    'AD-ACC-005' = @{
        Title = 'Computer Account Lifecycle Inventory'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADComputer -Filter * -SearchBase $root.defaultNamingContext -SearchScope Subtree -Properties LastLogonDate, PasswordLastSet, whenCreated @ad |
                Select-Object Name, Enabled, LastLogonDate, PasswordLastSet, whenCreated
        }
    }
    'AD-ACC-006' = @{
        Title = 'Managed Service Account Inventory'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADServiceAccount -Filter * -SearchBase $root.defaultNamingContext -SearchScope Subtree @ad |
                Select-Object Name, ObjectClass, Enabled
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
