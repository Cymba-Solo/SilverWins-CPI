# Configuration tree — 2.0.0-preview.6

Condensed, sanitized inventory from the previously inspected deployment archive. The following paths describe selected components of the private source package, not files currently published in this repository.

```text
SilverWins-CPI/
├── .github/workflows/ci.yml
├── config/
│   ├── capabilities.catalog.json
│   ├── connectors.catalog.json
│   ├── policy.default.json
│   └── fixtures/simulated/fixtures.json
├── src/
│   ├── SilverWins.Applications/
│   ├── SilverWins.Contracts/
│   ├── SilverWins.Core/
│   ├── SilverWins.Connectors/
│   ├── SilverWins.Cli/
│   ├── SilverWins.Managed/
│   ├── SilverWins.Reporting/
│   ├── SilverWins.Desktop/
│   ├── SilverWins.Desktop.ViewModels/
│   ├── SilverWins.Service/
│   ├── SilverWins.Worker/
│   └── SilverWins.Recovery/
├── scripts/
│   ├── adapters/
│   └── service/
├── tests/
│   ├── SilverWins.Tests/
│   └── results/
├── tools/simenv/
├── SilverWins.sln
├── SilverWins.CrossPlatform.slnf
├── Directory.Build.props
├── global.json
├── NuGet.config
├── build.ps1
└── build.sh
```

Proprietary governance modules and legacy handoffs are intentionally omitted. Configuration values, credentials, executable files and private source contents are not published.

The original package includes a .NET 10 build configuration, application projects, connectors, desktop and command-line interfaces, service/worker components, reporting and test tooling.
