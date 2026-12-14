# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-ENC-001' = @{ Title = 'Storage Secure Transfer and Minimum TLS'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.storage/storageaccounts' | where id startswith '$subscriptionScope/' | project id, secureTransferRequired = properties.supportsHttpsTrafficOnly, minimumTlsVersion = properties.minimumTlsVersion | order by id asc" -Fields @('id','secureTransferRequired','minimumTlsVersion')
        }
    }
    'AZURE-ENC-002' = @{ Title = 'Storage Encryption Key Source'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.storage/storageaccounts' | where id startswith '$subscriptionScope/' | project id, keySource = properties.encryption.keySource, infrastructureEncryption = properties.encryption.requireInfrastructureEncryption | order by id asc" -Fields @('id','keySource','infrastructureEncryption')
        }
    }
    'AZURE-ENC-003' = @{ Title = 'Managed Disk Encryption Type'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.compute/disks' | where id startswith '$subscriptionScope/' | project id, encryptionType = properties.encryption.type | order by id asc" -Fields @('id','encryptionType')
        }
    }
    'AZURE-ENC-004' = @{ Title = 'Key Vault Deletion Protection'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.keyvault/vaults' | where id startswith '$subscriptionScope/' | project id, softDeleteEnabled = properties.enableSoftDelete, purgeProtectionEnabled = properties.enablePurgeProtection, retentionDays = properties.softDeleteRetentionInDays | order by id asc" -Fields @('id','softDeleteEnabled','purgeProtectionEnabled','retentionDays')
        }
    }
    'AZURE-ENC-005' = @{ Title = 'Azure SQL Minimum TLS Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.sql/servers' | where id startswith '$subscriptionScope/' | project id, minimumTlsVersion = properties.minimalTlsVersion | order by id asc" -Fields @('id','minimumTlsVersion')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
