# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-SYS-001' = @{ Title = 'Current Azure Context'; Mode = 'Default'; Scope = 'Connection'; Run = {
            [pscustomobject]@{ TenantId = [string]$initialContext.Tenant.Id; SubscriptionId = [string]$initialContext.Subscription.Id; Environment = [string]$initialContext.Environment.Name; AccountType = [string]$initialContext.Account.Type }
        }
    }
    'AZURE-SYS-002' = @{ Title = 'Subscription Identity and State'; Mode = 'Default'; Scope = 'Subscription'; Run = {
            [pscustomobject]@{ SubscriptionId = $subscription['subscriptionId']; TenantId = $subscription['tenantId']; State = $subscription['state']; DisplayName = $subscription['displayName'] }
        }
    }
    'AZURE-SYS-003' = @{ Title = 'Resource Group Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "ResourceContainers | where type =~ 'microsoft.resources/subscriptions/resourcegroups' | where id startswith '$subscriptionScope/' | project id, name, location | order by id asc" -Fields @('id','name','location')
        }
    }
    'AZURE-SYS-004' = @{ Title = 'Resource Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where id startswith '$subscriptionScope/' | project id, type, resourceGroup, location | order by id asc" -Fields @('id','type','resourceGroup','location')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
