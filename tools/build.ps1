# Build TJ20Helper.exe from helper_src/TJ20Helper.cs using the .NET Framework C# compiler.
# Author: HunNingTuu | Licensed under the MIT License (see LICENSE).
# ASCII-only. Works even when the repository is under a path containing non-ASCII characters.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$src = Join-Path $root 'helper_src\TJ20Helper.cs'
$outDir = Join-Path $root 'mod\TJ20Plus\Scripts\bin'
$out = Join-Path $outDir 'TJ20Helper.exe'

$cscCandidates = @(
    (Join-Path $env:SystemRoot 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'),
    (Join-Path $env:SystemRoot 'Microsoft.NET\Framework\v4.0.30319\csc.exe')
)
$csc = $cscCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $csc) { throw 'Could not find csc.exe from .NET Framework 4.x.' }
if (-not (Test-Path -LiteralPath $src)) { throw "Source file missing: $src" }
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

# csc can fail with CS1567 when generating the Win32 resource in a non-ASCII
# working directory. Stage in a short ASCII-only directory and compile there.
$stage = Join-Path $env:PUBLIC ('TJ20Plus-build-' + $PID)
if (-not $env:PUBLIC) { $stage = Join-Path $env:SystemRoot 'Temp\TJ20Plus-build' }
Write-Host "Staging source in $stage"
if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
New-Item -ItemType Directory -Path $stage -Force | Out-Null
Copy-Item -LiteralPath $src -Destination (Join-Path $stage 'TJ20Helper.cs') -Force

Push-Location $stage
try {
    & $csc /nologo /optimize+ /target:exe "/out:$out" (Join-Path $stage 'TJ20Helper.cs')
    if ($LASTEXITCODE -ne 0) { throw "csc.exe failed with exit code $LASTEXITCODE" }
} finally {
    Pop-Location
}
if (-not (Test-Path -LiteralPath $out)) { throw "Build failed: $out was not created." }
$info = Get-Item -LiteralPath $out
Write-Host ("Built {0} ({1} bytes, SHA-256 {2})" -f $out, $info.Length, (Get-FileHash -LiteralPath $out -Algorithm SHA256).Hash)
try { Remove-Item -LiteralPath $stage -Recurse -Force } catch { }
