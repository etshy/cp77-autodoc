# Build Vortex-installable zips into dist/.
#   dist/Autodoc-dev-<stamp>.zip  release files + dev-only scripts (unique name so Vortex
#                                 never keeps an older copy; older dev zips are removed)
#   dist/Autodoc-<Version>.zip  release files only
# Zip root mirrors the game folder (r6\scripts\Autodoc\..., r6\tweaks\Autodoc\...),
# so Vortex "Install From File" places everything correctly.
#
# Usage: pwsh tools/build.ps1 -Version 0.1.0
param([Parameter(Mandatory)][string]$Version)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $repo 'dist'
New-Item -ItemType Directory -Force $dist | Out-Null

function New-AutodocZip([string]$zipName, [bool]$withDev) {
    $checkArgs = @{}
    if ($withDev) { $checkArgs.Dev = $true }
    & (Join-Path $PSScriptRoot 'check.ps1') @checkArgs
    if ($LASTEXITCODE -ne 0) { throw "Compile check failed; $zipName not built." }

    $stage = Join-Path $env:TEMP "autodoc-stage-$([guid]::NewGuid().ToString('N'))"
    New-Item -ItemType Directory -Force $stage | Out-Null
    try {
        Copy-Item -Recurse (Join-Path $repo 'src\r6') $stage
        if ($withDev) {
            $devR6 = Join-Path $repo 'src\dev\r6'
            if (Test-Path $devR6) { Copy-Item -Recurse "$devR6\*" (Join-Path $stage 'r6') -Force }
        }
        $zip = Join-Path $dist $zipName
        if (Test-Path $zip) { Remove-Item -Force $zip }
        Compress-Archive -Path (Join-Path $stage 'r6') -DestinationPath $zip
        Write-Host "Built $zip"
    } finally {
        Remove-Item -Recurse -Force $stage
    }
}

Get-ChildItem $dist -Filter 'Autodoc-dev*.zip' | Remove-Item -Force
New-AutodocZip "Autodoc-dev-$(Get-Date -Format 'MMdd-HHmm').zip" $true
New-AutodocZip "Autodoc-$Version.zip" $false

# Guard: the release zip must never contain dev-only scripts.
Add-Type -AssemblyName System.IO.Compression.FileSystem
$entries = [IO.Compression.ZipFile]::OpenRead((Join-Path $dist "Autodoc-$Version.zip"))
try {
    if ($entries.Entries.FullName -match 'Autodoc\.Dev') { throw 'Release zip contains Autodoc.Dev files.' }
} finally { $entries.Dispose() }
