# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 25)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'ENTRA-APP-001' = @{ Title = 'Application Registration Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/applications?$select=id,appId,displayName,signInAudience' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','appId','displayName','signInAudience') }
        }
    }
    'ENTRA-APP-002' = @{ Title = 'Service Principal Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/servicePrincipals?$select=id,appId,displayName,servicePrincipalType,accountEnabled,appRoleAssignmentRequired' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','appId','displayName','servicePrincipalType','accountEnabled','appRoleAssignmentRequired') }
        }
    }
    'ENTRA-APP-003' = @{ Title = 'Admin Consent Request Workflow Status'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrEntraFields (Get-TsrEntraObject '/policies/adminConsentRequestPolicy?$select=isEnabled,requestDurationInDays') @('isEnabled','requestDurationInDays')
        }
    }
}
Invoke-TsrEntraModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId -MaxPages $MaxPages
