# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-PAT-001' = @{ Title = 'Windows VM Patch and Assessment Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.compute/virtualmachines' | where id startswith '$subscriptionScope/' | where properties.storageProfile.osDisk.osType =~ 'Windows' | project id, patchMode = properties.osProfile.windowsConfiguration.patchSettings.patchMode, assessmentMode = properties.osProfile.windowsConfiguration.patchSettings.assessmentMode, automaticUpdates = properties.osProfile.windowsConfiguration.enableAutomaticUpdates | order by id asc" -Fields @('id','patchMode','assessmentMode','automaticUpdates')
        }
    }
    'AZURE-PAT-002' = @{ Title = 'Linux VM Patch and Assessment Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.compute/virtualmachines' | where id startswith '$subscriptionScope/' | where properties.storageProfile.osDisk.osType =~ 'Linux' | project id, patchMode = properties.osProfile.linuxConfiguration.patchSettings.patchMode, assessmentMode = properties.osProfile.linuxConfiguration.patchSettings.assessmentMode | order by id asc" -Fields @('id','patchMode','assessmentMode')
        }
    }
    'AZURE-PAT-003' = @{ Title = 'AKS Cluster and Node OS Upgrade Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.containerservice/managedclusters' | where id startswith '$subscriptionScope/' | project id, kubernetesVersion = properties.kubernetesVersion, clusterUpgradeChannel = properties.autoUpgradeProfile.upgradeChannel, nodeOSUpgradeChannel = properties.autoUpgradeProfile.nodeOSUpgradeChannel | order by id asc" -Fields @('id','kubernetesVersion','clusterUpgradeChannel','nodeOSUpgradeChannel')
        }
    }
    'AZURE-PAT-004' = @{ Title = 'Existing Azure VM Patch Assessment Summaries'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "patchassessmentresources | where id startswith '$subscriptionScope/' | where type =~ 'microsoft.compute/virtualmachines/patchassessmentresults' | project id, lastModifiedUtc = properties.lastModifiedDateTime, osType = properties.osType, securityCount = properties.availablePatchCountByClassification.security, criticalCount = properties.availablePatchCountByClassification.critical | order by id asc" -Fields @('id','lastModifiedUtc','osType','securityCount','criticalCount')
        }
    }
    'AZURE-PAT-005' = @{ Title = 'Recent Azure VM Patch Installation Summaries'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "patchinstallationresources | where id startswith '$subscriptionScope/' | where type =~ 'microsoft.compute/virtualmachines/patchinstallationresults' | where todatetime(properties.lastModifiedDateTime) > ago(7d) | project id, lastModifiedUtc = properties.lastModifiedDateTime, status = properties.status, installedCount = properties.installedPatchCount, failedCount = properties.failedPatchCount, pendingCount = properties.pendingPatchCount | order by id asc" -Fields @('id','lastModifiedUtc','status','installedCount','failedCount','pendingCount')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
