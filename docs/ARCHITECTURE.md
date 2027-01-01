# TJ20Plus 技术架构与逆向记录

> **v4.2.0 说明（当前）：** `helper_src/TJ20Helper.cs` 用 `BuildProfile[] PROFILES` 同时支持旧构建 `1.0.0-27472029`（配置名 `demo-27472029`）与 2027-01-01 Steam 更新 `1.0.0-69052845`（显示构建号；exe FileVersion `++UE5+Release-5.8-CL-58210709`，配置名 `ue58-58210709`）。新配置：建房人数设置指令 RVA `0x4A2349F`（`Session.NumPublicConnections` 立即数在 +4），`ATJGameMode::InitGameState` 的 `GameSession.MaxPlayers` 写入指令 RVA `0x4A34FF2`（立即数在 +6）；`ReturnToLobby(GM,0)` RVA `0x4A409A0`、`AirportRefresh(GM)` RVA `0x4A3B1A0`、`BeginBoarding(GM)` RVA `0x4A42530`。`apply` 只对有完整两处人数签名且取值命中 `C7 45 ?? imm32` / `C7 80 ?? ?? ?? ?? imm32` 模式的配置写入；`leaveflight`/`startday` 用选中配置的三处 UFunction 入口签名（48 字节）及 `GameMode+0x308 == GameState` 作为门禁。新 exe 大小 170,912,768 字节，SHA-256 `36f6ccd0096d16670a583c209e329642fbbac1774858d26d51eeb43b1fad5c0e`；旧配置与旧证据保持不变。**卡顿修复：** 旧 v4.1.0 的 `tick` 在 `helper_ok=false` 时每 3 秒同步 `os.execute`，更新后旧辅助每次 exit 3 并阻塞帧线程约 1–8 秒，形成无限冻结。v4.2.0 只在 `applyLimit` 失败后用 `AUTO_RETRY_DELAYS={5,20,60}` 安排 `LoopAsync` 异步重试；`tick` 只触发一次已到期的异步任务，绝不启动进程；最多 3 次后停止，手动应用成功或手动发起新尝试清零。界面绑定仅在面板打开时刷新。该规则由真实 `main.lua` 的 Lua 5.4 harness 验证；更新后实机启动辅助一次成功，用户主动存读档日志和只读截图亦证实新配置正常工作。

> **v4.1.0 说明：** 存档不再以 `bStaging == true` 为门槛：`main.lua` 的 `getSaveGame` 只要读到 `TJGameState` 就允许存档编码；`captureRunSnapshot` 仍只读 13 项白名单标量，不写入阶段和计时器。读档顺序为：备份 `before-load.tjsave` → 验签辅助 `leaveflight` 调 `ReturnToLobby(GM,0)`(RVA `0x4A52D70`) 与 `AirportRefresh(GM)`(RVA `0x4A4D6D0`) → Lua 清 `bStaging / StartAt / TurnAt` → 写回并回读 13 项 → 验签辅助 `startday` 调 `BeginBoarding(GM)`(RVA `0x4A548E0`) 进入当天机场 → 最终校验及必要时单次重写。`StartDay` 不在读档链里，`BeginBoarding` 本身把 `Phase` 设为 Boarding(1)；`ReturnToLobby(GM,0)` 的 `dl=0` 表示不强制结束该天。三个入口的机器码签名、`GameMode+0x308 == GameState`、进程路径均由 `TJHelper.cs` 在执行前校验。该流程在本机 Demo 构建 `1.0.0-27472029` 上通过离线模拟、只读签名核对，并已于 2026-12-27 22:54 在用户实机（PID 31688）成功执行：日志显示 `leaveflight ok`、`startday ok`，最终 `phase=airport`、`day=2`、`money=328`、`quota=1500`、`earned=328`；用户随后确认“可以用了”。细节与证据见 `TEST_REPORT.md` §0-X。

本文件记录为什么这样实现、改动的是哪两处内存指令、如何在中途加入场景下生效，以及游戏更新后如何重新适配。仅用于学习研究与个人联机。

> **v3.2.1 说明：** 下方架构图与部分小节沿用了 v2 时期的界面描述。自 v3.0.0 起，可见面板由原创的纯 Lua UMG/Slate 控制器 `mod/TJ20Plus/Scripts/lib/AppleUI.lua` 绘制（设计令牌、浅色／深色／自动主题、真实 `BackgroundBlur`、玻璃透明度滑块）；v3.2.0 又加入顶部「界面大小」整体缩放滑块（20%–300%，`uiscale=` 持久化）与顶部标题栏拖拽移动。缩放通过 `Panel:SetRenderScale` 同时作用于玻璃、模糊、图标、输入框和全部文字；`updatePlacement` 在整框放得下时把它限制在视口内，超屏时保证顶部大小滑块可达。`main.lua` 只负责应用逻辑、双语、快捷键、配置与回调；`lib/ModMenu/` 仅作为引擎输入／光标后端与辅助函数保留（`input.lua` 导出 `GetPointerXY` 供拖拽使用）。两处原生内存补丁（Steam 公开容量与 `GameSession.MaxPlayers`）与 v2 完全相同。v3.2.1 进一步修复拖动大小滑块时的自反馈：`pollUiSizeSlider` 在按下时快照 `trackX/width/value`，按固定轨道把起始指针位置映射为比例并回写原生 `USlider`；鼠标按住判据为 `Input.WidgetIsDown(slider)`（必要时叠加 `IsPointerButtonDown`），关闭面板时清理拖动与捕获。

> **v4.0.0 说明：** 可见面板现在由 `AppleUI.lua` 绘制三个同级页面 Canvas（`multiplayer`、`saves`、`appearance`），标题栏下方新增三个标签，`M.SetPage` 只切换各页 Canvas 的可见性并保留控件状态。联机页集中人数上限与应用按钮，外观页集中主题／语言／快捷键／玻璃透明度，新增的存档页集中六槽位存档库。`SaveManager.lua` 是独立模块：只在 `GameState.bStaging == true`（机组休息室）捕获存档；用白名单 13 个数值字段构造带格式版本、构建号和校验的纯文本 `.tjsave`；新增写 `slot-0N.tjsave`，覆盖／删除前写 `.tjsave.bak`，读取前写 `before-load.tjsave`，读取时逐字段回读校验并在失败时回滚当前游戏字段；任何存档内容都不会进入 `load`。原版游戏官方存档、exe、pak 不被改动。v4 开发期间用户正在正常游戏，未重启或注入其进程；v4 的界面与存档流程由真实模块的离线 UMG／文件系统自动化测试验证，实机像素及游戏内最终操作仍待用户重启后确认。

> **v4.0.1 修复：** v4.0.0 的三张页面 Canvas 后创建，ZOrder 高于标题栏原生大小 Slider，透明的整页热区会吞掉滑块点击。v4.0.1 在 `AppleUI.lua` 构建大小滑块时固定 `canvasAdd(..., 1200)`：高于全部页面 Canvas 与透明点击层（900+），因此三个标签页下均可直接拖动。另新增独立调校的浅色／深色 `saveDisabled*` / `saveLoad*` / `saveOverwrite*` / `saveDelete*` 令牌，存档操作在禁用时使用统一的中性弱化材质与灰字，启用时分别使用蓝、蓝描边、中性强调、红警示材质/文字/描边并保留悬停与按下反馈。只改界面，不改内存补丁、存档格式或配置键；本轮未重启或注入用户正在运行的游戏，需下次自行启动加载。

## 1. 总览

```
All Passengers Buckle Up Demo (UE5 / Shipping exe)
│
├─ UE4SS v4.0.0 (注入加载器, dwmapi.dll → ue4ss\UE4SS.dll)
│   └─ Lua mod "TJ20Plus"
│       ├─ lib/AppleUI.lua ── 自绘 Apple 玻璃拟态 UMG 面板（设计令牌、主题、真实模糊、滑块）
│       ├─ main.lua     ── 应用逻辑、双语、快捷键重绑、配置/校验/状态；调用 helper
│       └─ os.execute → TJ20Helper.exe apply <6..20>
│                              │ OpenProcess / ReadProcessMemory / WriteProcessMemory
│                              ▼
│         ┌─────────────────────────────────────────────────────┐
│         │ 原版 exe 中两个“6”：                                 │
│         │  A. ATJGameInstance 建房设置 NumPublicConnections     │
│         │  B. ATJGameMode 初始化 GameSession.MaxPlayers          │
│         └─────────────────────────────────────────────────────┘
└─ Steamworks: SteamMatchmaking lobby（好友/公开），P2P 数据通路（CONMETHOD=P2P, P2PPORT=7777）
```

没有修改磁盘上的游戏 `TrashJet-Win64-Shipping.exe`、pak 或存档；DLL/脚本在进程内生效。配置只写 `Mods\TJ20Plus\config.txt`，日志写同目录和 helper 同目录。

## 2. 为什么是两处“6”

### A. Steam 大厅公布容量 — 新房间

原版 `ATJGameInstance` 的高层建房入口（RVA `0x4A3A0C0`，`rcx=GameInstance`，`dl=mode`：0 公开 / 1 好友 / 2 仅邀请）会：

1. 清理旧会话状态，调用 `IOnlineSession` 辅助函数；
2. 在 RVA `0x4A38500` 的建房函数中构造 `FOnlineSessionSettings`；
3. 在这个构造里执行：

```asm
; RVA 0x4A3856F
48 C7 45 98 06 00 00 00    mov qword ptr [rbp-0x68], 6
```

`[rbp-0x68]` 是 `FOnlineSessionSettings.NumPublicConnections`（紧邻的 `NumPrivateConnections` 在高地址方向）。  
即原版最大 Steam 公开连接数是 **6**（含主机，所以最多 6 名玩家）。  
旁边还会写入允许中途加入、允许好友/公开搜索、自定义 `TJSTATE` / `TJFRIENDS` 等会话属性；`TJSTATE=1` 表示正在一场航班中。

**TJ20Plus 修改**：RVA `0x4A38573` 的 4 字节立即数 `06 00 00 00` → 目标值（如 `14 00 00 00`）。
这以后每次新建的 Steam 大厅会以新上限发布，并决定 `NUMOPENPUBCONN` 等公开空位。

> 错误教训：该指令的 imm 从 `0x4A38573` 开始，而不是 `0x4A38572`（后者的首字节是栈偏移 `0x98`）。最初一次补丁写错并立即恢复；最终 helper 以字节签名 `48 C7 45 98` + 回读校验避免再出现。

### B. 游戏内 `GameSession` 上限 — 实际对局对象

`ATJGameMode::InitGameState` 的代码（RVA `0x4A47712`）：

```asm
; RVA 0x4A47712
C7 80 AC 02 00 00 06 00 00 00   mov dword ptr [rax+0x2AC], 6   ; rax = GameSession
```

`rax` 来自 `ATJGameMode.GameSession`，该函数在创建 GameSession 后把 `MaxPlayers` 写成 6。  
原版 `GameSession.MaxPlayers` 的 UE 反射属性读回是 6。

**TJ20Plus 修改**：RVA `0x4A47718` 的 4 字节立即数 → 目标值。

此外，ModMenu 的 `applyLimit` 会对当前场景所有 `GameSession` 对象调用 `SetPropertyValue("MaxPlayers", value)`。因此：

- 新建房间：InitGameState 的原生补丁从源头给出新上限；
- 已有对局：反射同步当前 GameSession，无需重开即可影响新连接（但 Steam 公开空位/大厅容量只在重新创建房间时刷新）。

### 两处补丁对照表

| 层 | 含义 | 指令起始 RVA | 原字节 | 写入位置 RVA | 写入长度 | Helper 常量 |
|---|---|---|---|---|---|---|
| Steam 大厅 | `FOnlineSessionSettings.NumPublicConnections` | `0x4A3856F` | `48 C7 45 98 06 00 00 00` | `0x4A38573` | 4 | `SESSION_SETTINGS_RVA=0x4A3856F`，写 +4 |
| GameSession | `MaxPlayers`（`[GameSession+0x2AC]`） | `0x4A47712` | `C7 80 AC 02 00 00 06 00 00 00` | `0x4A47718` | 4 | `GAME_SESSION_RVA=0x4A47712`，写 +6 |

注意 RVA 是 **image RVA**（相对模块基址，非文件偏移）。基址每次启动可能不同；helper 用 `Process.MainModule.BaseAddress + RVA` 计算实际地址。

## 3. 中途加入（进行中航班）分析

### 3.1 原版网络栈

- `OnlineSubsystemSteam` 静态链接在游戏 exe 中；运行时加载 `Engine\Binaries\ThirdParty\Steamworks\Steamv164\Win64\steam_api64.dll`。
- 大厅属性（实测）：`CONMETHOD=P2P`、`P2PADDR=<主机 SteamID>`、`P2PPORT=7777`、`TJGAME_s=TrashJets`、`TJVERSION_s=1.0.0-27472029`、`TJSTATE_i=1`、`TJHOST_s=<主机名>`。
- 游戏自己维护 `TJGameState`/`TJPlayerState` 的玩家数组和 Ready 状态；Steam 大厅成员数在玩家通过 P2P 连入/离开后不总等于活跃玩家数。判断“满员”的联机路径最终用的是大厅的公开空位，而实际场景容纳受 `GameSession.MaxPlayers` 约束。

### 3.2 搜索结果与“空位”

- 搜索入口 RVA `0x4A39750` 调用 OnlineSubsystem `FindSessions`。`FOnlineSessionSearchResult` 包含内嵌 `FOnlineSession`（其中有 `SessionSettings`）、当前成员信息、公开/私有空位与 Ping 等。
- 可以实测到的字段（以搜索结果基址为基）：公开空位 `+0x114`、私有空位 `+0x110`、Ping `+0x118`（ms）；`SessionSettings.NumPublicConnections` 在 `+0x30` 位置（来自 `+0x28` 设置的 `+8`）。9 个公开房间实测：容量 6、空位 1–5、人数 1–3、Ping 93–248。
- 搜索回调把房间解析到 `GameInstance+0xD70` 的 UI 列表（每项 0x38 字节）：包含容量、当前人数、Ping、以及一个进行中/状态标记。在主机已起飞时实测返回 9 个其他公开房间，其中 **7 个标记为进行中**，且全部仍有公开空位——说明进行中的房间仍会被原版搜索接口展示。

### 3.3 Join 判定

- 真正发起加入的函数 RVA `0x4A3ADE0`（从搜索/邀请结果进入）。它检查：
  1. 结果有效且 `SessionSettings` 版本兼容（`incompatible version`/`version mismatch` 会拒绝）；
  2. 公开空位 `[result+0x114] > 0` **或** 私有空位 `[result+0x110] > 0`（和额外邀请条件）；
  3. 两者都为 0 → 显示 “Could not join that flight...”/“That flight is full.” 类提示，清理状态；
  4. 通过则置 `Boarding...`、发起 P2P 的连接流程。
- 在该路径没有看到“开始飞行后一律拒绝”的硬门槛；门槛是**版本和可用席位**。新主机房间以 20 发布且 GameSession 20 后，中途加入会看到公开空位，因而可以进入原本被 6 人“满员”挡住的加入路径。
- 私密/仅邀请模式（mode 2）关闭部分可被发现/可加入标志；测试中途加入请让主机用**“创建公开航班”**，至少用“创建航班（好友）”。

#### 3.3.1 `bAllowJoinInProgress` 的字节级确认

为避免把“允许中途加入”只当成口头结论，我把建房函数在公共模式（mode 0）写进 `FOnlineSessionSettings` 的字节与 UE 官方字段顺序逐项对上了。字段顺序参考 Unreal Engine 文档/公开头文件索引中的 [FOnlineSessionSettings](https://unreal-voyager.gitbook.io/reference/plugins/online/online-subsystem/online-session-settings/online-session-settings.md) 与 [UE 5.4 API](https://dev.epicgames.com/documentation/en-us/unreal-engine/API/Plugins/OnlineSubsystem/FOnlineSessionSettings?application_version=5.4)（官方 API 页仅证明字段和注释，声明顺序取自前者）：

| 相对 `FOnlineSessionSettings` 的偏移 | 字段 | 游戏建房写入（公开，Steam） |
|---:|---|---|
| `+0x08` | `NumPublicConnections` | 6（原版）/ 目标上限（TJ20Plus） |
| `+0x0C` | `NumPrivateConnections` | 0 |
| `+0x10` | `bShouldAdvertise` | 1 |
| `+0x11` | **`bAllowJoinInProgress`** | **1** |
| `+0x12` | `bIsLANMatch` | 0（Steam） |
| `+0x13` | `bIsDedicated` | 0 |
| `+0x14` | `bUsesStats` | 0 |
| `+0x15` | `bAllowInvites` | 1 |
| `+0x16` | `bUsesPresence` | 1 |
| `+0x17` | `bAllowJoinViaPresence` | 1 |
| `+0x18` | `bAllowJoinViaPresenceFriendsOnly` | 0（公开）；好友模式为 1 |
| `+0x19` | `bAntiCheatProtected` | 0 |
| `+0x1A` | `bUseLobbiesIfAvailable` | 1 |
| `+0x1B` | `bUseLobbiesVoiceChatIfAvailable` | 0 |

这些字节由建房函数 RVA `0x4A38500` 依次写入（在写入容量立即数之后）；实测创建出的 Steam 大厅也带 `CONMETHOD=P2P`、`TJSTATE=1`、`NUMPUBCONN=20`，说明我们看的确实是这个正在使用的设置对象，而不是没走到的死分支。

这说明：

1. 原版已经**显式允许**进行中加入（`bAllowJoinInProgress = 1`），不是我们凭猜测打开；真正缺的是人数上限。
2. UE 的 Steam 会话实现用这个标志更新大厅可加入状态；在对局进行中，只要成员数仍小于大厅成员上限，`SetLobbyJoinable` 保持为真。相关 OSS 行为可参见 Epic 论坛 [OnlineSubsystemSteam behaviour with Sessions and Join in Progress](https://forums.unrealengine.com/t/onlinesubsystemsteam-behaviour-with-sessions-and-join-in-progress-ue5-5/2500556) 中引用的 `SessionSettings.bAllowJoinInProgress && (LobbyMemberCount < MaxLobbyMembers)` 条件。
3. TJ20Plus 把 `NumPublicConnections` 从 6 改到 20 后，只要房间未满 20，空位就大于 0，可加入状态成立；不存在“要等到主机回休息室才能进”的代码条件（除非游戏其它非会话 UI 层另有拦截，见下方诚实边界）。

### 3.4 诚实边界

单机环境不能同时用同一 Steam 账号起两个有效客户端（第二实例停在“正在连接 Steam...”）。因此没有端到端证明两账号中间加入成功。可以确认的是：原版代码没有禁止进行中会话被搜索/加入，唯一实际拒绝条件是席位计算，而 TJ20Plus 把两个涉及席位的上限都扩大了。若你实机发现仍然拒绝，请保留 `UE4SS.log`、`TJ20Plus.log` 和当时的设置截图，这是最可能需要继续适配的点。

## 4. TJ20Plus 内部实现

### 4.1 `main.lua`

- `ModMenu.Init('TJ20Plus', initSpec)` 注册带 F3 开关的面板；`options`：`theme='dark'`, `inputBackend='engine'`, `cursorMode='modmenu'`, `cursorScale=1.25`, `fontScale=1.0`, `widthFrac=0.36`, `showFps=false` 等。
- 设置项：`maxPlayers` 数字输入，`fieldWidth` 足够宽，`min=6`, `max=20`, `step=1`；按钮 `apply` 与 `reset20` 调同一 `applyLimit`。
- `applyLimit(raw, request)`：
  - `math.floor(tonumber(raw))`，夹到 `[6,20]`，NaN/非数字回退到上次合法值；
  - 写 `config.txt`（纯数字 + 换行），更新 `state.target`；
  - 用 `os.execute('cmd /c ""'..helper..'" apply '..value..'"')` 启动 helper；检查 a/b/exit code；
  - 反射同步 `FindAllOf('GameSession')` → `SetPropertyValue('MaxPlayers', value)`，统计 `syncCount`；
  - 保存 `state.lastResult`、`state.lastSync`，更新标题/状态文本（例如 `已应用：20 人。当前对局对象已同步（1 个）。`）。
- 每次启动：读配置（缺省 20、非法夹取）→ apply → 打开 UI；`LoopAsync` 可做状态刷新。
- 日志：`TJ20Plus.log` 记录 helper 调用、退出码、同步数量、初始化就绪。无网络请求。

### 4.2 `TJ20Helper.exe`（C# / .NET Framework 4.x）

- `Main` 参数：`apply <6..20>` 或 `status`。无参/未知/越界返回 5。
- 查找当前用户同名游戏进程，优先校对路径为 `...\Win64\TrashJet-Win64-Shipping.exe`（从 helper 位置向上 5 层：`bin → Scripts → TJ20Plus → Mods → ue4ss → Win64`），避免误改其他进程。
- `OpenProcess` 所需权限。读取两处字节签名；任何一项不匹配，打印 `ERR unsupported_game_build`，返回 3，**不写任何字节**。
- 写入前 `VirtualProtectEx` 临时设 RWX（页原本 RX），写后恢复原保护；两处写入 4 字节；回读并确认等于请求值，否则返回 4。
- 日志 UTF-8 文本 `TJ20Helper.log`；成功退出码 0。
- 仅本地进程内存操作：不联网、不写注册表、不落服务、不改磁盘 exe。
- 错误码：0 OK；2 未找到/不能打开游戏；3 签名不符或版本不支持；4 回读失败；5 参数非法；99 未处理异常。

### 4.3 安装器

- `Install.ps1` 解析 `-GameDir`/环境变量/运行中进程路径/Steam 注册表 + `libraryfolders.vdf` + 各固定盘常见路径。
- 若缺 UE4SS：解压随包官方 v4.0.0 ZIP 到 `Win64`（得到 `dwmapi.dll`、`ue4ss\`），写 `.tj20plus-ue4ss-auto` 标记。
- 只把 `mod\TJ20Plus` 复制到 `ue4ss\Mods`；保留已有 `config.txt`；更新 `mods.txt` 顶部 `TJ20Plus : 1`，不破坏其他 mod 行。
- `Uninstall.ps1` 默认仅删 TJ20Plus；`-RemoveUE4SS` 才删整个 UE4SS（会连带其他 UE4SS mod，README 已警示）。

## 5. 游戏更新后怎么办

Shipping 版没有公开 PDB；本工程的 RVA 来自对本机 `v1.0.0-27472029` 与更新后 `v1.0.0-69052845` 的静态反汇编、验签和实时读取。v4.2.0 起更新适配流程为：

1. 先用 `TJ20Helper.exe status` 看选中的配置名、`nativeSignatures`、两处人数上限值；`apply` 对每个已知 `BuildProfile` 依次验签，全不匹配才 exit 3。
2. 在新 exe 中定位建房设置 `NumPublicConnections` 和 `ATJGameMode::InitGameState` 的 `GameSession.MaxPlayers` 写入；可用字符串 `"TJSTATE"`/`"Opening the gate..."`、UE 反射/对象转储存定位。新 UE5.8 指令模式为 `C7 45 ?? imm32` 和 `C7 80 ?? ?? ?? ?? imm32`；从旧版日志已知的 GameMode/GameState 继续定位三个 UFunction exec 入口并用 48 字节机器码确认。
3. 把新 RVA 与完整唯一机器码加入 `PROFILES`，保留旧配置；运行 `tools/build.ps1` 重编译，先 `status` 只读验签，再在用户允许时实机测试。未知构建始终拒绝，不能直接盲写。
4. 当前 v4.2.0 新配置证据：实机启动 `applied pid=32248 profile=ue58-58210709 limit=20`；`status` `sessionLimit=20 gameSessionMaxPlayers=20 nativeSignatures=True`；用户主动存读档 `leaveflight ok` → `startday ok` → `save loaded slot=1 ... phase=airport mod=4.2.0`。失败重试规则见顶部 v4.2.0 说明。

## 6. 逆向/调试参考（开发者环境，不在发行包中）

- UE4SS v4.0.0 + DevTools/Probe 生成对象/类转储；`ObjectDump` 的 `[f: addr]` 暴露 UFunction exec thunk。
- 用一个短命本地 C#/Python 辅助调用过 `ATJGameInstance` 的 Host 入口来进入真实机组休息室；用反射读 `MaxPlayers`；用 SteamMatchmaking 读大厅容量。
- 关键字符串 RVAs（.rdata，文件名偏移需 +0xA00 校正）：`That flight is full.` @ `0x85EDBA8`；`Server is full` @ `0x85EE080`；`Could not join that flight...` @ `0x85EDCF0`；`TJSTATE` @ `0x85ED4E8`；`TJFRIENDS` @ `0x85ED600`。
- 以上调试代码和过程不属于可分享 mod 的运行依赖；发布包只包含 `main.lua`, ModMenu, helper, 安装器与文档。

## 7. v2.0.0 界面与快捷键架构

v2 没有改动 native 补丁的偏移或写入流程，只重做了 Lua 侧界面与设置持久化：

- **单文件入口**：只有一个 `Scripts/main.lua`（约 30 KB）；v1 的 `ui.lua` 已并入。`config.txt` 变为 `limit`、`language`、`hotkey` 三个键，同时向后兼容 v1 的纯数字文件（`20`）。
- **ModMenu 本地主题**：`Scripts/lib/ModMenu` 是 vendored MIT ModMenu v1.4.0 的本地修改版。新增 `theme="game"` 配色（海军蓝面板、珊瑚橙主/选中按钮、橙金标题与当前值、深蓝输入框、细分隔线），显示标题/副标题、中文关闭按钮，隐藏默认英文 Dock 栏；中文字体强制加粗边缘避免游戏内缺字。修改明细见 `ModMenu-LOCAL-CHANGES.md`，原始许可见 `lib/ModMenu/LICENSE`。
- **语言**：`main.lua` 内置完整 `LOCALES.zh` / `LOCALES.en` 字符串表。`detectGameLanguage()` 读取 `%LOCALAPPDATA%\TrashJet\Saved\Config\TJSettings.ini` 的 `Language=<n>`；`0`→中文，其余→英文。`languageMode=auto` 时每秒检查一次并在变化时调用 `ModMenu.Register(buildSection())` + `SetChrome` 重建整页（保留面板开关状态）；手动 `zh`/`en` 固定语言并保存，不覆盖自动检测结果。
- **快捷键录制**：ModMenu 的 `input.lua` 增加 `BeginKeyCapture/EndKeyCapture/PollCapturedKey/IsCapturingKey/IsSupportedHotkey/SetToggleKeyName`。捕获期间引擎轮询暂停触发开关键并读取 `Key.IsInputKeyDown`。`main.lua` 在游戏线程 40 ms 轮询中接收 F1–F12、A–Z、0–9、SpaceBar；Esc 取消。通过 `ModMenu.SetKey(captured)` 立即替换轮询键、写回 config。
- **同步/异步应用**：启动仍同步运行 helper（保证首启即生效）。面板按钮走 `applyLimitFromUi`：校验/夹取 6–20 → 保存配置 → 显示“正在应用设置，请稍候…” → `LoopAsync(1, ...)` 在后台线程执行 `os.execute` 调用 helper；完成后回到游戏线程 `describeApplied()` 更新 `GameSession.MaxPlayers`、状态文本和保存。每秒 tick 仍只同步已存在的 `GameSession` actor（当前对局容量），不会反复写 Steam 状态。
- **配置写出**：ASCII 头注释 + CRLF，UTF-8 无 BOM；安装升级保留旧文件，仅缺省时复制默认 `limit=20, language=auto, hotkey=F3`。
- **测试钩子**：`dev_command.txt` / `LoopInGameThreadWithDelay(200, ...)` 只在测试时临时追加到已安装副本，**不属于源码和发布包**；最终安装由干净的 `main.lua` 覆盖。
