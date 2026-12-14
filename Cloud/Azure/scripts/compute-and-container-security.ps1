# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-SVC-001' = @{ Title = 'Virtual Machine Boot Security Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.compute/virtualmachines' | where id startswith '$subscriptionScope/' | project id, securityType = properties.securityProfile.securityType, secureBootEnabled = properties.securityProfile.uefiSettings.secureBootEnabled, vTpmEnabled = properties.securityProfile.uefiSettings.vTpmEnabled | order by id asc" -Fields @('id','securityType','secureBootEnabled','vTpmEnabled')
        }
    }
    'AZURE-SVC-002' = @{ Title = 'Virtual Machine Provisioning and Extension Settings'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.compute/virtualmachines' | where id startswith '$subscriptionScope/' | project id, osType = properties.storageProfile.osDisk.osType, windowsAgent = properties.osProfile.windowsConfiguration.provisionVMAgent, linuxAgent = properties.osProfile.linuxConfiguration.provisionVMAgent, allowExtensionOperations = properties.osProfile.allowExtensionOperations | order by id asc" -Fields @('id','osType','windowsAgent','linuxAgent','allowExtensionOperations')
        }
    }
    'AZURE-SVC-003' = @{ Title = 'AKS API Server Access Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.containerservice/managedclusters' | where id startswith '$subscriptionScope/' | project id, privateCluster = properties.apiServerAccessProfile.enablePrivateCluster, authorizedRangeCount = array_length(properties.apiServerAccessProfile.authorizedIPRanges), publicNetworkAccess = properties.publicNetworkAccess | order by id asc" -Fields @('id','privateCluster','authorizedRangeCount','publicNetworkAccess')
        }
    }
    'AZURE-SVC-004' = @{ Title = 'AKS Authorization Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.containerservice/managedclusters' | where id startswith '$subscriptionScope/' | project id, enableRBAC = properties.enableRBAC, disableLocalAccounts = properties.disableLocalAccounts, managedEntra = properties.aadProfile.managed, azureRBAC = properties.aadProfile.enableAzureRBAC | order by id asc" -Fields @('id','enableRBAC','disableLocalAccounts','managedEntra','azureRBAC')
        }
    }
    'AZURE-SVC-005' = @{ Title = 'AKS Network Policy Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.containerservice/managedclusters' | where id startswith '$subscriptionScope/' | project id, networkPlugin = properties.networkProfile.networkPlugin, networkPolicy = properties.networkProfile.networkPolicy, networkDataplane = properties.networkProfile.networkDataplane | order by id asc" -Fields @('id','networkPlugin','networkPolicy','networkDataplane')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
