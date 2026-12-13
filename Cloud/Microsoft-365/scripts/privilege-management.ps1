# SPDX-License-Identifier: MIT
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
    [ValidateNotNullOrEmpty()][string[]]$CheckId
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')
$checks = [ordered]@{
    'M365-PRV-001' = @{ Title = 'Exchange Management Role Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-ManagementRole' -Fields @('Name','RoleType')
        }
    }
    'M365-PRV-002' = @{ Title = 'Exchange End-User Role Assignment Policy Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-RoleAssignmentPolicy' -Fields @('Name','IsDefault')
        }
    }
}
Invoke-TsrM365Module -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId
