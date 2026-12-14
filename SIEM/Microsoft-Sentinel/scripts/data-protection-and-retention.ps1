# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [Parameter(Mandatory=$true)][string]$ExpectedWorkspaceResourceId,
      [string[]]$CheckId)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'SENTINEL-DAT-001' = @{ Title = 'Workspace Default Retention'; Mode = 'Default'; Scope = 'Workspace'; Run = {
            [pscustomobject]@{ RetentionInDays = $workspace.properties.retentionInDays }
        }
    }
    'SENTINEL-DAT-002' = @{ Title = 'Table Plans and Retention Inventory'; Mode = 'Opt-in'; Scope = 'Workspace'; Run = {
            Get-TsrSentinelTableRetention
        }
    }
}
Invoke-TsrSentinelModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -ExpectedWorkspaceResourceId $ExpectedWorkspaceResourceId -CheckId $CheckId
