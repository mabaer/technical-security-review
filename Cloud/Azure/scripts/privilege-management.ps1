# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-PRV-001' = @{ Title = 'Subscription-Level Role Assignment Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "AuthorizationResources | where type =~ 'microsoft.authorization/roleassignments' | where id startswith '$subscriptionScope/' | where tostring(properties.scope) =~ '$subscriptionScope' | project id, roleDefinitionId = tostring(properties.roleDefinitionId), principalId = tostring(properties.principalId), principalType = tostring(properties.principalType), assignmentScope = tostring(properties.scope), hasCondition = isnotempty(tostring(properties.condition)) | order by id asc" -Fields @('id','roleDefinitionId','principalId','principalType','assignmentScope','hasCondition')
        }
    }
    'AZURE-PRV-002' = @{ Title = 'Child-Scope Role Assignment Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "AuthorizationResources | where type =~ 'microsoft.authorization/roleassignments' | where id startswith '$subscriptionScope/' | where tostring(properties.scope) startswith '$subscriptionScope/' | project id, roleDefinitionId = tostring(properties.roleDefinitionId), principalId = tostring(properties.principalId), principalType = tostring(properties.principalType), assignmentScope = tostring(properties.scope), hasCondition = isnotempty(tostring(properties.condition)) | order by id asc" -Fields @('id','roleDefinitionId','principalId','principalType','assignmentScope','hasCondition')
        }
    }
    'AZURE-PRV-003' = @{ Title = 'Locally Defined Custom Role Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "AuthorizationResources | where type =~ 'microsoft.authorization/roledefinitions' | where id startswith '$subscriptionScope/' | where tostring(properties.type) =~ 'CustomRole' | project id, roleName = tostring(properties.roleName), roleType = tostring(properties.type) | order by id asc" -Fields @('id','roleName','roleType')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
