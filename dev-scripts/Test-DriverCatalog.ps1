# Tests the catalog generators using disposable INF and payload files only.
$ErrorActionPreference = 'Stop'
$root = Join-Path ([System.IO.Path]::GetTempPath()) ('AutoDeriva-catalog-' + [guid]::NewGuid())
$source = Join-Path $PSScriptRoot '../scripts'
$scripts = Join-Path $root 'scripts'
$exports = Join-Path $root 'exports'
$model = Join-Path $root 'drivers/fixture-model/audio'
$data = Join-Path $model 'data'
try {
    foreach ($directory in @($scripts, $exports, $data)) {
        $null = [System.IO.Directory]::CreateDirectory($directory)
    }
    foreach ($name in @('Get-DriverInventory.ps1', 'Get-DriverFileManifest.ps1')) {
        Copy-Item -LiteralPath (Join-Path $source $name) -Destination $scripts
    }
    $content = @'
[Version]
Class=MEDIA
Provider=Fixture
DriverVer=01/01/2025,1.2.3.4
[Models.NTamd64]
%media% = Install, MEDIA\REALTEKEFFECTS
%root% = Install, ROOT\ACPI_HAL
%bt% = Install, BTHENUM\{00001101-0000-1000-8000-00805F9B34FB}_LOCALMFG&0000
'@
    [System.IO.File]::WriteAllText((Join-Path $model 'Audio[1].INF'), $content, [System.Text.Encoding]::Unicode)
    $payload = Join-Path $data 'payload.bin'
    [System.IO.File]::WriteAllBytes($payload, [byte[]]@(1, 2, 3))
    [System.IO.File]::WriteAllText((Join-Path $model 'installer.LoG'), 'ignored')
    & (Join-Path $scripts 'Get-DriverInventory.ps1')
    $rows = @(Import-Csv -LiteralPath (Join-Path $exports 'driver_inventory.csv'))
    $ids = @($rows[0].HardwareIDs -split ';')
    if ($rows.Count -ne 1 -or $rows[0].ModelName -ne 'fixture-model' -or
        $rows[0].FileName -cne 'Audio[1].INF' -or $rows[0].Version -ne '1.2.3.4' -or
        $ids.Count -ne 3 -or 'MEDIA\REALTEKEFFECTS' -notin $ids -or
        'ROOT\ACPI_HAL' -notin $ids -or
        'BTHENUM\{00001101-0000-1000-8000-00805F9B34FB}_LOCALMFG&0000' -notin $ids) {
        throw 'Catalog inventory did not preserve the exact fixture metadata and hardware IDs.'
    }

    & (Join-Path $scripts 'Get-DriverFileManifest.ps1')
    $manifestPath = Join-Path $exports 'driver_file_manifest.csv'
    $rows = @(Import-Csv -LiteralPath $manifestPath)
    $entry = @($rows | Where-Object RelativePath -eq 'drivers/fixture-model/audio/data/payload.bin')
    $digest = (Get-FileHash -LiteralPath $payload -Algorithm SHA256).Hash
    if ($rows.Count -ne 2 -or $entry.Count -ne 1 -or
        $entry[0].AssociatedInf -cne 'drivers/fixture-model/audio/Audio[1].INF' -or
        $entry[0].Sha256 -ne $digest) {
        throw 'Catalog manifest lost the exact INF association or included installer logs.'
    }

    $before = [System.IO.File]::ReadAllText($manifestPath)
    $failed = & {
        function Invoke-SyntheticHashFailure { throw 'Synthetic hash error' }
        Set-Alias -Name Get-FileHash -Value Invoke-SyntheticHashFailure -Scope Local
        try {
            & (Join-Path $scripts 'Get-DriverFileManifest.ps1') | Out-Null
            $false
        }
        catch {
            if ($_.Exception.Message -notlike '*Synthetic hash error*') { throw }
            $true
        }
    }
    if (-not $failed -or [System.IO.File]::ReadAllText($manifestPath) -cne $before) {
        throw 'A hash failure must leave the previous manifest intact.'
    }
    Write-Host "Catalog fixture passed ($($PSVersionTable.PSEdition))."
}
finally {
    Remove-Item -LiteralPath $root -Recurse -Force
}
