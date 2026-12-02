# Compile-check Autodoc against the installed game's scripts, in a scratch copy.
# Never writes to the game folder: it only reads final.redscripts and the
# Codeware / Mod Settings script sources from it.
#
# NOTE: on a compile error scc.exe shows a Windows error popup titled
# "Compilation error". That popup comes from this check, not from the game.
#
# Usage: pwsh tools/check.ps1 [-Dev] [-Extra <folder>]
#   -Dev    also compiles src/dev (dev-only scripts: logging, self-test, probe)
#   -Extra  also compiles another mod's .reds (e.g. a disabled persistence mod in
#           Vortex staging) to check our @if(ModuleExists(...)) branches
param([switch]$Dev, [string]$Extra)

$ErrorActionPreference = 'Stop'
$game = if ($env:CP2077_PATH) { $env:CP2077_PATH } else { 'H:\SteamLibrary\steamapps\common\Cyberpunk 2077' }
$repo = Split-Path -Parent $PSScriptRoot
$work = Join-Path $env:TEMP 'autodoc-scc'

if (Test-Path $work) { Remove-Item -Recurse -Force $work }
$scripts = Join-Path $work 'r6\scripts'
$cache = Join-Path $work 'r6\cache'
New-Item -ItemType Directory -Force $scripts, $cache | Out-Null

Copy-Item (Join-Path $game 'r6\cache\final.redscripts') $cache

# Runtime dependencies' script sources (kept in their own folders).
$deps = @{
    'Codeware'    = Join-Path $game 'red4ext\plugins\Codeware\Scripts'
    'ModSettings' = Join-Path $game 'red4ext\plugins\mod_settings'
    'TweakXL'     = Join-Path $game 'red4ext\plugins\TweakXL\Scripts'
}
foreach ($name in $deps.Keys) {
    $dest = Join-Path $scripts "_deps\$name"
    New-Item -ItemType Directory -Force $dest | Out-Null
    Get-ChildItem $deps[$name] -Filter *.reds -Recurse | Copy-Item -Destination $dest
}

if ($Extra) {
    $dest = Join-Path $scripts '_deps\Extra'
    New-Item -ItemType Directory -Force $dest | Out-Null
    Get-ChildItem $Extra -Filter *.reds -Recurse | Copy-Item -Destination $dest
}

Copy-Item -Recurse (Join-Path $repo 'src\r6\scripts\*') $scripts
if ($Dev) {
    $devSrc = Join-Path $repo 'src\dev\r6\scripts'
    if (Test-Path $devSrc) { Copy-Item -Recurse "$devSrc\*" $scripts }
}

$scc = Join-Path $game 'engine\tools\scc.exe'
$out = & $scc -compile $scripts -customCacheDir $cache -outputCacheFile (Join-Path $cache 'out.redscripts') 2>&1
$code = $LASTEXITCODE

$log = Get-ChildItem $work -Filter *.log -Recurse -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1
$text = if ($log) { Get-Content $log.FullName } else { $out }
$text | Select-Object -Last 25 | ForEach-Object { Write-Host $_ }

$failed = ($code -ne 0) -or ($text | Select-String -SimpleMatch '[ERROR' -Quiet) -or -not ($text | Select-String -SimpleMatch 'Compilation complete' -Quiet)
if ($failed) { Write-Host 'CHECK FAILED'; exit 1 }
exit 0
