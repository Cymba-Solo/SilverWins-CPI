#Requires -Version 5.1
<#
.SYNOPSIS
Summarizes an English-header Process Monitor CSV export.
.DESCRIPTION
Streams CSV rows and groups them by process, operation and result. Limits rows
and groups, reports truncation, and omits paths and detail fields from output.
Results are investigation leads. Normal application probes can fail.
.PARAMETER LiteralPath
CSV exported by Process Monitor. Native PML captures must first be exported.
.PARAMETER ProcessName
Optional exact process names to include, for example outlook.exe.
.PARAMETER IncludeSuccess
Include SUCCESS groups in the summary.
.EXAMPLE
.Get-ProcessTraceSummary.ps1 -LiteralPath C:Cases	race.csv -ProcessName outlook.exe
.EXAMPLE
.Get-ProcessTraceSummary.ps1 -LiteralPath C:Cases	race.csv |
    ConvertTo-Json -Depth 6 | Set-Content C:Casessummary.json -Encoding UTF8
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$LiteralPath,
    [string[]]$ProcessName,
    [ValidateRange(1,10000000)][int]$MaxRows=500000,
    [ValidateRange(1,100000)][int]$MaxGroups=10000,
    [ValidateRange(1,1000)][int]$Top=30,
    [switch]$IncludeSuccess
)
$ErrorActionPreference='Stop'
$file=Get-Item -LiteralPath $LiteralPath
if ($file.PSIsContainer -or $file.Extension -ne '.csv') { throw 'Select a Process Monitor CSV export.' }
$groups=@{}
$state=@{Rows=0;Matched=0;Selected=0;DroppedGroups=0;Truncated=$false;HeaderChecked=$false}
Import-Csv -LiteralPath $file.FullName | Select-Object -First ($MaxRows + 1) | ForEach-Object {
    if (-not $state.HeaderChecked) {
        foreach ($column in 'Process Name','Operation','Result') {
            if ($_.PSObject.Properties.Name -notcontains $column) { throw "Missing column '$column'. Export CSV with English column names." }
        }
        $state.HeaderChecked=$true
    }
    if ($state.Rows -ge $MaxRows) {
        $state.Truncated=$true
    } else {
        $state.Rows++
        if (-not $ProcessName -or $_.'Process Name' -in $ProcessName) {
            $state.Matched++
            if ($IncludeSuccess -or $_.Result -ne 'SUCCESS') {
                $state.Selected++
                $parts=@([string]$_.'Process Name',[string]$_.Operation,[string]$_.Result)
                # Length-prefix each field to prevent delimiter collisions.
                $key=($parts | ForEach-Object { "$($_.Length):$_" }) -join ''
                if (-not $groups.ContainsKey($key)) {
                    if ($groups.Count -lt $MaxGroups) {
                        $groups[$key]=[pscustomobject]@{Process=$parts[0];Operation=$parts[1];Result=$parts[2];Count=0}
                    } else { $state.DroppedGroups++ }
                }
                if ($groups.ContainsKey($key)) { $groups[$key].Count++ }
            }
        }
    }
    # Stop after one additional row establishes that the selected cap was exceeded.
    if ($state.Truncated) { return }
} | Out-Null
if (-not $state.HeaderChecked) { throw 'The CSV contains no data rows.' }
$findings=@($groups.Values | Sort-Object @{Expression='Count';Descending=$true},Process,Operation,Result | Select-Object -First $Top | ForEach-Object {
    $next=switch ($_.Result) {
        'ACCESS DENIED' { 'Check the process identity and required object permissions. Correlate with the failing action before changing access.' }
        'SHARING VIOLATION' { 'Inspect which process holds the affected object during the failure.' }
        'NAME NOT FOUND' { 'Compare the missing-object lookup with later successful lookups. Search probes can be expected.' }
        'PATH NOT FOUND' { 'Verify the expected location and configuration during the failing action.' }
        default { 'Inspect neighboring operations and compare a successful run of the same action.' }
    }
    [pscustomobject]@{Process=$_.Process;Operation=$_.Operation;Result=$_.Result;Count=$_.Count;NextCheck=$next}
})
[pscustomobject]@{
    Tool='ProcessTrace';Version='1.0.0';CollectedAt=[datetime]::UtcNow.ToString('o')
    RowsRead=$state.Rows;MatchingProcessRows=$state.Matched;SelectedRows=$state.Selected
    RowLimitReached=$state.Truncated;GroupLimitDroppedRows=$state.DroppedGroups
    GroupCount=$groups.Count;GroupsShown=$findings.Count;Findings=$findings
    Interpretation='Frequency does not establish severity or root cause. Validate against the original symptom.'
}
