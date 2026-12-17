# ProcessTrace for Silver Wins

ProcessTrace is an original PowerShell companion for reviewing Process Monitor
CSV exports. It summarizes repeated process operations and results, and suggests
the next read-only check. It is a standalone Silver Wins portfolio example.
The public Silver Wins repository provides a documentation showcase; integration
into the proprietary runtime requires its source and adapter contract.

## Workflow

1. Download Process Monitor from Microsoft's official page.
2. On the affected Windows machine, capture a short reproduction of the symptom.
3. Stop capture and export the relevant events as CSV with English column names.
4. Run the summary and correlate its findings with the failing action.
5. Retest after any separately approved change.

[Microsoft Process Monitor](https://learn.microsoft.com/en-us/sysinternals/downloads/procmon)

```powershell
.\Get-ProcessTraceSummary.ps1 -LiteralPath C:\Cases\trace.csv -ProcessName outlook.exe
.\Get-ProcessTraceSummary.ps1 -LiteralPath C:\Cases\trace.csv |
    ConvertTo-Json -Depth 6 |
    Set-Content C:\Cases\trace-summary.json -Encoding UTF8
```

The output has a Findings array. Each entry contains Process, Operation, Result,
Count and NextCheck. ProcessName matches exact process names. SUCCESS results are
excluded by default; IncludeSuccess includes them. MaxRows defaults to 500,000,
MaxGroups to 10,000 and Top to 30. RowLimitReached and GroupLimitDroppedRows
identify incomplete coverage. GroupsShown may be smaller than GroupCount.

Paths, command details and source filenames are omitted from the output.
Process names and operation names remain visible and may identify internal
software. Review the summary before sharing it or supplying it as evidence to
ErrorFinder's chatbot mediator. Raw traces can contain sensitive information.
Keep incident files outside the repository.

## Interpreting results

ACCESS DENIED and SHARING VIOLATION can be relevant to a failed operation.
NAME NOT FOUND and PATH NOT FOUND can appear during expected lookup probes.
Frequency alone establishes neither severity nor cause. Compare a successful
reproduction and inspect neighboring records in Process Monitor.

```mermaid
flowchart TD
 A["CSV capture"] --> B["Validate and filter"]
 B --> C["Group operations and results"]
 C --> D{"Coverage limited?"}
 D -->|Yes| E["Refine capture or adjust limits"]
 D -->|No| F["Correlate with symptom"]
 E --> F
 F --> G["Review proposed change and retest"]
```

## Validation and distribution

Requires PowerShell 5.1 or later. Synthetic CSV tests passed under PowerShell 7
on Linux for grouping, filtering, limits, path omission and header rejection.
Live Windows capture/export validation and PowerShell 5.1 runtime validation
remain pending. Native PML files require export to CSV before analysis.

Run ProcessTrace.Tests.ps1 beside Get-ProcessTraceSummary.ps1 to reproduce the
synthetic tests. The input file is read only. JSON output is written only by an
operator-selected pipeline.

This repository distributes the original companion and its tests. Obtain
Microsoft's executables directly from Microsoft under their license.

[Sysinternals licensing FAQ](https://learn.microsoft.com/en-us/sysinternals/license-faq)
