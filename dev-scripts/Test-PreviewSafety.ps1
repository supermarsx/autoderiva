[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$entry = Join-Path (Join-Path $root 'scripts') 'Install-AutoDeriva.ps1'
if (-not (Test-Path -LiteralPath $entry -PathType Leaf)) { throw 'Installer script is missing.' }

# The test only runs inspection modes. Any attempted side effect fails the test.
$sideEffects = [System.Collections.Generic.List[string]]::new()
foreach ($command in @('Start-Process', 'Invoke-WebRequest', 'Invoke-RestMethod', 'Remove-Item', 'New-Item', 'Out-File', 'Set-Content', 'Add-Content', 'Get-CimInstance')) {
    $stub = {
        $sideEffects.Add($command)
        throw "Preview attempted a side effect ($command)."
    }.GetNewClosure()
    Set-Item -Path "Function:script:$command" -Value $stub
}

$preview = & $entry -DryRun -CleanLogs -EnableLogging -ConfigUrl 'https://example.invalid/config.json'
if (($preview -join "`n") -notmatch 'No devices were scanned and no changes were made') {
    throw 'Offline preview did not return its expected report.'
}

$shown = & $entry -DryRun -ShowConfig -ConfigUrl 'https://example.invalid/config.json'
if (($shown -join "`n") -notmatch 'AUTODERIVA::CONFIG::') { throw 'Local configuration marker missing.' }

# Catch side-effect calls inside the installer even if it caught the synthetic exception.
if ($sideEffects.Count -ne 0) { throw "Preview attempted: $($sideEffects -join ', ')" }
Write-Output 'Preview checks passed: no elevation, downloads, writes, or device scan.'
