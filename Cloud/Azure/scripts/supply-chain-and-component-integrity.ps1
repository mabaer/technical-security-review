# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-SUP-001' = @{ Title = 'Container Registry Authentication Policy'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.containerregistry/registries' | where id startswith '$subscriptionScope/' | project id, adminUserEnabled = properties.adminUserEnabled, anonymousPullEnabled = properties.anonymousPullEnabled | order by id asc" -Fields @('id','adminUserEnabled','anonymousPullEnabled')
        }
    }
    'AZURE-SUP-002' = @{ Title = 'Container Registry Network and Export Policy'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.containerregistry/registries' | where id startswith '$subscriptionScope/' | project id, publicNetworkAccess = properties.publicNetworkAccess, exportPolicy = properties.policies.exportPolicy.status, skuName = sku.name | order by id asc" -Fields @('id','publicNetworkAccess','exportPolicy','skuName')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
