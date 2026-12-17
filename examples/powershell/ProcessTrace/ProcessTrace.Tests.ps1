#Requires -Version 5.1
$ErrorActionPreference='Stop'
$work=Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$null=New-Item -ItemType Directory $work
try {
    @(
        '"Process Name","Operation","Result","Path","Detail"'
        '"app.exe","CreateFile","ACCESS DENIED","C:\private\secret","token=secret"'
        '"app.exe","CreateFile","ACCESS DENIED","C:\private\secret","token=secret"'
        '"app.exe","ReadFile","SUCCESS","C:\private\secret",""'
        '"other.exe","CreateFile","NAME NOT FOUND","C:\private\secret",""'
    ) | Set-Content "$work/trace.csv" -Encoding UTF8
    $script=Join-Path $PSScriptRoot 'Get-ProcessTraceSummary.ps1'
    $r=& $script -LiteralPath "$work/trace.csv"
    if ($r.RowsRead -ne 4 -or $r.Findings[0].Count -ne 2 -or $r.SelectedRows -ne 3) { throw 'Aggregation failed' }
    if (($r | ConvertTo-Json -Depth 6) -match 'secret|private') { throw 'Raw path or detail leaked' }
    $r=& $script -LiteralPath "$work/trace.csv" -MaxRows 2
    if (-not $r.RowLimitReached -or $r.RowsRead -ne 2) { throw 'Row cap failed' }
    $r=& $script -LiteralPath "$work/trace.csv" -ProcessName app.exe -IncludeSuccess
    if ($r.MatchingProcessRows -ne 3 -or $r.Findings.Count -ne 2) { throw 'Filter failed' }
    $r=& $script -LiteralPath "$work/trace.csv" -MaxGroups 1
    if ($r.GroupLimitDroppedRows -ne 1) { throw 'Group cap failed' }
    '"Wrong","Header"' , '"x","y"' | Set-Content "$work/bad.csv"
    $rejected=$false
    try { & $script -LiteralPath "$work/bad.csv" } catch { $rejected=$_.Exception.Message -like '*Missing column*' }
    if (-not $rejected) { throw 'Invalid CSV accepted' }
    'PASS: grouping, path omission, row cap, process filter, success inclusion, group cap, schema rejection.'
} finally { Remove-Item $work -Recurse -Force }
