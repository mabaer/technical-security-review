# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 25)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'ENTRA-ACC-001' = @{ Title = 'User Account State Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/users?$select=id,accountEnabled,userType,onPremisesSyncEnabled,createdDateTime' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','accountEnabled','userType','onPremisesSyncEnabled','createdDateTime') }
        }
    }
    'ENTRA-ACC-002' = @{ Title = 'Group Type and Management Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/groups?$select=id,groupTypes,securityEnabled,mailEnabled,isAssignableToRole,onPremisesSyncEnabled' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','groupTypes','securityEnabled','mailEnabled','isAssignableToRole','onPremisesSyncEnabled') }
        }
    }
}
Invoke-TsrEntraModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId -MaxPages $MaxPages
