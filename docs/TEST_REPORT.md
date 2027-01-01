# TJ20Plus v4.2.0 测试报告（含 2027-01-01 新版实机验证与 v4.1.0 / v4.0.1 / v4.0.0 / v3.x / v2.0.0 历史记录）

测试日期：2026-12-26 至 2027-01-01（Asia/Singapore，UTC+8）；v4.2.0 更新适配、回归与实机验证 2027-01-01 下午
环境：Windows x64；Steam 正版 **ALL PASSENGERS BUCKLE UP Demo**，AppID `5734740`。当前验证构建 **v1.0.0-69052845**（2027-01-01 更新，UE 5.8 CL 58210709）；历史验证构建 **v1.0.0-27472029**（v4.1.0 及以前）
游戏目录：`E:\steam\steamapps\common\ALL PASSENGERS BUCKLE UP Demo`

## 1. 被测/发布文件指纹（v4.2.0 当前）

| 文件 | SHA-256 |
|---|---|
| 更新后游戏 `TrashJet-Win64-Shipping.exe`（170,912,768 字节，FileVersion `++UE5+Release-5.8-CL-58210709`，未修改磁盘文件） | `36f6ccd0096d16670a583c209e329642fbbac1774858d26d51eeb43b1fad5c0e` |
| 旧游戏 `TrashJet-Win64-Shipping.exe`（历史记录） | `02EFD8BA20A441A63B78250D552BBC270397A8C71C5A9C895247319E8D5F0406` |
| 官方 `UE4SS_v4.0.0.zip` | `251AD0D1381A241750E036F5918CBF2B5D7EC58EBC608CB2DD09D459D0C81E45` |
| 最终 `TJ20Helper.exe`（v4.2.0 双配置，19,968 字节） | `8f57b2779c9f0446058622e230f772b432614756ce73c929586610c4ebce87e0` |
| `helper_src/TJ20Helper.cs`（v4.2.0 源码） | `83433f5a37e9d71685ef056a269ca0111143818c1755df33e11a447a5fb192ae` |
| 最终 `main.lua`（v4.2.0） | `9fbe257de964469db477d70690ab427add2b29b6275c996d096ee88c2084fbb0` |
| 最终 `AppleUI.lua`（v4.2.0） | `d100f61dffce62e884ad6f6e273973ba3614e61a150786da308998bfd59c6c13` |
| `SaveManager.lua`（沿用 v4.0.0） | `a97a8ff4bc2b9053da76e45941c8db13649403e00226266857a9b66528e3877c` |
| `tests/test_main_saves.py`（v4.2.0） | `a9003cb57e2ee04b21ca6eea5b35ee4ed8c958cec14a184374be7f45b4d0b778` |
| `tests/test_savemanager.py` | `015597f696911663800d00d26a86e223236ff7a8bea38f87b8698273d9554ef7` |
| `tests/test_appleui_live_mock.py`（保留 v4.0.1/v4.1 回归） | `169f23a0e735e4d4ddb76511e02e3682b9816c7320685faa24e4b323a70d130f` |
| 最终 `TJ20Plus-v4.2.0.zip` | 见 `dist/TJ20Plus-v4.2.0.zip.sha256` 与最终回复；ZIP 内部清单为 `SHA256SUMS.txt`（ZIP 自身哈希不能写入自身） |

历史 v4.1.0 指纹：`TJ20Helper.exe` `bc24a3f2…`，`TJ20Helper.cs` `9e5af91c…`，`main.lua` `7520633a…`，`AppleUI.lua` `22bdb1b6…`，`tests/test_main_saves.py` `e85a110c…`；完整值见 Git 历史或 v4.1.0 发布标签（commit d7c02ca）。上表是当前可复现的最终文件。

## 0-Y. v4.2.0 新版适配与卡顿修复（2027-01-01；实机日志＋离线自动化）

### 0-Y.1 更新后失效与卡顿的根因证据

- 游戏已在磁盘/运行中更新为显示版本 `v1.0.0-69052845`，exe FileVersion `++UE5+Release-5.8-CL-58210709`，大小 170,912,768 字节（旧版不同）。旧辅助只认识 `1.0.0-27472029` 固定 RVA/机器码，对新版 `apply` 返回 exit 3；`TJ20Helper.log`：`15:34:32.896 signature mismatch pid=14980 s=0D-18-42-EA-02-EB-03-0F g=00-00-10-C7-44-24-28-08-00-00`。
- 旧 `main.lua` 的 `tick` 在 `helper_ok=false` 时每 3 秒同步调用一次 `os.execute(... apply ...)`。安装日志中成对调用/结果相隔约 1–8 秒（如 15:32:16 调用→15:32:21 返回），同步阻塞期间游戏画面停滞；无限重试使卡顿持续。这是更新触发的失败重试路径缺陷，不是机器硬件问题。
- 修复后 `tick` 只触发已到期的单次异步重试：`applyLimit` 失败安排 +5 秒、再 +20 秒、再 +60 秒，最多三次后停止；手动应用/手动成功清除计数；成功后不重探。空闲 UI 绑定只在面板打开时刷新。启动时仍只调用一次辅助（15:44:31 调用→15:44:32 成功），新版一次即成功，故无重试。

### 0-Y.2 验收记录

| 编号 | 项目 | 结果 | 证据 |
|---|---|---|---|
| V42-1 | 新版辅助双配置验签与编译 | **PASS** | `tools/build.ps1` 重编译 19,968 字节；`status`：`OK pid=32248 base=0x7FF7972E0000 profile=ue58-58210709 sessionLimit=20 gameSessionMaxPlayers=20 nativeSignatures=True`；新构建两处人数指令与三处 native 入口签名匹配。 |
| V42-2 | 新版实机启动应用与 F3 显示 | **PASS（实机）** | 2027-01-01 15:44:31–32 `TJ20Plus.log`：`startup helper=true target=20 version=4.2.0`；辅助日志 `applied pid=32248 profile=ue58-58210709 limit=20 session=48-C7-45-98-14-00-00-00 gamesession=C7-80-AC-02-00-00-14-00-00-00`。只读截图 `docs/screenshots/panel-v4.2.0-new-build-zh.jpg` 显示版本号 1.0.0-69052845、绿色“设置已生效：20 人”、页脚 TJ20Plus v4.2.0。 |
| V42-3 | 卡顿修复离线回归 | **PASS（真实 main.lua，Lua 5.4 桩）** | `python tests/test_main_saves.py`：`MAIN_SAVE_V42_HARNESS_OK 405 views; 15 helper invocations; retry backoff verified`。确认 `tick` 无 helper 调用；离线失败精确触发 5/20/60 秒三次、各一次；耗尽后不再自动；成功后 200 帧不再探测。 |
| V42-4 | UI 与 SaveManager 回归 | **PASS（离线）** | `tests/test_appleui_live_mock.py` 输出 `V401_REGRESSIONS_OK sliderZ=1200 uiScale=1.80 leftDelta=496.0`、`APPLEUI_LIVE_MOCK_OK objects=385`、`APPLEUI_LIVE_MOCK_LOG_OK`。`PYTHONPATH='../_work/pylibs' python tests/test_savemanager.py` 输出 `savemanager tests OK`。最终 `main.lua`（改了存档元数据构建号）下重跑通过。 |
| V42-5 | 实机启动后无同步重试、游戏正常运行 | **PASS（实机日志/只读观察）** | 15:44:32 后安装日志无 `helper auto-retry`；只读截图显示大厅 FPS 约 110、F3 可打开，用户可正常操作。没有向游戏注入或附加调试器。 |
| V42-6 | 新版实机读档回存档当天机场 | **PASS（用户主动操作，只读日志/截图）** | 15:46:02–08 `TJ20Plus.log`：`save load begin slot=1 guard=before-load.tjsave mod=4.2.0` → `helper native leaveflight ... exit0 ok` (`phase=0 staging=False`) → `helper native startday ... exit0 ok` (`phase=1 day=5 money=3477 quota=6250 earned=6643`) → `save loaded slot=1 guard=before-load.tjsave phase=airport mod=4.2.0`。只读截图 `airport-loaded-v4.2.0-new-build-zh.jpg` 显示机场与 $3,477。 |
| V42-7 | 安装包与文档完整性 | **PASS（离线构建）** | `tools/package.ps1` 生成最终 v4.2.0 ZIP、两份 `.sha256`、包内 `SHA256SUMS.txt`；解压后逐条目检查 CRC、必需文件、无日志/私密截图残留，并核对清单中的 main.lua / AppleUI.lua / SaveManager.lua / helper exe / helper 源码 / UE4SS 六个哈希。实际哈希/大小见最终回复与 `.sha256`。 |
| V42-9 | 成品 ZIP 升级安装分支（假游戏目录）与全新安装限制 | **升级分支 PASS；全新 UE4SS 分支本轮未复验** | 最终 ZIP 解压到工作区临时 `_smoke_final`，假游戏目录内预置两个“已有 UE4SS”标记（目录桩 `dwmapi.dll` 与文本桩 `ue4ss\UE4SS.dll`，不含真实加载器），并放旧 `config.txt` 哨兵。实际运行包内 `Install.ps1 -GameDir … -NoPause`：输出 `Existing UE4SS detected; leaving it untouched.`、`Preserved existing config.txt.`，成功安装 v4.2.0；`main.lua` 哈希与包内相同，`mods.txt` 为 `TJ20Plus : 1`，旧配置哨兵保留。随后运行 `Uninstall.ps1`：因用户游戏正在运行按设计拒绝（退出码 2），模组仍在；测试未终止游戏，假目录随后清除。注：本机当前安全策略拒绝我们的进程新建名为 `dwmapi.dll` 的文件（PowerShell/.NET 的 `ExtractToDirectory`/`File.Create`、Python `open`、重命名到该名字均 Access Denied；旧版 `Install.ps1` 未改动），因此没有在本机重跑随包 UE4SS 的全新安装或完成卸载清理；历史全新安装 PASS 见 V321-5/V32-6。该限制不影响本机已安装且正在使用的真实环境。 |
| V42-8 | 20 个真人账号满员大厅、第二账号中途加入端到端 | **本机未验证（沿用已知限制）** | 仅一个 Steam 账号。新版实机回读的是两份内存上限均为 20，未实际联机 20 人；中途加入机制与旧版相同（提高两处上限并保留进行中可加入大厅），不能把内存值验证说成 20 人联机实测。 |

补充：实机加载的 `main.lua` 是启动时写入磁盘的版本 `8d6adf40a86cf44c3976967be0ec765b5569b860d4ef34f2af32ae1312f951af`；之后最终源码只把仅供存档元数据的 `GAME_BUILD` 常量改为 `1.0.0-69052845`（最终 SHA-256 `9fbe257d…`），执行逻辑、补丁、UI 完全相同，最终源码已重跑 V42-3/4 并通过。未重启正在被用户使用的游戏进程。

## 0-X. v4.1.0 随时存档 / 读档回到存档日机场（2026-12-27 晚；离线自动化 + 只读签名核对 + **用户实机确认**）

> **后续实机结果：用户自行重启后于 22:56 回复“可以用了，上传吧”，并授权上传 GitHub。** 以下保留开发期“不打扰正在运行的游戏”的原始隔离说明；实际保存与读档的成功证据见 V41-6。
>
> 用户当时仍在正常游玩，并再次明确要求“不要打扰我正常游戏”。本轮**没有**停止、重启、附加、注入、发送输入或写内存到运行中的游戏进程 PID `9212`。只对安装目录副本运行了只读的 `status` 验签；其它测试全部在离线 Lua 桩中执行。v4.1.0 文件已写入本地磁盘（安装目录与源码仓库），运行中的进程仍执行其启动时加载的 v4.0.1 代码，**下次用户自己退出并重启后才会加载 v4.1.0**。

### 设计上修复的根因

- v4.0.1 的 `getSaveGame()` 要求 `TJGameState.bStaging == true`；该标志只在机组休息室为真，用户进入第 1 天机场后已为假（`Phase == Boarding/Takeoff/Cruise/Approach/...` 亦然），所以存档页所有按钮都是灰的。v4.1.0 只要求存在可读的活动 `TJGameState`；主菜单/加载中才无进度可存。空槽、满六槽禁用和二次确认仍保留。
- 读取不再只回写数值：先备份 `before-load.tjsave`，经验签的内置原生小助手完成 `leaveflight → startday`，使游戏自身把状态切回休息室路径下的当天机场，再写入并回读 13 项白名单。仅保存关键数值，不保存机上场景、位置、乘客、货物、合同内容或多玩家会话。读取发生在机场＝存档的 Day 重新开始；不精确恢复存档时刻的航班状态。

### 验证表

| 编号 | 项目 | 结果 | 证据 / 说明 |
|---|---|---|---|
| V41-1 | Lua 5.4 语法解析（`main.lua`、`AppleUI.lua`、`lib/ModMenu/core/input.lua` 等；SaveManager / ModMenu 其它源） | **PASS（离线）** | 对工作源码与安装副本逐一解析，全部成功，退出码 0。 |
| V41-2 | 真正 `main.lua` + `SaveManager.lua` 在 Lua 5.4 离线桩下：任意阶段存/读行为、顺序、回滚 | **PASS（离线模拟）** | `tests/test_main_saves.py`：`MAIN_SAVE_V41_HARNESS_OK 56 views; 10 helper invocations`。覆盖休息室与机场/飞行中均可新建；`New` 后 `Load` 需再点确认；`Overwrite`/`Delete` 二次确认；读档严格按 `leaveflight` 成功 → 清 `bStaging/StartAt/TurnAt` 并回读13项 → `startday` 成功 → 终检、必要时一次重写；`leaveflight` 或 `startday` 失败分别走取消/恢复回滚路径且不改数值；写失败回滚已改字段；六满槽、损坏槽、文件读写异常信息等。桩只模拟原生调用契约，不执行真实游戏二进制。 |
| V41-3 | `SaveManager.lua` 单元测试 + AppleUI v4.0.1/v4.1 模型回归 | **PASS（离线模拟）** | `tests/test_savemanager.py`：`savemanager tests OK`（含损坏校验、原子写/备份、6槽上限等）。`tests/test_appleui_live_mock.py` 退出码 0：含 `V401_REGRESSIONS_OK`、`APPLEUI_LIVE_MOCK_OK objects=385`、`APPLEUI_LIVE_MOCK_LOG_OK`；确认 Save 页按钮在存在 GS、无 GS、禁用槽等状态的 token/材质、四组启用/禁用描边不同、确认按钮切换、重新进入 Saves 页等；同脚本载入真 `SaveManager.lua` 核对。模型/令牌级，不替代真实像素与真实鼠标。 |
| V41-4 | `TJ20Helper.exe` 新 native 入口在本机真实运行游戏中的只读验签 | **PASS（只读）** | `helper status`（以新 helper 对 PID `9212`，由安装路径查进程）输出：`nativeSignatures=true`, `limitImm=20`, `gameSessionLimit=20`、`gameModeInit found` 等；仅读取。新增 `ValidateNativeSignatures` 核对 `ReturnToLobby` @ `0x4A52D70`、`AirportRefresh` @ `0x4A4D6D0`、`BeginBoarding` @ `0x4A548E0` 的函数字节、`GameMode+0x308 == GameState` 与游戏路径。RVA/签名只适用本机 Demo `v1.0.0-27472029`，其它版本返回退出码 2，不盲调。 |
| V41-5 | v4.1.0 文档/校验/离线打包与包内指纹一致性 | **PASS（离线构建）** | 重新运行 `tools/package.ps1`；版本、`RELEASE_NOTES_v4.1.0.md`、截图、helper、tests 均入包；`SHA256SUMS.txt` 与最终 ZIP 同名 `.sha256` 见 `dist/`。最终具体文件大小、ZIP SHA-256 与条目核对在完成打包后记入最终回复与 `.sha256`。 |
| V41-6 | **实机**在游戏中保存、读取后回到存档当天机场并恢复数值 | **PASS（用户实机确认，2026-12-27 22:54–22:56；日志留证）** | 用户回复“可以用了，上传吧”。安装目录 `TJ20Plus.log` 原文：22:54:10 `save created slot=1 build=1.0.0-27472029 mod=4.1.0`；22:54:13 `save load begin slot=1 guard=before-load.tjsave mod=4.1.0`；辅助输出 `native leaveflight ok pid=31688 phase=0 staging=False day=2 money=328 quota=1500 earned=328`；随后 `native startday ok pid=31688 phase=1 staging=False day=2 money=328 quota=1500 earned=328`；22:54:20 `save loaded slot=1 guard=before-load.tjsave phase=airport mod=4.1.0`。直接证明：第 2 天成功创建存档；读取后原生切换成功，回到存档当天的机场（phase=airport），金钱 328、配额 1500、已赚配额 328 等日志映射字段与存档一致。该结论来自用户实机操作与游戏安装日志；日志未列出的字段/阶段以离线测试覆盖，不扩大宣称。 |
| V41-7 | 不打扰正在运行的游戏 | **遵守 / YES；用户后来自行重启** | 开发期未停止/重启旧进程、未发送输入、未写入旧 PID `9212`；只写盘安装副本。用户随后自行退出、重启加载 v4.1.0（新 PID `31688`），主动实测后确认“可以用了”。 |

### 已知边界与后续

1. 存档白名单仍是 13 项标量（`Money, Upgrades, RescueLines, Quota, QuotaEarned, FlightsLeft, Cycle, Day, HereBiome, HereSky, DaySky, SelectedContract, bFired`）；不包含 `Lots`、合同池内容、天气单元、乘务/乘客/货物/货舱状态、门/登机口/电话、玩家位置或机上状态。`Plane` 等仅间接由原生进入当天机场后重新生成/复位。
2. 读档后由 `ReturnToLobby` + `AirportRefresh` + `BeginBoarding` 走原生机场日流程；是否完整清理当前飞行中的委托、残留过场或远端乘客需要实机确认。帮助提示只在单机或有把握不干扰他人的主机上使用；不做多人同步。
3. 原生入口只匹配当前构建签名；游戏更新后 helper 会拒绝调用，届时需重新定位/验签。
4. 本版本已获用户授权并上传 GitHub Release v4.1.0；native 读档已由用户在实机确认可用（V41-6）。实机支持仍是 13 项关键数值 + 回到存档当天机场，不是整机快照；如遇特定阶段或多人场景异常，请把 `TJ20Plus.log` 与 `Saves` 目录备份交给作者定位；`before-load.tjsave` 是最近一次读档前的快照。

---

## 0-Y. v4.0.1 界面可用性修复（2026-12-27；仅在磁盘更新，未重启/注入正在运行的游戏）

> 本轮用户正在正常游玩并明确要求“不要打扰”。未执行停止、重启、注入、附加或输入动作；只在离线副本与临时目录运行检查，然后将 v4.0.1 文件写入磁盘。运行中的进程继续执行它启动时加载的脚本；下表实机项不作为 PASS。

| 编号 | 项目 | 结果 | 证据 / 说明 |
|---|---|---|---|
| V401-1 | 根因定位：`sizeSlider` 被后创建的页面 Canvas 遮挡 | **PASS（代码路径确认）** | `AppleUI.lua` 中 Slider 原用默认 `nextZ()`（约 36），随后三张 `pageCanvases` 各用 `nextZ()` 得到更高 ZOrder；整页 Canvas 覆盖到标题栏区域。标签／拖动透明按钮在 900+。将 Slider 槽显式设为 `ZOrder=1200` 后，它在兄弟层级优先参与 Slate 命中测试。 |
| V401-2 | Lua 5.4 语法解析（`main.lua`、`AppleUI.lua`、`ModMenu/core/input.lua`） | **PASS（离线）** | `python _work/syntaxcheck.py TJ20Plus/mod/TJ20Plus/Scripts`：`OK main.lua ...`、`OK lib/AppleUI.lua ...`、`OK lib/ModMenu/core/input.lua ...`，退出码 0。 |
| V401-3 | 真实 `main.lua` + `AppleUI.lua` + `SaveManager.lua` 记录式引擎桩回归 | **PASS（离线模拟）** | `python tests/test_appleui_live_mock.py`：`V401_REGRESSIONS_OK sliderZ=1200 uiScale=1.80 leftDelta=496.0`、`APPLEUI_LIVE_MOCK_OK objects=385`、`APPLEUI_LIVE_MOCK_LOG_OK`。断言：Slider `Slot._z == 1200` 且三张页面 Canvas 的 `_z < 1200`；对原生 Slider 设置 1.8 后主循环将其同步到 `uiScale=1.8`、标签 `180%` 并使面板重排；浅/深主题禁用材质与 accent/new/load/overwrite/delete 的底色、标签、描边均不同；启用中性、警示背景不透明度高于禁用背景。该测试为模型与令牌级，不替代真实像素或真实鼠标交互。 |
| V401-4 | v4.0.1 修复后的实机拖动大小滑块、存档页按钮实机观感 | **未执行 / NOT VERIFIED** | 遵守用户“正在玩，不要打扰”的约束，未重启或注入；v4.0.1 仅写入磁盘安装目录，下次用户自行重启后才加载。旧进程仍为 v4.0.0 加载版本。上线前/重启后应实机复测标题大小滑块在联机页/存档页/外观页均可拖动，并目视检查两种主题存档按钮启用/禁用区分。 |

---

## 0-Z. v4.0.0 存档管理器与三栏 UI 测试（2026-12-27；离线自动化，非实机）

> **范围说明：** 用户明确要求在正常游玩期间不要打扰。因此 v4.0.0 开发全程**没有重启、停止、注入、附加到正在运行的游戏进程，也没有发送游戏内输入**；仅将新脚本文件复制到磁盘安装目录（运行中的旧进程继续使用其已加载的代码，未受影响，下次自行重启才会加载 v4）。下面全部为离线验证；v4 的实机像素、鼠标点击与游戏内存档效果**尚未**在真实游戏里确认，报告不把它们算作 PASS。

| 编号 | 项目 | 结果 | 证据 / 说明 |
|---|---|---|---|
| V4-1 | Lua 5.4 语法解析：`main.lua`、`AppleUI.lua`、`SaveManager.lua`、`ModMenu/core/input.lua` | **PASS（离线）** | 使用 `luaparser`（Python）解析修改后的全部 Lua 文件，无语法错误；`main.lua` 56,140 bytes、`AppleUI.lua` 76,116 bytes、`SaveManager.lua` 10,963 bytes。 |
| V4-2 | `SaveManager.lua` 真实文件系统单元测试 | **PASS（离线）** | 运行 `python tests/test_savemanager.py`（需 `lupa`）：输出 `savemanager tests OK`。覆盖 6 槽位上限、空槽/满槽、中间槽位复用（新建→删除 2→新建回 2）、`Overwrite` 保留 created 并写 `.bak`、`before-load.tjsave` 保护、非法数值/缺失字段拒绝且原文件不变、删除保留 `.bak`、损坏槽检测并允许覆盖、可选 host 统计默认 0。测试只在 `C:/Users/Public/TJ20Plus-test-saves` 下写临时文件。 |
| V4-3 | `main.lua` + `SaveManager.lua` 离线集成（模拟游戏对象/定时器/文件系统） | **PASS（离线）** | 运行 `python tests/test_main_saves.py`：输出 `MAIN_SAVE_HARNESS_OK 34 views; 2 exec calls`。覆盖休息室/飞行/主菜单的可保存状态、六槽视图生成、中文/英文/自动语言切换、新建、第一次确认不执行、第二次确认读取与覆盖、覆盖与读取前备份、读取失败自动回滚（模拟写 `Quota` 失败）、满槽保护、损坏槽、两段式删除、切槽取消确认等。 |
| V4-4 | 真实 `main.lua` + 真实 `AppleUI.lua` + 真实 `SaveManager.lua` 在记录式 UMG 引擎桩中加载 | **PASS（离线模拟）** | 运行 `python tests/test_appleui_live_mock.py`：输出 `APPLEUI_LIVE_MOCK_OK objects=377` / `APPLEUI_LIVE_MOCK_LOG_OK`；实际日志 `built: 24 controls, 155 bindings`、`tabs ready`、`pages ready`，全程无 Lua 错误、绑定错误或回调错误。三页 Canvas 构造、切换页、主题/语言/透明度刷新、F3 开关面板和存档页置灰逻辑在桩中跑通。**这是引擎桩，不是游戏内截图或实机操作。** |
| V4-5 | 卸载前保留存档 | **PASS（离线，PowerShell 实跑）** | 对 `C:\Users\Public\TJ20Plus-uninstallsaves-test` 假游戏目录执行实际 `Uninstall.ps1 -GameDir`：首次两文件备份到 `TJ20Plus-Saves-backup`，第二次备份到带时间戳的子目录；模组目录与 `mods.txt` 条目被删除，`UE4SS.dll` 保留。输出 `UNINSTALL_SAVE_BACKUP_TEST_OK`。测试中仅把 `Get-Process` 替换为空返回以避开正在运行的真实游戏；没有停止或影响游戏。 |
| V4-6 | PowerShell 源码语法解析（含更新后的 `Uninstall.ps1`、`tools/package.ps1`、CI YAML 的对应脚本变更） | **PASS（离线）** | `System.Management.Automation.Language.Parser` 解析仓库内所有 `*.ps1`，输出 `PS syntax OK`。 |
| V4-7 | 正常游戏期间的进程隔离 | **PASS（约束遵守）** | v4 开发和测试只读仓库/生成离线临时目录与文档；未对运行中的 `TrashJet-Win64-Shipping.exe` 执行停止、重启、写内存或发送输入。v4 文件仅复制到磁盘安装目录，待用户下次自行重启才会由 UE4SS 加载。 |
| V4-8 | v4.0.0 成品 ZIP 重新打包与结构校验 | **PASS（离线）** | `tools/package.ps1` 打包版本 `4.0.0`；Python `zipfile.testzip()` CRC 全通过，74 个文件条目；全部文本正常 UTF-8 解码且无 BOM；必需文件含 `SaveManager.lua`、新 `AppleUI.lua`/`main.lua`、更新后的中英 README、NOTICE、SHARING、TEST_REPORT、CHANGELOG、ARCHITECTURE、RELEASE_NOTES_v4.0.0、历史截图；ZIP 内 main/SaveManager/AppleUI 与仓库逐字节一致；无 `*.log`、`*.tmp`、测试钩子、嵌套 `lib/lib`，`tests/` 只随 GitHub 源码仓库发布、不打入用户安装 ZIP。最终 SHA-256 在 ZIP 外部的 `dist/TJ20Plus-v4.0.0.zip.sha256`、发布附件与最终回复中。 |
| V4-9 | 真实游戏内 v4 三栏像素、点击存档页按钮、实际读档回游戏字段 | **未执行 / NOT VERIFIED** | 受“不要打扰我正常游戏”约束，本轮不重启、不附加正在运行的游戏。用户结束游戏后重启即可自动加载 v4；如游戏内出现任何问题请提供 `TJ20Plus.log` 再修复。 |

---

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
