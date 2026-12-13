# SPDX-License-Identifier: MIT
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
    [ValidateNotNullOrEmpty()][string[]]$CheckId
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')
$checks = [ordered]@{
    'M365-EXO-001' = @{ Title = 'Organization SMTP AUTH Configuration'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-TransportConfig' -Fields @('SmtpClientAuthenticationDisabled')
        }
    }
    'M365-EXO-002' = @{ Title = 'Remote Domain Forwarding Policy'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-RemoteDomain' -Fields @('Name','DomainName','AutoForwardEnabled')
        }
    }
    'M365-EXO-003' = @{ Title = 'Outbound Spam Automatic Forwarding Policy'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-HostedOutboundSpamFilterPolicy' -Fields @('Name','AutoForwardingMode')
        }
    }
    'M365-EXO-004' = @{ Title = 'Organization Mailbox Auditing Configuration'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-OrganizationConfig' -Fields @('AuditDisabled')
        }
    }
}
Invoke-TsrM365Module -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId
