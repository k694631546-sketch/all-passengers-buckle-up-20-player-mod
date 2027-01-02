# Nexus Mods 发布包 / Nexus Mods Release Kit

**English** | [简体中文](#中文)

This folder is the open-source companion to the **Nexus Mods** build of
[TJ20Plus v4.2.0](https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod).
It contains everything needed to reproduce, verify and publish the mod on
<https://www.nexusmods.com/games/allpassengersbuckleup/mods>.

## Why a separate Nexus build?

The normal GitHub release ZIP is an **offline installer package**: it contains
`Install.bat` / `Install.ps1`, a nested `redist\UE4SS_v4.0.0.zip`, source trees
and the full documentation set. That layout is great for double-click installs,
but it does **not** match how mods are distributed on Nexus Mods for this game:

| Rule (Nexus Mods) | GitHub installer ZIP | Nexus build |
|---|---|---|
| Archive root mirrors the game root (`TrashJet\...`) | ❌ own folder structure | ✅ |
| No nested archives (`.zip` inside `.zip`) | ❌ bundles UE4SS zip | ✅ UE4SS extracted |
| No installer `.bat` / `.ps1` executables in the mod file | ❌ | ✅ "NexusClean" style |
| Plain previewable ZIP, `/` separators, no password | ✅ | ✅ |
| README / licence / credits at the archive root | ✅ | ✅ |
| Manual "merge `TrashJet` into game root" install | ❌ | ✅ |

The Nexus build is therefore **not a repackaging of the GitHub ZIP**: it is a
layout conversion produced from the same source files by `tools\package-nexus.ps1`.

## Files produced

Run from the repository root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\package-nexus.ps1
```

| File in `dist\nexus\` | Nexus role | Contents |
|---|---|---|
| `TJ20Plus-v4.2.0-NexusFull-UE4SS.zip` | **Main file** (recommended) | `TrashJet\` tree including extracted RE-UE4SS v4.0.0 (`dwmapi.dll`, `ue4ss\UE4SS.dll`, defaults), the `TJ20Plus` mod folder, `mods.txt`, `enabled.txt`, README/licence/credits |
| `TJ20Plus-v4.2.0-NexusClean.zip` | Optional file for existing UE4SS users | Same mod folder + `mods.txt`, **no** loader binaries |
| `TJ20Plus-v4.2.0-Nexus-Source.zip` | GitHub Release / staff review | All Lua + C# sources, licences, docs and build scripts; **no** exe/dll/nested archives |
| `*.sha256`, `SHA256SUMS.txt` | Integrity | SHA-256 of each ZIP (kept outside the archives) |

Both downloadable mod ZIPs have **the same in-game behaviour** and the same
`README_INSTALL.txt`. A user downloads exactly one of them.

## Install (what a downloader sees)

1. Fully exit the game.
2. Extract the ZIP to any normal folder (not into the game folder).
3. Copy the `TrashJet` folder into the game root
   `...\steamapps\common\ALL PASSENGERS BUCKLE UP Demo\` and let Windows merge.
4. Launch through Steam and press **F3**.

See [`README_INSTALL.txt`](README_INSTALL.txt) for the full bilingual,
step-by-step instructions, usage, uninstall and troubleshooting, and
[`CREDITS.txt`](CREDITS.txt) for licences, permissions and the AI disclosure.

## Publishing checklist

See [`docs/NEXUSMODS.md`](../docs/NEXUSMODS.md) for the compliance checklist,
page settings, permissions, file descriptions and the quarantine appeal
template. Ready-to-paste BBCode page text lives in
[`docs/NEXUSMODS_PAGE.bbcode`](../docs/NEXUSMODS_PAGE.bbcode). Build steps for
the compiled helper are in [`docs/SOURCE_AND_BUILD.md`](../docs/SOURCE_AND_BUILD.md).

## Compliance notes

- **Use Manual Download, not Vortex.** This game (Nexus game ID `11544`) has no
  Vortex game extension, so its Files tabs show only a "Manual download" button
  (verified on <https://www.nexusmods.com/allpassengersbuckleup/mods/4?tab=files>).
  Vortex needs a JavaScript game extension per title; the "Supported by Vortex"
  checkbox in the mod index is a site-wide filter, not support for this game, and
  the header's "Download App" refers to the discontinued Nexus Mods App. See
  [`docs/NEXUSMODS.md`](../docs/NEXUSMODS.md) for the full verification.
- Existing mods all use manual "merge `TrashJet` into the game root" installation.
  The archive root therefore mirrors the game root, which is also Nexus's official
  "pack it relative to the game base folder" rule for Vortex-compatible archives —
  so the layout is future-proof if a game extension is ever written.
- `mods.txt` carries `TJ20Plus : 1` plus UE4SS defaults. `README_INSTALL.txt`
  tells users with other UE4SS mods to back up and merge instead of overwriting.
- `TJ20Helper.exe` is a compiled, fully offline helper. Its C# source and build
  command are public (see `SOURCE_AND_BUILD.md`), which is what Nexus staff ask
  for when a file containing an EXE is auto-quarantined.
- No game exe, `.pak`, extracted assets, account names, network calls,
  telemetry, auto-updaters, password-protected or nested archives are included.

---

## 中文

本目录是 TJ20Plus v4.2.0 的 **N 网（Nexus Mods）发布格式**开源配套文件，用于可复现地生成、校验并上传 <https://www.nexusmods.com/games/allpassengersbuckleup/mods> 所需的成品。

GitHub 常规 Release ZIP 是「双击 `Install.bat` 安装」的离线安装包，内含嵌套的 `redist\UE4SS_v4.0.0.zip` 与安装脚本；而 N 网该游戏区的通行格式是「压缩包按游戏根目录的相对路径打包，解压后把 `TrashJet` 文件夹合并进游戏根目录」。N 网规则禁止压缩包内再套压缩包、禁止加密、含 exe/脚本安装包会被隔离审查。因此本套件用同一份源码重新排版成 N 网格式，而不是简单改后缀。

在仓库根目录执行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\package-nexus.ps1
```

生成：主文件 `...-NexusFull-UE4SS.zip`（自带已解包的 UE4SS v4.0.0）、可选文件 `...-NexusClean.zip`（供已装 UE4SS 的用户）、`...-Nexus-Source.zip`（源码与文档，供 GitHub Release 与 N 网审查），以及 `.sha256` 校验文件。

下载者只需：退出游戏 → 解压 ZIP 到任意文件夹 → 把 `TrashJet` 文件夹复制合并进游戏根目录 → Steam 启动按 **F3**。完整双语说明见 [`README_INSTALL.txt`](README_INSTALL.txt)，许可/致谢/AI 声明见 [`CREDITS.txt`](CREDITS.txt)。上传页面文案见 [`docs/NEXUSMODS_PAGE.bbcode`](../docs/NEXUSMODS_PAGE.bbcode)，合规清单与被隔离申诉模板见 [`docs/NEXUSMODS.md`](../docs/NEXUSMODS.md)，辅助程序源码与编译步骤见 [`docs/SOURCE_AND_BUILD.md`](../docs/SOURCE_AND_BUILD.md)。
