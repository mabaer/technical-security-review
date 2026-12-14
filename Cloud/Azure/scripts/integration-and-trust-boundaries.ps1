# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-INT-001' = @{ Title = 'Azure Lighthouse Local Registration Assignment Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "ManagedServicesResources | where type =~ 'microsoft.managedservices/registrationassignments' | where id startswith '$subscriptionScope/' | project id, registrationDefinitionId = properties.registrationDefinitionId | order by id asc" -Fields @('id','registrationDefinitionId')
        }
    }
    'AZURE-INT-002' = @{ Title = 'Service Bus Namespace Local Authentication Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.servicebus/namespaces' | where id startswith '$subscriptionScope/' | project id, disableLocalAuth = properties.disableLocalAuth | order by id asc" -Fields @('id','disableLocalAuth')
        }
    }
    'AZURE-INT-003' = @{ Title = 'Event Hubs Namespace Local Authentication Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.eventhub/namespaces' | where id startswith '$subscriptionScope/' | project id, disableLocalAuth = properties.disableLocalAuth | order by id asc" -Fields @('id','disableLocalAuth')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
