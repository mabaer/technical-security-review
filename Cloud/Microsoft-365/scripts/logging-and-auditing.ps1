# SPDX-License-Identifier: MIT
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
    [ValidateNotNullOrEmpty()][string[]]$CheckId
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')
$checks = [ordered]@{
    'M365-LOG-001' = @{ Title = 'Unified Audit Log Ingestion Configuration'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrM365Configuration -Name 'Get-AdminAuditLogConfig' -Fields @('UnifiedAuditLogIngestionEnabled')
        }
    }
}
Invoke-TsrM365Module -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId
