# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 25)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'ENTRA-SYS-001' = @{ Title = 'Current Graph Session Context'; Mode = 'Default'; Scope = 'Connection'; Run = {
            [pscustomobject]@{ TenantId = [string]$initialContext.TenantId; Environment = [string]$initialContext.Environment; AuthType = [string]$initialContext.AuthType; ClientId = [string]$initialContext.ClientId; ContextScope = [string]$initialContext.ContextScope }
        }
    }
    'ENTRA-SYS-002' = @{ Title = 'Organization Identity'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            $o = Get-TsrEntraObject ('/organization/' + $ExpectedTenantId.ToString() + '?$select=id,displayName')
            if ([string]$o['id'] -ine $ExpectedTenantId.ToString()) { throw 'Organization identity mismatch.' }
            Get-TsrEntraFields $o @('id','displayName')
        }
    }
    'ENTRA-SYS-003' = @{ Title = 'Domain Inventory and Authentication Type'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/domains?$select=id,isVerified,isInitial,isDefault,authenticationType' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','isVerified','isInitial','isDefault','authenticationType') }
        }
    }
    'ENTRA-SYS-004' = @{ Title = 'Subscribed Product and Service Plan Availability'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/subscribedSkus?$select=id,skuId,skuPartNumber,capabilityStatus,consumedUnits,servicePlans' -IdentityKey id | ForEach-Object {
                $item = Get-TsrEntraFields $_ @('skuId','skuPartNumber','capabilityStatus','consumedUnits')
                $plans = @($_['servicePlans'] | ForEach-Object { Get-TsrEntraFields $_ @('servicePlanId','servicePlanName','provisioningStatus') })
                $item | Add-Member -NotePropertyName ServicePlans -NotePropertyValue $plans
                $item
            }
        }
    }
    'ENTRA-SYS-005' = @{ Title = 'Directory Synchronization Indicator'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrEntraFields (Get-TsrEntraObject ('/organization/' + $ExpectedTenantId.ToString() + '?$select=id,onPremisesSyncEnabled,onPremisesLastSyncDateTime')) @('id','onPremisesSyncEnabled','onPremisesLastSyncDateTime')
        }
    }
}
Invoke-TsrEntraModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId -MaxPages $MaxPages
