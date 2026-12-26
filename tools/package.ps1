# Create dist/TJ20Plus-v4.0.1.zip from the release files.
# Author: HunNingTuu | Licensed under the MIT License (see LICENSE).
# ASCII-only for Windows PowerShell 5.1 safety.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$version = '4.0.1'
$name = "TJ20Plus-v$version"
$dist = Join-Path $root 'dist'
$stage = Join-Path $dist $name
$zip = Join-Path $dist "$name.zip"

$required = @(
    'Install.bat', 'Install.ps1', 'Uninstall.bat', 'Uninstall.ps1',
    'README.md', 'README.zh-CN.md', 'LICENSE', 'NOTICE.md', 'CHANGELOG.md',
    'CONTRIBUTING.md', 'SECURITY.md', 'CODE_OF_CONDUCT.md',
    'docs\TEST_REPORT.md', 'docs\ARCHITECTURE.md', 'docs\SHARING.md',
    'docs\ModMenu-LOCAL-CHANGES.md',
    'docs\RELEASE_NOTES_v4.0.1.md',
    'redist\UE4SS_v4.0.0.zip',
    'mod\TJ20Plus\Scripts\lib\ModMenu\LICENSE',
    'mod\TJ20Plus\Scripts\lib\AppleUI.lua',
    'mod\TJ20Plus\Scripts\main.lua',
    'mod\TJ20Plus\Scripts\SaveManager.lua',
    'mod\TJ20Plus\Scripts\bin\TJ20Helper.exe',
    'mod\TJ20Plus\config.txt'
)
foreach ($r in $required) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $r))) { throw "Release file missing: $r" }
}

# Guard against dev/test artifacts or unreviewed scripts sneaking into the package.
$forbidden = @('dev_command.txt')
$found = Get-ChildItem -LiteralPath $root -Recurse -File -ErrorAction SilentlyContinue | Where-Object {
    $_.FullName -notlike (Join-Path $dist '*') -and $forbidden -contains $_.Name.ToLowerInvariant()
}
if ($found) { throw "Development artifact found in release tree: $($found.FullName -join ', ')" }
if (Select-String -LiteralPath (Join-Path $root 'mod\TJ20Plus\Scripts\main.lua') -Pattern 'dev_command|TEST HARNESS' -Quiet) {
    throw 'main.lua still contains development/test hooks.'
}
if (Select-String -LiteralPath (Join-Path $root 'mod\TJ20Plus\Scripts\SaveManager.lua') -Pattern 'dev_command|TEST HOOK' -Quiet) {
    throw 'SaveManager.lua still contains development/test hooks.'
}

Write-Host "Staging $name..."
if (-not (Test-Path -LiteralPath $dist)) { New-Item -ItemType Directory -Path $dist -Force | Out-Null }
if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
New-Item -ItemType Directory -Path $stage -Force | Out-Null

foreach ($f in @('Install.bat', 'Install.ps1', 'Uninstall.bat', 'Uninstall.ps1', 'README.md', 'README.zh-CN.md', 'LICENSE', 'NOTICE.md', 'CHANGELOG.md', 'CONTRIBUTING.md', 'SECURITY.md', 'CODE_OF_CONDUCT.md')) {
    Copy-Item -LiteralPath (Join-Path $root $f) -Destination (Join-Path $stage $f) -Force
}
foreach ($d in @('mod', 'helper_src', 'redist', 'docs', 'tools')) {
    Copy-Item -LiteralPath (Join-Path $root $d) -Destination (Join-Path $stage $d) -Recurse -Force
}

# Remove stale logs if a developer copied an installed mod back into the tree.
# Use Where-Object: Windows PowerShell's -Include with -LiteralPath + -Recurse
# can otherwise select far more than the requested names.
Get-ChildItem -LiteralPath $stage -Recurse -File | Where-Object {
    $_.Name -match '\.(log|tmp)$' -or $_.Name -eq 'dev_command.txt'
} | ForEach-Object {
    if ($_.FullName -notlike '*lib\ModMenu*') { Remove-Item -LiteralPath $_.FullName -Force }
}

if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip -Force }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory($stage, $zip, [IO.Compression.CompressionLevel]::Optimal, $true)
$info = Get-Item -LiteralPath $zip
Write-Host ("Created {0} ({1:N0} bytes, SHA-256 {2})" -f $zip, $info.Length, (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash)
Write-Host "Staged folder kept for inspection: $stage"
