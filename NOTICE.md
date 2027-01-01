# Notices and third-party credits / 声明与第三方致谢

## Project ownership / 项目归属

**TJ20Plus — ALL PASSENGERS BUCKLE UP 20-Player & Late Join Mod**  
Original mod code, reverse-engineering notes, installer and documentation:  
**© 2026 HunNingTuu** — GitHub: [@k694631546-sketch](https://github.com/k694631546-sketch)

The original parts of this project are released under the [MIT License](LICENSE).

本项目的原创部分（模组脚本、内存辅助程序、安装/卸载脚本、逆向说明与文档）由 **HunNingTuu** 创作，采用 [MIT License](LICENSE) 开源。

## Third-party components / 第三方组件

These components remain under their respective licenses and copyrights. Their original notices are kept intact and are **not** relicensed as HunNingTuu's work.

| Component | Version | Author / Source | License | Location in this repository |
|---|---|---|---|---|
| RE-UE4SS | v4.0.0 | UE4SS team, Narknon and contributors — <https://github.com/UE4SS-RE/RE-UE4SS> | MIT | [redist/UE4SS_v4.0.0.zip](redist/UE4SS_v4.0.0.zip) (original `ue4ss/LICENSE` inside), [redist/LICENSE-UE4SS.txt](redist/LICENSE-UE4SS.txt) |
| ModMenu Framework | v1.4.0 | Matthew “arvidson” — <https://github.com/arvidson/ue4ss-ModMenu> | MIT | [mod/TJ20Plus/Scripts/lib/ModMenu/LICENSE](mod/TJ20Plus/Scripts/lib/ModMenu/LICENSE), original README included in that folder |

### AppleUI / 原创玻璃拟态界面

`mod/TJ20Plus/Scripts/lib/AppleUI.lua` is an original TJ20Plus file written by **HunNingTuu** in 2026 and is licensed under the project's MIT License. It implements the Apple iOS-inspired design tokens, light/dark themes, glass-panel components, animations and the custom panel used since v3.0.0, including the real backdrop blur and opacity slider added in v3.1.0 and the whole-panel size slider and header-drag positioning added in v3.2.0, the stable drag-start track mapping and widget-capture fallback added in v3.2.1, the Play / Saves / Appearance page switch added in v4.0.0, and the v4.0.1 slider layering fix plus independently tuned enabled/disabled save-action state tokens. It does not copy code or assets from Apple Inc.; “Apple”, “iOS”, “Control Center” and related names are referenced only as design inspiration and belong to their respective owners.

`mod/TJ20Plus/Scripts/lib/AppleUI.lua` 是 **HunNingTuu** 于 2026 年为 TJ20Plus 原创的界面文件，同样采用本项目 MIT 许可。它实现了自 v3.0.0 起使用的 iOS 原生风格设计令牌、浅色／深色主题、玻璃组件、动效与自绘面板，并包含 v3.1.0 加入的真实背景模糊与透明度滑块、v3.2.0 加入的整体缩放滑块与顶部拖动定位，以及 v3.2.1 加入的固定起始轨道映射与控件按住状态回退判据，包含 v4.0.0 加入的「联机／存档／外观」三栏分页，以及 v4.0.1 的标题大小滑块层级修复和独立调校的存档按钮启用／禁用状态令牌。本项目未复制 Apple Inc. 的代码或素材；文中提及 Apple、iOS、Control Center 仅作设计风格说明，相关名称归其权利人所有。

### SaveManager / 六槽位存档引擎

`mod/TJ20Plus/Scripts/SaveManager.lua` is an original TJ20Plus file written by **HunNingTuu** in 2026 and licensed under the project's MIT License. It is a self-contained numeric-progress save manager: it validates a fixed field whitelist, never executes code from a save file, writes only under `Mods\TJ20Plus\Saves`, keeps `.bak` / `before-load.tjsave` backups and rolls back a failed load. It does not copy or bundle third-party save-editor code.

`mod/TJ20Plus/Scripts/SaveManager.lua` 是 **HunNingTuu** 于 2026 年为 TJ20Plus 原创的文件，采用本项目 MIT 许可。它是自包含的数值进度存档管理器：按固定字段白名单校验、绝不执行存档文件中的代码、只写入 `Mods\TJ20Plus\Saves`、保留 `.bak`／`before-load.tjsave` 备份并在读取失败时回滚；未复制或捆绑第三方存档编辑器代码。

### v4.2.0 updated-build and stutter-fix changes / v4.2.0 新版适配与卡顿修复

The v4.2.0 changes to `helper_src/TJ20Helper.cs`, `mod/TJ20Plus/Scripts/main.lua` and `mod/TJ20Plus/Scripts/lib/AppleUI.lua` are original work by **HunNingTuu**, licensed under this project's MIT License. The helper adds a second, separately signature-checked build profile and keeps the previous one; the Lua changes replace unbounded synchronous retries with three asynchronous delayed attempts and reduce idle UI refresh work. No new third-party code or game assets are included; the game executable and its native routines are not redistributed. The new screenshots in `docs/screenshots/` are read-only captures of the running game; `panel-v4.2.0-new-build-zh.jpg` is cropped to remove the bottom status bar containing the player account name. No personal chat, Steam ID or account identifier is included.

v4.2.0 对 `helper_src/TJ20Helper.cs`、`mod/TJ20Plus/Scripts/main.lua`、`mod/TJ20Plus/Scripts/lib/AppleUI.lua` 的修改均为 **HunNingTuu** 原创并沿用本项目 MIT 许可：辅助程序新增一套独立验签的新版构建配置并保留旧配置；Lua 将无上限同步重试改为三次异步延迟重试，并减少空闲界面的刷新工作。未引入新的第三方代码或游戏素材，也未再分发游戏可执行文件或原生例程。`docs/screenshots/` 中新增的是实机运行截图的只读捕获。

### v4.1.0 anytime-save additions / v4.1.0 随时存档补充

The v4.1.0 changes to `main.lua` and `helper_src/TJ20Helper.cs` are original work by **HunNingTuu**: saving is enabled whenever an active `TJGameState` exists, and loading backs up the current run before calling the game's own return-to-lobby, airport-refresh and boarding routines through signature-checked fixed addresses. They do not include or relicense any game code or third-party save editor. 此次 v4.1.0 对 `main.lua` 与 `helper_src/TJ20Helper.cs` 的修改同样为 **HunNingTuu** 原创：游戏中存在活动 `TJGameState` 时即可存档；读档先备份当前进度，再经验签的固定地址调用游戏自带的返回大厅／机场刷新／登机流程；不包含或重新许可任何游戏代码或第三方存档编辑器。

### Local changes to ModMenu / 对 ModMenu 的本地修改

The copy under `mod/TJ20Plus/Scripts/lib/ModMenu/` is a modified MIT-licensed copy of ModMenu v1.4.0. From v3.x it is kept in the package as the engine input/cursor backend and for helper functions; the visible Apple-glass skin is the separate original `lib/AppleUI.lua`, not a ModMenu theme. Earlier local theme, bilingual chrome and rebindable-hotkey additions written for TJ20Plus by **HunNingTuu** in 2026 remain recorded in [docs/ModMenu-LOCAL-CHANGES.md](docs/ModMenu-LOCAL-CHANGES.md). ModMenu's original copyright notice and MIT license remain in place.

`mod/TJ20Plus/Scripts/lib/ModMenu/` 是 MIT 许可的 ModMenu v1.4.0 的本地修改副本。自 v3.x 起，它仅作为引擎输入／光标后端与辅助函数保留；可见的 Apple 玻璃皮肤来自独立的原创文件 `lib/AppleUI.lua`，不是 ModMenu 主题。TJ20Plus 在 v2 时期为 ModMenu 增加的本地主题、双语标题栏与面板内改键代码仍保留在本地副本中，详见 [docs/ModMenu-LOCAL-CHANGES.md](docs/ModMenu-LOCAL-CHANGES.md)。ModMenu 的原始版权声明与 MIT 许可原样保留，这些本地修改不代表 ModMenu 上游官方版本。

### Nexus Mods release package / N 网发布包

The Nexus Mods-formatted archives built by `tools/package-nexus.ps1` are layout conversions of the same original files, not relicensing or re-authorship of any component. In `TJ20Plus-v4.2.0-NexusFull-UE4SS.zip` the official RE-UE4SS v4.0.0 archive is **extracted** (Nexus Mods rejects nested archives) and its `ue4ss/LICENSE` is kept verbatim next to `UE4SS.dll`; `dwmapi.dll` is likewise unmodified. `CREDITS.txt` at the archive root repeats the MIT notices, permissions and AI disclosure, and `README_INSTALL.txt` is the bilingual install/usage text. No game assets, executables from the game, account identifiers or network-capable tools are added. The source-only `TJ20Plus-v4.2.0-Nexus-Source.zip` contains no binaries.

`tools/package-nexus.ps1` 生成的 N 网格式 ZIP 只是同一批原始文件的**排版转换**，不改变任何组件的许可或署名：`...-NexusFull-UE4SS.zip` 里把官方 RE-UE4SS v4.0.0 压缩包解包（N 网禁止嵌套压缩包），`ue4ss/LICENSE` 与未修改的 `dwmapi.dll` 一并保留；根目录 `CREDITS.txt` 重申 MIT 声明、授权与 AI 辅助声明，`README_INSTALL.txt` 为中英双语安装使用说明。未加入游戏素材、游戏可执行文件、账号标识或联网工具；`...-Nexus-Source.zip` 不含任何二进制。

## Trademarks and game assets / 商标与游戏资产

This is an unofficial fan-made mod. It is not affiliated with, endorsed by, or sponsored by the developer or publisher of **ALL PASSENGERS BUCKLE UP**, Valve/Steam, Nexus Mods, Thunderstore or r2modman. “ALL PASSENGERS BUCKLE UP” and related names belong to their respective owners. This repository does not include the game itself or any extracted game assets; you must own a legitimate copy of the game.

本模组是非官方粉丝作品，与《ALL PASSENGERS BUCKLE UP》的开发商、发行商、Valve/Steam、Nexus Mods、Thunderstore、r2modman 均无关联，也不代表其认可或赞助。“ALL PASSENGERS BUCKLE UP”及相关名称属于其各自权利人。本仓库不包含游戏本体或提取的游戏资产，使用前需自行拥有正版游戏。
