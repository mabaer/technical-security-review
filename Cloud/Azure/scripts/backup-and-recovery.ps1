# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-BAK-001' = @{ Title = 'Recovery Services Vault Deletion and Immutability Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "RecoveryServicesResources | where type =~ 'microsoft.recoveryservices/vaults' | where id startswith '$subscriptionScope/' | project id, softDeleteState = properties.securitySettings.softDeleteSettings.softDeleteState, softDeleteRetentionDays = properties.securitySettings.softDeleteSettings.softDeleteRetentionPeriodInDays, immutabilityState = properties.securitySettings.immutabilitySettings.state | order by id asc" -Fields @('id','softDeleteState','softDeleteRetentionDays','immutabilityState')
        }
    }
    'AZURE-BAK-002' = @{ Title = 'Backup Vault Deletion and Immutability Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.dataprotection/backupvaults' | where id startswith '$subscriptionScope/' | project id, softDeleteState = properties.securitySettings.softDeleteSettings.state, softDeleteRetentionDays = properties.securitySettings.softDeleteSettings.retentionDurationInDays, immutabilityState = properties.securitySettings.immutabilitySettings.state | order by id asc" -Fields @('id','softDeleteState','softDeleteRetentionDays','immutabilityState')
        }
    }
    'AZURE-BAK-003' = @{ Title = 'Azure VM Backup Protection and Recovery Point Metadata'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "RecoveryServicesResources | where type =~ 'microsoft.recoveryservices/vaults/backupfabrics/protectioncontainers/protecteditems' | where id startswith '$subscriptionScope/' | where properties.backupManagementType =~ 'AzureIaasVM' | project id, protectionState = properties.protectionState, lastBackupStatus = properties.lastBackupStatus, lastRecoveryPoint = properties.lastRecoveryPoint | order by id asc" -Fields @('id','protectionState','lastBackupStatus','lastRecoveryPoint')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
