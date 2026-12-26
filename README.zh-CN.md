# ALL PASSENGERS BUCKLE UP — 20 人上限与中途加入模组（TJ20Plus）

[English](README.md) | **简体中文**

![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)
![Platform: Windows 10/11 x64](https://img.shields.io/badge/platform-Windows%2010%2F11%20x64-blue.svg)
![Game build: 1.0.0-27472029](https://img.shields.io/badge/game%20build-1.0.0--27472029-orange.svg)
![Latest release](https://img.shields.io/github/v/release/k694631546-sketch/all-passengers-buckle-up-20-player-mod)

**《ALL PASSENGERS BUCKLE UP》Steam Demo 的开源多人模组。**  
把房间人数上限从原版 **6 人**提高到 **6–20 人**（默认 **20 人**）；在游戏内按 **F3** 打开面板即可调整，并让后来者在还有空位时**中途加入已经起飞的航班**，不再因为 6 人上限提示“航班已满”。

> **English TL;DR:** An open-source UE4SS multiplayer mod for the Steam demo of _ALL PASSENGERS BUCKLE UP_. Press **F3** in game to raise the room limit from 6 up to **20** (default 20) and let friends **join flights already in progress** while seats are open. Extract the release ZIP, run `Install.bat`, launch through Steam. Full English guide: **[README.md](README.md)**.

![TJ20Plus v3.2 Apple 玻璃面板——简体中文，界面大小 77%](docs/screenshots/panel-glass-v3.2-zh.jpg)

*v3.2 界面实机截图（截于 v3.2.0；v3.2.1 布局完全相同）（浅色主题、界面大小 77%）：顶部「界面大小」滑块可整体缩放框体与文字；**直接拖动面板顶部即可移动面板**。旧版 v2 截图保留在 [panel-f3.jpg](docs/screenshots/panel-f3.jpg)（中文）与 [panel-f3-en.jpg](docs/screenshots/panel-f3-en.jpg)（英文）作为历史记录。*

## 快速开始

1. 从 [Releases](../../releases/latest) 页面下载 **`TJ20Plus-v3.2.1.zip`**。
2. **完全退出**《ALL PASSENGERS BUCKLE UP》。
3. 把 ZIP 解压到游戏目录以外的普通文件夹（例如桌面）。
4. 双击 **`Install.bat`**。
5. 从 Steam 启动游戏，按 **F3**。

发布 ZIP 是完整离线包：内含 **RE-UE4SS v4.0.0**、模组本体、一键卸载脚本、全部源码、许可证和使用说明。无需再单独下载加载器。

> **不提供 Thunderstore / 雷霆管理器安装包。** 该 Demo 没有对应的 Thunderstore 社区页，且 TJ20Plus 是 UE4SS 模组而不是 BepInEx 插件，硬套 Thunderstore 清单无法正确部署。请使用 ZIP + `Install.bat`。

## 功能一览

- **游戏内调节房间容量 6–20 人**：人数包含主机，默认 **20 人**。在面板输入数字后点「应用」；点「恢复 20 人」立即回到最大值。
- **真正的中途加入支持**：原版“航班已满”来自两个彼此独立的 6 人闸门——Steam 会话公开连接名额 `NumPublicConnections`，以及运行中的 `GameSession.MaxPlayers`。TJ20Plus 同时放大两处，使仍在进行中且尚有空位的航班继续可加入，而不会在第 6 人被卡住。
- **Apple iOS 原生感玻璃界面**：半透明磨砂玻璃面板、20–28 px 大圆角、1px 半透明高光描边、柔和多层阴影与真实 UMG `BackgroundBlur` 背景模糊；支持 **自动／浅色／深色** 主题并记住选择。主题颜色与材质平滑过渡，面板以克制的淡入＋缩放＋上移动效弹出。
- **可调玻璃透明度**：设置区新增「玻璃透明度」滑块（35%–95%），直接调节玻璃磨砂底色浓度；数值以 `glassopacity=` 自动保存到 `config.txt`，下次启动恢复。
- **整体缩放 20%–300%**：面板顶部右侧的「界面大小」滑块实时缩放整个面板——背景模糊、圆角、图标、输入框、文字与控件同步缩放，并显示当前百分比。范围 20%–300%（相对于 v3.1.0 的默认大小），数值以 `uiscale=` 自动保存、启动自动恢复。
- **拖动顶部自由移动**：按住面板顶部的标题区域拖动即可移动面板；顶部的「界面大小」滑块始终保持可见，不会因为放大后找不到或移出屏幕。整块面板在屏幕放得下时自动限制在屏幕内；超过屏幕尺寸时仍保证可从顶部滑块随时缩小。
- **完整中英双语界面**：默认「自动」跟随游戏语言；也可手动选「简体中文」或「English」，选择会被记住。
- **可自由改键**：支持 **F1–F12、A–Z、0–9、空格**；录制时按 `Esc` 取消。新按键立即生效，重启后保持。
- **应用上限不卡顿**：带签名校验的辅助程序在后台线程调用，应用时不会冻结游戏。
- **设置自动保存**：人数上限、界面语言、快捷键、主题、玻璃透明度与界面大小自动写入 `config.txt`，每次启动自动应用。
- **仅修改内存且强制验签**：不修改游戏 exe、pak 或存档。辅助程序写入前核对两处机器码签名，写入后回读验证；游戏更新导致签名不匹配时会明确报错，不会乱写内存。

## 已测试游戏版本

| 项目 | 内容 |
|---|---|
| 游戏 | 《ALL PASSENGERS BUCKLE UP》**Steam Demo** |
| 实测构建 | **v1.0.0-27472029**（主菜单右上角可见） |
| Steam AppID | `5734740` |
| 平台 | Windows 10 / 11 x64 |
| 模组加载器 | RE-UE4SS **v4.0.0**（发布 ZIP 已内置） |
| 模组版本 | TJ20Plus **v3.2.1** |
| 作者 | **HunNingTuu** — [@k694631546-sketch](https://github.com/k694631546-sketch) |

**不承诺兼容其他游戏构建。** 遇到未知版本时，原生辅助程序会拒绝打补丁；纯 Lua 的界面仍可打开。

## 使用方法

按 **F3**（或你改绑后的按键），面板会停靠在画面右侧。

> 面板当前打开时，直接**按住顶部标题区域拖动**即可移动。顶部「界面大小」滑块的范围为 **20%–300%**：框体、背景材质、图标和文字会成比例同步缩放；拖动时百分比实时更新，松开后自动保存。

### 1. 调整人数上限

1. 在人数上限输入框输入 **6–20** 的整数。
2. 点「应用」。状态先显示“正在应用设置…”，成功后显示“设置已生效：N 人。”
3. 点「恢复 20 人」可直接回到最大值。

当前 `GameSession` 对象会立即同步。**要让 Steam 房间列表显示新容量，请离开当前房间后重新创建航班**：点休息室里的「离开」回到主菜单，再点「创建航班」或「创建公开航班」。已经发布出去的 Steam 大厅不会原地重发容量。

### 2. 开启中途加入

1. 主机在面板里应用想要的上限（例如 20）。
2. 主机离开旧房间，重新创建一次**公开航班**。
3. 正常开始航班。
4. 想中途加入的朋友，在你飞行途中打开「查找航班」找到房间，或接受邀请。

提示：

- 人数上限**包含主机本人**。
- 调低上限**不会踢出**已经在线的玩家，只是不再允许新人占用剩余名额。
- 主机必须安装 TJ20Plus。进入 6 人以上房间的所有玩家都**强烈建议安装相同模组版本并使用相同游戏版本**；未安装模组的原版客户端加入 12–20 人房间的情况未经验证。
- 超过 6 人后的座位、任务、HUD、语音与带宽稳定性超出原版测试范围。建议先让 **8–10 人**试飞，再逐步组织 20 人航班。

### 3. 调整界面大小与位置（v3.2.1）

- **大小**：拖动面板顶部右侧的「界面大小」滑块，可在 **20%–300%** 间调整；框体、圆角玻璃、图标、文字和全部控件作为一个整体同步缩放。拖动时顶部标签实时显示百分比，松手后写入 `uiscale=`，重启游戏自动恢复。
- **移动**：在面板顶部标题区域按住鼠标左键拖动，即可把面板移到任意位置；拖动的是顶部空白／标题区域，不会误触关闭按钮或快捷操作。
- **边界保护**：整块面板在屏幕内放得下时会完整留在屏幕内；当放大到超过屏幕尺寸时，边界会自动保证顶部的「界面大小」滑块区域仍在屏幕内，随时可以缩小或再次拖动。
- 100% 即旧版默认大小；20% 最小、300% 最大。若想恢复默认位置，重开游戏即可；位置是临时布局（本次运行内保持），缩放百分比则会持久化保存。

### 4. 切换界面语言

在面板中选「自动」「简体中文」或「English」。当前选项以 iOS 风格强调色高亮，整块面板立即切换。手动选择会保存；选「自动」即可重新跟随游戏语言。自动模式只区分简体中文与英文：游戏语言为中文时用中文，其余语言回退英文，仍可手动选中文。

### 5. 修改快捷键

1. 点「修改快捷键」。
2. 提示出现后直接按新按键。
3. 支持 **F1–F12、A–Z、0–9、空格**；按 **Esc** 取消录制。

新快捷键立即生效并自动保存到 `config.txt`。

### 配置文件

面板写入的位置：

```text
...\ALL PASSENGERS BUCKLE UP Demo\TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\config.txt
```

默认内容：

```ini
limit=20
language=auto
hotkey=F3
theme=auto
glassopacity=72
uiscale=100
```

- `limit`：6–20 的整数。
- `language`：`auto`（跟随游戏）、`zh`（手动简体中文）或 `en`（手动英文）。
- `hotkey`：`F1`–`F12`、`A`–`Z`、`Zero`–`Nine`（主键盘数字行）或 `SpaceBar`；不支持的值回退到 `F3`。
- `theme`：`auto`（跟随 Windows 浅色／深色系统设置）、`light` 或 `dark`。
- `glassopacity`：玻璃面板不透明度，35–95 的整数（百分比）。
- `uiscale`：面板与字体整体缩放百分比，**20–300** 的整数（100 = 默认大小）。

可在关闭游戏后用记事本修改；平时直接使用面板即可。旧版 v1 的纯数字配置会自动迁移。

## 安装方法

### 方式 A：一键安装（推荐）

1. 从 [Releases](../../releases/latest) 下载 `TJ20Plus-v3.2.1.zip` 并解压。
2. 完全退出游戏。
3. 双击 `Install.bat`。
   - 自动查找 Steam 与该 Demo；
   - 若游戏尚未安装 UE4SS，则解压内置的官方 RE-UE4SS v4.0.0；
   - 复制模组到 `TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus`；
   - 在 `ue4ss\Mods\mods.txt` 顶部添加 `TJ20Plus : 1`，保留已有模组；
   - 升级时保留已有的 `config.txt`。
4. 从 Steam 启动游戏，按 **F3**。

若 Steam 在非默认位置或自动识别失败，在该文件夹的地址栏输入 `powershell` 回车，然后执行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1 -GameDir "D:\你的路径\steamapps\common\ALL PASSENGERS BUCKLE UP Demo"
```

### 方式 B：已有 UE4SS 的手动安装

1. 如尚未安装，从包内 `redist\UE4SS_v4.0.0.zip` 解压到游戏的 `TrashJet\Binaries\Win64\`，最终应有 `Win64\dwmapi.dll` 和 `Win64\ue4ss\`。已有可用 UE4SS 版本可保留。
2. 把整个 `mod\TJ20Plus` 文件夹复制到 `...\Win64\ue4ss\Mods\TJ20Plus`。
3. 打开 `...\Win64\ue4ss\Mods\mods.txt`，在**最顶部**添加：

   ```text
   TJ20Plus : 1
   ```

4. 确认存在 `Mods\TJ20Plus\enabled.txt`，并确认安全软件没有隔离 `Scripts\bin\TJ20Helper.exe`。
5. 从 Steam 启动游戏，按 **F3**。

**安装或更新后必须完全退出并重新启动游戏。** 只关闭面板不会重新加载 Lua。

`TJ20Helper.exe` 是用随附 [C# 源码](helper_src/TJ20Helper.cs)编译的小型未签名 .NET Framework 辅助程序，所以新下载的副本可能被 Windows SmartScreen 提醒。源码与可复现的构建脚本完全公开，供你审查或自行编译。

### 卸载

- 双击 **`Uninstall.bat`**：只移除 TJ20Plus 及 `mods.txt` 中对应条目，保留 UE4SS 与其他模组。
- 卸载 UE4SS：`Uninstall.bat -RemoveUE4SS`。这会删除整个 `ue4ss` 文件夹与 `dwmapi.dll`；若你还装着其他 UE4SS 模组请勿使用。
- 本模组从未改动磁盘上的游戏文件，因此不需要在 Steam 中“验证游戏文件完整性”。

## 验证情况：已验证与未验证的边界

我们在真实游戏上实测，而不是只做静态分析。完整证据、命令与日志摘要见 [docs/TEST_REPORT.md](docs/TEST_REPORT.md)。

| 项目 | 状态 | 证据 |
|---|---|---|
| 启动自动应用 20 并回读两处上限 | **通过** | 辅助日志 `applied ... limit=20`；两处补丁点回读均为 `0x14` |
| F3 开关重新设计的中文面板 | **通过** | 开、关两种状态均实测；上方截图记录的是旧版 v2 皮肤 |
| 中文/英文渲染、自动与手动语言切换 | **通过** | 中英文面板截图；真实鼠标点击切换 `en`/`zh` 与日志一致 |
| 真实鼠标点击「应用」/「恢复 20 人」 | **通过** | 用户实机点击，辅助日志记录应用了 20 |
| 改键、旧键失效、重启保持 | **通过** | 真实操作 F3→F2→F3；受控 F3→F4 后重启仍为 F4；Esc 取消；最终恢复 F3 |
| 后台异步应用、每次只调用一次辅助程序 | **通过** | 受控应用 12 仅一次辅助调用，随后恢复 20；修复重复回调后已复测 |
| 移除测试后门并验证正式安装 | **通过** | 正式版无 `dev_command`/测试钩子；安装的 `main.lua` 与源码一致 |
| Apple 玻璃 UI（v3.0.0）——圆角玻璃、浅色／深色／自动主题、语言与快捷键行 | **通过** | 在真实游戏中构建并操作；`TJ20Plus.log` 记录 `glass ready` 与 `settings rows ready`，无界面报错 |
| 真实背景模糊＋玻璃透明度滑块（v3.1.0） | **通过** | 实机日志 `glass slider ready`；控件/绑定计数由 68 增至 76；拖动滑块后 `config.txt` 写入 `glassopacity=95`，游戏保持稳定 |
| 整体缩放滑块 20%–300%＋字体同步缩放（v3.2.1） | **通过** | v3.2.0 真实拖动覆盖 164%、118%、77%，`uiscale=24/77` 持久化且重启恢复 77%；v3.2.1 真实用户拖动复测：100% 拖遍 20%–300% 全程 129 次更新后松手 104%，再由 104% 向左平滑缩小到 **72%**（17 次更新，范围 71%–104%，未跳到 300%），`config.txt` 写入 `uiscale=72`，日志无 `tick error` |
| 拖动面板顶部移动（v3.2.1） | **通过** | 真实鼠标拖动日志 `drag start/moving/end` 随指针连续变化，截图确认面板移动到新位置；v3.2.1 修复后用户还在 72% 比例下连续多次拖动面板。修正后的边界钳制已随重启加载并通过静态核算，未对每个百分比逐一穷举拖动 |
| v3.2.1 成品 ZIP 干净目录安装＋卸载冒烟 | **通过** | 将发布 ZIP 解压后对假游戏目录 `C:\Users\Public\TJ20Plus-test-v321` 运行 `Install.ps1 ... -NoPause`：内置 RE-UE4SS 安装成功，写入 `TJ20Plus : 1`，模组已启用，`main.lua`／`AppleUI.lua` 的 SHA-256 与包内一致，默认 `uiscale=100`，且不存在残留的嵌套 `lib\lib`；随后 `Uninstall.ps1` 成功移除模组目录和 `mods.txt` 条目并保留 UE4SS。另一次对 `%ProgramData%` 的尝试在解压前被 Windows 文件夹 ACL 拒绝（不是安装器缺陷）；不把 `%TEMP%`／`%ProgramData%` 的尝试算作通过 |
| 两个 Steam 账号、6 人以上与中途加入端到端 | **本机未验证** | 本机只有一个 Steam 账号；同账号启动第二个游戏进程停在“正在连接 Steam…”。我们不会把未实际联机的部分说成已成功 |

### 中途加入的剩余风险说明

对该构建的反汇编显示，并不存在单独的“已起飞就禁止加入”开关：只要会话仍报告有空位，进行中的航班就会保留在搜索结果里；造成“航班已满”的两道检查正是本模组放大的名额计数。因此本模组是沿游戏原有加入路径扩大容量，而不是替换联机逻辑。

本机唯一无法演练的是**第二个已认证 Steam 客户端真正进入 7–20 人航班的那一刻**。如果朋友加入时你的面板显示 20、房间不足 20 人，而对方仍看到“航班已满”，请开 Issue 并附上 `TJ20Plus.log`、`TJ20Helper.log`、对方的游戏构建号和房间列表截图。这会是最有价值的实测反馈。

## 常见问题与排错

| 现象 | 检查与处理 |
|---|---|
| 按 F3 没反应 | 安装后彻底退出并重启游戏；查看 `TJ20Plus.log` 是否有 `UI ready (hotkey=...)`。输入法或悬浮窗可能占用按键，可改 `config.txt` 或进面板改键。 |
| 面板提示补丁失败 | 查看 `Scripts\bin\TJ20Helper.log`：可能游戏更新导致签名不符、辅助程序被隔离或进程无法访问。辅助程序会拒绝写未知版本，这是安全设计。 |
| 点按钮没反应 | 确保游戏窗口在前台，鼠标先移入面板再点击；自绘界面使用引擎真实指针与 UMG `UButton` 命中检测。 |
| 新建房间仍显示 6 人 | 先应用新上限，再**离开旧房间并重新创建**。旧 Steam 大厅不会原地更新容量。 |
| 游戏更新后不能用 | 不要尝试强制写内存；验签保护就是为了避免坏档。需要按 [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) 重新定位地址并发布新版本。 |
| 想完全恢复原版 | 运行 `Uninstall.bat` 并重启游戏；所有内存补丁随进程退出消失。 |

日志相对游戏的 `Win64` 目录：

- `ue4ss\UE4SS.log`：UE4SS 加载日志
- `ue4ss\Mods\TJ20Plus\TJ20Plus.log`：界面、语言、快捷键与应用记录
- `ue4ss\Mods\TJ20Plus\Scripts\bin\TJ20Helper.log`：验签与内存写入记录

## 常见问答

**会改坏游戏文件或被封号吗？**  
不会修改磁盘上的 exe、pak 或存档。仅改运行中进程的两处 immediate 常量，退出即恢复。但线上游戏仍可能受各自服务条款约束，请只与朋友使用并自行承担风险。

**每个玩家都要装吗？**  
仅主机必须安装才能扩容。由于原版客户端在 6 人以上未经测试，稳妥建议是参与大房间的每个人都装同版本。

**改了上限为什么要重新开房？**  
新上限已即时写入本机内存和当前 `GameSession`，但已发布的 Steam 大厅不会自动重新广播容量。重新开房才会把新 `NumPublicConnections` 写进大厅数据。

**能和别的 UE4SS 模组一起用吗？**  
安装器只复制自己的目录并加一行启用项，不替换其他模组。与同时修改这两处会话函数的其他模组是否冲突，尚未测试。

**能上传到 Thunderstore 或直接用雷霆管理器安装吗？**  
目前不行：没有对应社区页且格式不是 BepInEx。请直接分享 GitHub Release 的 ZIP 和本仓库，用户双击 `Install.bat` 即可。

**支持正式版或非 Steam 版吗？**  
本版本只针对 Steam Demo 构建 `1.0.0-27472029`；其他版本不保证可用，验签会拒绝未知内存签名。

## 仓库结构

```text
.
├─ .github/                          Issue/PR 模板、验证工作流
├─ Install.bat / Install.ps1        一键本地安装器（自带离线 UE4SS）
├─ Uninstall.bat / Uninstall.ps1    一键卸载器
├─ README.md                        完整英文说明
├─ README.zh-CN.md                  本文件：完整简体中文说明
├─ LICENSE                          MIT License © 2026 HunNingTuu
├─ NOTICE.md                        第三方组件与 ModMenu 本地修改声明
├─ CHANGELOG.md                     更新日志
├─ CONTRIBUTING.md / SECURITY.md / CODE_OF_CONDUCT.md
├─ mod/TJ20Plus/                    会被复制到游戏的文件
│  ├─ config.txt                    默认 limit=20 / language=auto / hotkey=F3
│  ├─ enabled.txt
│  └─ Scripts/
│     ├─ main.lua                   应用逻辑、双语、改键、配置与应用逻辑
│     ├─ bin/TJ20Helper.exe         带验签的内存辅助程序
│     ├─ lib/AppleUI.lua            自包含的 Apple 玻璃拟态 Design Tokens、控件与面板
│     └─ lib/ModMenu/               内置 MIT ModMenu v1.4.0（提供引擎输入后端与辅助函数）
├─ helper_src/TJ20Helper.cs         原生辅助程序的 C# 源码
├─ redist/UE4SS_v4.0.0.zip          官方 UE4SS v4.0.0 发布包及许可证
├─ docs/
│  ├─ TEST_REPORT.md                实测证据与限制
│  ├─ ARCHITECTURE.md               逆向笔记、RVA、为何要打两处补丁
│  ├─ ModMenu-LOCAL-CHANGES.md      ModMenu 的全部本地修改
│  ├─ SHARING.md                    分享/发布检查清单
│  └─ screenshots/                  真实中文与英文面板截图
└─ tools/
   ├─ build.ps1                     从源码重建 TJ20Helper.exe
   └─ package.ps1                   生成 dist/TJ20Plus-v3.2.1.zip 及 SHA-256
```

## 从源码构建与打包

需要 Windows、Windows PowerShell 5.1 或 PowerShell 7+，以及 .NET Framework 4.x 的 `csc.exe`（Windows 自带）。打包不需要 Node.js、Python 或 Lua 工具链。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\package.ps1
```

- `tools\build.ps1`：由 `helper_src\TJ20Helper.cs` 重建 `mod\TJ20Plus\Scripts\bin\TJ20Helper.exe`。
- `tools\package.ps1`：生成 `dist\TJ20Plus-v3.2.1.zip` 并打印 SHA-256；ZIP 包含安装器、模组、辅助程序源码、UE4SS、文档和工具。
- Lua 文件由 UE4SS 直接解释，无需编译。

## 贡献、安全与许可

- 欢迎参与改进：请先读 [CONTRIBUTING.md](CONTRIBUTING.md)，并按 PR 模板提交。
- 普通问题或兼容性报告请走 [Issues](../../issues/new/choose)；若发现安全漏洞，请按 [SECURITY.md](SECURITY.md) 通过 GitHub 私密漏洞报告提交，不要公开发布利用细节。
- 参与本项目即表示同意遵守 [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)。
- 原创 TJ20Plus 代码、辅助程序源码、安装器与文档采用 **MIT License © 2026 HunNingTuu**，详见 [LICENSE](LICENSE)。
- RE-UE4SS（MIT，© 2022 Narknon 及贡献者）与 ModMenu v1.4.0（MIT，© 2026 Matthew arvidson）保留各自原许可证；详见 [NOTICE.md](NOTICE.md) 及各组件随附的 LICENSE。

## 免责声明

这是非官方、非商业的爱好者项目，供与朋友私下联机及学习 UE4SS 模组开发使用。与游戏开发商/发行商、Steam/Valve、Nexus Mods、Thunderstore 均无关联，也未获其背书。请遵守游戏规则与当地法律，合理使用；作者不对账号处罚、存档损坏、联机不稳定或其他损失负责。
