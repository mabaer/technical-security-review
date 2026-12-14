# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [Parameter(Mandatory=$true)][string]$ExpectedWorkspaceResourceId,
      [string[]]$CheckId)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'SENTINEL-SVC-001' = @{ Title = 'Analytics Rule Configuration Inventory'; Mode = 'Opt-in'; Scope = 'Workspace'; Run = {
            Get-TsrSentinelConfigurationInventory -Collection 'alertRules'
        }
    }
}
Invoke-TsrSentinelModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -ExpectedWorkspaceResourceId $ExpectedWorkspaceResourceId -CheckId $CheckId
