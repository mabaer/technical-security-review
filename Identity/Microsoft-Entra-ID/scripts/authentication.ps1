# SPDX-License-Identifier: MIT
[CmdletBinding()]
param([Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
      [string[]]$CheckId,[ValidateRange(1,100)][int]$MaxPages = 25)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/_common.ps1"
$checks = [ordered]@{
    'ENTRA-AUTH-001' = @{ Title = 'Security Defaults Status'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrEntraFields (Get-TsrEntraObject '/policies/identitySecurityDefaultsEnforcementPolicy?$select=isEnabled') @('isEnabled')
        }
    }
    'ENTRA-AUTH-002' = @{ Title = 'Authentication Methods Policy Migration State'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            Get-TsrEntraFields (Get-TsrEntraObject '/policies/authenticationMethodsPolicy?$select=policyMigrationState') @('policyMigrationState')
        }
    }
    'ENTRA-AUTH-003' = @{ Title = 'Authentication Method Configuration Inventory'; Mode = 'Opt-in'; Scope = 'Tenant'; Run = {
            Get-TsrEntraPages '/policies/authenticationMethodsPolicy/authenticationMethodConfigurations?$select=id,state' -IdentityKey id | ForEach-Object { Get-TsrEntraFields $_ @('id','state') }
        }
    }
    'ENTRA-AUTH-004' = @{ Title = 'Authentication Registration Campaign'; Mode = 'Default'; Scope = 'Tenant'; Run = {
            $p = Get-TsrEntraObject '/policies/authenticationMethodsPolicy?$select=registrationEnforcement'
            if ($null -eq $p['registrationEnforcement'] -or $null -eq $p['registrationEnforcement']['authenticationMethodsRegistrationCampaign']) { throw 'Registration campaign metadata unavailable.' }
            Get-TsrEntraFields $p['registrationEnforcement']['authenticationMethodsRegistrationCampaign'] @('state')
        }
    }
}
Invoke-TsrEntraModule -Checks $checks -ExpectedTenantId $ExpectedTenantId -CheckId $CheckId -MaxPages $MaxPages
