# Checks the brain, then starts the Brain Lab match lab.yaml describes: every
# seat a computer player, watched. -Headless plays it without a window for
# -Ticks ticks and prints the game's report instead.
param(
    [string]$Setup = (Join-Path $PSScriptRoot "..\lab.yaml"),
    # Overrides the "# mod:" line in the setup file: a folder name under Mods,
    # "base" for the base game, or "game" for whichever mod the game has chosen.
    [string]$Mod,
    [switch]$Headless,
    [int]$Ticks = 18000,
    [string]$GameDir
)

. (Join-Path $PSScriptRoot "common.ps1")

if (-not (Test-Path $Setup)) { Write-Output "No Brain Lab setup at $Setup"; exit 1 }
$Setup = (Resolve-Path $Setup).Path

& (Join-Path $PSScriptRoot "check.ps1") -GameDir $GameDir
if ($LASTEXITCODE -ne 0) { Write-Output "Check failed; not starting the game."; exit $LASTEXITCODE }

if (-not $Mod) {
    $line = [regex]::Match((Get-Content $Setup -Raw), '(?m)^#\s*mod:\s*(\S+)')
    if ($line.Success) { $Mod = $line.Groups[1].Value }
}

$Game = Join-Path (Split-Path $OaTool) "open-annihilation.exe"
$arguments = @("--skip-intro")
if ($Mod -eq "base") {
    $arguments += "--base-game"
} elseif ($Mod -and $Mod -ne "game") {
    $modDir = Join-Path $DataDir "Mods\$Mod"
    if (-not (Test-Path $modDir)) { Write-Output "No mod folder at $modDir"; exit 1 }
    $arguments += @("--mod-dir", "`"$modDir`"")
}

if ($Headless) {
    # Without a window the game cannot ask where Total Annihilation is, and it
    # does not use the folder from its preferences, so pass that one along.
    if (-not $GameDir) {
        $preferences = Join-Path $env:LOCALAPPDATA "CorePrime\Open Annihilation\preferences.conf"
        if (Test-Path $preferences) {
            $line = [regex]::Match((Get-Content $preferences -Raw), '(?m)^"open-annihilation\.game-directory"\s+"(.*)"\s*$')
            if ($line.Success) { $GameDir = $line.Groups[1].Value -replace '\\\\', '\' }
        }
    }
    if (-not $GameDir) { $GameDir = $DefaultGameDir }
    $arguments += @("--game-dir", "`"$GameDir`"", "--mute","--headless-check", "--match-ticks", "$Ticks", "--brain-lab", "`"$Setup`"")
    Write-Output "Running $Game $($arguments -join ' ')"
    $process = Start-Process -FilePath $Game -ArgumentList $arguments -NoNewWindow -Wait -PassThru
    exit $process.ExitCode
}

$arguments += @("--brain-lab", "`"$Setup`"")
Start-Process -FilePath $Game -ArgumentList $arguments
Write-Output "Started $Game $($arguments -join ' ')"
exit 0
