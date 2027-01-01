# Create dist/TJ20Plus-v4.2.0.zip from the release files.
# Author: HunNingTuu | Licensed under the MIT License (see LICENSE).
# ASCII-only for Windows PowerShell 5.1 safety.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$version = '4.2.0'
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
    'docs\RELEASE_NOTES_v4.2.0.md',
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
if (Test-Path -LiteralPath $stage) {
    # Directory.Delete is deterministic here; Windows PowerShell 5.1 Remove-Item
    # on a populated staged tree occasionally stalls indefinitely.
    Get-ChildItem -LiteralPath $stage -Recurse -Force -File | ForEach-Object { $_.Attributes = 'Normal' }
    [IO.Directory]::Delete($stage, $true)
}
New-Item -ItemType Directory -Path $stage -Force | Out-Null

foreach ($f in @('Install.bat', 'Install.ps1', 'Uninstall.bat', 'Uninstall.ps1', 'README.md', 'README.zh-CN.md', 'LICENSE', 'NOTICE.md', 'CHANGELOG.md', 'CONTRIBUTING.md', 'SECURITY.md', 'CODE_OF_CONDUCT.md')) {
    Copy-Item -LiteralPath (Join-Path $root $f) -Destination (Join-Path $stage $f) -Force
}
foreach ($d in @('mod', 'helper_src', 'redist', 'docs', 'tests', 'tools')) {
    Copy-Item -LiteralPath (Join-Path $root $d) -Destination (Join-Path $stage $d) -Recurse -Force
}

Write-Host 'Copied release payloads.'
# Remove stale logs if a developer copied an installed mod back into the tree.
# Use Where-Object: Windows PowerShell's -Include with -LiteralPath + -Recurse
# can otherwise select far more than the requested names.
Get-ChildItem -LiteralPath $stage -Recurse -File | Where-Object {
    $_.Name -match '\.(log|tmp)$' -or $_.Name -eq 'dev_command.txt'
} | ForEach-Object {
    if ($_.FullName -notlike '*lib\ModMenu*') { Remove-Item -LiteralPath $_.FullName -Force }
}

# Write a small in-package checksum manifest for the critical runnable sources and bundled redist.
$sumLines = @()
foreach ($rel in @('mod\TJ20Plus\Scripts\main.lua', 'mod\TJ20Plus\Scripts\SaveManager.lua', 'mod\TJ20Plus\Scripts\lib\AppleUI.lua', 'mod\TJ20Plus\Scripts\bin\TJ20Helper.exe', 'helper_src\TJ20Helper.cs', 'redist\UE4SS_v4.0.0.zip')) {
    $h = (Get-FileHash -LiteralPath (Join-Path $stage $rel) -Algorithm SHA256).Hash.ToLowerInvariant()
    $sumLines += ("{0}  {1}" -f $h, ($rel -replace '\\', '/'))
}
Set-Content -LiteralPath (Join-Path $stage 'SHA256SUMS.txt') -Value $sumLines -Encoding Ascii
Write-Host 'Wrote SHA256SUMS.txt.'

Write-Host 'Checking existing archive...'
if (Test-Path -LiteralPath $zip) { [System.IO.File]::Delete($zip) }
Write-Host 'Removed old archive if present.'
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory($stage, $zip, [IO.Compression.CompressionLevel]::Optimal, $true)
Write-Host 'Zip creation call returned.'
$info = Get-Item -LiteralPath $zip
Write-Host ("Created {0} ({1:N0} bytes, SHA-256 {2})" -f $zip, $info.Length, (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash)
$zipHash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
Set-Content -LiteralPath ($zip + '.sha256') -Value ("{0}  {1}.zip" -f $zipHash, $name) -Encoding Ascii
Copy-Item -LiteralPath ($zip + '.sha256') -Destination (Join-Path $dist ($name + '.sha256')) -Force
Write-Host ("SHA-256 sidecar: {0}.zip.sha256 / {0}.sha256" -f $name)
Write-Host "Staged folder kept for inspection: $stage"
