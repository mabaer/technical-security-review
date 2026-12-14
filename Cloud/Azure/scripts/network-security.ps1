# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-NET-001' = @{ Title = 'Public IP Resource Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.network/publicipaddresses' | where id startswith '$subscriptionScope/' | project id, allocationMethod = properties.publicIPAllocationMethod, ipVersion = properties.publicIPAddressVersion, skuName = sku.name | order by id asc" -Fields @('id','allocationMethod','ipVersion','skuName')
        }
    }
    'AZURE-NET-002' = @{ Title = 'Network Security Group Association Summary'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.network/networksecuritygroups' | where id startswith '$subscriptionScope/' | project id, customRuleCount = array_length(properties.securityRules), subnetCount = array_length(properties.subnets), nicCount = array_length(properties.networkInterfaces) | order by id asc" -Fields @('id','customRuleCount','subnetCount','nicCount')
        }
    }
    'AZURE-NET-003' = @{ Title = 'Private Endpoint Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.network/privateendpoints' | where id startswith '$subscriptionScope/' | project id, provisioningState = properties.provisioningState, connectionCount = array_length(properties.privateLinkServiceConnections), manualConnectionCount = array_length(properties.manualPrivateLinkServiceConnections) | order by id asc" -Fields @('id','provisioningState','connectionCount','manualConnectionCount')
        }
    }
    'AZURE-NET-004' = @{ Title = 'Storage Network Access Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.storage/storageaccounts' | where id startswith '$subscriptionScope/' | project id, publicNetworkAccess = properties.publicNetworkAccess, defaultAction = properties.networkAcls.defaultAction, bypass = properties.networkAcls.bypass | order by id asc" -Fields @('id','publicNetworkAccess','defaultAction','bypass')
        }
    }
    'AZURE-NET-005' = @{ Title = 'Key Vault Network Access Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.keyvault/vaults' | where id startswith '$subscriptionScope/' | project id, publicNetworkAccess = properties.publicNetworkAccess, defaultAction = properties.networkAcls.defaultAction, bypass = properties.networkAcls.bypass | order by id asc" -Fields @('id','publicNetworkAccess','defaultAction','bypass')
        }
    }
    'AZURE-NET-006' = @{ Title = 'Azure SQL Logical Server Network Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.sql/servers' | where id startswith '$subscriptionScope/' | project id, publicNetworkAccess = properties.publicNetworkAccess | order by id asc" -Fields @('id','publicNetworkAccess')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
