# TJ20Plus v4.0.0 — 六槽位存档管理器与三栏玻璃面板 / Six-Slot Save Manager & Tabbed Glass UI

发布日期 / Released: 2026-12-27

适用于 `ALL PASSENGERS BUCKLE UP Demo` Steam 构建 `v1.0.0-27472029`（AppID `5734740`）。作者 **HunNingTuu**，MIT License；`RE-UE4SS v4.0.0` 与 `ModMenu v1.4.0` 保留各自 MIT 许可和原始署名（详见 NOTICE.md）。

## 中文

### 这次更新

- **存档页（Saves）**：F3 面板新增三个顶级标签「联机 / 存档 / 外观」。存档页提供 **6 个槽位卡片**，每张卡片显示槽位号、空/已保存/损坏、日期、金钱、航班剩余、升级、救援线、配额和保存时间。支持：
  - **新建存档**：仅在机组休息室（已创建航班、尚未开始飞行、`bStaging=true`）可用；满 6 个槽位时禁用并提示先覆盖或删除。
  - **读取存档**：需连续点击两次「读取」→「确认读取」；先备份 `before-load.tjsave`，再写入游戏字段并逐项回读验证，失败自动回滚。
  - **覆盖存档**：需连续点击两次；旧槽位先备份为 `slot-0N.tjsave.bak`，保留创建时间。
  - **删除存档**：需连续点击两次；保留 `.bak` 备份并释放槽位；损坏的槽位也可删除或用新进度覆盖。
  - 切换槽位、切换标签、关闭面板或点击别的操作，都会取消尚未确认的读取/覆盖/删除。
- **独立存档模块** `mod/TJ20Plus/Scripts/SaveManager.lua`（原创，MIT）：
  - 白名单保存 **13 个数值进度字段**：`Money`、`Upgrades`、`RescueLines`、`Quota`、`QuotaEarned`、`FlightsLeft`、`Cycle`、`Day`、`HereBiome`、`HereSky`、`DaySky`、`SelectedContract`、`bFired`。
  - 存档格式为带签名、格式版本、构建标记、字段校验的 UTF-8 文本 `*.tjsave`；每个字段有类型/范围校验，读取绝不执行存档中的代码。
  - 仅写入 `Mods\TJ20Plus\Saves\`；不会修改游戏官方存档、pak、exe 或游戏安装目录外的文件。
  - **不是完整关卡快照**：不保存位置、朝向、飞机姿态、乘客/行李/舱门等场景 Actor、契约列表内容、外观或多人会话；只保存单人/主机自身的数值进度。多人时建议主机独自在休息室使用，不会同步给其他玩家。
- **界面更清爽**：联机页只保留房间人数与操作反馈；外观页集中主题、界面语言、快捷键、玻璃透明度；顶部界面大小滑块、标题栏拖动与关闭按钮在所有页保持可用。原有房间上限 6–20、中途加入、真实背景模糊、玻璃透明度、主题/语言/快捷键和拖动等能力全部保留。
- **卸载保护**：`Uninstall.ps1` 删除模组前把非空存档复制到同级 `Mods\TJ20Plus-Saves-backup`（再次卸载会放到带时间戳的新子目录），避免手动卸载或运行卸载器丢档。

### 使用方法

1. 用 `Install.bat` 安装（或直接覆盖升级旧版），启动游戏按 **F3**。如果游戏在更新前已经启动，需要**自行重启游戏**才会载入 v4。
2. 顶部选「存档」。在主菜单或飞行中，只有「删除」可用；要新建/读取/覆盖，请先创建航班并停留在机组休息室。
3. 点击一张槽位卡片，再点「新建存档」。读取/覆盖/删除需要再点一次确认按钮。
4. 重启后槽位仍在；把 `Saves\slot-0N.tjsave` 复制走即可手动备份，复制回来即可迁移。

### 验证范围（诚实声明）

本版本在用户正在正常游玩、明确要求不要打扰的情况下开发：**没有重启、停止或附加正在运行的游戏进程**；仅更新了安装目录中的磁盘文件。全部 v4 检查为离线 Lua/文件系统/UMG 引擎桩自动化测试：语法解析、34 个 main+SaveManager 集成视图/回调、真实 AppleUI 377 个模拟对象/24 个控件/155 个绑定构建、6 槽文件单元测试、卸载备份假目录测试。**尚未在本轮真实游戏里目视/点击/读档验证**（报告 V4-9），不要将离线模拟称为实机通过。你结束游戏并重启后，UE4SS 会自动加载 v4；若出现问题请附 `TJ20Plus.log`。

### 升级 / 兼容性

- 向下兼容 v3.x 的 `config.txt`（含 `uiscale`、`glassopacity`、`theme`、`language`、`hotkey`、`limit`），不会改动你的旧设置。
- 内存两处原版补丁与 v2–v3.2.1 相同；游戏构建未适配置签名时 helper 会拒绝写入。
- 完整测试见 `docs/TEST_REPORT.md` §0-Z；开发测试脚本见仓库 `tests/`（不在安装 ZIP 内，需要 `lupa` 可选安装）。

## English

### What's new

- **Saves page**: the F3 panel now has three top-level tabs — **Play / Saves / Appearance**. The Saves page provides **six slot cards** showing slot id, empty/saved/corrupted state, date, money, flights left, upgrades, rescue lines, quota and saved time. It supports:
  - **New save**: available only in the crew lounge (a flight has been created but not started; `bStaging=true`). Disabled with a hint when six slots are already full.
  - **Load**: two-step confirmation (`Load` → `Confirm load`); backs up current progress as `before-load.tjsave`, applies the snapshot and reads every field back, rolling back on any failure.
  - **Overwrite**: two-step confirmation; keeps the previous version as `slot-0N.tjsave.bak` and preserves the slot's creation time.
  - **Delete**: two-step confirmation; keeps `.bak` and frees the slot. Corrupted slots can also be deleted or overwritten with the current run.
  - Selecting another slot, switching tabs, closing the panel or starting another slot action cancels any unresolved load/overwrite/delete confirmation.
- **Standalone save module** `mod/TJ20Plus/Scripts/SaveManager.lua` (original, MIT):
  - Whitelist of **13 numeric progress fields**: `Money`, `Upgrades`, `RescueLines`, `Quota`, `QuotaEarned`, `FlightsLeft`, `Cycle`, `Day`, `HereBiome`, `HereSky`, `DaySky`, `SelectedContract`, `bFired`.
  - UTF-8 text `*.tjsave` with signature, format version, build marker and field checksum; per-field type/range validation. Loading never executes code from a save file.
  - Writes only under `Mods\TJ20Plus\Saves\`; does not touch official game saves, pak/exe or anything outside the mod folder.
  - **Not a full level snapshot**: position, facing, aircraft pose, passengers, baggage, doors and other level actors, contract list contents, cosmetics and multiplayer session state are not saved. Only the host's own numeric progress is stored. In multiplayer, use it alone in the crew lounge as host; it is not synced to clients.
- **Cleaner layout**: Play keeps only room capacity and action feedback; Appearance groups theme, interface language, hotkey and glass opacity; the interface-size slider, header drag and Close button stay available on every tab. All prior 6–20 capacity, join-in-progress, real blur, opacity, theme/language/hotkey and drag features remain.
- **Safer removal**: `Uninstall.ps1` copies non-empty mod saves to a sibling `Mods\TJ20Plus-Saves-backup` folder before deleting the mod (a later uninstall gets a timestamped subfolder).

### How to use

1. Install with `Install.bat` (or overwrite an older copy), start the game and press **F3**. If the game was already running before updating, **restart it yourself** so UE4SS loads v4.
2. Choose **Saves** at the top. From the main menu or in flight only **Delete** is available for old slots. To create/load/overwrite, first host a flight and stay in the crew lounge.
3. Pick a slot card and choose **New save**. Load, Overwrite and Delete require a second click on the Confirm button.
4. Slots persist across restarts. Copy `Saves\slot-0N.tjsave` somewhere to back it up manually, or copy it back under the same name to restore/migrate.

### Verification scope (honest statement)

You were actively playing and explicitly asked not to be disturbed while this version was built: **the running game was not restarted, stopped, injected or attached to**. Only on-disk files in the installed mod folder were updated. Every v4 check is an offline Lua/filesystem/UMG engine-stub automated test: Lua syntax parsing, 34 integrated main+SaveManager views/callbacks, the real AppleUI building 377 simulated objects / 24 controls / 155 bindings, six-slot filesystem unit tests, and an uninstall-backup fake-directory test. **No real-game visual, click-through or in-game load was performed in this round** (report V4-9); offline simulations are not described as live passes. When you quit and relaunch, UE4SS will load v4 automatically; if anything looks wrong, attach `TJ20Plus.log`.

### Upgrade / compatibility

- Existing v3.x `config.txt` keys (`uiscale`, `glassopacity`, `theme`, `language`, `hotkey`, `limit`) are preserved by upgrade and remain compatible.
- The two original memory patches are unchanged from v2 through v3.2.1; the helper still refuses to write on an unadapted build signature.
- Full test notes live in `docs/TEST_REPORT.md` §0-Z. Developer test scripts are in `tests/` (GitHub source only, not in the install ZIP; optional `lupa` dependency).
