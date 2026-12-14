# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 25)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'ENTRA-ACL-001' = @{ Title = 'Conditional Access Policy State Inventory'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/identity/conditionalAccess/policies?$select=id,state' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','state') }
        }
    }
    'ENTRA-ACL-002' = @{ Title = 'Named Location Metadata'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/identity/conditionalAccess/namedLocations?$select=id,displayName' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','displayName') }
        }
    }
}
Invoke-TsrEntraModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId -MaxPages $MaxPages
