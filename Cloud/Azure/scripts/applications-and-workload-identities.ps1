# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 20)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'AZURE-APP-001' = @{ Title = 'App Service and Functions HTTPS Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.web/sites' | where id startswith '$subscriptionScope/' | project id, kind = kind, httpsOnly = properties.httpsOnly, clientCertEnabled = properties.clientCertEnabled, clientCertMode = properties.clientCertMode | order by id asc" -Fields @('id','kind','httpsOnly','clientCertEnabled','clientCertMode')
        }
    }
    'AZURE-APP-002' = @{ Title = 'App Service and Functions Managed Identity Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.web/sites' | where id startswith '$subscriptionScope/' | project id, kind = kind, identityType = identity.type | order by id asc" -Fields @('id','kind','identityType')
        }
    }
    'AZURE-APP-003' = @{ Title = 'Virtual Machine Managed Identity Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.compute/virtualmachines' | where id startswith '$subscriptionScope/' | project id, identityType = identity.type | order by id asc" -Fields @('id','identityType')
        }
    }
    'AZURE-APP-004' = @{ Title = 'AKS Workload Identity Configuration'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.containerservice/managedclusters' | where id startswith '$subscriptionScope/' | project id, oidcEnabled = properties.oidcIssuerProfile.enabled, workloadIdentityEnabled = properties.securityProfile.workloadIdentity.enabled | order by id asc" -Fields @('id','oidcEnabled','workloadIdentityEnabled')
        }
    }
    'AZURE-APP-005' = @{ Title = 'User-Assigned Managed Identity Inventory'; Mode = 'Opt-in'; Scope = 'Subscription'; Run = {
            Get-TsrAzureGraph -Query "Resources | where type =~ 'microsoft.managedidentity/userassignedidentities' | where id startswith '$subscriptionScope/' | project id, location = location | order by id asc" -Fields @('id','location')
        }
    }
}
Invoke-TsrAzureModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -ExpectedSubscriptionId $ExpectedSubscriptionId -CheckId $CheckId -MaxPages $MaxPages
