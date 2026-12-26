# TJ20Plus shared installer helpers. ASCII-only for Windows PowerShell 5.1 safety.
# Author: HunNingTuu | Licensed under the MIT License (see LICENSE).

function Resolve-TJ20Paths {
    param([string]$Requested)

    $candidates = New-Object System.Collections.Generic.List[string]
    $seen = New-Object System.Collections.Generic.HashSet[string]([StringComparer]::OrdinalIgnoreCase)

    function Add-Candidate([string]$p) {
        if ([string]::IsNullOrWhiteSpace($p)) { return }
        $p = $p.Trim().Trim('"')
        try { $p = [IO.Path]::GetFullPath($p) } catch { return }
        if ($seen.Add($p)) { [void]$candidates.Add($p) }
    }

    if ($Requested) { Add-Candidate $Requested }

    # Running game instance (most reliable when the game is already open).
    try {
        Get-Process -Name 'TrashJet-Win64-Shipping' -ErrorAction SilentlyContinue | ForEach-Object {
            try {
                if ($_.Path) {
                    $w = Split-Path -Parent $_.Path
                    $p = Split-Path -Parent $w
                    $p = Split-Path -Parent $p
                    $p = Split-Path -Parent $p
                    Add-Candidate $p
                }
            } catch { }
        }
    } catch { }

    # Steam installed for the current user + every Steam library.
    $steam = $null
    try { $steam = (Get-ItemProperty -Path 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath } catch { }
    if ($steam) {
        Add-Candidate $steam
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            try {
                $txt = [IO.File]::ReadAllText($vdf)
                foreach ($m in [regex]::Matches($txt, '"path"\s+"([^"]+)"')) {
                    Add-Candidate $m.Groups[1].Value.Replace('\\', '\')
                }
            } catch { }
        }
    }

    # Common locations on all fixed drives.
    try {
        foreach ($drv in [IO.DriveInfo]::GetDrives()) {
            if ($drv.DriveType -ne 'Fixed' -or -not $drv.IsReady) { continue }
            Add-Candidate (Join-Path $drv.RootDirectory.FullName 'steam\steamapps\common\ALL PASSENGERS BUCKLE UP Demo')
            Add-Candidate (Join-Path $drv.RootDirectory.FullName 'SteamLibrary\steamapps\common\ALL PASSENGERS BUCKLE UP Demo')
            Add-Candidate (Join-Path $drv.RootDirectory.FullName 'Program Files (x86)\Steam\steamapps\common\ALL PASSENGERS BUCKLE UP Demo')
        }
    } catch { }

    $leaf = 'TrashJet\Binaries\Win64\TrashJet-Win64-Shipping.exe'
    foreach ($cand in $candidates) {
        try {
            # Caller may pass the game root (contains TrashJet) or the Win64 folder.
            if (Test-Path -LiteralPath (Join-Path $cand $leaf)) {
                return [pscustomobject]@{ Root = $cand; Win64 = (Join-Path $cand 'TrashJet\Binaries\Win64') }
            }
            if (Test-Path -LiteralPath (Join-Path $cand 'TrashJet-Win64-Shipping.exe')) {
                $root = Split-Path -Parent $cand
                $root = Split-Path -Parent $root
                $root = Split-Path -Parent $root
                return [pscustomobject]@{ Root = $root; Win64 = $cand }
            }
        } catch { }
    }
    return $null
}

function Confirm-TJ20Game {
    param([string]$GameDir, [string]$PromptTitle)
    $paths = Resolve-TJ20Paths -Requested $GameDir
    while (-not $paths) {
        Write-Host ""
        Write-Host "Could not find the game automatically." -ForegroundColor Yellow
        $answer = Read-Host "Paste the ALL PASSENGERS BUCKLE UP Demo folder (or its Win64 folder), then press Enter"
        if ([string]::IsNullOrWhiteSpace($answer)) { break }
        $paths = Resolve-TJ20Paths -Requested $answer
    }
    return $paths
}
