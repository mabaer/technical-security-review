# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 25)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'ENTRA-PRV-001' = @{ Title = 'Directory Role Definition Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/roleManagement/directory/roleDefinitions?$select=id,displayName,isBuiltIn,isEnabled' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','displayName','isBuiltIn','isEnabled') }
        }
    }
    'ENTRA-PRV-002' = @{ Title = 'Directory Role Assignment Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/roleManagement/directory/roleAssignments?$select=id,principalId,roleDefinitionId,directoryScopeId,appScopeId' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','principalId','roleDefinitionId','directoryScopeId','appScopeId') }
        }
    }
    'ENTRA-PRV-003' = @{ Title = 'PIM Eligible Role Schedule Instances'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/roleManagement/directory/roleEligibilityScheduleInstances?$select=id,principalId,roleDefinitionId,directoryScopeId,appScopeId,startDateTime,endDateTime,memberType' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','principalId','roleDefinitionId','directoryScopeId','appScopeId','startDateTime','endDateTime','memberType') }
        }
    }
    'ENTRA-PRV-004' = @{ Title = 'PIM Active Role Schedule Instances'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/roleManagement/directory/roleAssignmentScheduleInstances?$select=id,principalId,roleDefinitionId,directoryScopeId,appScopeId,startDateTime,endDateTime,assignmentType,memberType' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','principalId','roleDefinitionId','directoryScopeId','appScopeId','startDateTime','endDateTime','assignmentType','memberType') }
        }
    }
}
Invoke-TsrEntraModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId -MaxPages $MaxPages
