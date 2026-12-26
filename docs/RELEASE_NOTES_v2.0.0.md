# TJ20Plus v2.0.0 — 20-player rooms & late join

_ALL PASSENGERS BUCKLE UP_ Steam Demo multiplayer mod. Tested on game build **v1.0.0-27472029** (AppID `5734740`).

## What's new / 更新内容

- **Game-styled bilingual panel** — navy/coral palette matching the game; complete Simplified Chinese and English text, Auto/中文/English selection.
- **Rebindable hotkey** — default **F3**; choose F1–F12, A–Z, 0–9 or Space from the panel. Esc cancels. Saved across restarts.
- **Non-blocking Apply** — the signature-checked helper now runs in a background thread; the panel updates immediately.
- **Autosaved settings** — `limit`, `language` and `hotkey` in `config.txt`; old v1 numeric configs migrate automatically.
- **Open source** — full EN/ZH guides, helper source, architecture/test notes, MIT license, third-party notices, issue/PR templates and Windows validation workflow.
- **Unchanged core** — limit 6–20 (default 20), applied to both `FOnlineSessionSettings.NumPublicConnections` and `GameSession.MaxPlayers` in memory only; signature checks before and after writing.

## Download / 下载

Download **`TJ20Plus-v2.0.0.zip`** below and verify it against **`TJ20Plus-v2.0.0.zip.sha256`**.

1. Fully exit the game.
2. Extract the ZIP outside the game folder and run **`Install.bat`**.
3. Launch through Steam and press **F3**.

完全退出游戏 → 解压 ZIP → 双击 `Install.bat` → 从 Steam 启动游戏 → 按 **F3**。

The ZIP is self-contained: it bundles the official RE-UE4SS v4.0.0 loader plus the mod, uninstaller, helper source, licenses and bilingual documentation. **No Thunderstore package** is provided — see the README for why.

## Verified

- Auto-applies 20 at launch and reads both limits back.
- F3 open/close, complete Chinese and English panel rendering, real-mouse language switching and Apply/Reset 20.
- Rebind hotkey (F3→F2/F4→…), old key disabled, Esc cancel, persistence across restart.
- Asynchronous Apply triggers exactly one helper call; test hooks removed from the installed clean build; installer/uninstaller smoke-tested.
- **Limitation:** only one Steam account was available locally. Above-6-player sessions and late join with a second authenticated Steam account were not exercised end-to-end. The mod removes both 6-seat gates the game uses; please report your real multi-account results in Issues.

See [README.md](https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod#readme), [中文说明](https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod/blob/main/README.zh-CN.md) and [docs/TEST_REPORT.md](https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod/blob/main/docs/TEST_REPORT.md).

## Credits & license

Original TJ20Plus code, helper, installer and docs: **HunNingTuu** — MIT License © 2026 HunNingTuu.  
Third-party: RE-UE4SS v4.0.0 (MIT, © 2022 Narknon and contributors); ModMenu Framework v1.4.0 (MIT, © 2026 Matthew arvidson; local theme/input changes by HunNingTuu). See `NOTICE.md` and bundled licenses.

Unofficial fan project; not affiliated with or endorsed by the game’s developer/publisher, Valve/Steam, Nexus Mods or Thunderstore.
