# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [Parameter(Mandatory=$true)][string]$ExpectedWorkspaceResourceId,
      [string[]]$CheckId)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'SENTINEL-INT-001' = @{ Title = 'Default Workspace Data Collection Rule Linkage'; Mode = 'Default'; Scope = 'Workspace'; Run = {
            $p = $workspace.properties
            $present = if ($p.Contains('defaultDataCollectionRuleResourceId')) { -not [string]::IsNullOrWhiteSpace([string]$p.defaultDataCollectionRuleResourceId) } else { $null }
            [pscustomobject]@{ DefaultDcrReferencePresent = $present }
        }
    }
}
Invoke-TsrSentinelModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -ExpectedWorkspaceResourceId $ExpectedWorkspaceResourceId -CheckId $CheckId
