# 分享、发布与维护清单

本仓库由作者 **HunNingTuu** 维护并开源在 GitHub：

**https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod**

> GitHub 的实际登录名是 `k694631546-sketch`，显示名称与所有作者署名统一为 **HunNingTuu**；第三方组件的原作者署名不改变，详见 [NOTICE.md](../NOTICE.md)。

## 1. 发布包应该包含什么

运行 `powershell -NoProfile -ExecutionPolicy Bypass -File tools\package.ps1` 生成 `dist\TJ20Plus-v4.2.0.zip`。发布 ZIP 包含：

- `Install.bat` / `Install.ps1` / `Uninstall.bat` / `Uninstall.ps1`
- `tools\common.ps1`, `tools\build.ps1`, `tools\package.ps1`
- `mod\TJ20Plus\`（整个目录，含自绘 `lib\AppleUI.lua`、`Scripts\SaveManager.lua` 与内置 MIT ModMenu 依赖及许可证）
- `helper_src\TJ20Helper.cs`（辅助程序源码）
- `redist\UE4SS_v4.0.0.zip`（官方发布包，含其 LICENSE）与 `redist\LICENSE-UE4SS.txt`
- `README.md`（完整英文）、`README.zh-CN.md`（完整中文）
- `LICENSE`, `NOTICE.md`, `CHANGELOG.md`, `CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`
- `docs\TEST_REPORT.md`, `docs\ARCHITECTURE.md`, `docs\SHARING.md`, `docs\ModMenu-LOCAL-CHANGES.md`, `docs\RELEASE_NOTES_v4.2.0.md`
- `docs\screenshots\panel-glass-v3.2-zh.jpg`（v3.2 外观页历史实机截图，截于 v3.2.0；v4.0.0 保留该外观并新增三栏标签；v4.2.0 的随时存档／读档回机场已由用户实机确认可用，但本历史截图不展示存档页），新增实机截图 `docs\screenshots\panel-v4.2.0-new-build-zh.jpg`（新版 F3 面板显示生效 20 人；已裁掉底部含账号名的状态栏，仅保留面板与游戏界面）、`airport-loaded-v4.2.0-new-build-zh.jpg`（用户主动读档后回到机场，$3,477；仅游戏 HUD，无账号名），以及历史截图 `panel-f3.jpg`、`panel-f3-en.jpg`

发布前运行 `tools\package.ps1`；它还会拒绝意外的 `dev_command.txt`，并检查 `main.lua` 不含测试钩子。

**不要**把以下内容上传到 Issue、仓库或网盘分享包：

- 游戏 exe、pak、资源提取物、对象转储；
- 含自己或他人 Steam 账号名/ID 的未裁剪截图或邀请链接（仓库截图只截取了面板）；
- `_work` 开发目录、调试 Probe/DevTools、测试 helper；
- `*.log`、`dev_command.txt`、`dist/` 构建产物（`.gitignore` 已忽略，GitHub Release 单独附 ZIP）。

## 2. 首次推送仓库

本机 git / gh 路径（未加入默认 PATH 时）：

```powershell
$git = 'C:\Program Files\Git\cmd\git.exe'
$gh  = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GitHub.cli_Microsoft.Winget.Source_8wekyb3d8bbwe\bin\gh.exe"
```

仓库内已配置 `.gitignore`、`.gitattributes`、`.editorconfig`、Issue 表单、PR 模板与 GitHub Actions 工作流。在仓库根目录：

```powershell
& $git init -b main
& $git config user.name "HunNingTuu"
& $git config user.email "277420722+k694631546-sketch@users.noreply.github.com"
& $git add .
& $git commit -m "TJ20Plus v2.0.0: open-source 20-player and late-join mod"
& $gh repo create k694631546-sketch/all-passengers-buckle-up-20-player-mod --public --source=. --remote=origin --push --description "ALL PASSENGERS BUCKLE UP Demo multiplayer mod: raise the room limit from 6 to 20 (in-game F3 panel) and let friends join flights already in progress. | 《ALL PASSENGERS BUCKLE UP》Demo 多人模组：6–20 人房间上限可调，支持中途加入。"
& $git tag -a v2.0.0 -m "TJ20Plus v2.0.0"
& $git push origin v2.0.0
```

仓库 Topics（GitHub 网页或 `gh repo edit --add-topic`）：

```text
all-passengers-buckle-up, multiplayer-mod, ue4ss, ue4ss-mod, steam-demo,
20-players, join-in-progress, save-manager, unreal-engine-5, game-mod, windows
```

## 3. 创建 GitHub Release

```powershell
# 先生成并记录哈希
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\package.ps1
$zip = 'dist\TJ20Plus-v4.2.0.zip'
$hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
"$hash  TJ20Plus-v4.2.0.zip" | Set-Content -LiteralPath "$zip.sha256" -Encoding ASCII

# 创建 release 并上传 ZIP 与校验文件
& $gh release create v4.2.0 $zip "$zip.sha256" --verify-tag `
  --title "TJ20Plus v4.2.0 — Updated Game Build & Stutter Fix" `
  --notes-file docs\RELEASE_NOTES_v4.2.0.md
```

也可在 GitHub 网页 **Releases → Draft a new release** 选择标签 `v4.2.0`，标题与说明复制 [RELEASE_NOTES_v4.2.0.md](RELEASE_NOTES_v4.2.0.md)，并上传 `dist\TJ20Plus-v4.2.0.zip` 与 `.sha256`。**不要把 ZIP 自身的哈希写进 ZIP 内**；哈希写在 Release 说明、`.sha256` 附件和最终回复中即可。v3.1.0 与 v2.0.0 的说明保留在各自的 RELEASE_NOTES 文件中作为历史记录。

发布后确认：

- Release 页面附件可下载且 SHA-256 与 `.sha256` 一致；
- 仓库主页能正确显示中英文 README 与徽章；
- Actions 的 `Validate mod package` 工作流在 `main` 上通过；
- Issues、私密漏洞报告已开启。

## 4. 版本/兼容性声明模板

```text
TJ20Plus v4.2.0 — Updated Game Build & Stutter Fix
Highlights: dual signature-checked build profiles; fixes capacity patch and saves/load on the 2027-01-01 update; bounded asynchronous retries stop update-related frame-loop stutters; keeps 6-slot saves, F3 glass panel and late-join capacity
Game builds tested: v1.0.0-69052845 (UE 5.8 CL 58210709, current) and v1.0.0-27472029 (previous) — Steam Demo, AppID 5734740
Loader: RE-UE4SS v4.0.0 (bundled, MIT)
UI framework: self-contained AppleUI (MIT) with real UMG BackgroundBlur; ModMenu v1.4.0 (MIT) input backend
Artifact SHA-256: <从发布 ZIP 与 .sha256 附件填写实际值>
```

每次游戏更新后请重新验证并在 CHANGELOG 标注新的 build 号；helper 的签名保护会在未适配版本拒绝写入，这是有意的安全设计，不要绕过。v4.2.0 起自动重试最多三次（5/20/60 秒）且全部异步，失败后停止；不要把重试改回同步。

## 5. 关于 Thunderstore / r2modman / “雷霆管理器”

- Thunderstore 包需要目标游戏有相应社区，且多数 UE 游戏按 BepInEx 插件路径部署；制作时未查到该 Demo 的 Thunderstore 社区，本模组是 UE4SS 格式，不是 BepInEx 插件。
- 因此**不**提供 Thunderstore 包，也不宣称管理器可直接安装。把 GitHub Release 的 ZIP 作为本地安装包分享，双击 `Install.bat` 是最可靠、离线可用的方式。
- 若未来该 Demo 获得官方支持的 Thunderstore 社区且支持 UE4SS 布局，可复用本项目的 `NOTICE.md`、`README.md` 与 ZIP 结构提交；请先核对平台规范。

## 6. 分享文案（可直接复制）

**中文：**

> 给《ALL PASSENGERS BUCKLE UP》Demo 做了个开源多人模组 TJ20Plus：按 F3 打开 Apple iOS 风格玻璃拟态面板，房间上限可从 6 人调到 6–20 人（默认 20），同时放大 Steam 大厅与游戏内两个人数限制，保留进行中航班的空位，让朋友可以中途加入。带真实背景模糊、浅色／深色／自动主题、玻璃透明度滑块、**20%–300% 整体缩放与拖动顶部移动**、六槽位存档（v4.2.0 起休息室、机场、航班途中均可存档；读取先备份，再回到存档当天的机场并恢复关键数值）、中英双语、改快捷键、自动保存、离线一键安装（自带 UE4SS v4.0.0）和完整源码/MIT 许可。已实测面板、应用、改键、滑块、缩放与拖动等；随时存档与原生读档回存档当天机场已在旧版与 2027-01-01 新版由用户实机验证可用；v4.2.0 已适配新版并修复更新后卡顿，6 人以上真机联机仍建议先 8–10 人测试。下载：https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod/releases/latest

**English:**

> I built TJ20Plus, an open-source multiplayer mod for the ALL PASSENGERS BUCKLE UP demo. Press F3 for an Apple iOS-inspired glass panel and raise the room limit from 6 to up to 20 players (default 20). It lifts both the Steam lobby and GameSession limits so in-progress flights with free seats stay joinable. Real backdrop blur, light/dark/auto themes, a glass opacity slider, a 20%–300% whole-panel size slider and header-drag positioning, a six-slot save manager (since v4.2.0 saves work in the lounge, airport or in flight; Load backs up first and returns to the saved day’s airport with its key values), bilingual English/Simplified Chinese UI, rebindable hotkey, autosaved config, bundled UE4SS v4.0.0 offline installer and full source under MIT. Download: https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod/releases/latest

**Nexus Mods（已制作上传包，页面文案见 `docs/NEXUSMODS_PAGE.bbcode`）：**

**Title:** TJ20Plus - 20 Player Limit, Late Join & Save Manager (F3 Panel)

**Short description:** Raise the lobby limit from 6 to 6–20 in-game with an F3 panel, keep in-progress flights joinable, and manage six save slots. Bilingual, open source (MIT), offline. Includes UE4SS v4.0.0 in the Full file.

**Credits:** TJ20Plus code, helper, installer and documentation by **HunNingTuu**. Includes RE-UE4SS v4.0.0 (MIT, Narknon and contributors) and ModMenu Framework v1.4.0 (MIT, Matthew arvidson; local modifications by HunNingTuu).

## 7. Nexus Mods 上传格式（v4.2.0-nexusmods）

N 网该游戏区没有 Vortex 扩展，现有模组统一采用「压缩包按游戏根目录相对路径打包，解压后把 `TrashJet` 文件夹合并进游戏根目录」的手工安装方式；N 网同时禁止包内嵌压缩包、加密包与含 `.bat`/`.ps1` 的安装器。因此 `docs/SHARING.md` 第 1 节描述的 GitHub 安装包**不能**直接上传 N 网。

用 `tools\package-nexus.ps1` 从同一份源码生成 `dist\nexus\` 下三个文件（可由 `.github/workflows/validate-nexus.yml` 复现校验）：

| 文件 | 用途 |
|---|---|
| `TJ20Plus-v4.2.0-NexusFull-UE4SS.zip` | N 网主文件：含已解包的 RE-UE4SS v4.0.0 |
| `TJ20Plus-v4.2.0-NexusClean.zip` | N 网可选文件：仅模组，供已装 UE4SS 的用户 |
| `TJ20Plus-v4.2.0-Nexus-Source.zip` | GitHub Release 附件：源码/文档，供 N 网隔离审查 |

三个 ZIP 与 `.sha256`、`SHA256SUMS.txt` 一起上传到 Release `v4.2.0-nexusmods`（不要设为 Latest，避免掩盖 v4.2.0 主 Release）。压缩包根含双语 `README_INSTALL.txt`、`LICENSE.txt`、`CREDITS.txt`，下载者按 README 三步合并 `TrashJet` 后按 F3 即可。页面设置、BBCode 文案、权限与 AI 声明、被隔离申诉邮件模板见 `docs/NEXUSMODS.md`；辅助程序源码与编译步骤见 `docs/SOURCE_AND_BUILD.md`。
