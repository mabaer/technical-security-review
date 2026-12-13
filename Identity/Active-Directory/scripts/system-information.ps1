# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/system-information.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-SYS-001', 'AD-SYS-002', 'AD-SYS-003', 'AD-SYS-004', 'AD-SYS-005', 'AD-SYS-006', 'AD-SYS-007')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-SYS-001' = @{
        Title = 'Directory Server Identity and Naming Context'
        Mode = 'Default'
        Scope = 'DC'
        Run = {
            $root | Select-Object dnsHostName, defaultNamingContext, domainControllerFunctionality, domainFunctionality
        }
    }
    'AD-SYS-002' = @{
        Title = 'Domain Identity and Functional Level'
        Mode = 'Default'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADDomain -Identity $root.defaultNamingContext @ad |
                Select-Object DNSRoot, DomainSID, DomainMode
        }
    }
    'AD-SYS-003' = @{
        Title = 'Selected Domain Controller Metadata'
        Mode = 'Default'
        Scope = 'DC'
        Run = {
            ActiveDirectory\Get-ADDomainController -Identity $Server @ad |
                Select-Object HostName, Site, IsReadOnly, IsGlobalCatalog, OperatingSystem, OperatingSystemVersion
        }
    }
    'AD-SYS-004' = @{
        Title = 'Domain Operations Master Role Holders'
        Mode = 'Default'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADDomain -Identity $root.defaultNamingContext @ad |
                Select-Object PDCEmulator, RIDMaster, InfrastructureMaster
        }
    }
    'AD-SYS-005' = @{
        Title = 'Forest Identity and Functional Level'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            $root | Select-Object rootDomainNamingContext, forestFunctionality, configurationNamingContext, schemaNamingContext
        }
    }
    'AD-SYS-006' = @{
        Title = 'Domain Controller Inventory'
        Mode = 'Opt-in'
        Scope = 'Domain'
        Run = {
            ActiveDirectory\Get-ADDomainController -Filter * @ad |
                Select-Object HostName, Site, IsReadOnly, IsGlobalCatalog, OperatingSystem, OperatingSystemVersion
        }
    }
    'AD-SYS-007' = @{
        Title = 'Forest Schema Version'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            ActiveDirectory\Get-ADObject -Identity $root.schemaNamingContext -Partition $root.schemaNamingContext -Properties objectVersion @ad |
                Select-Object objectVersion
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
