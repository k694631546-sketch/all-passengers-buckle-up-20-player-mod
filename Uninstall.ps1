# Part of TJ20Plus - ALL PASSENGERS BUCKLE UP 20-player mod.
# Author: HunNingTuu | Licensed under the MIT License (see LICENSE).
[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$GameDir,
    [switch]$RemoveUE4SS
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
. (Join-Path $root 'tools\common.ps1')

try {
    $paths = Confirm-TJ20Game -GameDir $GameDir
    if (-not $paths) { throw 'Game folder was not selected or is invalid.' }
    $win64 = $paths.Win64
    $ue4ssDir = Join-Path $win64 'ue4ss'
    $modsDir = Join-Path $ue4ssDir 'Mods'

    if (Get-Process -Name 'TrashJet-Win64-Shipping' -ErrorAction SilentlyContinue) {
        Write-Host "Please completely exit the game before uninstalling TJ20Plus." -ForegroundColor Yellow
        exit 2
    }

    $destMod = Join-Path $modsDir 'TJ20Plus'
    if (Test-Path -LiteralPath $destMod) {
        # v4: keep the user's own mod save slots when uninstalling the mod.
        $savesDir = Join-Path $destMod 'Saves'
        $saveFiles = @()
        if (Test-Path -LiteralPath $savesDir) {
            $saveFiles = @(Get-ChildItem -LiteralPath $savesDir -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Length -gt 0 })
        }
        if ($saveFiles.Count -gt 0) {
            $backupRoot = Join-Path $modsDir 'TJ20Plus-Saves-backup'
            if (Test-Path -LiteralPath $backupRoot) {
                $backupDir = Join-Path $backupRoot ('saves-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
                $suffix = 2
                while (Test-Path -LiteralPath $backupDir) {
                    $backupDir = Join-Path $backupRoot ('saves-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + "-$suffix")
                    $suffix++
                }
            } else {
                $backupDir = $backupRoot
            }
            New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
            foreach ($sf in $saveFiles) {
                Copy-Item -LiteralPath $sf.FullName -Destination (Join-Path $backupDir $sf.Name) -Force
            }
            Write-Host "Backed up $($saveFiles.Count) TJ20Plus save file(s) to $backupDir"
        }
        Remove-Item -LiteralPath $destMod -Recurse -Force
        Write-Host "Removed TJ20Plus mod folder."
    } else {
        Write-Host "TJ20Plus mod folder was not present."
    }

    $modsTxt = Join-Path $modsDir 'mods.txt'
    if (Test-Path -LiteralPath $modsTxt) {
        $lines = [IO.File]::ReadAllLines($modsTxt) | Where-Object { $_ -notmatch '^\s*TJ20Plus\s*:' }
        [IO.File]::WriteAllLines($modsTxt, [string[]]@($lines), [Text.Encoding]::ASCII)
        Write-Host "Removed TJ20Plus from mods.txt."
    }

    if ($RemoveUE4SS) {
        Write-Host "Removing UE4SS and all UE4SS mods at your explicit request (-RemoveUE4SS)..."
        $autoMarker = Join-Path $win64 '.tj20plus-ue4ss-auto'
        if (Test-Path -LiteralPath $ue4ssDir) { Remove-Item -LiteralPath $ue4ssDir -Recurse -Force }
        $dwm = Join-Path $win64 'dwmapi.dll'
        if (Test-Path -LiteralPath $dwm) { Remove-Item -LiteralPath $dwm -Force }
        if (Test-Path -LiteralPath $autoMarker) { Remove-Item -LiteralPath $autoMarker -Force }
        Write-Host "Removed UE4SS."
    } else {
        Write-Host "UE4SS and any other UE4SS mods were left in place (use -RemoveUE4SS to remove them too)."
    }

    Write-Host ""
    Write-Host "TJ20Plus uninstalled. Restart the game to return to vanilla memory values." -ForegroundColor Green
    if ($RemoveUE4SS -and (Test-Path -LiteralPath $win64)) {
        Write-Host "Steam 'Verify integrity of game files' can download fresh original binaries if needed."
    }
    exit 0
}
catch {
    Write-Host ""
    Write-Host ("Uninstall failed: " + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
