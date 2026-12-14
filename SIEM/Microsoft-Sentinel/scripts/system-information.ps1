# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [Parameter(Mandatory=$true)][string]$ExpectedWorkspaceResourceId,
      [string[]]$CheckId)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'SENTINEL-SYS-001' = @{ Title = 'Current Azure Context'; Mode = 'Default'; Scope = 'Connection'; Run = {
            [pscustomobject]@{ TenantId = [string]$initialContext.Tenant.Id; SubscriptionId = [string]$initialContext.Subscription.Id; Environment = [string]$initialContext.Environment.Name; AccountType = [string]$initialContext.Account.Type }
        }
    }
    'SENTINEL-SYS-002' = @{ Title = 'Workspace Identity and Provisioning State'; Mode = 'Default'; Scope = 'Workspace'; Run = {
            [pscustomobject]@{ ResourceId = $workspace['id']; Location = $workspace['location']; ProvisioningState = $workspace.properties.provisioningState; Sku = $workspace.properties.sku.name }
        }
    }
    'SENTINEL-SYS-003' = @{ Title = 'Sentinel ARM Onboarding State'; Mode = 'Default'; Scope = 'Workspace'; Run = {
            $onboarding = Get-TsrSentinelResource -Resource Onboarding
            [pscustomobject]@{ ResourceId = $onboarding['id']; OnboardingResourcePresent = $true }
        }
    }
}
Invoke-TsrSentinelModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -ExpectedWorkspaceResourceId $ExpectedWorkspaceResourceId -CheckId $CheckId
