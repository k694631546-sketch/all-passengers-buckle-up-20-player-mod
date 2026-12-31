# Changelog

## Unreleased — 2026-12-31

### Fixed / 修复
- **适配 2026-12-31 Steam Demo 更新（Steam build `27809580` / `1.0.0-27809580`）**：
  - 更新 `helper_src/TJ20Helper.cs` 中的两处联机人数上限 RVA（`SESSION_SETTINGS_RVA=0x4A2349F`、`GAME_SESSION_RVA=0x4A34FF2`）与三处读档原生入口 RVA 及机器码签名（`RETURN_TO_LOBBY_RVA=0x4A409A0`、`REFRESH_AT_AIRPORT_RVA=0x4A3B1A0`、`BEGIN_BOARDING_RVA=0x4A42530`），保留全部签名校验与回读校验。
  - 使用 `tools/build.ps1` 重新编译 `mod/TJ20Plus/Scripts/bin/TJ20Helper.exe`。
  - 同步更新 `Install.ps1` 中的受测可执行文件 SHA-256（`36F6CCD0096D16670A583C209E329642FBBAC1774858D26D51EEB43B1FAD5C0E`）、`mod/TJ20Plus/Scripts/main.lua` 中的 `GAME_BUILD`，以及 `docs/ARCHITECTURE.md`、`README.md`、`README.zh-CN.md`。

### Verified / 验证
- **实机验证通过（Steam build `27809580`）**：运行游戏后通过 F3 面板调整人数上限为 `20` 与 `10`，`TJ20Plus.log` 与 `TJ20Helper.log` 均记录 `exit c=0 ok=true`；执行 `TJ20Helper.exe status` 返回 `OK pid=54660 base=0x7FF7B0F20000 sessionLimit=10 gameSessionMaxPlayers=10 nativeSignatures=True`。
- `tools/build.ps1`、`tools/package.ps1` 及一次性虚拟游戏目录的 `Install.ps1` / `Uninstall.ps1` 冒烟测试通过。

---

## 4.1.0 — 2026-12-27

### Fixed / 修复
- **存档不再限制在机组休息室**：移除了 `getSaveGame()` 对 `GameState.bStaging == true` 的硬性门槛。只要游戏存在可读取的 `TJGameState`，休息室、当天机场、航班途中与结算阶段都能新建／覆盖／读取存档；主菜单或加载中才会禁用编辑按钮。空槽不能读取、满六槽不能新建、删除旧槽仍需确认等原有保护不变。存档仍为 `TJ20PLUS_SAVE_V1`，只保存 13 个白名单关键数值，旧档可读。
- **读取回到存档当天的机场（v4.1.0 原生流程）**：读取先备份 `before-load.tjsave`，再调用验签后的内置辅助入口：`leaveflight` → 本作 `ReturnToLobby(GM,0)` + `AirportRefresh(GM)`；清掉残留的 `bStaging / StartAt / TurnAt`；写入并逐项回读 13 个值；随后 `startday` → 本作 `BeginBoarding(GM)` 进入存档日期的机场；最后再次校验并在必要时重写存档值。写入失败回滚已改字段并尽量恢复机场；`leaveflight` 失败则取消且不改数值。
- `TJ20Helper.exe` 新增 `leaveflight` / `startday` 子命令和真实进程验签：只调本构建 `1.0.0-27472029` 的固定 RVA，启动前核对三处入口机器码、`GameMode+0x308 == GameState` 以及当前进程路径；验签失败返回退出码 2，不会写未知版本。
- 界面仍为 F3 →「联机／存档／外观」三栏：存档页文案更新为“随时可保存或读取；读取返回存档当天机场”，v3.2.1 / v4.0.1 的拖动、缩放与按钮状态修复保留。无新增配置键。

### Verified / 验证
- Lua 5.4 语法解析通过（main.lua、AppleUI.lua、ModMenu input.lua 等）；`tests/test_savemanager.py` 通过。
- 更新 `tests/test_main_saves.py`（v4.1 harness）：真实 `main.lua` + `SaveManager.lua` 在 Lua 5.4 离线桩运行 56 个视图、10 次受控 helper 调用，覆盖任意阶段新建、两段确认、`leaveflight → startday` 顺序、13 项恢复与校验、写入失败回滚、切换失败不改数值、清残留计时、满槽、损坏槽、删除；输出 `MAIN_SAVE_V41_HARNESS_OK 56 views; 10 helper invocations`。
- 更新 `tests/test_appleui_live_mock.py`：`V401_REGRESSIONS_OK ...`、`APPLEUI_LIVE_MOCK_OK objects=385`、`APPLEUI_LIVE_MOCK_LOG_OK`。均为离线模拟，不等同于实机操作。
- **只读实机核对通过**：对运行中的 PID `9212` 执行 `TJ20Helper.exe status` 得到 `nativeSignatures=True`（三处新入口签名＋人数两处上限回读）。未 inject、未调用 native 入口、未写内存。
- **用户实机确认通过（2026-12-27 22:54–22:56）**：用户自行重启加载 v4.1.0 后确认“可以用了，上传吧”。安装目录 `TJ20Plus.log`：22:54:10 `save created slot=1 build=1.0.0-27472029 mod=4.1.0`；22:54:13 `save load begin slot=1 guard=before-load.tjsave mod=4.1.0`；helper `leaveflight ok pid=31688 phase=0 staging=False day=2 money=328 quota=1500 earned=328`，随后 `startday ok pid=31688 phase=1 staging=False day=2 money=328 quota=1500 earned=328`；22:54:20 `save loaded slot=1 guard=before-load.tjsave phase=airport mod=4.1.0`。实机保存后可回到存档当天机场且关键值保持；开发期仍遵守未重启/未注入/未向旧进程发送输入。
- 用户随后明确指示“可以用了，上传吧”；v4.1.0 已获授权上传 GitHub Release。

---

## 4.0.1 — 2026-12-27

### Fixed / 修复
- **「界面大小」滑块在 v4.0.0 被页面 Canvas 遮挡**：三张页面 Canvas 在标题栏控件之后创建，默认 ZOrder 更高，整页透明热区盖住了原生 Slider。现在把大小滑块固定为根面板 ZOrder **1200**，高于全部页面 Canvas 与透明点击层（900+），在「联机／存档／外观」任一页均可直接拖动（20%–300% 实时缩放）。
- **存档页按钮可用／禁用状态对比度加强**：浅色、深色各自新增 `saveDisabled*`、`saveLoad*`、`saveOverwrite*`、`saveDelete*` 设计令牌。禁用态为低存在感中性材质、弱化灰字、无彩色描边；启用操作分别采用实心蓝（新建）、蓝色柔和填充+蓝字+蓝边（读取）、更强中性填充+主文字+中性边（覆盖）、红色柔和底+高对比红字+红边（删除），均有独立悬停与按下反馈。深色主题单独调校，不是反色。

### Verified / 验证
- Lua 5.4 语法解析通过。
- 真实 `main.lua` + `AppleUI.lua` 的记录式 UMG 引擎桩回归通过：`V401_REGRESSIONS_OK sliderZ=1200 uiScale=1.80 leftDelta=496.0`、`APPLEUI_LIVE_MOCK_OK objects=385`、`APPLEUI_LIVE_MOCK_LOG_OK`。
- **未实机验证**：遵守“不要打扰正常游戏”，本轮没有重启、停止、注入或向运行中的游戏发送输入；正在运行的游戏仍是启动时加载的版本，v4.0.1 仅写入磁盘，下次用户自行重启后加载。未上传 GitHub。

---

## 4.0.0 — 2026-12-27

### Added / 新增
- **六槽位存档管理器**：面板新增「存档 / Saves」页，可对 6 个槽位执行新建、读取、覆盖、删除；读取／覆盖／删除需连续两次确认，切槽、切页或关闭取消待确认；满槽禁止新建，损坏槽显示“已损坏”并可覆盖或删除。
- `mod/TJ20Plus/Scripts/SaveManager.lua`：白名单保存 `Money`、`Upgrades`、`RescueLines`、`Quota`、`QuotaEarned`、`FlightsLeft`、`Cycle`、`Day`、`HereBiome`、`HereSky`、`DaySky`、`SelectedContract`、`bFired` 共 13 个数值进度字段；带格式版本、构建标记与字段校验；读取前写 `before-load.tjsave`，覆盖／删除前写 `slot-0N.tjsave.bak`；写入后逐项回读校验，失败回滚；仅在机组休息室可写读，主菜单或飞行中只允许删除旧槽位。不是完整关卡快照（不保存位置、乘客、行李、飞机姿态等），多人模式下仅建议主机独自在休息室使用。
- **UI 三栏分区**：标题栏下方新增「联机 / 存档 / 外观 / Play / Saves / Appearance」标签页；标题栏的界面大小滑块、拖动与关闭在所有页保留；联机页保留人数上限与提示，外观页整合主题／语言／快捷键／玻璃透明度，存档页集中槽位卡片、新建、读取、覆盖、删除和反馈提示。
- `Uninstall.ps1` 卸载前将非空模组存档复制到 `Mods\TJ20Plus-Saves-backup`（重名附时间戳），不随模组目录删除。
- 文档同步：README（中/英）、ARCHITECTURE、NOTICE、SHARING、TEST_REPORT、RELEASE_NOTES_v4.0.0；版本号与打包/CI脚本更新到 4.0.0。

### Verified / 验证（离线自动化，非实机）
- Lua 语法检查通过；`SaveManager.lua` 受控文件系统测试 `savemanager tests OK`。
- 真实 `main.lua`＋`SaveManager.lua`＋模拟游戏对象：34 个视图更新与回调通过，覆盖新建、二次确认读取、覆盖备份、满槽保护、两段式删除、损坏槽、休息室外保护与回滚、语言与定时器；`MAIN_SAVE_HARNESS_OK 34 views; 2 exec calls`。
- 真实 `main.lua`＋真实 `AppleUI.lua`＋记录式 UMG 引擎桩：构建 377 个对象、24 个控件、155 个显示绑定；三页切换、主题／语言切换、Refresh、打开与关闭无 Lua／绑定／回调错误，`APPLEUI_LIVE_MOCK_OK objects=377`。
- **未在本轮实机验证**：用户正在游玩，按“不要打扰正常游戏”仅更新磁盘文件，未重启或注入；真实游戏像素、鼠标点击存档按钮与游戏内读档需重启后确认，不把离线模拟写成实机通过。

---

## 3.2.1 — 2026-12-26

### Fixed / 修复
- **界面大小滑块拖动时“越缩越大”的反馈问题**：原生 UMG `USlider` 在面板缩小时会按新的轨道位置/长度重新计算原生值，旧轮询代码下一帧又把它当成新比例，导致从 104% 向左拖动时瞬间跳到 300%。现在按下瞬间记录“起始指针 + 起始轨道矩形 + 起始值”，整个拖动期间只按固定轨道矩形把指针映射成 20%–300%，并回写原生滑块屏蔽其过期的几何反馈。松手后 0.25 秒内同样忽略原生滑块滞后值，保存最终值；普通点击和键盘仍走原生滑块。
- **修复鼠标按住判定**：实测本作拖动原生 `USlider` 时 `IsInputKeyDown(LeftMouseButton)` 返回 `false`。新增的 `ModMenu.core.input.IsPointerButtonDown` 之外，以 `Input.WidgetIsDown(slider)`（`IsPressed` / `HasMouseCapture`）作为按住判据；一旦确认按住即可持续拖出轨道，松手或关闭面板（`M.Close`）时清理状态与鼠标捕获。
- 清除了本机旧版安装目录中残留的嵌套重复 `Scripts/lib/lib/ModMenu`（仓库/成品 ZIP 本来就没有）。它可能让开发时的局部测试加载旧 `input.lua`；安装脚本的干净目录安装不受影响。

### Verified / 验证
- 真实用户操作（16:49:38–16:49:52）：第一轮从 100% 拖遍 `0.20..3.00` 全程 129 次更新，松手为 **104%**；第二轮从 104% 向左拖到 **72%**（17 次更新，范围仅 `0.71..1.04`，没有跳到 300%），`config.txt` 写入 `uiscale=72`。日志无 `tick error`。
- 启动日志 `ui size drag input rawApi=true rawDown=false widgetDown=true` 证明降级判据确实在真实拖动中生效；结束后日志停止且面板正常响应。
- `docs/TEST_REPORT.md` 新增 V321-1..V321-4；版本号同步到 v3.2.1 并重新打包、校验与发布。

---

## 3.2.0 — 2026-12-26

### Added / 新增
- **整体缩放滑块（20%–300%）**：面板顶部右侧新增「界面大小 / Interface size」滑块；整块玻璃面板、圆角、真实背景模糊、图标、输入框、按钮、文字和全部控件随 `RenderScale` 同步缩放，并实时显示百分比。默认 100%（与 v3.1.0 相同），`config.txt` 新增 `uiscale=` 持久化保存，启动自动恢复。
- **拖动顶部移动面板**：按住面板顶部标题区域拖动即可移动到任意位置；拖动表面避开顶部快捷按钮与右上角关闭按钮。
- **可适配的边界保护**：整块面板能放进当前视口时保持在屏幕内（左右/上下各留 16px）；当放大到超过视口尺寸时，边界退回为始终保证顶部「界面大小」滑块所在条带可达，从而随时可以缩小或再次拖动。
- `main.lua` 的 `uiscale` 配置 clamp 到 20–300；旧 `config.txt` 缺失该键时默认 100。中文/英文界面、帮助文字、配置注释同步更新；`input.lua` 导出 `GetPointerXY` 供面板拖动读取指针。
- 版本升至 **v3.2.0**：`main.lua`、`AppleUI.lua` 页脚、`package.ps1`、CI、README（中/英）、NOTICE、ARCHITECTURE、TEST_REPORT、RELEASE_NOTES、SHARING 文档同步；发布截图更新为 `docs/screenshots/panel-glass-v3.2-zh.jpg`。

### Verified / 验证
- 实机干净构建：`size slider ready`、`built: 11 controls, 81 bindings`，无 `tick error`。
- 用户真实拖动测试覆盖 `uiscale=24/77`、164%、118%、77%；配置文件与重启恢复 77% 均确认，中文面板显示 v3.2.0 页脚。
- 拖动面板顶部实测成功（日志多次 `drag start → drag moving → drag end ... moved=true`）。
- 边界保护修正版已重启加载并打开复测；CUA 真实鼠标拖动因用户正在操作返回 `USER_ACTIVE`，修正后的边界钳制以代码与数值核算为准（见 `docs/TEST_REPORT.md` V32-4）。

---

## 3.1.0 — 2026-12-26

### Changed / 变更
- 玻璃拟态面板改用**真实背景模糊**：`BackgroundBlur` 的 `BlurStrength` 从 3.8/3.4 提升到 22（浅色与深色主题一致），并带 `-webkit` 等价物在 UMG 中无需额外处理；模糊强度随面板一起渐变。
- 新增**玻璃透明度滑块**：设置列表底部增加“玻璃透明度”行，可拖动 35%–95% 调节玻璃面板的不透明度；松手后自动保存到 `config.txt` 的 `glassopacity=`（35–95），重启后保持。
- 模组版本号升为 `3.1.0`；默认配置 `config.txt` 增加 `theme=auto` 与 `glassopacity=72` 两行自述默认值（旧配置自动兼容，缺失键按默认值处理）。
- 同步面板页脚、打包脚本、README（中英文）、NOTICE、测试报告与 GitHub Actions 工作流到 `v3.1.0`；新增本版发布说明与 CI 打包校验。
- 修复离开主菜单进入飞行场景后 F3 面板不显示：游戏切换自己的菜单层时会移除先前的 Widget；`AppleUI.Open` 现会在显示前重新 `AddToViewport(1005)`，运行中每 0.5 秒检查 `IsInViewport()` 并在被移除时自动重挂载（待重启游戏后实机复测）。

### Verified / 验证
- 实机构建无崩溃：`glass slider ready` 日志出现，控件/绑定计数由 68 增至 76（滑块相关 8 处），面板 F3 打开/关闭正常。
- 实机拖动滑块生效：用户拖动后 `config.txt` 写入 `glassopacity=95`，证明滑块回调、透明度写入与持久化链路完整。

---

## 3.0.0 — 2026-12-26

### Added / 新增
- 全新 **Apple iOS 原生玻璃拟态（Glassmorphism）界面**：`lib/AppleUI.lua` 自绘 UMG 面板，替代上一版 ModMenu 皮肤。
  - 浅色主题（珍珠白 `#F5F5F7`）与深色主题（深空灰 `#0A0A0B`）两套完整设计，圆角 20–28px，1px 半透明高光描边，多层柔和阴影，真实背景模糊。
  - 顶部快捷操作条（− / ＋ / ↺ / 文）＋ 细分隔线，下方为“外观主题／界面语言／快捷键”三行圆形图标菜单，行高 60px、图标底座 38px。
  - 打开动画 opacity＋scale(0.96→1)＋translateY，180–240ms ease-out；关闭平滑淡出；主题切换 240ms 颜色过渡。
  - 外观主题支持“自动（跟随 Windows）／浅色／深色”，手动选择后写入 `config.txt` 的 `theme=` 并持久化。
- 容量调节、应用、恢复 20 人、中途加入、快捷键改键、语言切换等既有功能全部保留，行为与 v2 一致。

### Changed / 变更
- 模组版本号升为 `3.0.0`；配置文件新增 `theme=auto|light|dark`（旧配置自动兼容）。
- 界面不再依赖 ModMenu 的皮肤层，仅复用其输入后端（引擎按键轮询）；`lib/AppleUI.lua` 为自包含 UI 控制器。

### Verified / 验证
- 实机构建无崩溃：根控件、背景模糊、玻璃面板、标题、快捷条、容量字段、主/次按钮、设置列表全部创建成功并加入视口；面板 F3 打开/关闭正常。
- 圆角采用反射修改引擎自有 `FSlateBrush`（`DrawAs=4` 圆角盒、`OutlineSettings.CornerRadii`、`RoundingType=1`），经探针实测可正确渲染，并带 `pcall` 兜底。

---

## 2.0.0 — 2026-12-26

### Repository publication / 开源发布
- Published publicly on GitHub by **HunNingTuu** at `k694631546-sketch/all-passengers-buckle-up-20-player-mod`, with the author name and copyright notices updated to HunNingTuu (third-party notices left intact).
- Added a full English guide in `README.md` and a full Simplified Chinese guide in `README.zh-CN.md`, plus contributing, security, code-of-conduct, issue/PR templates and a validation workflow.
- Repository metadata, bilingual descriptions and build/release instructions were added. Runtime behaviour of the mod is unchanged from the tested v2.0.0 build.

### Changed
- 面板改为与游戏一致的海军蓝／珊瑚橙配色：圆角标题、橙色主按钮、橙色选中态、深色细分隔线，去掉灰色默认皮肤与英文调试栏。
- 模组中文名统一为「多人模组」；中英文界面完整本地化，不再混杂两套文案。
- 界面语言支持“自动／简体中文／英文”，默认自动跟随游戏 `TJSettings.ini` 的 `Language`；手动选择后持久化。
- 默认快捷键仍为 F3，并可在面板中点击“修改快捷键”后直接按新键（F1–F12、A–Z、0–9、空格）；Esc 取消，设置立即生效并持久化。
- “应用”与“恢复 20 人”改在后台线程调用辅助程序，不再阻塞渲染线程；界面即时显示“正在应用设置…”。
- 配置文件升级为 UTF-8 的 `limit=20 / language=auto / hotkey=F3`，自动兼容并迁移 v1 的纯数字配置。

### Verified
- 新版中文面板在游戏实机成功打开／关闭；用户实际点击并验证了语言按钮、恢复 20 人与应用按钮。
- 实机验证：自动中文/手动英文渲染、Esc 取消改键、F3→F2→F3 用户改键、受控 F3→F4→（重启后仍为 F4）→改回 F3、旧键失效。
- 修复 `LoopAsync` 一次性后台应用需返回 true 的问题，并复测 12 人应用只触发一次、随后恢复 20；修复配置双 CRLF、安装脚本写坏 UTF-8 注释的问题。完整证据见 `docs/TEST_REPORT.md`。

## 1.0.0 — 2026-12-26

### Added
- F3 开关的中文游戏内 UMG 面板，可输入 6–20 的机组总人数上限并点击“应用上限”。
- 上限自动持久化到 `config.txt`，每次启动自动应用。
- 双内存补丁辅助程序 `TJ20Helper.exe`：带版本签名校验、范围校验、回读校验与本地日志。
- 对当前 `GameSession.MaxPlayers` 的实时同步，使已有对局对象跟随所选上限。
- 自带 UE4SS v4.0.0 离线安装包、一键安装/卸载脚本、MIT 许可与第三方声明。
- 说明：中途加入依赖原版进行中会话仍留在 Steam 搜索/允许 Join 的通路；提高并保留公开会话名额可避免“航班已满”。该联机行为受单账号测试环境限制，边界见 `docs/TEST_REPORT.md`。
