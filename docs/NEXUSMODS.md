# Nexus Mods 上传规范与发布清单 / Publishing on Nexus Mods

**English** | [简体中文](#中文)

Target page: <https://www.nexusmods.com/games/allpassengersbuckleup/mods>
Mod: **TJ20Plus v4.2.0** · Author: **HunNingTuu** · Licence: **MIT**

---

## 1. Compliance checklist / 合规清单

| # | Nexus Mods requirement | How this build satisfies it |
|---|---|---|
| 1 | ZIP or 7z recommended; `.rar` causes false positives | Standard deflate ZIP created with `/` separators, no password, no self-extracting stub |
| 2 | **No nested archives** — an inner `.zip` cannot be scanned | RE-UE4SS v4.0.0 is **extracted** into `TrashJet\Binaries\Win64\`; no `.zip`/`.7z`/`.rar` inside either mod ZIP |
| 3 | No password protection | None |
| 4 | Archive previewable by the scanner | Standard ZIP; `tools\package-nexus.ps1` writes entries explicitly |
| 5 | Root mirrors the game root ("pack it relative to the game base folder" — the official Vortex packaging rule) | `TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\Scripts\main.lua`; no extra wrapper folder, no `fomod`/`Submodule.xml`; user merges `TrashJet` into the game root |
| 6 | No `.bat`/`.ps1` installer executables in the mod file | "NexusClean" layout; `Install.bat`/`Install.ps1` stay on GitHub only |
| 7 | README / documentation | Bilingual `README_INSTALL.txt` at the ZIP root, plus the Nexus page description |
| 8 | Copyright and credits | `LICENSE.txt` (MIT), `CREDITS.txt`, `ue4ss\LICENSE`, `ModMenu\LICENSE`, `NOTICE.md` on GitHub |
| 9 | No game files / extracted assets | Only original Lua/C# code and MIT-licensed third-party components |
| 10 | No internet access, telemetry, auto-update | Fully offline; the helper only reads/writes local game process memory |
| 11 | EXE files need source + build steps for review | `TJ20Helper.exe` ← `helper_src\TJ20Helper.cs` + [`SOURCE_AND_BUILD.md`](SOURCE_AND_BUILD.md); see §5 |
| 12 | 2026 AI policy: AI-assisted content must be disclosed | "AI disclosure" section in the page description, `CREDITS.txt` and the Nexus AI disclosure field |
| 13 | No persistent-multiplayer disruption | Memory-only patch on the host; no server-side or save-file changes |
| 14 | Single file ≤ 5 GB | Both ZIPs are ~10–30 MB |

### Vortex / Mod Manager Download — verified state (2027-01-02)

**This game is not Vortex-supported.** Nexus game ID `11544` (`allpassengersbuckleup`) has no
official or community Vortex **game extension**, so its mod pages do **not** render a
"Mod Manager Download" / "Vortex" button. A direct check of an existing mod's Files tab
(<https://www.nexusmods.com/allpassengersbuckleup/mods/4?tab=files>) shows **only
"Manual download"**, plus "Preview file contents" and "Version history". All 9 mods in
this game's index are installed by hand ("extract `TrashJet` to game root", "merge the
TrashJet folder"), and the site-wide "Supported by Vortex" filter matches nothing here.

Why: Vortex does not auto-detect games — a JavaScript game extension must be written for
each title (Nexus staff: "Vortex is not magic. It cannot suddenly support new games
unless someone writes a JavaScript extension for the game"). A community extension page
states the rule verbatim: "Tyranny has no official Vortex support, so Nexus shows no
**Mod Manager Download** button for Tyranny mods." The "Download App" header link is a
different, discontinued product (Nexus Mods App development stopped 2026-01-14); the
"Supported by Vortex" checkbox is a site-wide filter, not proof of support for this game.

Consequences for this release:

- The **supported flow is Manual Download → extract → merge `TrashJet` → launch → F3**,
  exactly what `README_INSTALL.txt` describes. Do not tell users to look for a Vortex button.
- The archive **is** Vortex-compatible in *layout*: it is packed relative to the game base
  folder, which is Nexus's own "How to make your mods Vortex compatible" rule. If a game
  extension is published later, the package needs no structural change.
- Even with a future extension, Vortex deploys via hard links from a staging folder. The
  bundled loader (`dwmapi.dll`, `UE4SS.dll`), the shared `mods.txt`, and UE4SS writing
  configs/logs into `ue4ss\` are exactly the kind of files that cause deployment conflicts
  and "External changes" warnings. That is why this game's existing mods use manual install
  and ask users to back up `mods.txt`. Do not promise Vortex management of the loader.
- If an extension ever appears, note that Nexus only shows the manager button for a
  **single main file** or a file explicitly marked as the "main Vortex file". Our two files
  (Full + Clean) would need the Full file marked accordingly.

### Why not just upload the GitHub release ZIP?

The GitHub `TJ20Plus-v4.2.0.zip` is an installer package: it has its own top-level
`TJ20Plus-v4.2.0\` folder, bundles `redist\UE4SS_v4.0.0.zip` as a **nested
archive**, and contains `Install.bat`/`Install.ps1`. Uploading it as-is would
trigger "nested archives" rejection and likely quarantine, and it would not
install correctly by merging folders. `tools\package-nexus.ps1` converts the
same sources into the Nexus layout instead.

---

## 2. Files to upload / 上传文件

Create the mod page, then upload **two** files (Nexus allows multiple files;
mark the Full one as the latest/main version):

### Main file — `TJ20Plus-v4.2.0-NexusFull-UE4SS.zip`

- **File name / version:** `4.2.0`
- **Category:** Miscellaneous (or the closest gameplay category)
- **Short description:** "Full / all-in-one: includes RE-UE4SS v4.0.0. Extract, merge `TrashJet` into the game root, press F3."
- **Mark as latest version:** yes

### Optional file — `TJ20Plus-v4.2.0-NexusClean.zip`

- **Short description:** "Mod only, for users who already have RE-UE4SS v4.0.0. Back up `mods.txt` before merging if you use other UE4SS mods."
- **Mark as latest version:** no (optional / update file)

### Do **not** upload

`TJ20Plus-v4.2.0-Nexus-Source.zip` belongs on the GitHub Release (source link
for staff review). `*.sha256` and `SHA256SUMS.txt` are for the release page,
not the mod files section.

### Internal structure (both mod ZIPs)

```text
README_INSTALL.txt            bilingual install / use / uninstall / FAQ
LICENSE.txt                   MIT
CREDITS.txt                   third-party credits, permissions, AI disclosure
TrashJet\
  Binaries\
    Win64\
      dwmapi.dll              (Full only)
      ue4ss\
        UE4SS.dll, LICENSE, UE4SS-settings.ini, UE4SS_SDK_Backends\  (Full only)
        Mods\
          mods.txt            "TJ20Plus : 1" + UE4SS defaults
          ...UE4SS default mods...  (Full only)
          TJ20Plus\
            enabled.txt
            config.txt
            Scripts\
              main.lua, SaveManager.lua
              bin\TJ20Helper.exe
              lib\AppleUI.lua, LICENSE-ModMenu.txt
              lib\ModMenu\... (including LICENSE)
```

`README_INSTALL.txt` warns users who already run other UE4SS mods to back up
`mods.txt` and add their lines back (or copy only `TJ20Plus` and add
`TJ20Plus : 1` manually). `enabled.txt` also enables the mod.

---

## 3. Page settings / 页面设置

- **Title:** `TJ20Plus - 20 Player Limit, Late Join & Save Manager (F3 Panel)`
- **Brief Overview / short description:** "Raise the lobby limit from 6 to 6–20 in-game with an F3 panel, keep in-progress flights joinable, and manage six save slots. Bilingual, open source (MIT), offline. Includes UE4SS v4.0.0 in the Full file."
- **Category:** Miscellaneous
- **Tags:** `Multiplayer`, `UI`, `Quality of Life`, `Bilingual`, `AI Assisted` (only if you want to declare AI-assisted docs/translation)
- **Requirements → Other:** `RE-UE4SS v4.0.0` — <https://github.com/UE4SS-RE/RE-UE4SS> — "Bundled in the Full file; only needed for the Clean file"; `ALL PASSENGERS BUCKLE UP Steam Demo build 1.0.0-69052845 or 1.0.0-27472029`
- **Documentation:** upload/paste `README_INSTALL.txt` content
- **Permissions:** uploading/modification/conversion allowed with credit (MIT); asset use — original files only; AI training — allowed for MIT files only; donation points — not requested
- **Credits field:** HunNingTuu (author); UE4SS team, Narknon and contributors (RE-UE4SS v4.0.0, MIT); Matthew "arvidson" (ModMenu Framework v1.4.0, MIT); the developers of ALL PASSENGERS BUCKLE UP
- **AI disclosure field:** see [`NEXUSMODS_PAGE.bbcode`](NEXUSMODS_PAGE.bbcode) § AI disclosure
- **Images:** use `docs\screenshots\panel-v4.2.0-new-build-zh.jpg` (cropped, no account name) and the other screenshots; all are read-only captures of the running game, no account identifiers

Ready-to-paste BBCode for the long description: [`NEXUSMODS_PAGE.bbcode`](NEXUSMODS_PAGE.bbcode).
It follows the recommended order: **what it does → installation & requirements → usage → credits**.

---

## 4. Integrity / 校验

`tools\package-nexus.ps1` writes a `.sha256` sidecar for every ZIP and a
`SHA256SUMS.txt`. Put the main file's hash in the page description (Security
section) so downloaders can verify:

```powershell
certutil -hashfile .\TJ20Plus-v4.2.0-NexusFull-UE4SS.zip SHA256
```

The GitHub Release `v4.2.0-nexusmods` also attaches the identical ZIPs and
sidecars, so the Nexus page can link to the exact same artefacts.

---

## 5. If the file is quarantined / 被隔离时的申诉

Nexus auto-quarantines archives containing compiled code (`.exe`/`.dll`).
`TJ20Helper.exe`, `UE4SS.dll` and `dwmapi.dll` fall into that category; several
mods on this game show "Some suspicious files" for the same reason. Prepare:

- Source repository: <https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod>
- Exact source file: `helper_src/TJ20Helper.cs`; build command and verification in [`SOURCE_AND_BUILD.md`](SOURCE_AND_BUILD.md)
- SHA-256 sidecars and the note that everything runs 100% offline

Email template to `support@nexusmods.com`:

```text
Subject: Quarantine review - TJ20Plus v4.2.0 (All Passengers Buckle Up)

Hello,

My upload "TJ20Plus - 20 Player Limit, Late Join & Save Manager" was
auto-quarantined because it contains compiled code. Please review it.

- Mod page: <Nexus mod page URL>
- Files: TJ20Plus-v4.2.0-NexusFull-UE4SS.zip (contains RE-UE4SS v4.0.0
  dwmapi.dll / UE4SS.dll, MIT) and TJ20Plus-v4.2.0-NexusClean.zip
- The only executable written by me is TJ20Helper.exe (C#, .NET Framework
  4.x). Full source:
  https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod/blob/main/helper_src/TJ20Helper.cs
- Build instructions:
  https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod/blob/main/docs/SOURCE_AND_BUILD.md
  (one-line build: tools\build.ps1, csc.exe /optimize+ /target:exe)
- Source-only archive: TJ20Plus-v4.2.0-Nexus-Source.zip on the GitHub
  Release v4.2.0-nexusmods
- SHA-256 sidecars are attached to that release and in the page description.
- The mod is fully offline: no network calls, no telemetry, no auto-updater,
  no downloader, no password-protected or nested archives. It patches only
  in-memory values and writes .tjsave files inside the mod folder.

Thank you,
HunNingTuu
```

---

## 中文

**目标页面**：<https://www.nexusmods.com/games/allpassengersbuckleup/mods>

N 网该游戏区没有 Vortex 扩展，现有模组一律采用「压缩包按游戏根目录相对路径打包，解压后把 `TrashJet` 文件夹合并进游戏根目录」的手工安装方式。因此本构建把 `TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\` 放在压缩包根下，并在根放 `README_INSTALL.txt`／`LICENSE.txt`／`CREDITS.txt`。

**关键合规点**：ZIP 不加密、不用 `.rar`；UE4SS 官方包必须先解包（N 网明令禁止包内嵌压缩包，否则直接被拒）；不含 `Install.bat`/`Install.ps1`（含脚本/EXE 的安装器会被隔离审查，该游戏区已有 "NexusClean" 做法）；`mods.txt` 含 `TJ20Plus : 1` 且 README 明确提示已有其他 UE4SS 模组的用户先备份合并；`TJ20Helper.exe` 的 C# 源码与编译步骤公开，供审查；在页面与 `CREDITS.txt` 写明 AI 辅助声明、MIT 许可与第三方致谢（UE4SS v4.0.0 MIT、ModMenu v1.4.0 MIT）。

**上传两个文件**：主文件 `TJ20Plus-v4.2.0-NexusFull-UE4SS.zip`（自带 UE4SS，勾选最新版本），可选文件 `TJ20Plus-v4.2.0-NexusClean.zip`（已有 UE4SS 的用户）。源码包 `TJ20Plus-v4.2.0-Nexus-Source.zip` 只放 GitHub Release，作为审查用源码链接。页面设置、BBCode 文案、被隔离申诉邮件模板与校验方法见上文及 [`NEXUSMODS_PAGE.bbcode`](NEXUSMODS_PAGE.bbcode)、[`SOURCE_AND_BUILD.md`](SOURCE_AND_BUILD.md)。
