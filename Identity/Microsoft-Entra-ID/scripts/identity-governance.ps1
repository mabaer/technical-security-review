# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 25)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'ENTRA-GOV-001' = @{ Title = 'Access Review Definition Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/identityGovernance/accessReviews/definitions?$select=id,status' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','status') }
        }
    }
    'ENTRA-GOV-002' = @{ Title = 'Entitlement Management Catalog Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/identityGovernance/entitlementManagement/catalogs?$select=id,state,isExternallyVisible' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','state','isExternallyVisible') }
        }
    }
    'ENTRA-GOV-003' = @{ Title = 'Lifecycle Workflow State Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/identityGovernance/lifecycleWorkflows/workflows?$select=id,category,isEnabled,isSchedulingEnabled' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','category','isEnabled','isSchedulingEnabled') }
        }
    }
}
Invoke-TsrEntraModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId -MaxPages $MaxPages
