# SPDX-License-Identifier: MIT
# Read-only Sentinel workspace collection. Caller owns the existing Az context.
function Assert-TsrSentinelContext {
    $contexts = @(Az.Accounts\Get-AzContext -ErrorAction Stop)
    if ($contexts.Count -ne 1) { throw 'Exactly one active Azure context is required.' }
    $c = $contexts[0]
    if ([string]$c.Environment.Name -cne 'AzureCloud' -or
        [string]$c.Environment.ResourceManagerUrl -notin @('https://management.azure.com/','https://management.azure.com') -or
        [string]$c.Tenant.Id -ine $ExpectedTenantId.ToString() -or
        [string]$c.Subscription.Id -ine $ExpectedSubscriptionId.ToString() -or
        [string]::IsNullOrWhiteSpace([string]$c.Account.Id)) {
        throw 'Azure commercial cloud, tenant or subscription context mismatch.'
    }
    if ($null -ne $initialContext -and ([string]$c.Account.Id -cne $initialAccountId -or
        [string]$c.Account.Type -cne $initialAccountType -or [string]$c.Name -cne $initialContextName)) {
        throw 'Azure context changed; stop collection.'
    }
    $c
}
function Get-TsrSentinelResource {
    param([Parameter(Mandatory=$true)][ValidateSet('Workspace','Onboarding')][string]$Resource)
    # Only two fixed singleton endpoints; no user-controlled URL or continuation.
    if ($Resource -eq 'Workspace') {
        $resourceId = $ExpectedWorkspaceResourceId
        $resourceType = 'Microsoft.OperationalInsights/workspaces'
        $version = '2023-09-01'
    } else {
        $resourceId = $ExpectedWorkspaceResourceId + '/providers/Microsoft.SecurityInsights/onboardingStates/default'
        $resourceType = 'Microsoft.SecurityInsights/onboardingStates'
        $version = '2025-09-01'
    }
    $null = Assert-TsrSentinelContext
    $r = Az.Accounts\Invoke-AzRestMethod -Path ($resourceId + '?api-version=' + $version) -Method GET -DefaultProfile $initialContext -ErrorAction Stop -Verbose:$false -Debug:$false
    $null = Assert-TsrSentinelContext
    if ([int]$r.StatusCode -ne 200) { throw 'Workspace configuration read failed.' }
    $body = $r.Content | ConvertFrom-Json -AsHashtable -ErrorAction Stop
    if ($body -isnot [System.Collections.IDictionary] -or
        [string]$body['id'] -ine $resourceId -or [string]$body['type'] -ine $resourceType -or
        $body['properties'] -isnot [System.Collections.IDictionary] -or $body['nextLink']) {
        throw 'Unexpected resource identity or response shape.'
    }
    $body
}
function Invoke-TsrSentinelModule {
    [CmdletBinding()]
    param([Parameter(Mandatory=$true)][System.Collections.IDictionary]$Checks,
          [Parameter(Mandatory=$true)][guid]$ExpectedTenantId,
          [Parameter(Mandatory=$true)][guid]$ExpectedSubscriptionId,
          [Parameter(Mandatory=$true)][string]$ExpectedWorkspaceResourceId,
          [string[]]$CheckId)
    $ErrorActionPreference = 'Stop'; $PSDefaultParameterValues = @{}
    $VerbosePreference = 'SilentlyContinue'; $DebugPreference = 'SilentlyContinue'
    if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'Use supported PowerShell 7.' }
    if ($ExpectedTenantId -eq [guid]::Empty -or $ExpectedSubscriptionId -eq [guid]::Empty) { throw 'Explicit non-empty GUIDs are required.' }
    # Deliberately conservative ASCII resource names; reject URL encodings, paths and queries.
    $pattern = '^/subscriptions/' + [regex]::Escape($ExpectedSubscriptionId.ToString()) + '/resourceGroups/[A-Za-z0-9_().-]{1,90}/providers/Microsoft\.OperationalInsights/workspaces/[A-Za-z0-9][A-Za-z0-9-]{0,88}[A-Za-z0-9]$'
    if ($ExpectedWorkspaceResourceId -inotmatch $pattern -or $ExpectedWorkspaceResourceId -match '/\.{1,2}/' -or $ExpectedWorkspaceResourceId -match '[\r\n]') { throw 'Expected workspace must be an unencoded ARM workspace resource ID in the approved subscription.' }
    if (@(Get-Module Az.Accounts).Count -ne 1) { throw 'Load one supported Az.Accounts module and establish authorized context first.' }
    $selected = if ($CheckId) { @($CheckId | Select-Object -Unique) } else { @($Checks.Keys | Where-Object { $Checks[$_].Mode -eq 'Default' }) }
    if (-not $selected) { throw 'No default checks; explicitly select an approved automated check ID.' }
    foreach ($id in $selected) { if (-not $Checks.Contains($id)) { throw 'Unknown or manual-only check ID. No collection started.' } }
    $initialContext = $null; $initialContext = Assert-TsrSentinelContext
    $initialAccountId = [string]$initialContext.Account.Id; $initialAccountType = [string]$initialContext.Account.Type; $initialContextName = [string]$initialContext.Name
    $workspace = $null
    foreach ($id in $selected) {
        $null = Assert-TsrSentinelContext
        $check = $Checks[$id]; $data = @(); $status = 'collected'; $diagnostic = $null
        try {
            if ($check.Scope -ne 'Connection') { $workspace = Get-TsrSentinelResource -Resource Workspace }
            $data = @(& $check.Run)
            if ($data.Count -eq 0) { $status = 'partial'; $diagnostic = 'No visible rows; absence and authorization cannot be established.' }
            elseif (@($data | Where-Object { @($_.PSObject.Properties | Where-Object { $null -eq $_.Value }).Count -gt 0 }).Count -gt 0) { $status = 'partial'; $diagnostic = 'One or more values are null; review applicability and visibility.' }
        } catch { $data = @(); $status = 'error'; $diagnostic = 'Read or evidence validation failed; review approved local diagnostics, permissions, service limits and scope.' }
        $null = Assert-TsrSentinelContext
        [pscustomobject]@{ CheckId = $id; Title = $check.Title; Mode = $check.Mode; Scope = $check.Scope; CollectionStatus = $status; CollectedAtUtc = [DateTime]::UtcNow.ToString('o'); ExpectedTenantId = $ExpectedTenantId.ToString(); ExpectedSubscriptionId = $ExpectedSubscriptionId.ToString(); ExpectedWorkspaceResourceId = $ExpectedWorkspaceResourceId; EvidenceCount = $data.Count; Evidence = $data; Diagnostic = $diagnostic }
        if ($status -eq 'error') { throw "Collection stopped after $id; remaining checks not run." }
    }
}
