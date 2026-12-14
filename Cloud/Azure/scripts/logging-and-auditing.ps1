# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-LOG-001' = @{ Title = 'Log Analytics Workspace Retention and Daily Cap'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.operationalinsights/workspaces' | where id startswith '$subscriptionScope/' | project id, retentionInDays = properties.retentionInDays, dailyQuotaGb = properties.workspaceCapping.dailyQuotaGb | order by id asc" -Fields @('id','retentionInDays','dailyQuotaGb')
        }
    }
    'AZURE-LOG-002' = @{ Title = 'Log Analytics Workspace Network and Access Mode'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.operationalinsights/workspaces' | where id startswith '$subscriptionScope/' | project id, publicNetworkAccessForIngestion = properties.publicNetworkAccessForIngestion, publicNetworkAccessForQuery = properties.publicNetworkAccessForQuery, enableResourceContextAccess = properties.features.enableLogAccessUsingOnlyResourcePermissions | order by id asc" -Fields @('id','publicNetworkAccessForIngestion','publicNetworkAccessForQuery','enableResourceContextAccess')
        }
    }
    'AZURE-LOG-003' = @{ Title = 'Activity Log Alert Rule Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.insights/activitylogalerts' | where id startswith '$subscriptionScope/' | project id, enabled = properties.enabled | order by id asc" -Fields @('id','enabled')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
