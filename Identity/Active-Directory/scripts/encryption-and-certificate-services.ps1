# SPDX-License-Identifier: MIT
# Draft: native validation pending. Read checks/encryption-and-certificate-services.md before use.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][string]$ExpectedDomain,
    [ValidateSet('AD-ENC-001', 'AD-ENC-002', 'AD-ENC-003')]
    [string[]]$CheckId,
    [switch]$AllowForest
)
. (Join-Path $PSScriptRoot '_common.ps1')

$checks = [ordered]@{
    'AD-ENC-001' = @{
        Title = 'Enterprise CA Publication Inventory'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            $base = "CN=Enrollment Services,CN=Public Key Services,CN=Services,$($root.configurationNamingContext)"
            ActiveDirectory\Get-ADObject -LDAPFilter '(objectClass=pKIEnrollmentService)' -SearchBase $base -SearchScope OneLevel -Properties dNSHostName @ad |
                Select-Object Name, dNSHostName
        }
    }
    'AD-ENC-002' = @{
        Title = 'Certificate Template Inventory'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            $base = "CN=Certificate Templates,CN=Public Key Services,CN=Services,$($root.configurationNamingContext)"
            ActiveDirectory\Get-ADObject -LDAPFilter '(objectClass=pKICertificateTemplate)' -SearchBase $base -SearchScope OneLevel -Properties 'msPKI-Template-Schema-Version' @ad |
                Select-Object Name, 'msPKI-Template-Schema-Version'
        }
    }
    'AD-ENC-003' = @{
        Title = 'Published Certificate Template Assignments'
        Mode = 'Opt-in'
        Scope = 'Forest'
        Run = {
            $base = "CN=Enrollment Services,CN=Public Key Services,CN=Services,$($root.configurationNamingContext)"
            ActiveDirectory\Get-ADObject -LDAPFilter '(objectClass=pKIEnrollmentService)' -SearchBase $base -SearchScope OneLevel -Properties certificateTemplates @ad |
                Select-Object Name, @{Name='PublishedTemplateNames';Expression={ @($_.certificateTemplates | Where-Object { $null -ne $_ }) }}
        }
    }
}

Invoke-TsrAdModule -Checks $checks -Server $Server -ExpectedDomain $ExpectedDomain `
    -CheckId $CheckId -AllowForest:$AllowForest
