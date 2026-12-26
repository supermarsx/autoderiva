# AutoDeriva

Windows PowerShell scripts for inventory-based driver matching and system setup. Start with a read-only preview on a disposable Windows machine. An actual run may install drivers and change Windows settings.

[![CI](https://img.shields.io/github/actions/workflow/status/supermarsx/autoderiva/ci.yml?branch=main&style=flat-square)](https://github.com/supermarsx/autoderiva/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-MIT-6c8cff?style=flat-square)](license.md)

## CLI screenshot

![AutoDeriva in Windows PowerShell, showing a completed driver scan, log location, and section timings](https://github.com/user-attachments/assets/5bc5dcff-f764-48cb-bf46-7174357acabe)

*Example from an earlier version. This run found no compatible drivers and did not install any.*

## Read the guide

[User guide](https://supermarsx.github.io/autoderiva/) · [Command builder](https://supermarsx.github.io/autoderiva/#builder) · [Configuration reference](docs/configuration.md)

Automatic launcher publication is paused during the safety review. Older BAT downloads fetch the current installer at runtime; they are not pinned, self-contained installers. The repository's MIT license covers its source, not third-party drivers or vendor binaries.
