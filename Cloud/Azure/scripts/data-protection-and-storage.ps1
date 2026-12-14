# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-DAT-001' = @{ Title = 'Storage Anonymous Blob Access Policy'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.storage/storageaccounts' | where id startswith '$subscriptionScope/' | project id, allowBlobPublicAccess = properties.allowBlobPublicAccess | order by id asc" -Fields @('id','allowBlobPublicAccess')
        }
    }
    'AZURE-DAT-002' = @{ Title = 'Storage Account Resilience Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.storage/storageaccounts' | where id startswith '$subscriptionScope/' | project id, accountKind = kind, redundancySku = sku.name | order by id asc" -Fields @('id','accountKind','redundancySku')
        }
    }
    'AZURE-DAT-003' = @{ Title = 'Managed Disk Network Export Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.compute/disks' | where id startswith '$subscriptionScope/' | project id, networkAccessPolicy = properties.networkAccessPolicy, publicNetworkAccess = properties.publicNetworkAccess, dataAccessAuthMode = properties.dataAccessAuthMode | order by id asc" -Fields @('id','networkAccessPolicy','publicNetworkAccess','dataAccessAuthMode')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
