# AutoDeriva development

For supported actions and safety limits, start with the [user guide](https://supermarsx.github.io/autoderiva/).

## Repository layout

- `scripts/Install-AutoDeriva.ps1`: Windows PowerShell entry point for inventory-based matching and driver setup.
- `scripts/Get-SystemHardwareIDs.ps1`: reads hardware IDs for an explicitly authorized fixture.
- `scripts/Get-DriverInventory.ps1` and `scripts/Get-DriverFileManifest.ps1`: generate metadata from a local driver collection.
- `exports/driver_inventory.csv`: hardware IDs and package metadata.
- `exports/driver_file_manifest.csv`: associated INF, paths, file sizes and SHA-256 digests. A digest from the package's own download origin is not independent publisher proof.
- `tests/`: Pester suites; no personal hardware or driver installation is needed for routine tests.
- `dev-scripts/`: syntax, lint, CSV, batch and release tooling.

## Checks

From a disposable checkout, run these checks with Windows PowerShell 5.1 and PowerShell 7 as applicable. Install the CI-approved Pester dependency first.

```powershell
.\dev-scripts\Test-PreviewSafety.ps1
.\dev-scripts\Test-Check.ps1
.\dev-scripts\Batch-Check.ps1 -Mode All
```

The parser and offline-preview job runs on both Windows shells. Passing an offline check does not validate physical hardware, Windows driver approval, vendor provenance, every hardware ID or an unattended installation. Keep those claims separate.

## Release boundaries

The old release asset is a BAT downloader, not a package containing the script version named in its release. Automatic publishing is paused. Before resuming it, require a commit-pinned, inspectable package of maintainer-owned files, exact release tests, and digest verification. Do not copy third-party driver or vendor utility binaries into a new release. Keep instructions compatible with organizational signing and deployment policy.
