# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-CFG-001' = @{ Title = 'Subscription Placement and Offer Metadata'; Mode = 'Default'; Scope = 'Subscription'; Run = {
            [pscustomobject]@{ LocationPlacementId = $subscription['subscriptionPolicies']['locationPlacementId']; QuotaId = $subscription['subscriptionPolicies']['quotaId']; SpendingLimit = $subscription['subscriptionPolicies']['spendingLimit'] }
        }
    }
    'AZURE-CFG-002' = @{ Title = 'Resource Provider Registration Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureProviders
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
