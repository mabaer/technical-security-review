# SPDX-License-Identifier: MIT
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
    [ValidateNotNullOrEmpty()][string[]]$CheckId
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')
$checks = [ordered]@{
    'M365-PRO-001' = @{ Title = 'Inbound Anti-Spam Policy Configuration'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-HostedContentFilterPolicy' -Fields @('Name','SpamAction','HighConfidenceSpamAction','PhishSpamAction','HighConfidencePhishAction','BulkThreshold')
        }
    }
    'M365-PRO-002' = @{ Title = 'Anti-Malware Policy Configuration'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-MalwareFilterPolicy' -Fields @('Name','EnableFileFilter','FileTypeAction')
        }
    }
    'M365-PRO-003' = @{ Title = 'Anti-Phishing Policy Configuration'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-AntiPhishPolicy' -Fields @('Name','EnableSpoofIntelligence','EnableMailboxIntelligence','EnableMailboxIntelligenceProtection','EnableOrganizationDomainsProtection')
        }
    }
    'M365-PRO-004' = @{ Title = 'Safe Links Policy Configuration'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-SafeLinksPolicy' -Fields @('Name','EnableSafeLinksForEmail','EnableSafeLinksForOffice','EnableSafeLinksForTeams','AllowClickThrough','ScanUrls')
        }
    }
    'M365-PRO-005' = @{ Title = 'Safe Attachments Policy Configuration'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-SafeAttachmentPolicy' -Fields @('Name','Enable','Action')
        }
    }
    'M365-PRO-006' = @{ Title = 'DKIM Signing Configuration'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-DkimSigningConfig' -Fields @('Name','Enabled','Status')
        }
    }
}
Invoke-TsrM365Module -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId
