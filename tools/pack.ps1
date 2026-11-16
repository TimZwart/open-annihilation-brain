# Packs timwaagh-simple-attacker/ into dist/<id>-<version>.oabrain, then checks
# the packed file against the game. Packing checks the manifest and the file
# layout and compiles (but does not run) the Lua.
#
# It packs a copy with debug chat off (`local debugChat = false`), so the
# published brain only prints to its log. The folder itself is not changed.
param([string]$GameDir)

. (Join-Path $PSScriptRoot "common.ps1")
if (-not $GameDir) { $GameDir = $DefaultGameDir }
Assert-BrainSupport

$manifest = Get-BrainManifest
$dist = Join-Path $PSScriptRoot "..\dist"
$stage = Join-Path $dist "stage\$($manifest.Id)"
$out = Join-Path $dist "$($manifest.Id)-$($manifest.Version).oabrain"

# The stage folder is named by the id, as a checked brain folder must be.
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory -Force $stage | Out-Null
robocopy $BrainDir $stage /MIR /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { exit $LASTEXITCODE }

$entry = Join-Path $stage "brain.lua"
$lua = [IO.File]::ReadAllText($entry)
$switch = '(?m)^local debugChat = true\b'
if ($lua -notmatch $switch) {
    Write-Output "brain.lua has no line starting 'local debugChat = true'; not packing."
    exit 1
}
$lua = $lua -replace $switch, 'local debugChat = false'
[IO.File]::WriteAllText($entry, $lua, (New-Object Text.UTF8Encoding $false))

& $OaTool brain pack $stage --out $out --force
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& $OaTool brain check $out --game-dir $GameDir
exit $LASTEXITCODE
