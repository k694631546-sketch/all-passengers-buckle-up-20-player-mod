# TJ20Plus v4.2.0 — Nexus Mods 上传格式 / Nexus Mods Release Format

适用游戏：ALL PASSENGERS BUCKLE UP **Steam Demo** `v1.0.0-69052845`（2027-01-01 更新）与 `v1.0.0-27472029` · 许可：MIT · 作者：HunNingTuu

这不是新版本的模组，而是 **v4.2.0 的 N 网（Nexus Mods）排版构建**：把同一份源码按 N 网该游戏区的约定重新打包，便于上传到 <https://www.nexusmods.com/games/allpassengersbuckleup/mods>。常规「双击 `Install.bat`」安装包仍在 [v4.2.0 Release](https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod/releases/tag/v4.2.0)。

## 下载哪个 / Which file to download

| 文件 | 用途 |
|---|---|
| **`TJ20Plus-v4.2.0-NexusFull-UE4SS.zip`** | **主文件**。没装过 UE4SS 就用它，已内含解包后的官方 RE-UE4SS v4.0.0 |
| `TJ20Plus-v4.2.0-NexusClean.zip` | 可选文件。已装 RE-UE4SS v4.0.0 的用户只需模组本体 |
| `TJ20Plus-v4.2.0-Nexus-Source.zip` | 源码／文档包：全部 Lua + C# 源码、脚本、文档，无 exe/dll，供审查与二次开发 |
| `*.sha256` / `SHA256SUMS.txt` | 完整性校验 |

两个模组 ZIP 的游戏内功能完全相同，**只下载其中一个**。

> **请用 N 网页面的「Manual download / 手动下载」按钮。** 该游戏（Nexus game ID 11544）没有 Vortex 游戏扩展，Files 页不会显示「Mod Manager Download / Vortex」按钮（已在 [现有 mod 的 Files 页](https://www.nexusmods.com/allpassengersbuckleup/mods/4?tab=files) 核实）；页面头的 "Download App" 是已停更的 Nexus Mods App，"Supported by Vortex" 是站点通用筛选项，都不是本游戏可用管理器的证据。详见 [`docs/NEXUSMODS.md`](NEXUSMODS.md)。

## 三步安装 / Install in 3 steps

1. **完全退出游戏**。
2. 把 ZIP 解压到任意普通文件夹（不要直接解压进游戏目录）。
3. 把解压出的 **`TrashJet`** 文件夹复制／合并进游戏根目录
   `...\steamapps\common\ALL PASSENGERS BUCKLE UP Demo\`，Windows 提示合并/替换时确认。
   **从 Steam 启动游戏，按 F3** 打开面板。

> 已启用其他 UE4SS 模组：合并前先备份 `TrashJet\Binaries\Win64\ue4ss\Mods\mods.txt`，合并后把原有模组行补回去；或只复制 `TJ20Plus` 文件夹并手动在 `mods.txt` 加 `TJ20Plus : 1`。包内 `README_INSTALL.txt` 有完整中英双语图文步骤、功能用法、卸载与排错。

按 F3 后：联机页输入 6–20 点「应用设置」；房主应用后需离开旧房间重新创建「公开航班」才能在 Steam 上生效；存档页六槽位；外观页主题/语言/改键/透明度；顶部滑块 20%–300% 缩放、拖标题栏移动。

## 与 GitHub 安装包的区别（N 网合规）

- 压缩包根按**游戏根目录相对路径**排版：`TrashJet/Binaries/Win64/ue4ss/Mods/TJ20Plus/Scripts/main.lua`；该游戏区没有 Vortex 扩展，现有模组都用「合并 TrashJet 文件夹」的手工安装。
- UE4SS 官方 ZIP **先解包**再打包 —— N 网明确禁止「包内嵌压缩包」，否则会被直接拒绝/隔离；不含加密、自解压包。
- 不含 `Install.bat` / `Install.ps1` 等安装器脚本，采用该游戏区通行的 "NexusClean" 做法，降低自动隔离风险。
- 根目录附 `README_INSTALL.txt`（中英双语）、`LICENSE.txt`（MIT）、`CREDITS.txt`（第三方致谢、授权、AI 辅助声明）。
- `mods.txt` 含 `TJ20Plus : 1`，`TJ20Plus\enabled.txt` 存在；不含日志、临时文件、开发钩子、游戏 exe/pak/素材、账号标识。
- `TJ20Helper.exe` 为纯本地离线辅助程序，C# 源码与构建步骤见 `docs/SOURCE_AND_BUILD.md`；若 N 网自动隔离，可按 `docs/NEXUSMODS.md` 的邮件模板申诉。
- 标准 ZIP（`/` 分隔符、可预览、无密码）、固定时间戳，重复构建字节一致；由 `.github/workflows/validate-nexus.yml` 自动重建校验。

## SHA-256

```text
5c090575c673e9a9d00fde5814beb068e42f4650c2a3b729d2c2512fcde769a9  TJ20Plus-v4.2.0-NexusFull-UE4SS.zip
65e6da46b51f80e75cfd3ce07bc9696401da670cef231f5aac1105cfce92986d  TJ20Plus-v4.2.0-NexusClean.zip
2da865e6407f9bf60535bde242afcfc8c592966d8b02f2617bef4d0538abbc0b  TJ20Plus-v4.2.0-Nexus-Source.zip
```

校验：`certutil -hashfile <文件> SHA256`

## 开源与文档

- 打包脚本：`tools/package-nexus.ps1`（`powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\package-nexus.ps1`）
- 发布套件说明：[`nexus/README.md`](../nexus/README.md)
- 合规清单、页面设置与申诉模板：[`docs/NEXUSMODS.md`](NEXUSMODS.md)
- 可直接粘贴的 N 网页面 BBCode：[`docs/NEXUSMODS_PAGE.bbcode`](NEXUSMODS_PAGE.bbcode)
- 源码与编译步骤：[`docs/SOURCE_AND_BUILD.md`](SOURCE_AND_BUILD.md)
- 第三方许可与本地修改：[`NOTICE.md`](../NOTICE.md)

---

## English

This is the **Nexus Mods-formatted build of TJ20Plus v4.2.0**, not a new mod version. The regular one-click installer release is at `v4.2.0`. **Use the "Manual download" button** — this game has no Vortex game extension, so no "Mod Manager Download" button exists on its Files tabs. Download `TJ20Plus-v4.2.0-NexusFull-UE4SS.zip` (main file, bundled RE-UE4SS v4.0.0) or `TJ20Plus-v4.2.0-NexusClean.zip` (mod only, for existing UE4SS users) — never both. Fully exit the game, extract the ZIP to any folder, merge the `TrashJet` folder into the game root `...\steamapps\common\ALL PASSENGERS BUCKLE UP Demo\`, launch through Steam and press **F3**. The included bilingual `README_INSTALL.txt` covers usage, uninstall and troubleshooting; back up `mods.txt` first if you use other UE4SS mods.

The archive root mirrors the game root (this game has no Vortex extension), UE4SS is extracted so there are no nested archives, and no installer scripts are shipped — all to satisfy Nexus Mods file rules. `LICENSE.txt` (MIT), `CREDITS.txt` (third-party credits, permissions, AI disclosure) and SHA-256 sidecars are included. Source-only ZIP and build instructions are provided for quarantine review.
