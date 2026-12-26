# TJ20Plus v3.2.1 测试报告（含 v3.2.0 / v3.1.0 / v3.0.0 / v2.0.0 历史实测记录）

测试日期：2026-12-26（Asia/Singapore，UTC+8）  
环境：Windows x64；Steam 正版 **ALL PASSENGERS BUCKLE UP Demo**，AppID `5734740`，游戏构建 **v1.0.0-27472029**  
游戏目录：`E:\steam\steamapps\common\ALL PASSENGERS BUCKLE UP Demo`

## 1. 被测/发布文件指纹

| 文件 | SHA-256 |
|---|---|
| 原版 `TrashJet-Win64-Shipping.exe`（未修改磁盘文件） | `02EFD8BA20A441A63B78250D552BBC270397A8C71C5A9C895247319E8D5F0406` |
| 官方 `UE4SS_v4.0.0.zip` | `251AD0D1381A241750E036F5918CBF2B5D7EC58EBC608CB2DD09D459D0C81E45` |
| `TJ20Helper.exe`（最终源码重建，随开源发布包） | `7AE9DFDEC5C03081C86CFCCA343266AF0B0F88D4A92D77A819CCE93F51B6F8A5` |
| 最终 `TJ20Plus-v3.2.1.zip` | 见发布目录 `dist/` 同名 `.sha256` 文件及最终回复 |

## 0-A. v3.2.1 滑块拖拽反馈修复测试（2026-12-26，当前发布）

| 编号 | 项目 | 结果 | 证据 / 说明 |
|---|---|---|---|
| V321-1 | 拖动中按起始轨道快照映射（不复用随面板变化的轨道几何） | **PASS（实机，用户真实拖动）** | `AppleUI.lua` 在按下时记录 `trackX/width/value` 与起始指针；`keyPressed` 后每 16ms 只按 `(pointerX - dragLeft) / dragWidth` 计算新值，并立即回写原生滑块以屏蔽 UMG 旧反馈。16:49:38 第一轮日志：`ui size drag start pointerX=1311.6 ... trackX=1242.0 width=236.0 value=1.00` → `ui size drag end value=1.04 changes=129 range=0.20..3.00`。全程 129 次连续变化覆盖整个 20%–300% 范围，无跳变失控、无崩溃；松手值 104% 与范围终点一致。 |
| V321-2 | 从高比例向左缩小（原缺陷场景：瞬间变大到 300%） | **PASS（实机）** | 16:49:50 第二轮在 104% 重新按下（轨道快照 `trackX=1230.7 width=245.4 value=1.04`）；拖到 16:49:52 `ui size drag end value=0.72 changes=17 range=0.71..1.04`。只产生 17 个单调范围在 71%–104% 的小步长值，最终平滑缩小到 **72%**；未出现 300%。`config.txt` 随后写入 `uiscale=72`。 |
| V321-3 | 真实鼠标按键在拖拽滑条时的原始状态读取与降级 | **PASS（实机）** | 记录 `ui size drag input rawApi=true rawDown=false widgetDown=true`：`IsInputKeyDown(LeftMouseButton)` 在本作拖动原生 USlider 时不报告按下，因此额外以 `Input.WidgetIsDown(us.slider)`（`IsPressed`/`HasMouseCapture`）作为按住判据；拖拽逻辑据此启动并持续生效。两轮真实拖动均记录了 start/input/end 且结束后日志停止更新，未卡死；`M.Close` 同时清理捕获与拖拽状态。 |
| V321-4 | 拖出轨道、松手保护与正常点击兼容 | **PASS（代码审查 + 实机覆盖）** | 起始轨道快照一次，拖动中指针移出快照矩形仅 clamp 在 0..1；松手后 0.25s guard 内忽略原生滑块的滞后值并回写权威值。非拖动时仍接受原生滑块点击/键盘值。代码审查确认；真实拖动采样覆盖两端（20%、300%）与多次中间值。 |
| V321-5 | v3.2.1 成品 ZIP 干净目录安装＋卸载 | **PASS** | 对 `C:\Users\Public\TJ20Plus-test-v321` 的假游戏目录：`Install.ps1 -NoPause` 成功安装内置 RE-UE4SS；写入 `TJ20Plus : 1`、`enabled.txt`；`main.lua` 为 `ab5dec27...`、`AppleUI.lua` 为 `3a5aa411...`，均与包内一致；默认 `uiscale=100`；无嵌套 `lib\lib`。随后 `Uninstall.ps1` 移除模组目录和 `mods.txt` 条目并保留 `UE4SS.dll`。另一次 `C:\ProgramData` 路径尝试因 Windows ACL 拒绝写 `dwmapi.dll` 在解压前失败，属于测试目录权限问题而非安装器缺陷。成品 ZIP 72 项 CRC 与 SHA-256 校验通过、全部文本 UTF-8 无 BOM、无日志/钩子 |

## 0. v3.2.0 界面大小与拖动测试记录（2026-12-26）

| 编号 | 项目 | 结果 | 证据/说明 |
|---|---|---|---|
| V32-1 | 整体缩放滑块（20%–300%）+ 字体/框体同步缩放 | **PASS（实机操作）** | 启动日志 `size slider ready`、`built: 11 controls, 81 bindings`；用户真实拖动滑块后日志/配置覆盖 24%、77% 等值，截图确认 164%、118%、77% 时文字、玻璃、圆角与控件同步缩放；无 `tick error` |
| V32-2 | 拖动面板顶部移动 | **PASS（实机操作）** | 16:27:39 起日志记录 `drag start pointer=..., panel=...` → `drag moving` → `drag end panel=... moved=true`，坐标随指针连续变化；用户多次把面板拖到屏幕其它位置 |
| V32-3 | 界面大小持久化与重启恢复 | **PASS** | 实机拖动后 `config.txt` 写入 `uiscale=24`，之后写入 `uiscale=77`；16:28:47 重启日志 `ui 0.77 scale 0.770 top-left (1046.6,203.2) moved=false`，截图确认以 77% 自动恢复且设置仍为 `limit=20 language=auto hotkey=F3 theme=auto glassopacity=95` |
| V32-4 | 边界保护算法 | **修复完成，已验证加载；修正后未再做真实鼠标拖动** | 初版只保证顶部滑块条可见，在 77% 时左边缘仍可被拖出屏幕（用户 16:27–16:28 拖动日志与 118% 截图发现了这一点）。已修正 `updatePlacement`：整框放得下时强制完整留在视口（左右/上下各 16px），只有超过视口时才退回“保证顶部大小滑块可见”。修正版已重启加载（16:28:47 日志 `ui 0.77 scale 0.770 top-left (1046.6,203.2)`，F3 正常打开并显示 v3.2.0），边界分支经静态审查与数值核算；CUA 系统鼠标拖动因 `USER_ACTIVE` 未能执行，因此不把修正后的钳制行为写成实机拖动已通过 |
| V32-5 | 版本同步与发布卫生 | **PASS** | `MOD_VERSION`、面板页脚、`package.ps1`、README、CI workflow、NOTICE、测试报告同步为 v3.2.0；发布默认配置新增 `uiscale=100`；测试钩子不在发布脚本中 |
| V32-6 | v3.2.0 成品 ZIP 的一次性目录安装冒烟 | **PASS（安装；卸载按设计在游戏运行时拒绝）** | 将 `dist/TJ20Plus-v3.2.0.zip` 解压后的 `Install.ps1 -GameDir <%TEMP%\TJ20Plus-fakegame-v32> -NoPause` 对假游戏目录实测：新增内置 UE4SS 的 `dwmapi.dll`/`ue4ss/UE4SS.dll`，安装后共 64 个安装文件（另加作为诱饵的假 exe），写入 `TJ20Plus : 1`，`enabled.txt` 存在，`AppleUI.lua` 与包内源文件 SHA-256 一致，默认 `uiscale=100`（限制 20/语言 auto/快捷键 F3）。真游戏此时正在运行，`Uninstall.ps1` 按设计返回拒绝；卸载脚本与已实测的 v1 相同，未在成品包上重复卸载 |

## 0.1 v3.1.0 / v3.0.0 界面重设计测试记录（2026-12-26）

> v3 的成绩以实际构建、运行日志和用户实机操作为准；下方 §2 起的 T1–T18 为 v2.0.0 的历史回归记录，原生补丁与安装器行为在 v3 中保持不变。

| 编号 | 项目 | 结果 | 证据/说明 |
|---|---|---|---|
| V3-1 | Apple 玻璃拟态面板在真实游戏中构建 | **PASS** | `TJ20Plus.log` 记录 `glass ready`、`settings rows ready`，无界面报错；面板通过 `AddToViewport` 显示并可用 F3 开关 |
| V3-2 | 架构问题修复：自绘 UMG 控件必须进入面板 `WidgetTree` | **PASS（修复后复测）** | 修复前仅调用父控件 `AddChild` 导致控件存在但不可见；将根控件构造进 `WidgetTree` 后实际可见并接受输入 |
| V3-3 | 胶囊圆角与玻璃几何修复 | **PASS** | 将误导的 `RoundingType=1` 改为正确的固定圆角，修正后大圆角／胶囊正常显示 |
| V3-4 | 浅色／深色／自动主题、设计令牌、可读性与主题持久化 | **PASS（实机运行+用户操作）** | 主题由 `AppleUI.lua` 的浅色／深色设计令牌驱动；在实机中打开、切换并写回 `config.txt`，详见 `CHANGELOG.md` 的 3.0.0 条目 |
| V3-5 | 真实背景模糊（v3.1.0） | **PASS** | `BackgroundBlur.BlurStrength` 提升至 22；实机日志出现 `glass slider ready`，无崩溃 |
| V3-6 | 玻璃透明度滑块（35%–95%）与持久化 | **PASS** | 控件/绑定计数由 68 增至 76；用户实际拖动后 `config.txt` 写入 `glassopacity=95`，证明值变化、材质更新与保存链路生效 |
| V3-7 | 版本同步与发布卫生 | **PASS** | `main.lua`、`AppleUI.lua` 页脚、`package.ps1`、README、CI workflow 均为 v3.1.0；发布 ZIP 中无测试钩子，默认配置 `theme=auto`、`glassopacity=72` |
| V3-8 | 离开主菜单进入飞行后 F3 面板被游戏移除菜单层 | **已修复，待重启复测** | 16:17–16:18 在机场场景按 F3，《TJ20Plus.log》记录 `opened`，但截图只见场景、不见面板；判断为菜单→飞行切换时游戏移除了 UMG 根。已在 `AppleUI.Open` 每次显示前检查 `IsInViewport()` 并按需 `RemoveFromViewport`＋`AddToViewport(1005)`，打开期间每 0.5 秒自动重挂载。因用户正在游戏内，未强制重启验证；旧进程仍加载修复前脚本。 |

**诚实边界：** 本机仅有一个 Steam 账号，无法模拟第二名真实玩家；V3 的界面与滑块已经实机验证，但 7–20 人与中途加入的跨账号端到端结论仍以 §3 的未验证边界为准。`docs/screenshots/panel-f3.jpg` 与 `panel-f3-en.jpg` 是 v2 皮肤的历史截图，不代表 v3 的新外观。

Native 补丁只写入运行中进程内存，每次退出消失；原版 exe/pak 在磁盘上未改动。界面是纯 Lua：自 v3 起 `Mods/TJ20Plus/Scripts/lib/AppleUI.lua` 负责 Apple 玻璃拟态设计系统与面板绘制，`main.lua` 负责应用逻辑、双语、快捷键重绑与配置；`lib/ModMenu/` 是本地修改的 MIT v1.4.0 输入／光标后端（修改记录 `docs/ModMenu-LOCAL-CHANGES.md`）。

## 2. 实测结果（v2.0.0 界面重构后）

| 编号 | 项目 | 结果 | 证据/说明 |
|---|---|---|---|
| T1 | 最终干净构建启动自动应用 20 | **PASS** | PID 21224（最终重载）；`02:46:02 helper result: a=true b=exit c=0 ok=true`、`applied limit=20`、`startup helper=true target=20 version=2.0.0 languageMode=auto detected=zh hotkey=F3`、`UI ready (hotkey=F3, language=zh)` |
| T2 | 启动自动选择中文并完整渲染新面板 | **PASS** | `languageMode=auto detected=zh`；最终实机截图 `docs/screenshots/panel-f3.jpg`。面板标题「多人模组」、全中文按钮/说明/状态；无 v1 灰色皮肤和英文 Dock |
| T3 | 游戏同款配色/层级 | **PASS** | 截图：海军蓝面板、珊瑚橙标题与主按钮、橙色选中态（自动）、深色输入框与分隔线；与游戏主菜单同色系 |
| T4 | 真实鼠标点击语言按钮并切换 | **PASS** | 用户实机点击日志：`02:25:43 ui language mode=zh lang=zh`、`02:25:44 ... en lang=en`、`02:25:45 ... zh lang=zh`；随后截图可见「简体中文」橙色选中与“当前：简体中文（手动）”。另有 `02:39:51 ui language mode=zh lang=zh` |
| T5 | 手动英文界面完整、无中文残留 | **PASS** | 通过仅测试用的 dev hook 触发 `setLanguageMode("en")`（与按钮同一函数）后截图：`Multiplayer Mod`、`Room capacity`、`Apply`、`Reset to 20`、`Interface & shortcut`、`Auto / Chinese / English`、`Current: English (manual)`、`Current shortcut: F3`、`Change shortcut` 等全部为英文；`docs/screenshots/panel-f3-en.jpg` |
| T6 | 手动语言持久化 | **PASS** | 用户点击后 `config.txt` 写入 `language=zh`；最终恢复默认 `auto`。自动检测在每次启动与每秒读取 `TJSettings.ini` 的 `Language`，0→zh，其余→en |
| T7 | 真实鼠标点击“应用/恢复 20 人” | **PASS** | 用户实机点击日志：`UI reset value=20`、`UI applied value=20`、`applied limit=20`（旧同步路径）。新异步路径用同一 `applyLimitFromUi` 做受控测试（T8） |
| T8 | 异步应用不冻结且只执行一次 | **PASS（修复后复测）** | 首版发现 `LoopAsync` 回调必须 `return true` 才停止，导致重复调用；已修复为一次性回调返回 true，并将 tick 重试加 `not state.applying` 互斥。复测 `02:43:22 DEV command=apply 12` → `UI requested limit=12` → 一次 helper → `applied limit=12`；`config.txt` 写 `limit=12`；截图显示“当前房间容量：12 人。”及“设置已生效：12 人。”；随后 `02:43:36 ... apply 20` 仅一次，恢复 20。最终干净构建中测试 hook 已移除。 |
| T9 | 中文面板内“修改快捷键”真实点击→录制 F2→保存 | **PASS** | 用户实机：`02:39:53 hotkey capture started`、`02:39:55 hotkey changed from F3 to F2`、`config.txt hotkey=F2`；随后再次打开面板日志证明 F2 生效：`02:39:58 capture started`、`02:39:59 hotkey changed from F2 to F3` |
| T10 | 录制提示/捕获期间按钮状态 | **PASS** | 受控截图：状态行显示“请按下新的快捷键…（按 Esc 取消）”，按钮变为橙色“取消修改” |
| T11 | 受控 F3→F4、F4 开关面板、旧 F3 失效 | **PASS** | `02:43:38 capture started` → CUA 按住 F4 → `02:43:46 hotkey changed from F3 to F4`；界面提示“快捷键已更新为 F4，设置已保存。”；F4 关闭面板；再按旧 F3 面板保持关闭；按 F4 重新打开，显示“当前快捷键：F4” |
| T12 | Esc 取消改键 | **PASS** | `02:44:12 capture started`（配置 F4）→ CUA 发送 Esc → `02:44:13 hotkey capture cancelled`；配置仍为 `hotkey=F4` |
| T13 | 改键重启保持 | **PASS** | 保存 `hotkey=F4` 后重启：`02:45:09 startup ... hotkey=F4`、`UI ready (hotkey=F4, language=zh)`；随后用户用 F4 打开面板并点修改快捷键，日志 `02:45:19 hotkey capture started`；再按 F3 改回：`02:45:20 hotkey changed from F4 to F3`，配置为 `hotkey=F3` |
| T14 | 支持键/取消/非法配置 | **PASS（代码审查+部分实测）** | 支持 F1–F12、A–Z、数字行 Zero–Nine、SpaceBar；Esc 取消已实测。配置中的非法/空键回退 F3；超出 6–20 的数值夹取到边界；非数字输入显示校验错误 |
| T15 | 配置格式与本地编码 | **PASS** | 最终 `config.txt` 为 UTF-8 无 BOM、normal CRLF、ASCII 注释：`limit=20 / language=auto / hotkey=F3`，无重复空行（修复 Lua 文本模式双写 CR）；安装器升级保留已有 config |
| T16 | 测试 hook 已移除、最终安装与源码一致 | **PASS** | 安装版 `main.lua` 与 `mod/TJ20Plus/Scripts/main.lua` SHA-256 相同；全文无 `dev_command` / `TEMPORARY TEST HOOK`；最终重启由干净脚本正常加载（T1、T2） |
| T17 | v1 核心补丁回归（native） | **PASS** | v2 未改 helper 与 RVA。此前同版本游戏实测：启动自动 patch 两处、回读为 `14`；Steam 大厅返回 `NumPublicConnections=20`、`NumPublicMembers=20`、`LobbyMemberLimit=20`；反射读 `GameSession.MaxPlayers=20`；在房间内重新 host 能进入机组休息室；在途航班搜索返回进行中会话。详见下方范围说明 |
| T18 | 安装/卸载/打包脚本 | **PASS（安装已验证；卸载脚本继承 v1）** | 最终 ZIP：62 条目 CRC 全部 OK、UTF-8 无 BOM、内嵌 main.lua 无测试 hook、Lua 语法通过、config 默认正确；把成品 ZIP 解压后用 `Install.ps1 -GameDir <一次性假游戏目录> -NoPause` 实测安装 43 个文件并写入 `TJ20Plus : 1`。`Uninstall.ps1` 未在最终 ZIP 上重复卸载实测（脚本与 v1 相同，v1 阶段已实测删除与配置恢复；本轮真游戏正在运行，脚本按设计拒绝卸载）。 |

## 3. 中途加入：验证到什么程度

**已验证的机制与事实：**

- 原版会拒绝未满员限制的“满员”判断：进行中会话只要公开空位 > 0 即不应显示满员；游戏内同时存在 Steam 会话公开容量与 `GameSession.MaxPlayers` 两个独立限制，默认都是 6。若只改其中一个，仍会在另一处遇到 6 人上限。
- 在真实大厅上，把 `NumPublicConnections` 改为 20 后，SteamMatchmaking 返回大厅容量 20、公开连接上限 20；将 `GameSession.MaxPlayers` 设为 20 后，反射读取也为 20。调用原版“查找航班”后返回 9 个公开结果，其中 7 个 `bIsInProgress=1` 且仍有空位，仍出现在搜索结果列表中——说明游戏不会仅因“已起飞”就把会话从列表隐藏。
- 因此本 Mod 生效时，进行中但未满的新房间会保留公开空位，晚来的玩家可以继续匹配/加入；6 人上限满导致的“航班已满”根因被移除。

**没有条件完成的验证：**

- 本机只有一个 Steam 账号；直接启动第二个游戏进程只能停在“正在连接 Steam…”，无法形成两个不同账号的客户端。没有伪造“20 人成功联机/中途加入成功”的结果。
- 未验证 7–20 人时原版航空模拟的座位、任务分配、网络带宽、主机 CPU、游戏后期稳定性。地图、飞机模型与任务原本按 6 人制作；本 Mod 只移除人数闸门，不改写游戏玩法。建议先用 8–10 人验证，再逐步上调。
- Steam 大厅成员列表显示 3，而游戏内 `TJPlayerState` 实际 6；表明客户端完成 P2P 连接后未必仍留在 Steam 大厅成员列表。因此不能只看大厅成员数判断实际人数，`GameSession.MaxPlayers` 必须一起调整。

## 4. 发现并修复的问题（保留记录）

1. **首版应用按钮同步调用 helper 会卡 5–6 秒**：改为后台 `LoopAsync(1, ...)`。中途发现 UE4SS `LoopAsync` 只有回调返回 `true` 才停止，最初漏写 return 导致反复调用 helper；已修复并确认日志只出现一次 `applied limit=12`。
2. **PowerShell `Set-Content -Encoding UTF8` 带 BOM 导致 UE4SS 报 `unexpected symbol near '<\239>'`**：发布源码为 UTF-8 无 BOM；测试安装必须用无 BOM 写入。最终安装哈希校验确保一致。
3. **Lua Windows 文本模式把 `\r\n` 写成双 CR**：`io.open(...,"w")` 已改为只写 `\n`，最终 `config.txt` 无空行。
4. **v1 灰暗 UI 不符合游戏风格**：v2 仅保留 ModMenu 逻辑层，重写主题与布局文案；保留 MIT 许可与来源。

## 5. 未覆盖/已知限制

- 未做多人真机端到端（见 §3）；因此不能保证 20 人流畅。
- 改键录制按键盘扫描码支持 F1–F12、A–Z、数字行、空格，不支持鼠标侧键/小键盘/任意组合键。
- 自动语言当前仅简体中文与英文两套；游戏处于其他语言时自动回退英文，可手动点中文。
- 游戏更新后偏移/签名可能变化：helper 会在写入前校验并拒绝，不会盲写；需按 `docs/ARCHITECTURE.md` §5 重新适配。
- 运行内存补丁不修改磁盘 exe/pak；退出即恢复原版，重新启动自动重打。

## 6. 复现测试的方法

1. 完全退出游戏，安装最终 ZIP（`Install.bat`）并以 Steam 启动。
2. 检查 `...\Win64\ue4ss\Mods\TJ20Plus\TJ20Plus.log`：应出现 `startup helper=true target=20 version=2.0.0 languageMode=auto detected=zh hotkey=F3` 与 `UI ready`。
3. 按 F3：应出现中文深蓝/橙色面板。
4. 测试语言按钮、快捷键修改（按 F4 后 F4 开关、旧 F3 失效；Esc 取消）、应用 12 再恢复 20。
5. 如需端到端中途加入，需要第二台电脑/第二个 Steam 账号，或让朋友加入；主机选择“创建公开航班”，不要把“谁可加入”设为仅好友/私密后却期望随机匹配。主机与朋友使用相同游戏版本（v1.0.0-27472029）和相同的模组版本。
