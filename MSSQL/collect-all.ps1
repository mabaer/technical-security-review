# SPDX-License-Identifier: MIT
# Technical Security Review | Microsoft SQL Server | Optional collector
# Draft. Initial client baseline: native Windows PowerShell 5.1 and System.Data.SqlClient.
[CmdletBinding(DefaultParameterSetName='Collect')]
param(
    [Parameter(Mandatory, ParameterSetName='Collect')]
    [ValidateNotNullOrEmpty()][string]$Server,
    [Parameter(Mandatory, ParameterSetName='Collect')]
    [ValidateNotNullOrEmpty()][string]$Database,
    [Parameter(Mandatory, ParameterSetName='Collect')]
    [ValidateSet('Instance','Database','Both')][string]$Scope,
    [Parameter(ParameterSetName='Collect')]
    [ValidateNotNullOrEmpty()][string[]]$CheckId,
    [Parameter(ParameterSetName='Collect')]
    [ValidateNotNullOrEmpty()][string[]]$Module,
    [Parameter(ParameterSetName='Collect')]
    [ValidateRange(1,3600)][int]$CommandTimeoutSeconds = 60,
    [Parameter(Mandatory, ParameterSetName='List')][switch]$ListChecks,
    [Parameter(Mandatory, ParameterSetName='Generate')][switch]$GenerateSql
)
$ErrorActionPreference = 'Stop'
$moduleNames = @(
    'system-information','security-configuration','authentication','password-policy',
    'account-management','privilege-management','access-control','logging-and-auditing',
    'encryption','network-security','integration-security','backup-and-recovery'
)

# Trusted repository files only. Scope annotations are routing metadata, not a SQL sandbox.
function Get-CheckInventory {
    $seen = @{}
    foreach ($name in $moduleNames) {
        $path = Join-Path (Join-Path $PSScriptRoot 'scripts') ($name + '.sql')
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing module: $path" }
        $source = [IO.File]::ReadAllText($path).Replace("`r`n", "`n")
        $pattern = '(?ms)^-- (?<id>MSSQL-[A-Z]+-\d{3}) \| (?<title>[^\n]+?) \| Scope: (?<scope>Instance|Database|Connection|Both)[ \t]*\n(?<query>.*?)(?=^-- MSSQL-|\z)'
        $matchesFound = [regex]::Matches($source, $pattern)
        $headerCount = [regex]::Matches($source, '(?m)^-- MSSQL-').Count
        if ($matchesFound.Count -eq 0 -or $matchesFound.Count -ne $headerCount) {
            throw "Missing or invalid check scope annotation in $name."
        }
        foreach ($match in $matchesFound) {
            $id = $match.Groups['id'].Value
            $query = $match.Groups['query'].Value.Trim()
            if ($seen.ContainsKey($id)) { throw "Duplicate check ID: $id" }
            if ($query -notmatch '^SELECT\s' -or -not $query.EndsWith(';') -or
                $query -notmatch ("'" + [regex]::Escape($id) + "'\s+AS\s+CheckId\b")) {
                throw "Unexpected query format for $id. Inspect the module before collection."
            }
            $seen[$id] = $true
            [pscustomobject]@{
                CheckId = $id; Title = $match.Groups['title'].Value
                Scope = $match.Groups['scope'].Value; Module = $name; Query = $query
            }
        }
    }
}

function Test-CheckScope {
    param([string]$CheckScope, [string]$SelectedScope)
    return ($CheckScope -eq 'Connection' -or $SelectedScope -eq 'Both' -or $CheckScope -eq $SelectedScope)
}

function New-NativeCollector {
    param([object[]]$Inventory)
    $header = @'
-- SPDX-License-Identifier: MIT
-- Technical Security Review | Microsoft SQL Server | Full collector (generated)
-- Draft; review all selected queries before use on an authorized instance.
-- Source of truth: scripts/*.sql. Regenerate with collect-all.ps1 -GenerateSql.
-- Execute this entire file as one batch in SSMS or another T-SQL client.
-- Edit BOTH settings below. No automatic database switching or enumeration.
-- Instance = instance + current connection; Database = one database + current connection;
-- Both = instance + one database + current connection (including mixed-scope checks).
-- Instance / Both include reads of local msdb backup history.
-- Do not run with an open transaction or implicit transactions enabled.
-- Status rows are separate from native evidence. Empty evidence is not a security verdict.
DECLARE @Scope nvarchar(16) = N'';
DECLARE @ExpectedDatabase sysname = N'';

IF @Scope IS NULL OR @Scope NOT IN (N'Instance', N'Database', N'Both')
    THROW 51000, 'Set @Scope to Instance, Database, or Both before executing.', 1;
IF @ExpectedDatabase IS NULL OR @ExpectedDatabase = N''
    OR DB_ID(@ExpectedDatabase) IS NULL OR DB_ID(@ExpectedDatabase) <> DB_ID()
    THROW 51001, 'Select the authorized database and set @ExpectedDatabase to match.', 1;
IF @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) = 2
    THROW 51002, 'Use a fresh session without active or implicit transactions.', 1;
IF ISNULL(TRY_CONVERT(int, SERVERPROPERTY('ProductMajorVersion')), 0) < 14
    OR ISNULL(TRY_CONVERT(int, SERVERPROPERTY('EngineEdition')), 0) NOT IN (2, 3, 4)
    THROW 51003, 'This draft collector targets traditional SQL Server 2017+ only.', 1;

SELECT @Scope AS CollectionScope, DB_NAME() AS SelectedDatabase,
    SERVERPROPERTY('ServerName') AS ServerName, ORIGINAL_LOGIN() AS OriginalLogin,
    SYSUTCDATETIME() AS StartedAtUtc;
'@
    $parts = [System.Collections.Generic.List[string]]::new()
    $parts.Add($header)
    $conditions = @{
        Instance = "@Scope IN (N'Instance', N'Both')"
        Database = "@Scope IN (N'Database', N'Both')"
        Connection = "@Scope IN (N'Instance', N'Database', N'Both')"
        Both = "@Scope = N'Both'"
    }
    foreach ($check in $Inventory) {
        $id = $check.CheckId
        $title = $check.Title
        $checkScope = $check.Scope
        $condition = $conditions[$checkScope]
        $escaped = $check.Query.Replace("'", "''")
        $block = @"
-- $id | $title | Scope: $checkScope
IF $condition
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql N'$escaped';
        SELECT N'$id' AS CheckId, N'collected' AS CollectionStatus,
            CAST(NULL AS int) AS ErrorNumber, CAST(NULL AS nvarchar(4000)) AS Diagnostic;
    END TRY
    BEGIN CATCH
        SELECT N'$id' AS CheckId, N'error' AS CollectionStatus,
            ERROR_NUMBER() AS ErrorNumber, CAST(N'Query execution failed; consult protected local diagnostics if authorized.' AS nvarchar(4000)) AS Diagnostic;
    END CATCH;
END;
"@
        $parts.Add($block)
    }
    $parts.Add("SELECT N'collection_end' AS CollectionMarker, SYSUTCDATETIME() AS FinishedAtUtc;")
    return ($parts.ToArray() -join "`n`n")
}

$inventory = @(Get-CheckInventory)
if ($PSCmdlet.ParameterSetName -eq 'List') {
    $inventory | Select-Object CheckId, Title, Module, Scope
    return
}
if ($PSCmdlet.ParameterSetName -eq 'Generate') {
    New-NativeCollector -Inventory $inventory
    return
}

# Validate selection before opening any SQL connection.
if ([string]::IsNullOrWhiteSpace($Server) -or [string]::IsNullOrWhiteSpace($Database)) {
    throw 'Specify an authorized server and database explicitly.'
}
if ($PSBoundParameters.ContainsKey('CheckId') -and $PSBoundParameters.ContainsKey('Module')) {
    throw 'Specify -CheckId or -Module, not both.'
}
if ($PSBoundParameters.ContainsKey('CheckId')) {
    foreach ($id in $CheckId) {
        $match = @($inventory | Where-Object CheckId -eq $id)
        if ($match.Count -ne 1) { throw "Unknown or manual-only check: $id" }
        if (-not (Test-CheckScope -CheckScope $match[0].Scope -SelectedScope $Scope)) {
            throw "Check $id requires scope $($match[0].Scope); selected scope is $Scope."
        }
    }
    $selected = @($inventory | Where-Object { $CheckId -contains $_.CheckId })
} elseif ($PSBoundParameters.ContainsKey('Module')) {
    foreach ($name in $Module) {
        if ($moduleNames -notcontains $name) { throw "Unknown module: $name" }
        $eligible = @($inventory | Where-Object { $_.Module -eq $name -and (Test-CheckScope -CheckScope $_.Scope -SelectedScope $Scope) })
        if ($eligible.Count -eq 0) { throw "Module $name has no automated checks in scope $Scope." }
    }
    $selected = @($inventory | Where-Object { $Module -contains $_.Module -and (Test-CheckScope -CheckScope $_.Scope -SelectedScope $Scope) })
} else {
    $selected = @($inventory | Where-Object { Test-CheckScope -CheckScope $_.Scope -SelectedScope $Scope })
}
if ($selected.Count -eq 0) { throw 'No automated checks selected.' }

# Native Windows PowerShell 5.1 is the initial online baseline. Do not install providers automatically.
if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion -lt [version]'5.1') {
    throw 'Online collection currently targets Windows PowerShell 5.1. Use the native SQL collector otherwise.'
}
$conn = $null
try {
    Add-Type -AssemblyName System.Data
    $builder = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
    $builder.DataSource = $Server
    $builder.InitialCatalog = $Database
    $builder.IntegratedSecurity = $true
    $builder.Encrypt = $true
    $builder.TrustServerCertificate = $false
    $builder.ConnectTimeout = 15
    $builder.Pooling = $false
    $builder.ConnectRetryCount = 0
    $builder.ApplicationName = 'Technical Security Review'
    $conn = [System.Data.SqlClient.SqlConnection]::new($builder.ConnectionString)

    function Convert-EvidenceValue {
        param($Value, [string]$ColumnName)
        if ($Value -is [DBNull]) { return $null }
        if ($Value -is [byte[]]) { return ('0x' + [BitConverter]::ToString($Value).Replace('-', '')) }
        if ($Value -is [datetime]) {
            if ($ColumnName -eq 'CollectedAtUtc') { $Value = [datetime]::SpecifyKind($Value, [DateTimeKind]::Utc) }
            return $Value.ToString('o', [Globalization.CultureInfo]::InvariantCulture)
        }
        return $Value
    }

    $conn.Open()
    $preflight = $conn.CreateCommand()
    $preflight.CommandTimeout = $CommandTimeoutSeconds
    $preflight.CommandText = @'
SELECT DB_NAME() AS SelectedDatabase, CONVERT(nvarchar(128), SERVERPROPERTY('ServerName')) AS ServerName,
    TRY_CONVERT(int, SERVERPROPERTY('ProductMajorVersion')) AS MajorVersion,
    TRY_CONVERT(int, SERVERPROPERTY('EngineEdition')) AS EngineEdition,
    CASE WHEN DB_ID(@ExpectedDatabase) = DB_ID() THEN 1 ELSE 0 END AS DatabaseMatches,
    @@TRANCOUNT AS TransactionCount, (@@OPTIONS & 2) AS ImplicitTransactions;
'@
    $p = $preflight.Parameters.Add('@ExpectedDatabase', [System.Data.SqlDbType]::NVarChar, 128)
    $p.Value = $Database
    $preReader = $null
    try {
        $preReader = $preflight.ExecuteReader()
        if (-not $preReader.Read()) { throw 'No SQL Server preflight evidence returned.' }
        $actualDatabase = [string]$preReader.GetValue(0)
        $actualServer = [string]$preReader.GetValue(1)
        if ($preReader.GetValue(2) -is [DBNull] -or $preReader.GetValue(3) -is [DBNull] -or
            [int]($preReader.GetValue(2)) -lt 14 -or [int]($preReader.GetValue(3)) -notin @(2,3,4)) {
            throw 'This draft collector targets traditional SQL Server 2017+ only.'
        }
        if ([int]($preReader.GetValue(4)) -ne 1) { throw 'Connected database does not match the requested database.' }
        if ([int]($preReader.GetValue(5)) -ne 0 -or [int]($preReader.GetValue(6)) -ne 0) {
            throw 'Use a fresh session without active or implicit transactions.'
        }
    } finally {
        try { if ($null -ne $preReader) { $preReader.Dispose() } }
        finally { $preflight.Dispose() }
    }

    foreach ($check in $selected) {
        $started = [datetime]::UtcNow.ToString('o')
        $sets = [System.Collections.Generic.List[object]]::new()
        $rowCount = 0
        $status = 'collected'
        $diagnostic = $null
        $sqlErrors = [System.Collections.Generic.List[object]]::new()
        if ($conn.State -ne [System.Data.ConnectionState]::Open) {
            $status = 'not_run'
            $diagnostic = 'Connection is no longer open. No automatic reconnect.'
        } else {
            $command = $conn.CreateCommand()
            $command.CommandText = $check.Query
            $command.CommandTimeout = $CommandTimeoutSeconds
            $reader = $null
            try {
                $reader = $command.ExecuteReader()
                do {
                    if ($reader.FieldCount -gt 0) {
                        $columns = @(for ($i=0; $i -lt $reader.FieldCount; $i++) { $reader.GetName($i) })
                        $rows = [System.Collections.Generic.List[object]]::new()
                        try {
                            while ($reader.Read()) {
                                $row = [ordered]@{}
                                for ($i=0; $i -lt $columns.Count; $i++) {
                                    $column = $columns[$i]
                                    if ($row.Contains($column)) { throw "Duplicate output column: $column" }
                                    $row[$column] = Convert-EvidenceValue -Value ($reader.GetValue($i)) -ColumnName $column
                                }
                                $rows.Add([pscustomobject]$row)
                                $rowCount++
                            }
                        } finally {
                            $sets.Add([pscustomobject]@{ Columns = $columns; Rows = $rows.ToArray() })
                        }
                    }
                } while ($reader.NextResult())
                if ($sets.Count -eq 0) { throw 'Query returned no result-set schema.' }
            } catch {
                $status = if ($rowCount -gt 0) { 'partial' } else { 'error' }
                $diagnostic = 'Query execution or result validation failed.'
                $ex = $_.Exception
                while ($null -ne $ex -and $ex -isnot [System.Data.SqlClient.SqlException]) { $ex = $ex.InnerException }
                if ($ex -is [System.Data.SqlClient.SqlException]) {
                    foreach ($sqlError in $ex.Errors) {
                        $sqlErrors.Add([pscustomobject]@{ Number=$sqlError.Number; Severity=$sqlError.Class; State=$sqlError.State; Message='SQL Server reported an error.' })
                    }
                }
            } finally {
                try { if ($null -ne $reader) { $reader.Dispose() } }
                finally { $command.Dispose() }
            }
        }
        [pscustomobject]@{
            CheckId = $check.CheckId; Title = $check.Title; Scope = $check.Scope
            CollectionStatus = $status; Server = $actualServer; Database = $actualDatabase
            CollectedAtUtc = $started; EvidenceCount = $rowCount; Evidence = $sets.ToArray()
            Diagnostic = $diagnostic; SqlErrors = $sqlErrors.ToArray()
        }
    }
} catch {
    throw 'SQL Server setup, preflight or collection failed; collection stopped. No raw provider error returned.'
} finally {
    try { if ($null -ne $conn) { $conn.Dispose() } }
    catch { throw 'SQL Server cleanup failed; collection stopped. No raw provider error returned.' }
}
