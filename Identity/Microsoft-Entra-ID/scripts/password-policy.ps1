# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 25)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'ENTRA-PWD-001' = @{ Title = 'Domain Password Expiration and Notification'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/domains?$select=id,authenticationType,isVerified,passwordValidityPeriodInDays,passwordNotificationWindowInDays' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','authenticationType','isVerified','passwordValidityPeriodInDays','passwordNotificationWindowInDays') }
        }
    }
}
Invoke-TsrEntraModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId -MaxPages $MaxPages
