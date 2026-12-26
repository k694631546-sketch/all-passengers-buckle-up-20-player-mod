# TJ20Plus v3.1.0 — Apple Glass UI, Real Blur & Opacity Slider / Apple 玻璃拟态界面、真实模糊与透明度滑块

发布日期 / Released: 2026-12-26

## 中文说明

TJ20Plus 是《ALL PASSENGERS BUCKLE UP》Steam Demo 的开源 UE4SS 多人模组：把房间从原版 6 人上限提升到 **6–20 人**（默认 20），并保留进行中航班的空位，让朋友可以中途加入。本版本完整重做了游戏内 UI，核心扩容与中途加入机制与 v2.0.0 一致。

### 本次更新

- **全新 Apple iOS 原生感玻璃拟态 UI**：`lib/AppleUI.lua` 自绘 UMG 面板，替换旧版 ModMenu 皮肤。
  - 浅色（珍珠白 `#F5F5F7`）与深色（深空灰 `#0A0A0B`）两套独立设计令牌；支持 **自动／浅色／深色** 并持久化到 `config.txt` 的 `theme=`。
  - 大圆角玻璃面板、1px 半透明高光描边、多层柔和阴影、圆形图标底座与统一间距；打开为淡入＋缩放（0.96→1）＋上移动效，关闭平滑淡出，主题与材质平滑过渡。
  - 完整保留 6–20 人上限调节、应用、恢复 20、中英双语与快捷键改绑。
- **真实背景模糊**：使用 UMG `BackgroundBlur`（`BlurStrength=22`），而非单纯透明色。
- **可拖动玻璃透明度滑块**：设置区新增「玻璃透明度」滑块，35%–95% 可调，自动保存到 `config.txt` 的 `glassopacity=`，重启保持。
- **修复**：自绘 UMG 控件未加入面板 `WidgetTree` 导致不可见；胶囊／大圆角几何问题；版本号在界面页脚与打包脚本中的同步。
- **修复（需重启加载）**：离开主菜单进入飞行后，游戏切换菜单层会移除旧 Widget；现在 F3 显示前及打开期间会检查并自动重新挂载到视口（`AddToViewport(1005)`）。
- **默认配置**：新增 `theme=auto`、`glassopacity=72` 两行自述默认值，旧配置自动兼容。

### 实机验证

- 游戏构建：`v1.0.0-27472029`（Steam Demo，AppID `5734740`），RE-UE4SS v4.0.0，Windows x64。
- `TJ20Plus.log` 出现 `glass ready`、`settings rows ready`、`glass slider ready`，无界面报错；控件/绑定计数由 68 增至 76。
- 用户实机拖动滑块后 `config.txt` 写入 `glassopacity=95`，证明透明度写入与持久化链路生效；F3 开关正常。
- 未验证边界（与 v2 相同）：本机只有单个 Steam 账号，无法演练第二名真实玩家加入；7–20 人及中途加入的跨账号端到端仍需朋友实测。界面与参数可验证，但不能承诺 20 人时的游戏性能。

### 安装

1. 完全退出游戏。
2. 下载 `TJ20Plus-v3.1.0.zip`，用同目录 `.sha256` 核对完整性。
3. 解压到游戏目录外的普通文件夹，双击 `Install.bat`（离线自带 RE-UE4SS v4.0.0；升级会保留现有 `config.txt`）。
4. 从 Steam 启动游戏，按 **F3**。若从旧版升级，请彻底重启游戏进程。

完整双语说明见仓库 [README.md](../README.md) 与 [README.zh-CN.md](../README.zh-CN.md)。本项目为 MIT 开源，作者 **HunNingTuu**；第三方署名见 [NOTICE.md](../NOTICE.md)。

---

## English

TJ20Plus is an open-source UE4SS multiplayer mod for the Steam demo of **ALL PASSENGERS BUCKLE UP**: raise rooms from the vanilla 6-player cap to **6–20** (default 20) and keep seats in in-progress flights available for late joiners. This release is a complete in-game UI redesign; the capacity/late-join mechanics are the same as v2.0.0.

### What's new

- **Apple iOS-inspired glassmorphism UI** — `lib/AppleUI.lua` is a self-contained UMG panel replacing the old ModMenu skin.
  - Separate **Light** (`#F5F5F7` pearl) and **Dark** (`#0A0A0B` deep space grey) design tokens, with **Auto / Light / Dark** persisted as `theme=` in `config.txt`.
  - Large-radius glass, hairline translucent highlight borders, soft layered shadows, circular icon pods and consistent spacing. Restrained fade + scale (0.96→1) + slide-in, smooth fade-out and theme/material transitions.
  - All v2 functions retained: 6–20 limit control, Apply, Reset to 20, bilingual UI and rebindable hotkey.
- **Real backdrop blur** via UMG `BackgroundBlur` (`BlurStrength=22`), not just tinted translucency.
- **Draggable glass opacity slider** (35%–95%) persisted as `glassopacity=` and restored on launch.
- **Fixes** — self-drawn UMG controls were invisible until added to the panel's `WidgetTree`; capsule/large-radii geometry; version sync across the footer, packaging script, docs and CI.
- **Fix (restart to load)** — entering an in-flight scene can make the game tear down its old menu layer and remove the widget; the panel now checks `IsInViewport()` and re-attaches itself on open and while open.
- **Defaults** — `theme=auto`, `glassopacity=72`; existing configs remain compatible.

### Verification

- Game build `v1.0.0-27472029` (Steam demo, AppID `5734740`), RE-UE4SS v4.0.0, Windows x64.
- `TJ20Plus.log` recorded `glass ready`, `settings rows ready` and `glass slider ready` with no UI errors; control/binding count went from 68 to 76.
- After the user dragged the slider in-game, `config.txt` contained `glassopacity=95`, proving the opacity update/persist chain; F3 open/close works.
- Same honest limitation as v2: only one Steam account is available locally, so cross-account 7–20 player / mid-flight joining was not exercised end-to-end. The UI is verified on the live game, but 20-player performance is not guaranteed.

### Install

1. Fully exit the game.
2. Download `TJ20Plus-v3.1.0.zip` and verify it against the attached `.sha256`.
3. Extract outside the game folder and double-click `Install.bat` (bundles RE-UE4SS v4.0.0 offline; upgrades preserve `config.txt`).
4. Launch through Steam and press **F3**. Restart the game process completely when upgrading from an older version.

Full guide: [README.md](../README.md) / [README.zh-CN.md](../README.zh-CN.md). Original code and docs are MIT-licensed © 2026 **HunNingTuu**; third-party credits are in [NOTICE.md](../NOTICE.md).
