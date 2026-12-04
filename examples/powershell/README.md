# PowerShell infrastructure engineering examples

Four portfolio adaptations of supplied administrative scripts. Original authorship has not been established; these are not represented as exclusively original code. AI-assisted cleanup and safety-oriented revisions were applied for public presentation.

| Script | Purpose |
|---|---|
| Get-SqlCpuInventory.ps1 | SQL edition and processor topology inventory |
| Get-VMHostNetworkInventory.ps1 | VMware standard port group and adapter inventory |
| Get-EmptyADGroup.ps1 | Active Directory empty-group candidate discovery |
| Get-DcDnsDiagnostic.ps1 | Domain controller DNS diagnostics |

Run only in an authorized environment with the relevant modules, connectivity and permissions. These are standalone examples, not Silver Wins runtime components. No credentials or real hostnames are included. No live execution or PowerShell parser test was performed for this publication.

Examples (placeholder systems):
```powershell
.\Get-SqlCpuInventory.ps1 -SqlInstance 'sql.example.test'
.\Get-VMHostNetworkInventory.ps1 | Export-Csv inventory.csv -NoTypeInformation
.\Get-EmptyADGroup.ps1
.\Get-DcDnsDiagnostic.ps1 -DomainController 'dc.example.test'
```

The DNS diagnostic defaults to basic tests. Other test modes, especially dynamic-update tests, can create temporary DNS records; review native DCDiag behavior before choosing them. Diagnostic reports may contain sensitive infrastructure information; keep collected outputs private. SQL inventory is not a license-compliance determination.
