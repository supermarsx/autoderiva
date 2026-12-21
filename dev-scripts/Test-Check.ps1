<#
.SYNOPSIS
    Runs Pester tests for the repository.

.DESCRIPTION
    This script executes all Pester tests located in the 'tests' directory.
    It validates script syntax and runs any defined unit/integration tests.

.EXAMPLE
    .\dev-scripts\Test-Check.ps1
#>

$ErrorActionPreference = "Stop"

# Ensure Pester is imported to access [PesterConfiguration]
Import-Module Pester -RequiredVersion 5.7.1 -ErrorAction Stop

$repoRoot = (Resolve-Path "$PSScriptRoot\..").Path
$testsPath = Join-Path $repoRoot "tests"

Write-Host "Running Pester Tests..." -ForegroundColor Cyan

$config = [PesterConfiguration]::Default
$config.Run.Path = $testsPath

# Default to Normal verbosity to reduce output volume (helps VS Code not hang).
# Override by setting AUTODERIVA_PESTER_VERBOSE=Detailed|Diagnostic|Normal
$verbosity = $env:AUTODERIVA_PESTER_VERBOSE
if ([string]::IsNullOrWhiteSpace($verbosity)) {
    $verbosity = "Normal"
}
$config.Output.Verbosity = $verbosity

$config.Run.PassThru = $true
$result = Invoke-Pester -Configuration $config
if ($null -eq $result -or $result.Result -ne 'Passed' -or $result.TotalCount -lt 1 -or $result.FailedCount -ne 0) {
    throw 'Pester did not complete successfully with at least one test.'
}
