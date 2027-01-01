# ALL PASSENGERS BUCKLE UP — 20-Player, Late Join & Save Manager Mod (TJ20Plus)

**English** | [简体中文](README.zh-CN.md)

![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)
![Platform: Windows 10/11 x64](https://img.shields.io/badge/platform-Windows%2010%2F11%20x64-blue.svg)
![Game builds: 1.0.0-69052845 / 1.0.0-27472029](https://img.shields.io/badge/game%20builds-1.0.0--69052845%20%7C%201.0.0--27472029-orange.svg)
![Latest release](https://img.shields.io/github/v/release/k694631546-sketch/all-passengers-buckle-up-20-player-mod)

**A free, open-source multiplayer mod for the Steam demo of _ALL PASSENGERS BUCKLE UP_.**  
Raise the room limit from the vanilla **6** players to **6–20** (default **20**) from an in-game panel, let friends join **flights that are already in progress** when seats are available (no more “flight is full” at 6 people), and keep up to six numeric-progress backups in a built-in **save manager** (v4.0.0). The panel is organised into **Play / Saves / Appearance** tabs.

> **中文简介：**《ALL PASSENGERS BUCKLE UP Demo》开源多人模组。在游戏里按 **F3**，可把原本 6 人的房间上限调到 **6–20 人**（默认 20 人），并保留进行中航班的空位，让后来者可以**中途加入**。安装只需解压后双击 `Install.bat`，无需 Thunderstore。完整中文说明请看 **[README.zh-CN.md](README.zh-CN.md)**。

![TJ20Plus v3.2 Apple glass panel — Simplified Chinese at 77% size](docs/screenshots/panel-glass-v3.2-zh.jpg)

*Historical real in-game screenshot of the **v3.2 UI** (captured on v3.2.0; v4.0.0 keeps this Appearance page and adds Play / Saves / Appearance tabs) (light theme, interface size 77%): the top-right **Interface size** slider scales the frame and text together, and dragging the panel header moves the whole panel. The new v4 save page and tab layout do not yet have a real-game screenshot; this image shows the glass styling and Appearance page only. Earlier v2 screenshots remain available as [panel-f3.jpg](docs/screenshots/panel-f3.jpg) (Chinese) and [panel-f3-en.jpg](docs/screenshots/panel-f3-en.jpg) (English).*

## Quick start

1. Download the latest **`TJ20Plus-v4.2.0.zip`** from the [Releases](../../releases/latest) page.
2. Fully exit _ALL PASSENGERS BUCKLE UP_.
3. Extract the ZIP to a normal folder outside the game directory (for example, Desktop).
4. Double-click **`Install.bat`**.
5. Launch the game through Steam and press **F3**.

That is all. The release ZIP is self-contained: it bundles **RE-UE4SS v4.0.0**, the mod, a one-click uninstaller, source code, licenses and documentation.

> **No Thunderstore / r2modman package is provided.** This demo has no Thunderstore community page, and TJ20Plus is a UE4SS mod rather than a BepInEx mod, so the standard Thunderstore manifest would not deploy it correctly. The ZIP installer is the supported installation method.

## Nexus Mods version (upload-ready package)

If you downloaded TJ20Plus from [Nexus Mods](https://www.nexusmods.com/games/allpassengersbuckleup/mods), the install is even simpler — **no installer, no mod manager**:

1. Fully exit the game.
2. Extract the ZIP to any folder (not into the game folder).
3. Copy/merge the `TrashJet` folder into your game root `...\steamapps\common\ALL PASSENGERS BUCKLE UP Demo\`.
4. Launch through Steam and press **F3**.

Download **one** of these files from the [`v4.2.0-nexusmods` release](https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod/releases/tag/v4.2.0-nexusmods):

| File | For |
|---|---|
| `TJ20Plus-v4.2.0-NexusFull-UE4SS.zip` | Everyone who has not installed UE4SS — includes RE-UE4SS v4.0.0 (main file) |
| `TJ20Plus-v4.2.0-NexusClean.zip` | Users who already have RE-UE4SS v4.0.0 (mod only) |

Both ZIPs contain the same mod plus a bilingual `README_INSTALL.txt`, `LICENSE.txt` and `CREDITS.txt`. The archive root mirrors the game root, UE4SS is **extracted** (Nexus rejects nested archives), and no `.bat`/`.ps1` installer is included. Users with other UE4SS mods should back up `mods.txt` before merging — the README explains it. See [nexus/README.md](nexus/README.md) and [docs/NEXUSMODS.md](docs/NEXUSMODS.md) for the open-source packaging kit, compliance checklist and page copy.

## Features

- **Room capacity from 6 to 20, adjustable in-game** — total players including the host. Default is **20**. Type a number and click **Apply**; **Reset to 20** restores the maximum.
- **True late join / join-in-progress support** — the vanilla full-room cutoff comes from two separate 6-slot limits. TJ20Plus raises both the Steam session’s public capacity (`NumPublicConnections`) and the running game’s `GameSession.MaxPlayers`, so in-progress flights that still have room remain joinable instead of hitting “flight is full” at 6.
- **Apple iOS-inspired glass UI** — a native-feeling translucent panel with 20–28 px rounded corners, hairline highlight borders, soft layered shadows and real UMG `BackgroundBlur`. Choose **Auto / Light / Dark**; the choice is remembered. Theme colours and materials animate smoothly, and the panel opens with a restrained fade + scale + slide.
- **Adjustable glass opacity** — a **Glass opacity** slider (35%–95%) controls the frost tint on the glass panel; it persists to `config.txt` as `glassopacity=` and is restored at launch.
- **Scale everything from 20% to 300%** — the **Interface size** slider at the top-right of the panel live-scales the entire panel, including blur, rounded shapes, icons, fields and text together, with a live percentage. Values persist as `uiscale=` and restore on launch; 100% is the v3.1.0 default size.
- **Drag the header to move the panel** — hold the title/header area and drag to any position. The size-slider strip always stays reachable; when the whole panel fits on screen it is clamped fully on-screen, and when zoomed larger than the display you can still reach the slider to shrink it again.
- **Six-slot save manager (added v4.0.0, available anywhere since v4.1.0):** in the **Saves** tab, **New / Load / Overwrite / Delete** work on six slots, with two-step confirmation for Load/Overwrite/Delete. **You can save in the lounge, at the airport or during a flight.** Loading first backs up your current run, then returns to the airport on the saved day and restarts it with the stored values. Only **13 key values** are saved (money, day, quota, upgrades, rescue lines, flights left, cycle, biome/sky and selected contract); no in-flight scene or player position is recorded. See [Save management](#4-save-management-v410--save-and-load-at-any-gameplay-stage).
- **UI usability fixes (v4.0.1)** — the header **Interface size** slider now accepts mouse dragging on every tab (its ZOrder 1200 sits above the page canvases), and save actions now use clearly distinct enabled vs disabled materials, labels and hairline rims in both Light and Dark themes.
- **Organised tabs (v4.0.0)** — the panel is split into **Play** (player limit + Apply/Reset), **Saves** (slot library) and **Appearance** (theme, language, hotkey, glass opacity). The Interface size slider and close button stay in the header on every tab.
- **Bilingual UI** — complete **简体中文** and **English** text. Default **Auto** follows the game language; you can also select a language manually and it is remembered.
- **Rebindable hotkey** — choose F1–F12, A–Z, 0–9 or Space. Press `Esc` to cancel recording. The new key works immediately and persists across restarts.
- **New game build support + stutter fix (v4.2.0)** — the helper now carries two signature-checked profiles: the current Steam update **v1.0.0-69052845** (UE 5.8, CL 58210709) and the previous v1.0.0-27472029. When a game update rejects every known signature, automatic retries are asynchronous and bounded to **5 s / 20 s / 60 s**; they never launch a helper process from the UI frame loop. This replaces the old every-3-seconds synchronous retry that froze the game after an update.
- **Autosaved settings** — the chosen limit, language, hotkey, theme, glass opacity and interface size are written to `config.txt` and re-applied at every launch.
- **Memory-only, signature-checked patches** — capacity changes live only in RAM; the game’s `.exe`, `.pak` files and its own official saves are never modified. The helper verifies both machine-code signatures before writing and checks the result after writing. Save management reads and writes only separate `.tjsave` files inside the mod folder. If the game updates, the helper reports an error instead of guessing.

## Tested game version

| | |
|---|---|
| Game | _ALL PASSENGERS BUCKLE UP_ — **Steam Demo** |
| Tested builds | **v1.0.0-69052845** — 2027-01-01 Steam update, UE 5.8 CL 58210709 (current live-tested build) · **v1.0.0-27472029** — previous build, profile retained |
| Steam AppID | `5734740` |
| Platform | Windows 10 / 11 x64 |
| Mod loader | RE-UE4SS **v4.0.0** (bundled in the release ZIP) |
| Mod version | TJ20Plus **v4.2.0** |
| Author | **HunNingTuu** — [@k694631546-sketch](https://github.com/k694631546-sketch) |

Only the two builds listed above have helper profiles. The native helper verifies each profile’s machine-code signatures and refuses unknown builds (it never patches unknown memory). The purely Lua UI can still be opened on an unsupported build;
if an update cannot be patched, retries stop after three background attempts and a red status asks you to update or press Apply again.

## How to use

Press **F3** (or your rebound key) to open the panel at the right side of the screen.

> While the panel is open, **hold and drag the top title area** to move it. The top **Interface size** slider covers **20%–300%** and scales the frame, blur material, icons and text together; the percentage updates live while dragging and is saved automatically on release. Below the header are three tabs: **Play**, **Saves** and **Appearance**.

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

### 3. Resize and move the panel (v4.0.0)

- **Size** — drag the **Interface size** slider on the right of the top strip from **20% to 300%**. The rounded glass panel, blur, icons, input field, buttons and all text scale as one. The percentage label updates live, and the value is saved as `uiscale=` and restored on the next launch.
- **Move** — press and hold the title/header area at the top of the panel and drag with the left mouse button. The drag surface stops before the Close button and quick-action strip, so those cannot be triggered by accident.
- **Bounds** — whenever the whole panel fits on screen it stays fully on-screen. Above that size, the bounds keep the top **Interface size** strip reachable so you can always shrink or drag it back. The position is a per-session layout (reset on relaunch); the size percentage is persisted.
- 100% is the earlier default size; 20% is the minimum and 300% the maximum.

### 4. Save management (v4.1.0 — save and load at any gameplay stage)

Press **F3**, then open the second tab **Saves**.

1. **When it is available:** as long as an active game state exists (`TJGameState`), you can **create, overwrite and load** from the crew lounge, the airport/terminal, during a flight or on results. Being in the airport or in flight no longer disables the buttons. They are grey only on the title/loading screen when no run can be read; existing slots can still be deleted.
2. Pick one of the **six slots** on the left, then use **New save**, **Load**, **Overwrite** or **Delete**. When all six are occupied, New is disabled until you overwrite or delete one.
3. **Load, overwrite and delete require two consecutive clicks** — the same button changes to **Confirm …** after the first click. Changing slot/tab or closing the panel cancels the pending confirmation. Load/overwrite first keeps the current run in `Saves\before-load.tjsave`; overwrite/delete keeps the old slot as `slot-0N.tjsave.bak`.
4. **What Load does:** the mod asks the game to run its own return-to-lobby → airport-refresh routines, clears the leftover boarding timers, writes the 13 whitelisted values back with a read-back check, and then has the game enter the **airport on the saved `Day`** through its boarding entry point. It is a restart of that saved day with the saved key progress — not a rewind to the exact second in flight. Passengers, cargo, aircraft pose and queue/airport actors are not preserved.
5. If a write or verification fails, changed fields are rolled back and the game tries to recover the airport. If switching fails, the UI reports it and leaves `before-load.tjsave` as a fallback. Corrupt slots are marked **Damaged**, never loaded, and can still be overwritten or deleted.

**Saved fields (whitelist, 13 total):** `Money`, `Upgrades`, `RescueLines`, `Quota`, `QuotaEarned`, `FlightsLeft`, `Cycle`, `Day`, `HereBiome`, `HereSky`, `DaySky`, `SelectedContract`, `bFired`. Cards show day, money, flights left, upgrades, rescue lines, quota progress and save time. The on-disk format is still v4.0's `TJ20PLUS_SAVE_V1`; old saves remain readable.

**Scope and limitations — read first:**

- This is a **key-progress checkpoint**, not a full world snapshot: it does not save position/facing, aircraft pose, passengers/baggage/cargo/doors, contract contents, cosmetics, weather cells, multiplayer session state or phase timers. Only the selected-contract id is stored; if that id is unavailable in the current run, loading falls back to `-1` (none).
- Loading returns your current session to the saved day's airport. In multiplayer only the host should use it when it will not disrupt others; saves are **not synced** and other clients are not teleported. Single-player is the safe case.
- Six slots, no timed autosave, no cloud sync. Files live only in the mod folder and never touch the official save. Back up `Saves` if you uninstall manually; `Uninstall.ps1` first copies non-empty saves to `TJ20Plus-Saves-backup`.
- v4.2.0 loads a separate `BuildProfile` after checking the executable build: `1.0.0-69052845` (UE 5.8) uses RVAs `0x4A409A0` (`ReturnToLobby`), `0x4A3B1A0` (`AirportRefresh`) and `0x4A42530` (`BeginBoarding`); the previous `1.0.0-27472029` profile is retained. Each profile verifies its own machine-code signatures before patching or calling any routine and refuses unknown builds. Capacity and save/load were exercised in the live game on both builds — see the verification table and `docs/TEST_REPORT.md` for exact evidence.

**Where saves live / format:**

```text
...\Win64\ue4ss\Mods\TJ20Plus\Saves\
  slot-01.tjsave … slot-06.tjsave      six UTF-8 text slots with format version, build marker and checksum
  slot-0N.tjsave.bak                   previous version before overwrite/delete
  before-load.tjsave                   current progress before the most recent load
```

Only whitelisted numeric values and format markers are stored. Loading parses against the whitelist, validates every field and reads it back after writing; **it never executes code from a save file**. Copy the six files to migrate slots. The `build` marker is only recorded, not a rejection criterion; missing fields, wrong types or illegal characters mark a slot corrupt.

### 5. Change the interface language

Choose **Auto**, **简体中文**, or **English**. The active choice is highlighted in the iOS-style accent colour and applied to the entire panel immediately. Manual choices are remembered; choose **Auto** to follow the game again.

### 6. Rebind the hotkey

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

Save files are stored in `Mods\TJ20Plus\Saves\`; see [Save management](#4-save-management-v400) for details.

You can edit the file in Notepad while the game is closed; normally you never need to, because the panel writes it for you.

## Installation

### Option A — one-click installer (recommended)

1. Download `TJ20Plus-v4.2.0.zip` from [Releases](../../releases/latest) and extract it.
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

- Double-click **`Uninstall.bat`** to remove only TJ20Plus and its `mods.txt` entry; UE4SS and other mods are preserved. If `Saves` contains save/backup files, the uninstaller first copies them to `...\ue4ss\Mods\TJ20Plus-Saves-backup` (with a timestamp suffix on collision); that backup is not auto-deleted and can be copied back into `TJ20Plus\Saves` after reinstalling.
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
| Whole-panel scale slider 20%–300% with synchronized text (v4.0.0) | **Passed** | Real drag tests on v3.2.0 covered 164%, 118% and 77%; `uiscale=24/77` persisted and 77% restored after restart. v4.0.0 real-user drag retest: 100% → swept 20%–300% → released at 104% (129 updates); then 104% → **72%** (17 updates, 71%–104%, no snap to 300%). `config.txt` saved `uiscale=72`. No `tick error` in the log |
| Drag the header to move (v4.0.0) | **Passed** | Real-mouse drag logs show `drag start/moving/end` tracking the pointer and screenshots confirm the panel at new positions, including repeated drags at 72% after the v4.0.0 fix. The revised on-screen bounds clamp loaded correctly after restart; not every percentage was exhaustively re-dragged |
| Final v4.0.0 ZIP clean-directory install + uninstall smoke | **Passed** | Extracted release ZIP and ran `Install.ps1 -GameDir C:\Users\Public\TJ20Plus-test-v321 -NoPause` on a throwaway fake game directory: bundled RE-UE4SS installed, `TJ20Plus : 1` written, mod enabled, `main.lua`/`AppleUI.lua` SHA-256 matched the package, default `uiscale=100`, and no stray nested `lib\lib` existed. `Uninstall.ps1` then removed the mod folder and its `mods.txt` entry while preserving UE4SS. A separate `%ProgramData%` attempt was denied by Windows folder ACLs before extraction (not an installer defect); `%TEMP%`/`%ProgramData%` test runs are not claimed as passing |
| v4.0.0 save manager logic tests | **Passed (offline automation)** | Controlled-filesystem tests of `SaveManager.lua` cover six-slot create/load/overwrite/delete, corruption detection, backups, rollback, whitelist fields and invalid input; result `savemanager tests OK` |
| v4.0.0 real `main.lua` save flow | **Passed (offline automation)** | Real `main.lua` + `SaveManager.lua` with mocked game objects drove 34 view updates/callbacks: new save, two-click confirmed load, overwrite keeping `.bak`, full-library guard, two-stage delete, corrupt/invalid cases, outside-lounge guard, load-time rollback, language and ticker smoke. Result `MAIN_SAVE_HARNESS_OK 34 views; 2 exec calls` |
| v4.0.0 three-tab UI build, switching and close (real `AppleUI.lua`) | **Passed (offline UMG mock)** | Real `main.lua` + real `AppleUI.lua` loaded against a recording UMG engine mock: built 377 objects, 24 controls and 155 visual bindings; three page switches, language/theme cycles, `Refresh`, open and close produced no Lua, binding or callback error. Result `APPLEUI_LIVE_MOCK_OK objects=377` |
| v4.0.0 live pixels, real mouse clicks and an in-game load success message | **Not verified in this session** | The user was playing throughout implementation; per the request not to interrupt, the running game was not restarted or injected. Only the on-disk mod files are updated, so the new UI loads on the next launch. The offline mock is not a substitute for a live visual check; after restarting, look for `UI ready`, `tabs ready`, all three page-ready log lines and the Save tab |
| v4.0.1 header size-slider layering + model regression | **Passed (offline UMG mock)** | Updated `tests/test_appleui_live_mock.py`: `V401_REGRESSIONS_OK sliderZ=1200 uiScale=1.80 leftDelta=496.0`; asserts the native Slider ZOrder is 1200, above all three page canvases, native value 1.8 updates `uiScale`, label `180%` and moves the frame; `APPLEUI_LIVE_MOCK_OK objects=385` |
| v4.0.1 enabled/disabled save-action tokens in Light + Dark | **Passed (token-level offline check)** | Mock assertions require disabled background, label and rim to differ from every enabled action/accent in both themes; enabled neutral and destructive fills are stronger than disabled. Not a pixel or real-game contrast measurement |
| v4.0.1 post-fix real mouse drag / save buttons | **Not verified in this session** | User was actively playing and asked not to be disturbed; no restart, injection or input was sent. Only the on-disk files are v4.0.1; the running process keeps its previously loaded scripts until the next user-initiated launch |
| v4.2.0 capacity patch on the updated game (v1.0.0-69052845 / UE 5.8) | **Passed — live** | Startup log on 2027-01-01 15:44:31–32: `startup helper=true target=20 version=4.2.0`; helper log `applied pid=32248 profile=ue58-58210709 limit=20`. Read-only `TJ20Helper.exe status` during the session returned `sessionLimit=20 gameSessionMaxPlayers=20 nativeSignatures=True`. The F3 panel showed the green “Active: 20 players” state and footer `TJ20Plus v4.2.0`. This verifies the in-memory limits; a 20-account live lobby was not available. |
| v4.2.0 stutter root cause + bounded asynchronous retry | **Passed — offline harness + live normal operation** | Logs from the affected 15:32–15:34 run showed the old helper exiting with code 3 on every synchronous retry; each `os.execute` blocked the frame thread for seconds. Real `main.lua` under Lua 5.4 with a controlled helper stub (`MAIN_SAVE_V42_HARNESS_OK 405 views; 15 helper invocations; retry backoff verified`) confirms: no helper call inside `tick`, exactly three background retries at +5 s, +20 s, +60 s, no re-probe after success. In the live updated game the startup helper succeeded once and no auto-retry lines appeared. |
| v4.2.0 real save/load flow on the updated game | **Passed — observed in the running game (user-triggered)** | While the user played the updated installed v4.2.0, the logs recorded `save load begin slot=1 ... mod=4.2.0`, `native leaveflight ok pid=32248 phase=0 staging=False day=1`, `native startday ok pid=32248 phase=1 staging=False day=5 money=3477 quota=6250 earned=6643`, then `save loaded slot=1 ... phase=airport mod=4.2.0`. A read-only screenshot afterwards showed the airport with $3,477. This confirms the new native profile’s three entry points in the live game. |
| v4.1.0 save at any stage + load back to the airport (offline automation) | **Passed (offline mock)** | Real `main.lua` + `SaveManager.lua` under Lua 5.4: `MAIN_SAVE_V41_HARNESS_OK 56 views; 10 helper invocations`. Covers saving in flight, two-step load/overwrite, the `leaveflight → startday` order, restoring/verifying the 13 values, rollback on write failure, no value changes when switching fails, six full slots, corrupt slots and delete. |
| v4.1.0 UI regressions (offline UMG mock) | **Passed (offline mock)** | `tests/test_appleui_live_mock.py`: `V401_REGRESSIONS_OK ...`, `APPLEUI_LIVE_MOCK_OK objects=385`, `APPLEUI_LIVE_MOCK_LOG_OK`, together with the real `SaveManager.lua` unit tests. These are not pixel or real-input evidence. |
| v4.1.0 native entry signatures against the running game (read-only) | **Passed (read-only)** | `TJ20Helper.exe status` from the updated installed folder: `nativeSignatures=True`, both player limits read 20. It only read signatures/current fields; **`leaveflight/startday` were not called and no live memory was written**. |
| v4.1.0 real in-game save, load and return to the saved day's airport | **Passed — user-confirmed in the live game** | **Confirmed by the user in the live game (2026-12-27 22:54–22:56)** — the user replied “可以用了” (“it works now”). The installed `TJ20Plus.log` records 22:54:10 `save created slot=1 build=1.0.0-27472029 mod=4.1.0`; 22:54:13 `save load begin slot=1 guard=before-load.tjsave mod=4.1.0`; helper `leaveflight ok pid=31688 phase=0 staging=False day=2 money=328 quota=1500 earned=328`; `startday ok pid=31688 phase=1 staging=False day=2 money=328 quota=1500 earned=328`; 22:54:20 `save loaded slot=1 guard=before-load.tjsave phase=airport mod=4.1.0`. This directly confirms a live save on Day 2 followed by a load back to the airport on that day with the key values intact. This is user/log confirmation, not an automated screenshot assertion. |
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
| Saves tab buttons are greyed out | New / Load / Overwrite are disabled only when no active run can be read (e.g. title screen or loading). The lounge, airport and in-flight states are all supported. An empty slot cannot be loaded and New is disabled with six slots occupied — this is normal. Load, overwrite and delete each require a second click on the Confirm button. |
| A slot says Corrupted | Its file has missing fields, illegal numbers or is not a TJ20Plus `.tjsave`. Select it and choose Overwrite to replace it with the current run, or Delete to remove it. |
| Completely restore vanilla | Run `Uninstall.bat` and restart the game; all memory patches disappear when the process exits. Non-empty mod saves are backed up to `TJ20Plus-Saves-backup` before removal; see Uninstall. |

Log files (relative to the game’s `Win64` folder):

- `ue4ss\UE4SS.log` — UE4SS loader log
- `ue4ss\Mods\TJ20Plus\TJ20Plus.log` — mod startup, language, hotkey and apply messages
- `ue4ss\Mods\TJ20Plus\Scripts\bin\TJ20Helper.log` — signature checks and memory writes

## Frequently asked questions

**Are saves uploaded to GitHub or shared with other players?**  
No. They stay in `Mods\TJ20Plus\Saves\` on your PC and there is no network upload. They leave your machine only if you share the files yourself; the uninstaller preserves them in `TJ20Plus-Saves-backup`.  

**Does this modify my game files or get me banned?**  
No game executable, pak or original game save on disk is edited. Two immediate constants in the running process are changed and revert when the game exits. Save management only reads/writes the mod's own `.tjsave` files. Online games can still have their own terms; use it with friends and at your own risk.

**Does every player need the mod?**  
Only the host must install it to raise the room capacity. Because clients on an unmodified demo have not been tested above 6 players, the safe recommendation is that everyone in a larger flight installs the same TJ20Plus version.

**Why do I have to leave and host again after changing the limit?**  
The new cap is applied to native memory immediately and to the current `GameSession`, but the already-published Steam lobby does not republish its capacity by itself. A fresh host advertises the new `NumPublicConnections`.

**Can I use it with other UE4SS mods?**  
Installation only adds the `TJ20Plus : 1` line and copies its own folder; it does not replace other mods. Conflicts with mods that alter the same two session functions have not been tested.

**Is Thunderstore / Thunderstore Mod Manager / r2modman supported?**  
Not at present. There is no Thunderstore community for this demo and TJ20Plus is not a BepInEx package. Use the GitHub release ZIP and `Install.bat`.

**Is there a non-Steam / full-game version?**  
This release targets the Steam demo builds `1.0.0-69052845` (UE 5.8, current) and `1.0.0-27472029` (previous). Other builds are not promised to work and are rejected by the signature guard; the bounded background retry then stops and reports unsupported.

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
│     ├─ main.lua                   tab controller, i18n, hotkey, config, apply and save callbacks
│     ├─ SaveManager.lua            six-slot save engine: whitelist, validation, backups, rollback
│     ├─ bin/TJ20Helper.exe         signature-checked memory helper
│     ├─ lib/AppleUI.lua            self-contained Apple-glass UMG design system and panel
│     └─ lib/ModMenu/               vendored MIT ModMenu v1.4.0 (engine input backend and helpers)
├─ helper_src/TJ20Helper.cs         C# source of the native helper
├─ redist/UE4SS_v4.0.0.zip          unmodified official UE4SS release + its license
├─ docs/
│  ├─ RELEASE_NOTES_v4.2.0.md       v4.2.0 release notes (current)
│  ├─ RELEASE_NOTES_v4.1.0.md       v4.1.0 release notes (historical)
│  ├─ RELEASE_NOTES_v4.0.1.md       v4.0.1 release notes (historical)
│  ├─ TEST_REPORT.md                test evidence and limitations
│  ├─ ARCHITECTURE.md               reverse-engineering notes, RVAs, why two patches
│  ├─ ModMenu-LOCAL-CHANGES.md      every local modification to vendored ModMenu
│  ├─ SHARING.md                    release copy and checklist
│  ├─ NEXUSMODS.md                 Nexus Mods compliance checklist and appeal template
│  ├─ NEXUSMODS_PAGE.bbcode        ready-to-paste Nexus page description
│  ├─ SOURCE_AND_BUILD.md          build steps for compiled artefacts (staff review)
│  └─ screenshots/                  real Chinese and English panel screenshots
├─ nexus/                           open-source Nexus release kit
│  ├─ README.md                     how to rebuild and publish the Nexus build
│  ├─ README_INSTALL.txt            bilingual install/use/uninstall text shipped in both ZIPs
│  └─ CREDITS.txt                   licences, permissions and AI disclosure
└─ tools/
   ├─ build.ps1                     rebuild TJ20Helper.exe from source
   ├─ package.ps1                   create dist/TJ20Plus-v4.2.0.zip and its SHA-256
   └─ package-nexus.ps1             create dist/nexus/ Nexus upload ZIPs + checksums
```

## Build and package from source

Requirements: Windows, Windows PowerShell 5.1 or PowerShell 7+, and .NET Framework 4.x (`csc.exe` is included with Windows). No Node.js, Python or Lua toolchain is needed to package the release.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\package.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\package-nexus.ps1
```

- `tools\build.ps1` rebuilds `mod\TJ20Plus\Scripts\bin\TJ20Helper.exe` from `helper_src\TJ20Helper.cs`.
- `tools\package.ps1` produces `dist\TJ20Plus-v4.2.0.zip` and prints its SHA-256. The release ZIP contains the installer, mod, helper source, UE4SS redistribution, docs and tools.
- `tools\package-nexus.ps1` produces the three `dist\nexus\` archives (Nexus Full / Clean / Source) plus `.sha256` sidecars. Its output is byte-reproducible (fixed ZIP timestamps), and it is validated by the `Validate Nexus Mods package` GitHub Actions workflow.
- Lua files are plain text interpreted by UE4SS; they need no compilation.

## Contributing, security and license

- Contributions are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md) and open a pull request using the template.
- Report bugs or compatibility results through [Issues](../../issues/new/choose). For a vulnerability, follow [SECURITY.md](SECURITY.md) instead of posting details publicly.
- By participating you agree to follow [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
- Original TJ20Plus code, helper source, installer and documentation are **MIT licensed © 2026 HunNingTuu** — see [LICENSE](LICENSE).
- RE-UE4SS (MIT, © 2022 Narknon and contributors) and ModMenu v1.4.0 (MIT, © 2026 Matthew arvidson) remain under their original licenses. See [NOTICE.md](NOTICE.md) and the license files shipped with each component.

## Disclaimer

This is an unofficial, non-commercial fan project for private sessions with friends and learning about UE4SS modding. It is not affiliated with or endorsed by the game’s developer/publisher, Steam/Valve, Nexus Mods or Thunderstore. Use it responsibly and follow the game’s rules and the laws that apply to you. The author is not responsible for account penalties, corrupted saves, online instability or other damage arising from use of the mod.
