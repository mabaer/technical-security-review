# SPDX-License-Identifier: MIT
# Offline inventory / generation and diagnostic contract checks; no SQL connection.
$ErrorActionPreference = 'Stop'
$collector = Join-Path $PSScriptRoot 'collect-all.ps1'
$tokens = $null; $parseErrors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($collector, [ref]$tokens, [ref]$parseErrors)
if ($parseErrors.Count) { throw 'Collector syntax validation failed.' }
if (@(& $collector -ListChecks).Count -ne 61) { throw 'Inventory mismatch.' }
$generated = (& $collector -GenerateSql).Replace("`r`n", "`n").TrimEnd()
$committed = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'collect-all.sql')).Replace("`r`n", "`n").TrimEnd()
if ($generated -cne $committed) { throw 'Native SQL generation drift.' }
if ($generated -match 'ERROR_MESSAGE\s*\(') { throw 'Native collector includes raw SQL error message.' }
if ([regex]::Matches($generated, 'ERROR_NUMBER\(\) AS ErrorNumber').Count -ne 61) { throw 'Missing numeric diagnostic.' }
$source = $ast.Extent.Text
if ($source -match '\$_.Exception.Message|\$sqlError.Message') { throw 'Raw provider message found.' }
Write-Output 'PASS inventory, syntax, exact generated SQL and diagnostic source contract. Native SQL/provider testing remains pending.'
