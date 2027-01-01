# Build Nexus Mods-ready archives for TJ20Plus v4.2.0.
# Author: HunNingTuu | Licensed under the MIT License (see LICENSE).
# ASCII-only for Windows PowerShell 5.1 safety; works under non-ASCII paths.
#
# Output (dist\nexus\):
#   TJ20Plus-v4.2.0-NexusFull-UE4SS.zip   main file, includes extracted RE-UE4SS v4.0.0
#   TJ20Plus-v4.2.0-NexusClean.zip        optional file, mod only (requires UE4SS v4.0.0)
#   TJ20Plus-v4.2.0-Nexus-Source.zip      source/doc kit for GitHub Release and quarantine review
#   *.sha256 sidecars and SHA256SUMS.txt
#
# Nexus Mods rules honoured here:
#   - plain ZIP, no password, no nested archives, no self-extracting EXE
#   - archive root mirrors the game root (merge "TrashJet" into the game folder)
#   - "/" entry separators (standard ZIP, previewable by the Nexus scanner)
#   - no installer .bat/.ps1 in the downloadable mod files ("NexusClean" style)
#   - licence, credits, AI disclosure and README_INSTALL.txt at the archive root
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = Split-Path -Parent $PSScriptRoot
$version = '4.2.0'
$releaseStamp = [datetime]'2027-01-01T15:59:00'
$prefix = "TJ20Plus-v$version"
$dist = Join-Path $root 'dist\nexus'
$stageRoot = Join-Path $dist '_stage'
if (-not (Test-Path -LiteralPath $dist)) { New-Item -ItemType Directory -Path $dist -Force | Out-Null }

function Reset-Dir([string]$path) {
    if (Test-Path -LiteralPath $path) {
        Get-ChildItem -LiteralPath $path -Recurse -Force -File -ErrorAction SilentlyContinue | ForEach-Object { $_.Attributes = 'Normal' }
        [IO.Directory]::Delete($path, $true)
    }
    New-Item -ItemType Directory -Path $path -Force | Out-Null
}

function Write-BomText([string]$src, [string]$dst) {
    $text = [IO.File]::ReadAllText($src, [Text.Encoding]::UTF8)
    [IO.File]::WriteAllText($dst, $text, (New-Object System.Text.UTF8Encoding($true)))
}

function New-NexusZip([string]$stage, [string]$zip) {
    # Standard-compliant ZIP: explicit "/" separators, deflate, no encryption.
    if (Test-Path -LiteralPath $zip) { [IO.File]::Delete($zip) }
    $base = (Resolve-Path -LiteralPath $stage).Path.TrimEnd('\', '/')
    $fs = [IO.File]::Open($zip, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
    try {
        $arch = [System.IO.Compression.ZipArchive]::new($fs, [System.IO.Compression.ZipArchiveMode]::Create, $false)
        try {
            $files = @(Get-ChildItem -LiteralPath $stage -Recurse -File | Sort-Object FullName)
            foreach ($f in $files) {
                $rel = $f.FullName.Substring($base.Length + 1).Replace('\', '/')
                $entry = $arch.CreateEntry($rel, [System.IO.Compression.CompressionLevel]::Optimal)
                # Deterministic timestamps: rebuilding identical sources yields identical bytes.
                $entry.LastWriteTime = $f.LastWriteTime
                $out = $entry.Open()
                try {
                    $in = [IO.File]::OpenRead($f.FullName)
                    try { $in.CopyTo($out) } finally { $in.Dispose() }
                } finally { $out.Dispose() }
            }
        } finally { $arch.Dispose() }
    } finally { $fs.Dispose() }
    $info = Get-Item -LiteralPath $zip
    $hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
    [IO.File]::WriteAllText(($zip + '.sha256'), ("{0}  {1}" -f $hash, (Split-Path -Leaf $zip)), (New-Object System.Text.UTF8Encoding($false)))
    Write-Host ("  {0} ({1:N0} bytes)" -f (Split-Path -Leaf $zip), $info.Length)
    Write-Host ("  SHA-256: {0}" -f $hash)
    return $hash
}

function Set-ModsTxt([string]$modsDir) {
    # UE4SS v4.0.0 defaults plus TJ20Plus at the top. Users with other mods
    # are told in README_INSTALL.txt to back up and merge instead of overwrite.
    $lines = @(
        'TJ20Plus : 1',
        'CheatManagerEnablerMod : 1',
        'ConsoleCommandsMod : 1',
        'ConsoleEnablerMod : 1',
        'SplitScreenMod : 0',
        'LineTraceMod : 0',
        'BPML_GenericFunctions : 1',
        'BPModLoaderMod : 1',
        '; Built-in keybinds, do not move up!',
        'Keybinds : 1'
    )
    [IO.File]::WriteAllLines((Join-Path $modsDir 'mods.txt'), [string[]]$lines, [Text.Encoding]::ASCII)
}

function Add-RootDocs([string]$stage) {
    Write-BomText (Join-Path $root 'nexus\README_INSTALL.txt') (Join-Path $stage 'README_INSTALL.txt')
    Write-BomText (Join-Path $root 'nexus\CREDITS.txt') (Join-Path $stage 'CREDITS.txt')
    Copy-Item -LiteralPath (Join-Path $root 'LICENSE') -Destination (Join-Path $stage 'LICENSE.txt') -Force
}

function Add-ModPayload([string]$modsDir) {
    if (-not (Test-Path -LiteralPath $modsDir)) { New-Item -ItemType Directory -Path $modsDir -Force | Out-Null }
    $dest = Join-Path $modsDir 'TJ20Plus'
    Copy-Item -LiteralPath (Join-Path $root 'mod\TJ20Plus') -Destination $dest -Recurse -Force
    [IO.File]::WriteAllBytes((Join-Path $dest 'enabled.txt'), @())
    Set-ModsTxt $modsDir
}

function Set-StageTimestamps([string]$stage, [datetime]$stamp) {
    # Fixed DOS-safe timestamp for every entry -> byte-identical rebuilds.
    Get-ChildItem -LiteralPath $stage -Recurse -Force | ForEach-Object { $_.LastWriteTime = $stamp }
}

function Remove-StrayFiles([string]$stage) {
    # No logs, temp files or dev hooks in published artefacts.
    Get-ChildItem -LiteralPath $stage -Recurse -File | Where-Object {
        $_.Name -match '\.(log|tmp)$' -or $_.Name -eq 'dev_command.txt'
    } | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force }
}

function Test-Stage([string]$stage, [string]$label) {
    $required = @(
        'README_INSTALL.txt', 'LICENSE.txt', 'CREDITS.txt',
        'TrashJet\Binaries\Win64\ue4ss\Mods\mods.txt',
        'TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\enabled.txt',
        'TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\config.txt',
        'TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\Scripts\main.lua',
        'TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\Scripts\SaveManager.lua',
        'TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\Scripts\lib\AppleUI.lua',
        'TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\Scripts\lib\ModMenu\LICENSE',
        'TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\Scripts\bin\TJ20Helper.exe'
    )
    foreach ($r in $required) {
        if (-not (Test-Path -LiteralPath (Join-Path $stage $r))) { throw "$label missing: $r" }
    }
    # Nexus rejects nested archives; no installer scripts in the mod files.
    $bad = @(Get-ChildItem -LiteralPath $stage -Recurse -File | Where-Object {
        ($_.Extension -in @('.zip', '.7z', '.rar', '.bat', '.ps1', '.exe') -and
        $_.Name -ne 'TJ20Helper.exe') -or
        $_.Extension -in @('.log', '.tmp') -or $_.Name -eq 'dev_command.txt'
    })
    if ($bad.Count -gt 0) { throw "$label contains a forbidden file: $($bad.FullName -join ', ')" }
    Write-Host ("  {0}: structure OK, no nested archives, installers or stray logs" -f $label)
}

# --------------------------------------------------------------------------
Write-Host 'Staging Nexus Mods packages...'
Reset-Dir $stageRoot

# 1. Full package (main file): extracted UE4SS v4.0.0 + the mod.
$full = Join-Path $stageRoot 'Full'
Reset-Dir $full
$win64 = Join-Path $full 'TrashJet\Binaries\Win64'
New-Item -ItemType Directory -Path $win64 -Force | Out-Null
[IO.Compression.ZipFile]::ExtractToDirectory((Join-Path $root 'redist\UE4SS_v4.0.0.zip'), $win64)
Add-ModPayload (Join-Path $win64 'ue4ss\Mods')
Add-RootDocs $full
Remove-StrayFiles $full
Set-StageTimestamps $full $releaseStamp
Test-Stage $full 'NexusFull-UE4SS'

# 2. Clean package (optional file): mod only, for existing UE4SS users.
$clean = Join-Path $stageRoot 'Clean'
Reset-Dir $clean
Add-ModPayload (Join-Path $clean 'TrashJet\Binaries\Win64\ue4ss\Mods')
Add-RootDocs $clean
Remove-StrayFiles $clean
Set-StageTimestamps $clean $releaseStamp
Test-Stage $clean 'NexusClean'

# 3. Source / open-source kit: no binaries, no archives, no game assets.
$source = Join-Path $stageRoot 'Source'
Reset-Dir $source
$srcTop = Join-Path $source ($prefix + '-Nexus-Source')
New-Item -ItemType Directory -Path $srcTop -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $root 'LICENSE') -Destination (Join-Path $srcTop 'LICENSE.txt') -Force
Copy-Item -LiteralPath (Join-Path $root 'NOTICE.md') -Destination (Join-Path $srcTop 'NOTICE.md') -Force
Write-BomText (Join-Path $root 'nexus\README_INSTALL.txt') (Join-Path $srcTop 'README_INSTALL.txt')
Write-BomText (Join-Path $root 'nexus\CREDITS.txt') (Join-Path $srcTop 'CREDITS.txt')
Copy-Item -LiteralPath (Join-Path $root 'nexus\README.md') -Destination (Join-Path $srcTop 'README.md') -Force
Copy-Item -LiteralPath (Join-Path $root 'helper_src') -Destination (Join-Path $srcTop 'helper_src') -Recurse -Force
Copy-Item -LiteralPath (Join-Path $root 'tools') -Destination (Join-Path $srcTop 'tools') -Recurse -Force
$srcMod = Join-Path $srcTop 'mod\TJ20Plus'
New-Item -ItemType Directory -Path $srcMod -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $root 'mod\TJ20Plus\Scripts') -Destination (Join-Path $srcMod 'Scripts') -Recurse -Force
Remove-Item -LiteralPath (Join-Path $srcMod 'Scripts\bin\TJ20Helper.exe') -Force
Copy-Item -LiteralPath (Join-Path $root 'mod\TJ20Plus\config.txt') -Destination (Join-Path $srcMod 'config.txt') -Force
$srcDocs = Join-Path $srcTop 'docs'
New-Item -ItemType Directory -Path $srcDocs -Force | Out-Null
foreach ($d in @('NEXUSMODS.md', 'SOURCE_AND_BUILD.md', 'NEXUSMODS_PAGE.bbcode', 'ModMenu-LOCAL-CHANGES.md', 'TEST_REPORT.md')) {
    Copy-Item -LiteralPath (Join-Path $root ('docs\' + $d)) -Destination (Join-Path $srcDocs $d) -Force
}
$srcNexus = Join-Path $srcTop 'nexus'
New-Item -ItemType Directory -Path $srcNexus -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $root 'nexus\README_INSTALL.txt') -Destination (Join-Path $srcNexus 'README_INSTALL.txt') -Force
Copy-Item -LiteralPath (Join-Path $root 'nexus\CREDITS.txt') -Destination (Join-Path $srcNexus 'CREDITS.txt') -Force
Remove-StrayFiles $srcTop
Set-StageTimestamps $srcTop $releaseStamp
$bad = @(Get-ChildItem -LiteralPath $srcTop -Recurse -File | Where-Object {
    $_.Extension -in @('.zip', '.7z', '.rar', '.exe', '.dll', '.log', '.tmp')
})
if ($bad.Count -gt 0) { throw "Source kit contains a binary or stray file: $($bad.FullName -join ', ')" }
Write-Host '  Nexus-Source: no binaries, nested archives or stray logs'

# --------------------------------------------------------------------------
Write-Host 'Creating archives...'
$hashes = @()
$hashes += New-NexusZip $full (Join-Path $dist ($prefix + '-NexusFull-UE4SS.zip'))
$hashes += New-NexusZip $clean (Join-Path $dist ($prefix + '-NexusClean.zip'))
$hashes += New-NexusZip $source (Join-Path $dist ($prefix + '-Nexus-Source.zip'))

$sumLines = @()
foreach ($name in @(($prefix + '-NexusFull-UE4SS.zip'), ($prefix + '-NexusClean.zip'), ($prefix + '-Nexus-Source.zip'))) {
    $h = (Get-FileHash -LiteralPath (Join-Path $dist $name) -Algorithm SHA256).Hash.ToLowerInvariant()
    $sumLines += ("{0}  {1}" -f $h, $name)
}
[IO.File]::WriteAllLines((Join-Path $dist 'SHA256SUMS.txt'), [string[]]$sumLines, [Text.Encoding]::ASCII)
Write-Host ("Wrote {0}" -f (Join-Path $dist 'SHA256SUMS.txt'))
Write-Host 'Done. Staged folders kept in dist\nexus\_stage for inspection.'
