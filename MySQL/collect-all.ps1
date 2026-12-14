# SPDX-License-Identifier: MIT
# Optional orchestration over an explicitly opened, caller-owned DbConnection.
# Draft: PowerShell syntax and database runtime validation pending.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(Mandatory, ParameterSetName = 'Collect')]
    [System.Data.Common.DbConnection]$Connection,
    [Parameter(Mandatory, ParameterSetName = 'Collect')]
    [ValidateSet('MySQL', 'MariaDB')][string]$Engine,
    [Parameter(Mandatory, ParameterSetName = 'Collect')]
    [ValidateSet('Instance', 'Database', 'Both')][string]$Scope,
    [Parameter(Mandatory, ParameterSetName = 'Collect')]
    [AllowEmptyString()][string]$ExpectedDatabase,
    [string[]]$Module,
    [string[]]$CheckId,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateRange(1, 3600)][int]$CommandTimeoutSeconds = 60
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-Inventory {
    $pattern = '(?m)^-- (MYSQL-[A-Z]+-[0-9]{3}) \| ([^\r\n|]+) \| Scope: (Instance|Database|Connection) \| Engine: (Shared|MySQL|MariaDB)$'
    $seen = @{}
    $files = @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'scripts') -File -Filter '*.sql' | Sort-Object Name)
    if ($files.Count -eq 0) { throw 'No domain scripts found.' }
    foreach ($file in $files) {
        if (($file.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { throw "Linked domain script: $($file.Name)" }
        $text = [System.IO.File]::ReadAllText($file.FullName).Replace("`r`n", "`n")
        $headers = [regex]::Matches($text, $pattern)
        if ($headers.Count -eq 0 -or $headers.Count -ne [regex]::Matches($text, '(?m)^-- MYSQL-').Count) { throw "Invalid annotations: $($file.Name)" }
        foreach ($line in ($text.Substring(0, $headers[0].Index) -split "`n")) {
            if ($line.Trim() -and -not $line.StartsWith('-- ')) { throw "Invalid preamble: $($file.Name)" }
        }
        $moduleName = $file.Name -creplace '(\.mysql|\.mariadb)?\.sql$', ''
        $fileEngine = if ($file.Name.EndsWith('.mysql.sql')) { 'MySQL' } elseif ($file.Name.EndsWith('.mariadb.sql')) { 'MariaDB' } else { 'Shared' }
        for ($i = 0; $i -lt $headers.Count; $i++) {
            $h = $headers[$i]
            $start = $h.Index + $h.Length
            $end = if ($i + 1 -lt $headers.Count) { $headers[$i + 1].Index } else { $text.Length }
            $query = $text.Substring($start, $end - $start).Trim()
            $id = $h.Groups[1].Value
            $declared = $h.Groups[4].Value
            # Structural validation only. Run only trusted, reviewed source files.
            if ($seen.ContainsKey($id) -or $declared -cne $fileEngine -or
                -not $query.StartsWith("SELECT`n") -or -not $query.EndsWith(';') -or
                [regex]::Matches($query, ';').Count -ne 1 -or $query.Contains('\') -or
                $query -cmatch '[^\x00-\x7f]' -or -not $query.Contains("'$id' AS CheckId")) {
                throw "Invalid query block: $($file.Name): $id"
            }
            $seen[$id] = $true
            [pscustomobject]@{
                CheckId = $id; Title = $h.Groups[2].Value; Module = $moduleName
                Scope = $h.Groups[3].Value; Engine = $declared; Query = $query
            }
        }
    }
}

function Get-Context {
    $cmd = $null
    $reader = $null
    try {
        if ($Connection.State -ne [System.Data.ConnectionState]::Open) { throw 'Connection is not open; no reconnection attempted.' }
        $cmd = $Connection.CreateCommand()
        $cmd.CommandTimeout = $CommandTimeoutSeconds
        $cmd.CommandText = 'SELECT VERSION(), @@GLOBAL.version_comment, DATABASE(), CONNECTION_ID(), CURRENT_USER()'
        $reader = $cmd.ExecuteReader()
        if ($reader.FieldCount -ne 5 -or -not $reader.Read()) { throw 'No valid connection context returned.' }
        if ($reader.IsDBNull(1)) { throw 'Incomplete connection context.' }
        foreach ($i in @(0, 3, 4)) {
            if ($reader.IsDBNull($i) -or [string]::IsNullOrWhiteSpace([string]$reader.GetValue($i))) { throw 'Incomplete connection context.' }
        }
        $db = if ($reader.IsDBNull(2)) { '' } else { [string]$reader.GetValue(2) }
        $context = [pscustomobject]@{
            Version = [string]$reader.GetValue(0); VersionComment = [string]$reader.GetValue(1)
            Database = $db; SessionId = [string]$reader.GetValue(3); MatchedAccount = [string]$reader.GetValue(4)
        }
        if ($reader.Read() -or $reader.NextResult()) { throw 'Unexpected connection context results.' }
        return $context
    } catch { throw 'Connection-context query failed; collection stopped. No raw provider error returned.' }
    finally {
        try {
            try { if ($null -ne $reader) { $reader.Dispose() } }
            finally { if ($null -ne $cmd) { $cmd.Dispose() } }
        } catch { throw 'Provider cleanup failed; collection stopped. No raw provider error returned.' }
    }
}

function Assert-Context {
    $current = Get-Context
    foreach ($property in @('Version', 'VersionComment', 'Database', 'SessionId', 'MatchedAccount')) {
        if (-not [string]::Equals($current.$property, $baseline.$property, [StringComparison]::Ordinal)) { throw 'Connection context changed; collection stopped.' }
    }
}

$inventory = @(Get-Inventory | Sort-Object CheckId)
if ($Module -and $CheckId) { throw 'Select modules or check IDs, not both.' }
foreach ($name in $Module) { if ($name -cnotin @($inventory.Module)) { throw "Unknown module: $name" } }
foreach ($id in $CheckId) { if ($id -cnotin @($inventory.CheckId)) { throw "Unknown or manual-only check: $id" } }
$selected = @($inventory | Where-Object {
    (-not $Module -or $_.Module -cin $Module) -and (-not $CheckId -or $_.CheckId -cin $CheckId)
})
if ($ListChecks) {
    $selected | Select-Object CheckId, Title, Module, Scope, Engine
    return
}
if (($Scope -ne 'Instance') -and [string]::IsNullOrEmpty($ExpectedDatabase)) { throw 'Database and Both scopes require an explicit database.' }
$eligible = @($selected | Where-Object {
    ($_.Engine -eq 'Shared' -or $_.Engine -eq $Engine) -and
    ($_.Scope -eq 'Connection' -or $Scope -eq 'Both' -or $_.Scope -eq $Scope)
})
if ($CheckId -and $eligible.Count -ne $selected.Count) { throw 'At least one requested check is outside the chosen engine or scope.' }
if ($Module) {
    foreach ($name in $Module) { if ($name -cnotin @($eligible | ForEach-Object { $_.Module })) { throw "No applicable checks in module: $name" } }
}
if ($eligible.Count -eq 0) { throw 'No applicable automated checks selected.' }
$baseline = Get-Context
$isMaria = ($baseline.Version + ' ' + $baseline.VersionComment) -match 'mariadb'
if ($Engine -eq 'MariaDB') {
    if (-not $isMaria -or $baseline.Version -notmatch '^(5[.]5[.]5-)?(10[.]11|11[.]4)[.]') { throw 'Reported engine/version outside MariaDB draft targets.' }
} elseif ($isMaria -or $baseline.Version -notmatch '^(8[.]0|8[.]4)[.]') { throw 'Reported engine/version outside MySQL draft targets.' }
if (-not [string]::Equals($baseline.Database, $ExpectedDatabase, [StringComparison]::Ordinal)) { throw 'Selected database does not match expected database.' }

foreach ($check in $eligible) {
    # The provider must not reconnect automatically; verify before and after each check.
    Assert-Context
    $started = [DateTime]::UtcNow
    $sets = [System.Collections.Generic.List[object]]::new()
    $status = 'collected'
    $diagnostic = $null
    $cmd = $null
    $reader = $null
    try {
        $cmd = $Connection.CreateCommand()
        $cmd.CommandTimeout = $CommandTimeoutSeconds
        $cmd.CommandText = $check.Query
        $reader = $cmd.ExecuteReader()
        do {
            if ($reader.FieldCount -gt 0) {
                $columns = @(for ($i = 0; $i -lt $reader.FieldCount; $i++) { $reader.GetName($i) })
                if ($columns.Count -ne @($columns | Sort-Object -Unique).Count -or
                    @($columns | Where-Object { [string]::IsNullOrWhiteSpace($_) }).Count -gt 0 -or
                    'CheckId' -cnotin $columns -or 'CollectedAtUtc' -cnotin $columns) {
                    throw 'Unexpected result-set schema.'
                }
                $idIndex = [array]::IndexOf($columns, 'CheckId')
                $timeIndex = [array]::IndexOf($columns, 'CollectedAtUtc')
                $rows = [System.Collections.Generic.List[object]]::new()
                while ($reader.Read()) {
                    $values = [object[]]::new($reader.FieldCount)
                    for ($i = 0; $i -lt $reader.FieldCount; $i++) {
                        if (-not $reader.IsDBNull($i)) { $values[$i] = $reader.GetValue($i) }
                    }
                    if ([string]$values[$idIndex] -cne $check.CheckId -or $null -eq $values[$timeIndex]) {
                        throw 'Unexpected result metadata.'
                    }
                    $rows.Add($values)
                }
                $sets.Add([pscustomobject]@{ Columns = $columns; Rows = $rows.ToArray(); RowCount = $rows.Count })
            }
        } while ($reader.NextResult())
    } catch {
        $status = if ($sets.Count) { 'partial' } else { 'error' }
        $ex = $_.Exception
        # PowerShell can wrap provider exceptions. Prefer innermost diagnostic.
        while ($null -ne $ex.InnerException) { $ex = $ex.InnerException }
        $number = $ex.PSObject.Properties['Number']
        $sqlState = $ex.PSObject.Properties['SqlState']
        $diagnostic = [pscustomobject]@{
            Type = $ex.GetType().FullName; Message = 'Query execution or result validation failed.'
            Number = $(if ($null -ne $number -and $number.Value -is [int]) { $number.Value })
            SqlState = $(if ($null -ne $sqlState -and $sqlState.Value -is [string] -and $sqlState.Value -cmatch '^[0-9A-Z]{5}$') { $sqlState.Value })
        }
    } finally {
        try {
            try { if ($null -ne $reader) { $reader.Dispose() } }
            finally { if ($null -ne $cmd) { $cmd.Dispose() } }
        } catch { throw 'Provider cleanup failed; collection stopped. No raw provider error returned.' }
    }
    # Withhold the entire current result if the context cannot be reverified.
    Assert-Context
    if ($status -eq 'collected' -and $sets.Count -eq 0) {
        $status = 'error'
        $diagnostic = [pscustomobject]@{ Type = 'MissingResultSet'; Message = 'Query returned no result-set schema.'; Number = $null; SqlState = $null }
    }
    [pscustomobject]@{
        CheckId = $check.CheckId; Title = $check.Title; Module = $check.Module
        Engine = $Engine; CheckEngine = $check.Engine; Scope = $check.Scope
        ServerVersion = $baseline.Version; CurrentDatabase = $baseline.Database
        SessionId = $baseline.SessionId; MatchedAccount = $baseline.MatchedAccount
        StartedAtUtc = $started; CompletedAtUtc = [DateTime]::UtcNow
        CollectionStatus = $status; ResultSets = $sets.ToArray(); Diagnostic = $diagnostic
    }
    # The next pre-check guard verifies the connection again before dispatch.
}
