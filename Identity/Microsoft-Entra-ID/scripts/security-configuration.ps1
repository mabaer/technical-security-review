# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 25)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'ENTRA-CFG-001' = @{ Title = 'Default Member Object Creation Permissions'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            $p = Get-TsrEntraObject '/policies/authorizationPolicy?$select=defaultUserRolePermissions'
            Get-TsrEntraFields $p['defaultUserRolePermissions'] @('allowedToCreateApps','allowedToCreateSecurityGroups','allowedToCreateTenants')
        }
    }
    'ENTRA-CFG-002' = @{ Title = 'Default Member Directory Read Permissions'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            $p = Get-TsrEntraObject '/policies/authorizationPolicy?$select=defaultUserRolePermissions'
            Get-TsrEntraFields $p['defaultUserRolePermissions'] @('allowedToReadOtherUsers')
        }
    }
    'ENTRA-CFG-003' = @{ Title = 'Email-Based Self-Service Organization Admission'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrEntraFields (Get-TsrEntraObject '/policies/authorizationPolicy?$select=allowEmailVerifiedUsersToJoinOrganization,allowedToSignUpEmailBasedSubscriptions') @('allowEmailVerifiedUsersToJoinOrganization','allowedToSignUpEmailBasedSubscriptions')
        }
    }
}
Invoke-TsrEntraModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId -MaxPages $MaxPages
