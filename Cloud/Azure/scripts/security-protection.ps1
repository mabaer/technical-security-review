# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-PRO-001' = @{ Title = 'Subscription Defender for Cloud Plan Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "SecurityResources | where type =~ 'microsoft.security/pricings' | where id startswith '$subscriptionScope/' | where id startswith '$subscriptionScope/providers/Microsoft.Security/pricings/' | project id, planName = name, pricingTier = properties.pricingTier, subPlan = properties.subPlan | order by id asc" -Fields @('id','planName','pricingTier','subPlan')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
