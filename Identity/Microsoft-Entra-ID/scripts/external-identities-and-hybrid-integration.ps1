# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 25)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'ENTRA-INT-001' = @{ Title = 'Guest Invitation Permission Policy'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrEntraFields (Get-TsrEntraObject '/policies/authorizationPolicy?$select=allowInvitesFrom') @('allowInvitesFrom')
        }
    }
    'ENTRA-INT-002' = @{ Title = 'Guest Directory Access Policy'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrEntraFields (Get-TsrEntraObject '/policies/authorizationPolicy?$select=guestUserRoleId') @('guestUserRoleId')
        }
    }
    'ENTRA-INT-003' = @{ Title = 'Cross-Tenant Partner Configuration Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/policies/crossTenantAccessPolicy/partners?$select=tenantId' -IdentityKey tenantId | ForEach-Object { Get-TsrEntraFields $_ @('tenantId') }
        }
    }
}
Invoke-TsrEntraModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId -MaxPages $MaxPages
