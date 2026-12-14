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


# Table metadata collection only. Other collections require their own explicit validation.
function Get-TsrSentinelTableRetention {
    $path = $ExpectedWorkspaceResourceId + '/tables'
    $version = '2025-07-01'
    $requestPath = $path + '?api-version=' + $version
    $seenRequests = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $seenIds = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $rows = [System.Collections.Generic.List[object]]::new()
    for ($page = 1; $page -le 20; $page++) {
        if (-not $seenRequests.Add($requestPath)) { throw 'Repeated table continuation.' }
        $null = Assert-TsrSentinelContext
        $r = Az.Accounts\Invoke-AzRestMethod -Path $requestPath -Method GET -DefaultProfile $initialContext -ErrorAction Stop -Verbose:$false -Debug:$false
        $null = Assert-TsrSentinelContext
        if ([int]$r.StatusCode -ne 200) { throw 'Table configuration read failed.' }
        $body = $r.Content | ConvertFrom-Json -AsHashtable -ErrorAction Stop
        if ($body -isnot [System.Collections.IDictionary] -or $body['value'] -isnot [array]) { throw 'Unexpected table list response.' }
        foreach ($item in $body['value']) {
            if ($item -isnot [System.Collections.IDictionary] -or $item['name'] -isnot [string] -or
                $item['name'] -cnotmatch '\A[A-Za-z][A-Za-z0-9_]{0,255}\z' -or
                $item['id'] -isnot [string] -or [string]$item['id'] -ine ($path + '/' + $item['name']) -or
                ($item.Contains('type') -and [string]$item['type'] -ine 'Microsoft.OperationalInsights/workspaces/tables') -or
                $item['properties'] -isnot [System.Collections.IDictionary] -or
                -not $seenIds.Add([string]$item['id'])) { throw 'Unexpected or duplicate table identity.' }
            if ($rows.Count -ge 5000) { throw 'Table row limit reached; collection incomplete.' }
            $p = $item['properties']
            # Select scalar metadata only; never return the table schema or raw ARM body.
            foreach ($key in @('plan','provisioningState')) {
                if ($null -ne $p[$key] -and ($p[$key] -isnot [string] -or $p[$key] -cnotmatch '\A[A-Za-z][A-Za-z0-9_]{0,63}\z')) { throw 'Unexpected table metadata.' }
            }
            foreach ($key in @('retentionInDays','totalRetentionInDays')) {
                if ($null -ne $p[$key] -and $p[$key] -isnot [int] -and $p[$key] -isnot [long]) { throw 'Unexpected retention metadata.' }
            }
            foreach ($key in @('retentionInDaysAsDefault','totalRetentionInDaysAsDefault')) {
                if ($null -ne $p[$key] -and $p[$key] -isnot [bool]) { throw 'Unexpected retention inheritance metadata.' }
            }
            $rows.Add([pscustomobject]@{
                TableName = $item['name']; Plan = $p['plan']; ProvisioningState = $p['provisioningState'];
                RetentionInDays = $p['retentionInDays']; TotalRetentionInDays = $p['totalRetentionInDays'];
                RetentionInDaysAsDefault = $p['retentionInDaysAsDefault']; TotalRetentionInDaysAsDefault = $p['totalRetentionInDaysAsDefault']
            })
        }
        $next = $body['nextLink']
        if ($null -eq $next -or ($next -is [string] -and $next -ceq '')) { return $rows.ToArray() }
        if ($page -eq 20) { throw 'Table page limit reached; collection incomplete.' }
        # Fail closed on undocumented continuation shapes. Match raw URL, not a normalized path;
        # only the exact commercial ARM host, exact table path and pinned API version are accepted.
        if ($next -isnot [string] -or $next.Length -gt 16384) { throw 'Invalid table continuation.' }
        $prefix = 'https://management.azure.com' + $path + '?'
        if (-not $next.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) { throw 'Out-of-scope table continuation.' }
        $query = $next.Substring($prefix.Length)
        $parts = @($query -split '&')
        if ($parts.Count -ne 2 -or @($parts | Where-Object { $_ -ceq ('api-version=' + $version) }).Count -ne 1 -or
            @($parts | Where-Object { $_ -cmatch '\A(?:\$skiptoken|%24skiptoken|skiptoken)=(?:[A-Za-z0-9._~+=/-]|%[0-9A-Fa-f]{2})+\z' }).Count -ne 1) {
            throw 'Unsupported table continuation parameters.'
        }
        $requestPath = $path + '?' + $query
    }
    throw 'Table collection incomplete.'
}

# Opt-in configuration inventory only; never export definitions or follow linked resources.
function Get-TsrSentinelInventoryScalar {
    param($Value, [Parameter(Mandatory=$true)][ValidateSet('Boolean','Integer','Token','Version')][string]$Kind)
    if ($null -eq $Value) { return $null }
    switch ($Kind) {
        'Boolean' { if ($Value -isnot [bool]) { throw 'Unexpected Boolean metadata.' } }
        'Integer' { if ($Value -isnot [int] -and $Value -isnot [long]) { throw 'Unexpected integer metadata.' } }
        'Token' { if ($Value -isnot [string] -or $Value -cnotmatch '\A[A-Za-z][A-Za-z0-9_]{0,63}\z') { throw 'Unexpected token metadata.' } }
        'Version' { if ($Value -isnot [string] -or $Value -cnotmatch '\A[0-9][A-Za-z0-9.+-]{0,127}\z') { throw 'Unexpected version metadata.' } }
    }
    $Value
}
function Get-TsrSentinelConfigurationInventory {
    param([Parameter(Mandatory=$true)][ValidateSet('alertRules','automationRules','contentPackages')][string]$Collection)
    $path = $ExpectedWorkspaceResourceId + '/providers/Microsoft.SecurityInsights/' + $Collection
    $version = '2025-09-01'
    $requestPath = $path + '?api-version=' + $version
    $seenRequests = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $seenIds = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $rows = [System.Collections.Generic.List[object]]::new()
    for ($page = 1; $page -le 20; $page++) {
        if (-not $seenRequests.Add($requestPath)) { throw 'Repeated configuration continuation.' }
        $null = Assert-TsrSentinelContext
        $r = Az.Accounts\Invoke-AzRestMethod -Path $requestPath -Method GET -DefaultProfile $initialContext -ErrorAction Stop -Verbose:$false -Debug:$false
        $null = Assert-TsrSentinelContext
        if ([int]$r.StatusCode -ne 200) { throw 'Configuration inventory read failed.' }
        $body = $r.Content | ConvertFrom-Json -AsHashtable -ErrorAction Stop
        if ($body -isnot [System.Collections.IDictionary] -or $body['value'] -isnot [array]) { throw 'Unexpected configuration list response.' }
        foreach ($item in $body['value']) {
            if ($item -isnot [System.Collections.IDictionary] -or $item['name'] -isnot [string] -or
                $item['name'] -cnotmatch '\A[A-Za-z0-9_][A-Za-z0-9_.-]{0,255}\z' -or
                $item['id'] -isnot [string] -or [string]$item['id'] -ine ($path + '/' + $item['name']) -or
                $item['type'] -isnot [string] -or [string]$item['type'] -ine ('Microsoft.SecurityInsights/' + $Collection) -or
                $item['properties'] -isnot [System.Collections.IDictionary] -or
                -not $seenIds.Add([string]$item['id'])) { throw 'Unexpected or duplicate configuration resource identity.' }
            if ($rows.Count -ge 5000) { throw 'Configuration row limit reached; collection incomplete.' }
            $p = $item['properties']
            switch ($Collection) {
                'alertRules' {
                    $incident = $p['incidentConfiguration']
                    if ($null -ne $incident -and $incident -isnot [System.Collections.IDictionary]) { throw 'Unexpected incident configuration shape.' }
                    $createIncident = if ($null -ne $incident) { Get-TsrSentinelInventoryScalar -Value $incident['createIncident'] -Kind Boolean } else { $null }
                    $rows.Add([pscustomobject]@{
                        ResourceName = $item['name']; RuleKind = (Get-TsrSentinelInventoryScalar -Value $item['kind'] -Kind Token);
                        Enabled = (Get-TsrSentinelInventoryScalar -Value $p['enabled'] -Kind Boolean);
                        Severity = (Get-TsrSentinelInventoryScalar -Value $p['severity'] -Kind Token);
                        SuppressionEnabled = (Get-TsrSentinelInventoryScalar -Value $p['suppressionEnabled'] -Kind Boolean);
                        CreateIncident = $createIncident
                    })
                }
                'automationRules' {
                    $trigger = $p['triggeringLogic']
                    if ($null -ne $trigger -and $trigger -isnot [System.Collections.IDictionary]) { throw 'Unexpected triggering logic shape.' }
                    $enabled = $null; $triggersOn = $null; $triggersWhen = $null
                    if ($null -ne $trigger) {
                        $enabled = Get-TsrSentinelInventoryScalar -Value $trigger['isEnabled'] -Kind Boolean
                        $triggersOn = Get-TsrSentinelInventoryScalar -Value $trigger['triggersOn'] -Kind Token
                        $triggersWhen = Get-TsrSentinelInventoryScalar -Value $trigger['triggersWhen'] -Kind Token
                    }
                    $rows.Add([pscustomobject]@{
                        ResourceName = $item['name']; Enabled = $enabled;
                        Order = (Get-TsrSentinelInventoryScalar -Value $p['order'] -Kind Integer);
                        TriggersOn = $triggersOn; TriggersWhen = $triggersWhen
                    })
                }
                'contentPackages' {
                    $rows.Add([pscustomobject]@{
                        ResourceName = $item['name']; ContentKind = (Get-TsrSentinelInventoryScalar -Value $p['contentKind'] -Kind Token);
                        Version = (Get-TsrSentinelInventoryScalar -Value $p['version'] -Kind Version)
                    })
                }
            }
        }
        $next = $body['nextLink']
        if ($null -eq $next -or ($next -is [string] -and $next -ceq '')) { return $rows.ToArray() }
        if ($page -eq 20) { throw 'Configuration page limit reached; collection incomplete.' }
        if ($next -isnot [string] -or $next.Length -gt 16384) { throw 'Invalid configuration continuation.' }
        $prefix = 'https://management.azure.com' + $path + '?'
        if (-not $next.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) { throw 'Out-of-scope configuration continuation.' }
        $query = $next.Substring($prefix.Length)
        $parts = @($query -split '&')
        if ($parts.Count -ne 2 -or @($parts | Where-Object { $_ -ceq ('api-version=' + $version) }).Count -ne 1 -or
            @($parts | Where-Object { $_ -cmatch '\A(?:\$skiptoken|%24skiptoken|skiptoken)=(?:[A-Za-z0-9._~+=/-]|%[0-9A-Fa-f]{2})+\z' }).Count -ne 1) {
            throw 'Unsupported configuration continuation parameters.'
        }
        $requestPath = $path + '?' + $query
    }
    throw 'Configuration collection incomplete.'
}
