# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [Parameter(Mandatory=$true)][string]$ExpectedWorkspaceResourceId,
      [string[]]$CheckId)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'SENTINEL-ACL-001' = @{ Title = 'Workspace Access Control Mode'; Mode = 'Default'; Scope = 'Workspace'; Run = {
            [pscustomobject]@{ EnableLogAccessUsingOnlyResourcePermissions = $workspace.properties.features.enableLogAccessUsingOnlyResourcePermissions }
        }
    }
    'SENTINEL-ACL-002' = @{ Title = 'Workspace Public Network Access Settings'; Mode = 'Opt-in'; Scope = 'Workspace'; Run = {
            [pscustomobject]@{ PublicNetworkAccessForIngestion = $workspace.properties.publicNetworkAccessForIngestion; PublicNetworkAccessForQuery = $workspace.properties.publicNetworkAccessForQuery }
        }
    }
}
Invoke-TsrSentinelModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -ExpectedWorkspaceResourceId $ExpectedWorkspaceResourceId -CheckId $CheckId
