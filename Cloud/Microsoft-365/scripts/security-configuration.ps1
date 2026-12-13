# SPDX-License-Identifier: MIT
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
    [ValidateNotNullOrEmpty()][string[]]$CheckId
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')
$checks = [ordered]@{
    'M365-CFG-001' = @{ Title = 'Exchange Modern Authentication Setting'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-OrganizationConfig' -Fields @('OAuth2ClientProfileEnabled')
        }
    }
    'M365-CFG-002' = @{ Title = 'Default Exchange Authentication Policy Assignment'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-OrganizationConfig' -Fields @('DefaultAuthenticationPolicy')
        }
    }
}
Invoke-TsrM365Module -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId
