# SPDX-License-Identifier: MIT
# Offline fake ADO.NET provider; does not open a database connection.
# Run under Windows PowerShell 5.1; PowerShell 7 compatibility is to be tested separately.
$ErrorActionPreference = 'Stop'
$collector = Join-Path $PSScriptRoot 'collect-all.ps1'
$tokens = $null; $parseErrors = $null
$null = [System.Management.Automation.Language.Parser]::ParseFile($collector, [ref]$tokens, [ref]$parseErrors)
if ($parseErrors.Count) { throw 'Collector syntax validation failed.' }
if (@(& $collector -ListChecks).Count -ne 75) { throw 'Inventory mismatch.' }
if (-not ('TsrQa02.Connection' -as [type])) {
    Add-Type -AssemblyName System.Data
    $source = @'
using System;
using System.Data;
using System.Data.Common;
namespace TsrQa02 {
    public class FakeProviderError : Exception {
        public FakeProviderError() : base("MOCK_SECRET_DO_NOT_EXPORT") {}
        public int Number { get { return 123; } }
        public string SqlState { get { return "HY000"; } }
    }
    public class Connection : DbConnection {
        public string Scenario;
        public string Engine;
        public int ContextCalls, QueryCalls;
        public Connection(string scenario, string engine) { Scenario = scenario; Engine = engine; }
        public override string ConnectionString { get; set; }
        public override string Database { get { return "qa"; } }
        public override string DataSource { get { return "offline"; } }
        public override string ServerVersion { get { return Engine == "MariaDB" ? "10.11.9-MariaDB" : "8.0.40"; } }
        public override ConnectionState State { get { return ConnectionState.Open; } }
        public override void Open() { throw new NotSupportedException(); }
        public override void Close() { throw new NotSupportedException(); }
        public override void ChangeDatabase(string name) { throw new NotSupportedException(); }
        protected override DbTransaction BeginDbTransaction(IsolationLevel level) { throw new NotSupportedException(); }
        protected override DbCommand CreateDbCommand() { return new Command(this); }
    }
    public class Command : DbCommand {
        private Connection owner;
        public Command(Connection c) { owner = c; }
        public override string CommandText { get; set; }
        public override int CommandTimeout { get; set; }
        public override CommandType CommandType { get; set; }
        public override bool DesignTimeVisible { get; set; }
        public override UpdateRowSource UpdatedRowSource { get; set; }
        protected override DbConnection DbConnection { get { return owner; } set { throw new NotSupportedException(); } }
        protected override DbTransaction DbTransaction { get; set; }
        protected override DbParameterCollection DbParameterCollection { get { throw new NotSupportedException(); } }
        protected override DbParameter CreateDbParameter() { throw new NotSupportedException(); }
        public override void Cancel() { throw new NotSupportedException(); }
        public override void Prepare() { throw new NotSupportedException(); }
        public override int ExecuteNonQuery() { throw new NotSupportedException(); }
        public override object ExecuteScalar() { throw new NotSupportedException(); }
        protected override DbDataReader ExecuteDbDataReader(CommandBehavior behavior) {
            DataTable table = new DataTable();
            if (CommandText.StartsWith("SELECT VERSION(),")) {
                owner.ContextCalls++;
                if (owner.Scenario == "post-failure" && owner.ContextCalls == 3) throw new FakeProviderError();
                for (int i = 0; i < 5; i++) table.Columns.Add("c" + i, typeof(string));
                string session = owner.Scenario == "post-mismatch" && owner.ContextCalls >= 3 ? "456" : "123";
                table.Rows.Add(owner.ServerVersion, owner.Engine, "qa", session, "tester@localhost");
                return table.CreateDataReader();
            }
            owner.QueryCalls++;
            if (owner.Scenario == "provider-error") throw new FakeProviderError();
            if (owner.Scenario == "no-schema") return table.CreateDataReader();
            table.Columns.Add("CheckId", typeof(string));
            if (owner.Scenario != "bad-schema") table.Columns.Add("CollectedAtUtc", typeof(string));
            if (owner.Scenario == "bad-schema") return table.CreateDataReader();
            if (owner.Scenario != "empty") table.Rows.Add(owner.Scenario == "wrong-id" ? "WRONG" : "MYSQL-SYS-001", "2026-01-01T00:00:00Z");
            return table.CreateDataReader();
        }
    }
}
'@
    if ($PSVersionTable.PSEdition -eq 'Desktop') {
        Add-Type -TypeDefinition $source -ReferencedAssemblies 'System.Data'
    } else {
        Add-Type -TypeDefinition $source
    }
}
foreach ($engine in @('MySQL', 'MariaDB')) {
    foreach ($scenario in @('valid','empty','no-schema','bad-schema','wrong-id','provider-error','post-mismatch','post-failure')) {
        $connection = [TsrQa02.Connection]::new($scenario, $engine)
        $records = [System.Collections.Generic.List[object]]::new()
        $failure = $null
        try {
            & $collector -Connection $connection -Engine $engine -Scope Instance -ExpectedDatabase qa -CheckId MYSQL-SYS-001 |
                ForEach-Object { $records.Add($_) }
        } catch { $failure = $_ }
        if ($connection.QueryCalls -ne 1 -or $connection.ContextCalls -ne 3) { throw "Unexpected dispatch: $engine/$scenario" }
        if ($scenario -in @('post-mismatch','post-failure')) {
            if ($null -eq $failure -or $records.Count -ne 0) { throw "Context failure published evidence: $engine/$scenario" }
            if ($failure.ToString() -match 'MOCK_SECRET_DO_NOT_EXPORT') { throw 'Raw error leaked.' }
        } else {
            if ($null -ne $failure -or $records.Count -ne 1) { throw "Unexpected result: $engine/$scenario" }
            $record = $records[0]
            $expected = if ($scenario -in @('valid','empty')) { 'collected' } else { 'error' }
            if ($record.CollectionStatus -ne $expected) { throw "Incorrect status: $engine/$scenario" }
            if ($scenario -eq 'empty' -and ($record.ResultSets.Count -ne 1 -or $record.ResultSets[0].RowCount -ne 0)) { throw 'Empty schema lost.' }
            if ($scenario -eq 'no-schema' -and $record.Diagnostic.Type -ne 'MissingResultSet') { throw 'Missing schema not detected.' }
            if ($scenario -eq 'provider-error' -and ($record.Diagnostic.Number -ne 123 -or $record.Diagnostic.SqlState -ne 'HY000')) { throw 'Structured diagnostic lost.' }
            if (($record | ConvertTo-Json -Depth 10) -match 'MOCK_SECRET_DO_NOT_EXPORT') { throw 'Raw error leaked.' }
        }
        Write-Output "PASS $engine/$scenario"
    }
}
