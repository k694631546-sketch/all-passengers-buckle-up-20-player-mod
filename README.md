# ALL PASSENGERS BUCKLE UP — 20-Player & Late Join Mod (TJ20Plus)

**English** | [简体中文](README.zh-CN.md)

![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)
![Platform: Windows 10/11 x64](https://img.shields.io/badge/platform-Windows%2010%2F11%20x64-blue.svg)
![Game build: 1.0.0-27472029](https://img.shields.io/badge/game%20build-1.0.0--27472029-orange.svg)
![Latest release](https://img.shields.io/github/v/release/k694631546-sketch/all-passengers-buckle-up-20-player-mod)

**A free, open-source multiplayer mod for the Steam demo of _ALL PASSENGERS BUCKLE UP_.**  
Raise the room limit from the vanilla **6** players to **6–20** (default **20**) from an in-game panel, and let friends join **flights that are already in progress** when seats are available. No more “flight is full” at 6 people.

> **中文简介：**《ALL PASSENGERS BUCKLE UP Demo》开源多人模组。在游戏里按 **F3**，可把原本 6 人的房间上限调到 **6–20 人**（默认 20 人），并保留进行中航班的空位，让后来者可以**中途加入**。安装只需解压后双击 `Install.bat`，无需 Thunderstore。完整中文说明请看 **[README.zh-CN.md](README.zh-CN.md)**。

![TJ20Plus v3.2 Apple glass panel — Simplified Chinese at 77% size](docs/screenshots/panel-glass-v3.2-zh.jpg)

*Real in-game screenshot of the **v3.2 UI** (captured on v3.2.0; identical layout in v3.2.1) (light theme, interface size 77%): the top-right **Interface size** slider scales the frame and text together, and dragging the panel header moves the whole panel. Earlier v2 screenshots remain available as [panel-f3.jpg](docs/screenshots/panel-f3.jpg) (Chinese) and [panel-f3-en.jpg](docs/screenshots/panel-f3-en.jpg) (English).*

## Quick start

1. Download the latest **`TJ20Plus-v3.2.1.zip`** from the [Releases](../../releases/latest) page.
2. Fully exit _ALL PASSENGERS BUCKLE UP_.
3. Extract the ZIP to a normal folder outside the game directory (for example, Desktop).
4. Double-click **`Install.bat`**.
5. Launch the game through Steam and press **F3**.

That is all. The release ZIP is self-contained: it bundles **RE-UE4SS v4.0.0**, the mod, a one-click uninstaller, source code, licenses and documentation.

> **No Thunderstore / r2modman package is provided.** This demo has no Thunderstore community page, and TJ20Plus is a UE4SS mod rather than a BepInEx mod, so the standard Thunderstore manifest would not deploy it correctly. The ZIP installer is the supported installation method.

## Features

- **Room capacity from 6 to 20, adjustable in-game** — total players including the host. Default is **20**. Type a number and click **Apply**; **Reset to 20** restores the maximum.
- **True late join / join-in-progress support** — the vanilla full-room cutoff comes from two separate 6-slot limits. TJ20Plus raises both the Steam session’s public capacity (`NumPublicConnections`) and the running game’s `GameSession.MaxPlayers`, so in-progress flights that still have room remain joinable instead of hitting “flight is full” at 6.
- **Apple iOS-inspired glass UI** — a native-feeling translucent panel with 20–28 px rounded corners, hairline highlight borders, soft layered shadows and real UMG `BackgroundBlur`. Choose **Auto / Light / Dark**; the choice is remembered. Theme colours and materials animate smoothly, and the panel opens with a restrained fade + scale + slide.
- **Adjustable glass opacity** — a **Glass opacity** slider (35%–95%) controls the frost tint on the glass panel; it persists to `config.txt` as `glassopacity=` and is restored at launch.
- **Scale everything from 20% to 300%** — the **Interface size** slider at the top-right of the panel live-scales the entire panel, including blur, rounded shapes, icons, fields and text together, with a live percentage. Values persist as `uiscale=` and restore on launch; 100% is the v3.1.0 default size.
- **Drag the header to move the panel** — hold the title/header area and drag to any position. The size-slider strip always stays reachable; when the whole panel fits on screen it is clamped fully on-screen, and when zoomed larger than the display you can still reach the slider to shrink it again.
- **Bilingual UI** — complete **简体中文** and **English** text. Default **Auto** follows the game language; you can also select a language manually and it is remembered.
- **Rebindable hotkey** — choose F1–F12, A–Z, 0–9 or Space. Press `Esc` to cancel recording. The new key works immediately and persists across restarts.
- **Non-blocking Apply** — the checked helper runs on a background thread, so the game does not freeze while the limit is applied.
- **Autosaved settings** — the chosen limit, language, hotkey, theme, glass opacity and interface size are written to `config.txt` and re-applied at every launch.
- **Memory-only, signature-checked patches** — changes live only in RAM; the game’s `.exe`, `.pak` files and saves on disk are never modified. The helper verifies both machine-code signatures before writing and checks the result after writing. If the game updates, it reports an error instead of guessing.

## Tested game version

| | |
|---|---|
| Game | _ALL PASSENGERS BUCKLE UP_ — **Steam Demo** |
| Tested build | **v1.0.0-27472029** (version string visible in the game) |
| Steam AppID | `5734740` |
| Platform | Windows 10 / 11 x64 |
| Mod loader | RE-UE4SS **v4.0.0** (bundled in the release ZIP) |
| Mod version | TJ20Plus **v3.2.1** |
| Author | **HunNingTuu** — [@k694631546-sketch](https://github.com/k694631546-sketch) |

Other game builds are **not** claimed to be compatible. The native helper refuses to patch unknown signatures; meanwhile the purely Lua UI can still be opened.

## How to use

Press **F3** (or your rebound key) to open the panel at the right side of the screen.

> While the panel is open, **hold and drag the top title area** to move it. The top **Interface size** slider covers **20%–300%** and scales the frame, blur material, icons and text together; the percentage updates live while dragging and is saved automatically on release.

### 1. Change the player limit

1. Enter an integer from **6 to 20** in the player-limit field.
2. Click **Apply**. The status first shows “Applying settings…”, then “Active: N players.”
3. Use **Reset to 20** to return to the maximum.

The current `GameSession` object is updated immediately. **To advertise the new capacity on Steam, leave the current room and host again**: click **Leave** to return to the main menu, then choose **Create Flight** or **Create Public Flight**. A Steam lobby that already exists will not be republished in place.

### 2. Enable late joining

1. Host applies the desired limit (for example 20).
2. Host leaves any old room and creates a new **Public Flight**.
3. Start the flight normally.
4. A friend who wants to join mid-flight uses **Find Flight** while your flight is in progress, or accepts an invitation.

Tips:

- The limit counts **all players including the host**.
- Lowering the limit does not kick connected players; it only prevents new players from taking the remaining seats.
- The host must have TJ20Plus installed. Everyone playing in a room above 6 is strongly advised to use the **same mod and game version**; an unmodified client joining a 12–20 player flight has not been tested.
- Stability with more than 6 players (seats, tasks, HUD updates, voice, bandwidth) is outside the vanilla-tested range. Try **8–10 players** first before organising a 20-player flight.

### 3. Resize and move the panel (v3.2.1)

- **Size** — drag the **Interface size** slider on the right of the top strip from **20% to 300%**. The rounded glass panel, blur, icons, input field, buttons and all text scale as one. The percentage label updates live, and the value is saved as `uiscale=` and restored on the next launch.
- **Move** — press and hold the title/header area at the top of the panel and drag with the left mouse button. The drag surface stops before the Close button and quick-action strip, so those cannot be triggered by accident.
- **Bounds** — whenever the whole panel fits on screen it stays fully on-screen. Above that size, the bounds keep the top **Interface size** strip reachable so you can always shrink or drag it back. The position is a per-session layout (reset on relaunch); the size percentage is persisted.
- 100% is the earlier default size; 20% is the minimum and 300% the maximum.

### 4. Change the interface language

Choose **Auto**, **简体中文**, or **English**. The active choice is highlighted in the iOS-style accent colour and applied to the entire panel immediately. Manual choices are remembered; choose **Auto** to follow the game again.

### 5. Rebind the hotkey

1. Click **Change hotkey** (中文界面为「修改快捷键」).
2. Press the new key while the prompt is shown.
3. Accepted keys: **F1–F12, A–Z, 0–9, Space**. Press **Esc** to cancel.

The new key takes effect immediately and is saved to `config.txt`.

### Configuration file

The panel saves to:

```text
...\ALL PASSENGERS BUCKLE UP Demo\TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\config.txt
```

```ini
limit=20
language=auto
hotkey=F3
theme=auto
glassopacity=72
uiscale=100
```

- `limit` — integer from 6 to 20.
- `language` — `auto` (follow the game), `zh` (manual Simplified Chinese), or `en` (manual English).
- `hotkey` — `F1`–`F12`, `A`–`Z`, `Zero`–`Nine` (number-row keys), or `SpaceBar`. Unsupported values fall back to `F3`.
- `theme` — `auto` (follow the Windows light/dark setting), `light`, or `dark`.
- `glassopacity` — glass panel opacity, integer from 35 to 95 (percent).
- `uiscale` — whole-panel and font scale percentage, integer from **20 to 300** (100 = default size).

You can edit the file in Notepad while the game is closed; normally you never need to, because the panel writes it for you.

## Installation

### Option A — one-click installer (recommended)

1. Download `TJ20Plus-v3.2.1.zip` from [Releases](../../releases/latest) and extract it.
2. Exit the game completely.
3. Run `Install.bat`.
   - Locates Steam and the demo automatically.
   - Installs the bundled RE-UE4SS v4.0.0 if the game does not already have UE4SS.
   - Copies the mod to `TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus`.
   - Adds `TJ20Plus : 1` at the top of `ue4ss\Mods\mods.txt`, keeping existing mods intact.
   - Preserves an existing `config.txt` when upgrading.
4. Start the game through Steam and press **F3**.

If auto-detection fails (for example, a portable Steam library), run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1 -GameDir "D:\YourPath\steamapps\common\ALL PASSENGERS BUCKLE UP Demo"
```

### Option B — manual installation for UE4SS users

1. Install **RE-UE4SS v4.0.0** from `redist\UE4SS_v4.0.0.zip` into the game’s `TrashJet\Binaries\Win64\` folder. You should end up with `Win64\dwmapi.dll` and `Win64\ue4ss\`. If you already use another working UE4SS version, you may keep it.
2. Copy the entire `mod\TJ20Plus` folder to `...\Win64\ue4ss\Mods\TJ20Plus`.
3. Open `...\Win64\ue4ss\Mods\mods.txt` and add this line at the top:

   ```text
   TJ20Plus : 1
   ```

4. Make sure `Mods\TJ20Plus\enabled.txt` exists and `Scripts\bin\TJ20Helper.exe` has not been quarantined by security software.
5. Launch the game through Steam and press **F3**.

**A complete game restart is required after installing or updating the mod.** Closing only the panel does not reload Lua scripts.

`TJ20Helper.exe` is a small unsigned .NET Framework helper built from the included [C# source](helper_src/TJ20Helper.cs). Windows SmartScreen may therefore show a warning for a newly downloaded copy; the full source and reproducible build script are provided so you can inspect or build it yourself.

### Uninstall

- Double-click **`Uninstall.bat`** to remove only TJ20Plus and its `mods.txt` entry. UE4SS and other UE4SS mods are preserved.
- To remove UE4SS as well: `Uninstall.bat -RemoveUE4SS`. This deletes the whole `ue4ss` folder and `dwmapi.dll`; do not use it if other UE4SS mods are installed.
- No game file verification or repair is needed, because the game’s disk files were never modified.

## Verification status — what is proven and what is not

TJ20Plus is tested on the real game installation, not only analysed statically. The full evidence, commands and logs are summarised in [docs/TEST_REPORT.md](docs/TEST_REPORT.md).

| Item | Status | Evidence |
|---|---|---|
| Auto-apply 20 at startup; write and read back both native limits | **Passed** | Helper log: `applied ... limit=20`; byte read-back shows `14` at both patch sites |
| F3 opens/closes the redesigned Chinese panel | **Passed** | Tested both panel states; the screenshot above documents the earlier v2 skin |
| Chinese / English rendering, automatic and manual language switching | **Passed** | Both panel screenshots; real mouse clicks switched `en`/`zh` and logs matched |
| Apply / Reset 20 via real mouse clicks | **Passed** | User clicked the buttons; helper log recorded the applied limit 20 |
| Rebind hotkey, old key disabled, restore after restart | **Passed** | F3→F2→F3 with real clicks and keys; controlled F3→F4 and restart still used F4; Esc cancelled; restored to F3 |
| Non-blocking background Apply — one helper call per click | **Passed** | Limit 12 applied asynchronously with exactly one helper call; Reset to 20 followed; a repeated-callback bug was fixed and re-tested |
| Test hooks removed; installed clean build verified | **Passed** | No `dev_command`/test harness in the release; installed `main.lua` matches the source |
| Apple-glass UI (v3.0.0) — rounded glass, light/dark/auto themes, language and hotkey rows | **Passed** | Built and exercised on the live game; `TJ20Plus.log` recorded `glass ready` and `settings rows ready` with no UI errors |
| Real backdrop blur + glass opacity slider (v3.1.0) | **Passed** | Live log `glass slider ready`; control/binding count rose 68 → 76; dragging the slider persisted `glassopacity=95` to `config.txt` and the game stayed stable |
| Whole-panel scale slider 20%–300% with synchronized text (v3.2.1) | **Passed** | Real drag tests on v3.2.0 covered 164%, 118% and 77%; `uiscale=24/77` persisted and 77% restored after restart. v3.2.1 real-user drag retest: 100% → swept 20%–300% → released at 104% (129 updates); then 104% → **72%** (17 updates, 71%–104%, no snap to 300%). `config.txt` saved `uiscale=72`. No `tick error` in the log |
| Drag the header to move (v3.2.1) | **Passed** | Real-mouse drag logs show `drag start/moving/end` tracking the pointer and screenshots confirm the panel at new positions, including repeated drags at 72% after the v3.2.1 fix. The revised on-screen bounds clamp loaded correctly after restart; not every percentage was exhaustively re-dragged |
| Final v3.2.1 ZIP clean-directory install + uninstall smoke | **Passed** | Extracted release ZIP and ran `Install.ps1 -GameDir C:\Users\Public\TJ20Plus-test-v321 -NoPause` on a throwaway fake game directory: bundled RE-UE4SS installed, `TJ20Plus : 1` written, mod enabled, `main.lua`/`AppleUI.lua` SHA-256 matched the package, default `uiscale=100`, and no stray nested `lib\lib` existed. `Uninstall.ps1` then removed the mod folder and its `mods.txt` entry while preserving UE4SS. A separate `%ProgramData%` attempt was denied by Windows folder ACLs before extraction (not an installer defect); `%TEMP%`/`%ProgramData%` test runs are not claimed as passing |
| Two Steam accounts, >6 players and late join end-to-end | **Not verified locally** | Only one Steam account is available; a second instance on the same account stops at “Connecting to Steam…”. We do not claim unverified multiplayer success |

### About late join and the remaining risk

Reverse engineering of this build found no separate in-progress code gate that closes the session. Sessions whose flights are in progress remain in search results as long as seats are reported open, and the two checks that cause “flight is full” are the seat counts TJ20Plus enlarges. The late-join design therefore follows the game’s own join path rather than replacing it.

The one thing that cannot be exercised on a single Steam account is the moment a second authenticated client enters a 7–20 player flight. If a friend still sees “flight is full” while your host panel says 20 and the room has fewer than 20 players, please open an issue with `TJ20Plus.log`, `TJ20Helper.log`, the friend’s game build and the room-list screenshot. That is the most useful field report for improving compatibility.

## Troubleshooting

| Symptom | What to check |
|---|---|
| F3 does nothing | Completely exit and restart the game after installation. Check `TJ20Plus.log` for `UI ready (hotkey=...)`. The key may be intercepted by an IME or another overlay; change `hotkey=` in `config.txt` or rebind inside the panel. |
| Panel says the patch failed | Open `Scripts\bin\TJ20Helper.log`: the game may have updated (signature mismatch), the helper may be quarantined, or the game process may not be accessible. The helper refuses to patch unknown builds by design. |
| Buttons do not react | Keep the game window in the foreground and move the mouse over the panel once; the custom UI uses the engine’s real pointer plus UMG `UButton` hit-testing. |
| A newly created room is still 6 players | Apply the new limit first, then **leave the old room and host a new one**. Existing Steam lobbies are not re-advertised in place. |
| A mod update broke after a game patch | Do not look for a way to force-write memory. The signature guard prevents damage; a new version must remap the RVAs/signatures documented in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). |
| Completely restore vanilla | Run `Uninstall.bat` and restart the game; all memory patches disappear with the process. |

Log files (relative to the game’s `Win64` folder):

- `ue4ss\UE4SS.log` — UE4SS loader log
- `ue4ss\Mods\TJ20Plus\TJ20Plus.log` — mod startup, language, hotkey and apply messages
- `ue4ss\Mods\TJ20Plus\Scripts\bin\TJ20Helper.log` — signature checks and memory writes

## Frequently asked questions

**Does this modify my game files or get me banned?**  
No game executable, pak or save on disk is edited. Two immediate constants in the running process are changed and revert when the game exits. Online games can still have their own terms; use it with friends and at your own risk.

**Does every player need the mod?**  
Only the host must install it to raise the room capacity. Because clients on an unmodified demo have not been tested above 6 players, the safe recommendation is that everyone in a larger flight installs the same TJ20Plus version.

**Why do I have to leave and host again after changing the limit?**  
The new cap is applied to native memory immediately and to the current `GameSession`, but the already-published Steam lobby does not republish its capacity by itself. A fresh host advertises the new `NumPublicConnections`.

**Can I use it with other UE4SS mods?**  
Installation only adds the `TJ20Plus : 1` line and copies its own folder; it does not replace other mods. Conflicts with mods that alter the same two session functions have not been tested.

**Is Thunderstore / Thunderstore Mod Manager / r2modman supported?**  
Not at present. There is no Thunderstore community for this demo and TJ20Plus is not a BepInEx package. Use the GitHub release ZIP and `Install.bat`.

**Is there a non-Steam / full-game version?**  
This release targets the Steam demo build `1.0.0-27472029`. Other builds are not promised to work and are rejected by the signature guard.

## Repository layout

```text
.
├─ .github/                          issue/PR templates, validation workflow
├─ Install.bat / Install.ps1        one-click local installer (offline UE4SS bundled)
├─ Uninstall.bat / Uninstall.ps1    one-click uninstaller
├─ README.md                        English guide (this file)
├─ README.zh-CN.md                  full Simplified Chinese guide
├─ LICENSE                          MIT License © 2026 HunNingTuu
├─ NOTICE.md                        third-party credits and local ModMenu changes
├─ CHANGELOG.md                     release history
├─ CONTRIBUTING.md / SECURITY.md / CODE_OF_CONDUCT.md
├─ mod/TJ20Plus/                    files copied into the game
│  ├─ config.txt                    default: limit=20, language=auto, hotkey=F3
│  ├─ enabled.txt
│  └─ Scripts/
│     ├─ main.lua                   app logic, i18n, hotkey rebinding, config, apply logic
│     ├─ bin/TJ20Helper.exe         signature-checked memory helper
│     ├─ lib/AppleUI.lua            self-contained Apple-glass UMG design system and panel
│     └─ lib/ModMenu/               vendored MIT ModMenu v1.4.0 (engine input backend and helpers)
├─ helper_src/TJ20Helper.cs         C# source of the native helper
├─ redist/UE4SS_v4.0.0.zip          unmodified official UE4SS release + its license
├─ docs/
│  ├─ TEST_REPORT.md                test evidence and limitations
│  ├─ ARCHITECTURE.md               reverse-engineering notes, RVAs, why two patches
│  ├─ ModMenu-LOCAL-CHANGES.md      every local modification to vendored ModMenu
│  ├─ SHARING.md                    release copy and checklist
│  └─ screenshots/                  real Chinese and English panel screenshots
└─ tools/
   ├─ build.ps1                     rebuild TJ20Helper.exe from source
   └─ package.ps1                   create dist/TJ20Plus-v3.2.1.zip and its SHA-256
```

## Build and package from source

Requirements: Windows, Windows PowerShell 5.1 or PowerShell 7+, and .NET Framework 4.x (`csc.exe` is included with Windows). No Node.js, Python or Lua toolchain is needed to package the release.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\package.ps1
```

- `tools\build.ps1` rebuilds `mod\TJ20Plus\Scripts\bin\TJ20Helper.exe` from `helper_src\TJ20Helper.cs`.
- `tools\package.ps1` produces `dist\TJ20Plus-v3.2.1.zip` and prints its SHA-256. The release ZIP contains the installer, mod, helper source, UE4SS redistribution, docs and tools.
- Lua files are plain text interpreted by UE4SS; they need no compilation.

## Contributing, security and license

- Contributions are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md) and open a pull request using the template.
- Report bugs or compatibility results through [Issues](../../issues/new/choose). For a vulnerability, follow [SECURITY.md](SECURITY.md) instead of posting details publicly.
- By participating you agree to follow [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
- Original TJ20Plus code, helper source, installer and documentation are **MIT licensed © 2026 HunNingTuu** — see [LICENSE](LICENSE).
- RE-UE4SS (MIT, © 2022 Narknon and contributors) and ModMenu v1.4.0 (MIT, © 2026 Matthew arvidson) remain under their original licenses. See [NOTICE.md](NOTICE.md) and the license files shipped with each component.

## Disclaimer

This is an unofficial, non-commercial fan project for private sessions with friends and learning about UE4SS modding. It is not affiliated with or endorsed by the game’s developer/publisher, Steam/Valve, Nexus Mods or Thunderstore. Use it responsibly and follow the game’s rules and the laws that apply to you. The author is not responsible for account penalties, corrupted saves, online instability or other damage arising from use of the mod.
