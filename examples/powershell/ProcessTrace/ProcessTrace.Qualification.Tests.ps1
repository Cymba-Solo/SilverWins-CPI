#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$script = Join-Path $PSScriptRoot 'Get-ProcessTraceSummary.ps1'
$work = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$null = New-Item -ItemType Directory -Path $work
function Assert-That([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}
try {
    $path = Join-Path $work 'trace.csv'
    @(
        '"Process Name","Operation","Result","Path","Detail"'
        '"app.exe","CreateFile","ACCESS DENIED","C:\private\a,b","sensitive=1"'
        '"app.exe","ReadFile","SUCCESS","C:\private\a",""'
        '"app.exe","CreateFile","ACCESS DENIED","C:\private\b",""'
        '"other.exe","QueryOpen","NAME NOT FOUND","C:\private\c",""'
    ) | Set-Content -LiteralPath $path -Encoding UTF8

    $r = & $script -LiteralPath $path -MaxRows 4
    Assert-That ($r.RowsRead -eq 4 -and -not $r.RowLimitReached) 'Exact row cap falsely reported truncation.'
    Assert-That ($r.SelectedRows -eq 3 -and $r.Findings[0].Count -eq 2) 'Quoted CSV aggregation failed.'
    $r = & $script -LiteralPath $path -Top 1
    Assert-That ($r.GroupCount -eq 2 -and $r.GroupsShown -eq 1) 'Top limit incorrectly changes group count.'
    $r = & $script -LiteralPath $path -ProcessName 'notpresent.exe'
    Assert-That ($r.MatchingProcessRows -eq 0 -and $r.SelectedRows -eq 0 -and $r.Findings.Count -eq 0) 'No-match capture must produce no findings.'
    $r = & $script -LiteralPath $path -MaxGroups 1
    Assert-That ($r.GroupLimitDroppedRows -eq 1 -and $r.Findings[0].Count -eq 2) 'Existing group should retain subsequent matching rows at group cap.'
    Assert-That (($r | ConvertTo-Json -Depth 6) -notmatch 'private|sensitive') 'Raw path or detail leaked.'
    $empty = Join-Path $work 'empty.csv'
    '"Process Name","Operation","Result"' | Set-Content -LiteralPath $empty -Encoding UTF8
    $rejected = $false
    try { $null = & $script -LiteralPath $empty } catch { $rejected = $_.Exception.Message -like '*no data rows*' }
    Assert-That $rejected 'Header-only CSV should be rejected.'
    $collision = Join-Path $work 'collision.csv'
    @(
        '"Process Name","Operation","Result"'
        '"a|b","c","ACCESS DENIED"'
        '"a","b|c","ACCESS DENIED"'
    ) | Set-Content -LiteralPath $collision -Encoding UTF8
    $r = & $script -LiteralPath $collision
    Assert-That ($r.GroupCount -eq 2) 'Distinct field tuples incorrectly merged.'
    Write-Output ('PASS: exact cap, quoted CSV, top limit, no match, group cap, privacy, header-only rejection, tuple separation. PowerShell ' + $PSVersionTable.PSVersion)
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force
}
