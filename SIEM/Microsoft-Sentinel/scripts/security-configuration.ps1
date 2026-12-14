# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [Parameter(Mandatory=$true)][string]$ExpectedWorkspaceResourceId,
      [string[]]$CheckId)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'SENTINEL-CFG-001' = @{ Title = 'Workspace Local Authentication Configuration'; Mode = 'Default'; Scope = 'Workspace'; Run = {
            [pscustomobject]@{ DisableLocalAuth = $workspace.properties.features.disableLocalAuth }
        }
    }
    'SENTINEL-CFG-002' = @{ Title = 'Workspace Daily Ingestion Cap'; Mode = 'Default'; Scope = 'Workspace'; Run = {
            [pscustomobject]@{ DailyQuotaGb = $workspace.properties.workspaceCapping.dailyQuotaGb }
        }
    }
}
Invoke-TsrSentinelModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -ExpectedWorkspaceResourceId $ExpectedWorkspaceResourceId -CheckId $CheckId
