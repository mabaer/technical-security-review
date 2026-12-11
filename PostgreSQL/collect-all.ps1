# SPDX-License-Identifier: MIT
# Optional collection over an already-open, dedicated caller-owned DbConnection.
# Draft: PowerShell syntax, provider and database runtime validation pending.
[CmdletBinding(DefaultParameterSetName = 'Collect')]
param(
    [Parameter(Mandatory, ParameterSetName = 'List')]
    [switch]$ListChecks,
    [Parameter(Mandatory, ParameterSetName = 'Collect')]
    [System.Data.Common.DbConnection]$Connection,
    [Parameter(Mandatory, ParameterSetName = 'Collect')]
    [ValidateSet('Instance', 'Database', 'Both')][string]$Scope,
    [Parameter(Mandatory, ParameterSetName = 'Collect')]
    [ValidateNotNullOrEmpty()][string]$ExpectedDatabase,
    [string[]]$Module,
    [string[]]$CheckId,
    [Parameter(ParameterSetName = 'Collect')]
    [ValidateRange(1, 3600)][int]$CommandTimeoutSeconds = 60
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-Inventory {
    $pattern = '(?m)^-- (PGSQL-[A-Z]+-[0-9]{3}) \| ([^\r\n|]+) \| Scope: (Instance|Database|Connection)$'
    $seen = @{}
    $files = @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'scripts') -File -Filter '*.sql' | Sort-Object Name)
    if ($files.Count -eq 0) { throw 'No domain scripts found.' }
    foreach ($file in $files) {
        if (($file.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { throw "Linked domain script: $($file.Name)" }
        $text = [System.IO.File]::ReadAllText($file.FullName).Replace("`r`n", "`n")
        $headers = [regex]::Matches($text, $pattern)
        if ($headers.Count -eq 0 -or $headers.Count -ne [regex]::Matches($text, '(?m)^-- PGSQL-').Count) { throw "Invalid annotations: $($file.Name)" }
        foreach ($line in ($text.Substring(0, $headers[0].Index) -split "`n")) {
            if ($line.Trim() -and -not $line.StartsWith('-- ')) { throw "Invalid preamble: $($file.Name)" }
        }
        for ($i = 0; $i -lt $headers.Count; $i++) {
            $h = $headers[$i]
            $start = $h.Index + $h.Length
            $end = if ($i + 1 -lt $headers.Count) { $headers[$i + 1].Index } else { $text.Length }
            $query = $text.Substring($start, $end - $start).Trim()
            $id = $h.Groups[1].Value
            # Structural validation only; this is not a SQL parser or sandbox.
            if ($seen.ContainsKey($id) -or -not $query.StartsWith("SELECT`n") -or
                -not $query.EndsWith(';') -or [regex]::Matches($query, ';').Count -ne 1 -or
                $query.Contains('\') -or -not $query.Contains("'$id' AS `"CheckId`"") -or
                -not $query.Contains('AS "CollectedAtUtc"')) { throw "Invalid query block: $id" }
            $seen[$id] = $true
            [pscustomobject]@{
                CheckId = $id; Title = $h.Groups[2].Value; Module = $file.BaseName
                Scope = $h.Groups[3].Value; Query = $query
            }
        }
    }
}

function Get-Context {
    if ($Connection.State -ne [System.Data.ConnectionState]::Open) { throw 'Connection not open; no reconnection attempted.' }
    $cmd = $null
    $reader = $null
    try {
        $cmd = $Connection.CreateCommand()
        $cmd.CommandTimeout = $CommandTimeoutSeconds
        $cmd.CommandText = @'
SELECT pg_catalog.current_database()::pg_catalog.text AS db,
       SESSION_USER::pg_catalog.text AS session_user_name,
       CURRENT_USER::pg_catalog.text AS effective_user_name,
       pg_catalog.pg_backend_pid()::pg_catalog.text AS pid,
       pg_catalog.pg_postmaster_start_time()::pg_catalog.text AS server_start,
       a.backend_start::pg_catalog.text AS backend_start,
       pg_catalog.current_setting('server_version_num') AS version_num,
       pg_catalog.current_setting('search_path') AS path,
       pg_catalog.current_schemas(true)::pg_catalog.text AS resolved_path,
       COALESCE((pg_catalog.current_schemas(true))[1] OPERATOR(pg_catalog.=) 'pg_catalog'::pg_catalog.name
           AND pg_catalog.pg_my_temp_schema() OPERATOR(pg_catalog.=) 0::pg_catalog.oid, false) AS path_ok
FROM pg_catalog.pg_stat_activity AS a
WHERE a.pid OPERATOR(pg_catalog.=) pg_catalog.pg_backend_pid()
'@
        $reader = $cmd.ExecuteReader()
        if (-not $reader.Read() -or $reader.FieldCount -ne 10) { throw 'Missing context.' }
        for ($i = 0; $i -lt 10; $i++) { if ($reader.IsDBNull($i)) { throw 'Incomplete context.' } }
        $context = [pscustomobject]@{
            Database = [string]$reader.GetValue(0); SessionUser = [string]$reader.GetValue(1)
            EffectiveUser = [string]$reader.GetValue(2); BackendPid = [string]$reader.GetValue(3)
            ServerStart = [string]$reader.GetValue(4); BackendStart = [string]$reader.GetValue(5)
            VersionNumber = [int]$reader.GetValue(6); SearchPath = [string]$reader.GetValue(7)
            ResolvedPath = [string]$reader.GetValue(8); PathOk = $reader.GetBoolean(9)
        }
        if ($reader.Read()) { throw 'Multiple context rows.' }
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
    if (-not $current.PathOk) { throw 'Search path guard rejected collection.' }
    foreach ($property in @('Database', 'SessionUser', 'EffectiveUser', 'BackendPid', 'ServerStart', 'BackendStart', 'VersionNumber', 'SearchPath', 'ResolvedPath')) {
        if (-not [string]::Equals([string]$current.$property, [string]$baseline.$property, [StringComparison]::Ordinal)) {
            throw 'Connection context changed; collection stopped.'
        }
    }
}

$inventory = @(Get-Inventory | Sort-Object CheckId)
if ($Module -and $CheckId) { throw 'Select modules or check IDs, not both.' }
foreach ($name in $Module) { if ($name -cnotin @($inventory.Module)) { throw "Unknown module: $name" } }
foreach ($id in $CheckId) { if ($id -cnotin @($inventory.CheckId)) { throw "Unknown or manual-only check: $id" } }
$selected = @($inventory | Where-Object {
    (-not $Module -or $_.Module -cin $Module) -and (-not $CheckId -or $_.CheckId -cin $CheckId)
})
if ($ListChecks) { $selected | Select-Object CheckId, Title, Module, Scope; return }
$eligible = @($selected | Where-Object { $_.Scope -eq 'Connection' -or $Scope -eq 'Both' -or $_.Scope -eq $Scope })
if ($CheckId -and $eligible.Count -ne $selected.Count) { throw 'Requested check outside authorized scope.' }
if ($Module) {
    foreach ($name in $Module) { if ($name -cnotin @($eligible | ForEach-Object { $_.Module })) { throw "No applicable checks in module: $name" } }
}
if ($eligible.Count -eq 0) { throw 'No applicable automated checks selected.' }
# Caller must supply a dedicated, non-multiplexed connection with no transaction,
# including ambient transactions. This cannot be proven from generic DbConnection.
$baseline = Get-Context
if ($baseline.VersionNumber -lt 150000 -or $baseline.VersionNumber -ge 190000) { throw 'Server version outside PostgreSQL 15–18 draft targets.' }
if (-not [string]::Equals($baseline.Database, $ExpectedDatabase, [StringComparison]::Ordinal)) { throw 'Connected database does not match expected database.' }
if (-not $baseline.PathOk) { throw 'Search path guard rejected collection (requires pg_catalog first and no temp schema).' }

foreach ($check in $eligible) {
    Write-Verbose "Attempting $($check.CheckId)"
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
                $rows = [System.Collections.Generic.List[object]]::new()
                $set = [pscustomobject]@{ Columns = $columns; Rows = $rows; RowCount = 0; Complete = $false }
                $sets.Add($set)
                while ($reader.Read()) {
                    $values = [object[]]::new($reader.FieldCount)
                    for ($i = 0; $i -lt $reader.FieldCount; $i++) {
                        if (-not $reader.IsDBNull($i)) { $values[$i] = $reader.GetValue($i) }
                    }
                    $rows.Add($values)
                    $set.RowCount = $rows.Count
                }
                $set.Complete = $true
            }
        } while ($reader.NextResult())
    } catch {
        $status = if ($sets.Count -gt 0) { 'partial' } else { 'error' }
        $ex = $_.Exception
        $sqlState = $null
        $type = $ex.GetType().FullName
        while ($null -ne $ex) {
            $prop = $ex.PSObject.Properties['SqlState']
            if ($null -ne $prop -and [string]$prop.Value -cmatch '^[0-9A-Z]{5}$') { $sqlState = [string]$prop.Value; $type = $ex.GetType().FullName; break }
            $ex = $ex.InnerException
        }
        if ($status -eq 'error' -and $sqlState -eq '42501') { $status = 'access_denied' }
        # Never emit free-text provider messages, which may contain secrets.
        $diagnostic = [pscustomobject]@{ Type = $type; SqlState = $sqlState }
    } finally {
        try {
            try { if ($null -ne $reader) { $reader.Dispose() } }
            finally { if ($null -ne $cmd) { $cmd.Dispose() } }
        } catch { throw 'Provider cleanup failed; collection stopped. No raw provider error returned.' }
    }
    # Do not publish possibly misattributed evidence if context changed mid-check.
    Assert-Context
    if ($status -eq 'collected' -and $sets.Count -eq 0) { $status = 'error'; $diagnostic = [pscustomobject]@{ Type = 'MissingResultSet'; SqlState = $null } }
    foreach ($set in $sets) { $set.Rows = $set.Rows.ToArray() }
    [pscustomobject]@{
        CheckId = $check.CheckId; Title = $check.Title; Module = $check.Module; Scope = $check.Scope
        ServerVersionNumber = $baseline.VersionNumber; CurrentDatabase = $baseline.Database
        SessionUser = $baseline.SessionUser; EffectiveUser = $baseline.EffectiveUser; BackendPid = $baseline.BackendPid
        StartedAtUtc = $started; CompletedAtUtc = [DateTime]::UtcNow
        CollectionStatus = $status; ResultSets = $sets.ToArray(); Diagnostic = $diagnostic
    }
}
