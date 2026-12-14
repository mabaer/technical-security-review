# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-ACL-001' = @{ Title = 'Storage Shared Key Authorization Policy'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.storage/storageaccounts' | where id startswith '$subscriptionScope/' | project id, allowSharedKeyAccess = properties.allowSharedKeyAccess, defaultToOAuthAuthentication = properties.defaultToOAuthAuthentication | order by id asc" -Fields @('id','allowSharedKeyAccess','defaultToOAuthAuthentication')
        }
    }
    'AZURE-ACL-002' = @{ Title = 'Key Vault Data Authorization Model'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.keyvault/vaults' | where id startswith '$subscriptionScope/' | project id, enableRbacAuthorization = properties.enableRbacAuthorization | order by id asc" -Fields @('id','enableRbacAuthorization')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
