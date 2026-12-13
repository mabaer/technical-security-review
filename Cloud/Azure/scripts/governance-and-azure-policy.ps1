# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-GOV-001' = @{ Title = 'Local Policy Assignment Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "PolicyResources | where type =~ 'microsoft.authorization/policyassignments' | where id startswith '$subscriptionScope/' | project id, policyDefinitionId = tostring(properties.policyDefinitionId), enforcementMode = tostring(properties.enforcementMode), excludedScopeCount = array_length(properties.notScopes) | order by id asc" -Fields @('id','policyDefinitionId','enforcementMode','excludedScopeCount')
        }
    }
    'AZURE-GOV-002' = @{ Title = 'Local Policy Exemption Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "PolicyResources | where type =~ 'microsoft.authorization/policyexemptions' | where id startswith '$subscriptionScope/' | project id, policyAssignmentId = tostring(properties.policyAssignmentId), exemptionCategory = tostring(properties.exemptionCategory), expiresOn = tostring(properties.expiresOn) | order by id asc" -Fields @('id','policyAssignmentId','exemptionCategory','expiresOn')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
