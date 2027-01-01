# Part of TJ20Plus - ALL PASSENGERS BUCKLE UP 20-player mod.
# Author: HunNingTuu | Licensed under the MIT License (see LICENSE).
[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$GameDir,
    [switch]$NoPause
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
. (Join-Path $root 'tools\common.ps1')

try {
    $paths = Confirm-TJ20Game -GameDir $GameDir
    if (-not $paths) { throw 'Game folder was not selected or is invalid.' }
    $gameRoot = $paths.Root
    $win64 = $paths.Win64
    $srcMod = Join-Path $root 'mod\TJ20Plus'
    $srcMain = Join-Path $srcMod 'Scripts\main.lua'
    if (-not (Test-Path -LiteralPath $srcMain)) { throw "The package is incomplete: $srcMain is missing. Extract the whole ZIP first." }

    Write-Host "Game folder: $gameRoot"
    $exe = Join-Path $win64 'TrashJet-Win64-Shipping.exe'
    $hash = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash
    $supported = @(
        '36F6CCD0096D16670A583C209E329642FBBAC1774858D26D51EEB43B1FAD5C0E',
        '02EFD8BA20A441A63B78250D552BBC270397A8C71C5A9C895247319E8D5F0406'
    )
    if ($supported -notcontains $hash) {
        Write-Warning "This executable is not a build tested for TJ20Plus v4.2.0 (v1.0.0-69052845 or v1.0.0-27472029). Installation can continue, but Apply will refuse to patch unknown memory signatures; automatic retry is bounded and will not freeze the game."
        Write-Host "Detected SHA-256: $hash"
    }

    if (Get-Process -Name 'TrashJet-Win64-Shipping' -ErrorAction SilentlyContinue) {
        Write-Host "Game is running. TJ20Plus will be updated on disk; restart the game before using the new files." -ForegroundColor Yellow
    }

    # 1. Install the bundled official UE4SS loader only if a complete loader is absent.
    $ue4ssDir = Join-Path $win64 'ue4ss'
    $hasUe4ss = (Test-Path -LiteralPath (Join-Path $ue4ssDir 'UE4SS.dll')) -and (Test-Path -LiteralPath (Join-Path $win64 'dwmapi.dll'))
    if (-not $hasUe4ss) {
        $zip = Join-Path $root 'redist\UE4SS_v4.0.0.zip'
        if (-not (Test-Path -LiteralPath $zip)) { throw "UE4SS is not installed and the bundled archive is missing: $zip" }
        Write-Host "Installing bundled RE-UE4SS v4.0.0 into the game folder..."
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($zip, $win64)
        [IO.File]::WriteAllText((Join-Path $win64 '.tj20plus-ue4ss-auto'), "UE4SS v4.0.0 installed by TJ20Plus`r`n", [Text.Encoding]::ASCII)
        Write-Host "UE4SS installed."
    } else {
        Write-Host "Existing UE4SS detected; leaving it untouched."
    }

    # 2. Copy mod, preserving an existing user config on upgrades.
    $modsDir = Join-Path $ue4ssDir 'Mods'
    if (-not (Test-Path -LiteralPath $modsDir)) { throw "UE4SS Mods folder is missing: $modsDir" }
    $destMod = Join-Path $modsDir 'TJ20Plus'
    $oldConfig = $null
    if (Test-Path -LiteralPath (Join-Path $destMod 'config.txt')) {
        $oldConfig = [IO.File]::ReadAllText((Join-Path $destMod 'config.txt'))
    }
    if (Test-Path -LiteralPath $destMod) { Remove-Item -LiteralPath $destMod -Recurse -Force }
    Copy-Item -LiteralPath $srcMod -Destination $destMod -Recurse -Force
    if ($null -ne $oldConfig) {
        # Config files are UTF-8 (the v2 format supports ASCII keys and may be
        # edited in Notepad by players). Preserve the bytes as UTF-8 without BOM.
        [IO.File]::WriteAllText((Join-Path $destMod 'config.txt'), $oldConfig, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "Preserved existing config.txt."
    } else {
        Write-Host "Default max players: 20 (config.txt)."
    }
    $enabled = Join-Path $destMod 'enabled.txt'
    if (-not (Test-Path -LiteralPath $enabled)) { New-Item -ItemType File -Path $enabled -Force | Out-Null }

    # 3. Enable TJ20Plus in UE4SS mods.txt at the top. Keep all other lines.
    $modsTxt = Join-Path $modsDir 'mods.txt'
    $text = ''
    if (Test-Path -LiteralPath $modsTxt) { $text = [IO.File]::ReadAllText($modsTxt) }
    $lines = $text -split "`r?`n" | Where-Object { $_ -notmatch '^\s*TJ20Plus\s*:' -and $_ -ne '' }
    $newLines = @('TJ20Plus : 1') + @($lines)
    [IO.File]::WriteAllLines($modsTxt, [string[]]$newLines, [Text.Encoding]::ASCII)

    Write-Host ""
    Write-Host "TJ20Plus installed successfully." -ForegroundColor Green
    Write-Host "  Mod:    $destMod"
    Write-Host "  Config: $(Join-Path $destMod 'config.txt')"
    Write-Host "Start the game through Steam, then press the panel shortcut (F3 by default)."
    Write-Host "If the game was already running, completely exit it and start it again."
    exit 0
}
catch {
    Write-Host ""
    Write-Host ("Installation failed: " + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
