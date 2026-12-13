# SPDX-License-Identifier: MIT
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
    [ValidateNotNullOrEmpty()][string[]]$CheckId
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')
$checks = [ordered]@{
    'M365-SYS-001' = @{ Title = 'Current Exchange Online Session Context'; Mode = 'Default'; Scope = 'Connection'; Run = {
            $s = Assert-TsrM365Context
            [pscustomobject]@{ TenantId = [string]$s.TenantID; State = [string]$s.State; Workload = 'ExchangeOnline'; Environment = 'Commercial' }
        }
    }
    'M365-SYS-002' = @{ Title = 'Accepted Mail Domain Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-AcceptedDomain' -Fields @('Name','DomainName','DomainType','Default')
        }
    }
}
Invoke-TsrM365Module -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId
