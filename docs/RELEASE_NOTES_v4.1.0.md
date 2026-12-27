# TJ20Plus v4.1.0 — 随时存档与回到当天机场 / Anytime Saves & Airport Restore

适用游戏构建：**v1.0.0-27472029**（Steam Demo，AppID `5734740`）  
模组版本：**4.1.0** · 作者：**HunNingTuu** · 许可：MIT

## 简体中文

### 为什么有这次更新

v4.0.0 / v4.0.1 的存档只能**新建航班但仍停在机组休息室**时使用；一旦进入机场或航班，「新建存档／读取／覆盖」都是灰的。这不是存档引擎坏了，而是 `main.lua` 里用 `bStaging == true` 当成了“能不能存档”的条件。

v4.1.0 重新划分了“存档”“读档”和“界面状态”：

| 操作 | v4.1.0 规则 |
|---|---|
| 新建 / 覆盖存档 | 只要游戏里存在可读取的 `TJGameState`（休息室、机场、航班途中、结算等阶段都可以），不要求休息室。只有主菜单、加载中或暂时读不到游戏对象时才灰。 |
| 删除存档 | 与以前一样，只看槽位文件是否存在，不要求进入对局。 |
| 读取存档 | 任何时候都可以点，不再被 `bStaging` 挡住；会先连续确认两次，再把当前进度备份为 `before-load.tjsave`，然后切回存档那一天的机场。 |

### 存档保存什么

仍然只存 **13 个标量进度字段**（存档格式仍为 `TJ20PLUS_SAVE_V1`，v4.0.0 的存档可以直接读取）：

`Money`、`Upgrades`、`RescueLines`、`Quota`、`QuotaEarned`、`FlightsLeft`、`Cycle`、`Day`、`HereBiome`、`HereSky`、`DaySky`、`SelectedContract`、`bFired`。

**不会保存**：角色位置、朝向、飞机姿态、机上乘客／行李／货舱／舱门、天气格子、合同列表内容、外观装扮、联机状态；`bStaging / Phase / StartAt / TurnAt` 这些阶段与计时器也不进存档。读取后不是“恢复坠机前那一秒”，而是**从存档里的那一天重新开始机场（登机口／值机区）**。

### 读取存档的新流程

1. 再次确认读取；先把当前进度写为 `Saves\before-load.tjsave`（仍失败则取消，不改任何游戏内存）。
2. `main.lua` 调用内置辅助程序 `TJ20Helper.exe leaveflight <GameMode> <GameState>`；辅助程序先校验游戏机器码签名和对象关系，然后调用本作自己的 **`ReturnToLobby(GM, 0)` → `AirportRefresh(GM)`**，把当前对局停下来并清回大厅状态。
3. 清掉返回大厅后残留的 `bStaging / StartAt / TurnAt`，把白名单中的 13 个值逐项写回 `TJGameState`；写入后立即逐字段回读，不一致会回滚本次改动。
4. 调用 `TJ20Helper.exe startday <GameMode> <GameState>`，进入同一个构建里的 **`BeginBoarding(GM)`**：重置登机口并进入存档当天机场的登机／值机流程。`BeginBoarding` 只在机器码验签、对象关系校验都通过后才会被调用。
5. 再回读校验 13 个值；如果 `BeginBoarding` 过程把某个值改了，会重写一次存档值并复查。成功后提示“已读取存档 N：回到存档当天的机场……”。

说明：`ReturnToLobby`、`AirportRefresh`、`BeginBoarding` 是本游戏 build `1.0.0-27472029` 内的原版例程，不是我们从外部修改磁盘文件。辅助程序只对验签通过的固定地址发起调用；`leaveflight` 失败时不会写存档数值，当前进度保持不变。若 `leaveflight` 成功但后续步骤失败，界面会明确提示，进度可能已经回到机场；原进度仍在 `before-load.tjsave` 中。

### 前端

没有新增页面；仍在 **F3 →「存档 / Saves」**。标题栏的分区保持为「联机 / 存档 / 外观」。由于存档不再受休息室限制，灰色按钮现在只用于真正不可用的情况（例如主菜单没有对局、空槽不能读取、满槽不能新建）。v4.0.1 的浅色／深色可用／禁用配色与滑块分层修复原样保留。

### 限制与安全提示

- **仅支持 build `v1.0.0-27472029`**。其他版本签名不同会自动拒绝调用，不会盲写；需要重新逆向后适配。
- 这是“**关键数值 + 回到当天机场**”的检查点，不是整机快照。载入不会保留飞行中的乘客、货物、飞机位置或当时机场里正在排队的人；这些场景会由游戏自己重新生成。
- **联机时**只建议房主在确认没有其他真实玩家的影响时读档；模组不会同步其他客户端的存档，也不会把他们传送回机场。
- 读档需要切换到机场，正常会短暂中断当前对局画面，这是预期行为。建议第一次使用前把重要进度另存一个槽位；不要把唯一的进度只放在 `before-load.tjsave` 里。
- 本版本已获用户明确授权并上传 GitHub Release v4.1.0。开发期间没有重启、停止、注入或向正在运行的游戏发送输入；用户自行重启加载 v4.1.0 后确认“可以用了”。安装日志显示第 2 天保存成功，读取时 `leaveflight`、`startday` 均成功，最终 `phase=airport` 且关键数值保持不变（详见 `docs/TEST_REPORT.md` 的 V41-6）。

### 验证摘要

- Lua 5.4 语法解析通过。
- 真实 `main.lua` + `SaveManager.lua` 在离线 Lua 5.4 模拟环境中运行 56 个视图、10 次受控 helper 调用：飞行途中新建可用，读取先备份，成功则依次 `leaveflight → startday` 并恢复字段，写入失败回滚，`startday` 失败有明确提示，满槽、损坏槽、删除等回归通过。输出：`MAIN_SAVE_V41_HARNESS_OK 56 views; 10 helper invocations`。
- 真实 `AppleUI.lua` + `main.lua` + `SaveManager.lua` 在记录式 UMG 引擎桩中通过：`APPLEUI_LIVE_MOCK_OK objects=385` / `APPLEUI_LIVE_MOCK_LOG_OK`。
- 对正在运行的游戏仅做了**只读**状态查询：运行中 PID 的辅助 `status` 显示 `nativeSignatures=True`、两处人数上限均为 20；未对其调用 `leaveflight/startday`，未写其内存。
- **用户实机确认通过（2026-12-27 22:54–22:56）**：用户回复“可以用了”。`TJ20Plus.log` 记录 22:54:10 `save created slot=1 build=1.0.0-27472029 mod=4.1.0`；22:54:13 `save load begin slot=1 guard=before-load.tjsave mod=4.1.0`；`leaveflight ok pid=31688 phase=0 staging=False day=2 money=328 quota=1500 earned=328`；`startday ok pid=31688 phase=1 staging=False day=2 money=328 quota=1500 earned=328`；22:54:20 `save loaded slot=1 guard=before-load.tjsave phase=airport mod=4.1.0`。实机第 2 天保存后能读档回到当天机场且金钱、配额等关键值一致。

---

## English

### What changed

v4.0.0/v4.0.1 only allowed **New / Load / Overwrite** while in the crew lounge (`GameState.bStaging == true`). v4.1.0 removes that gate for saving and loading.

- **Save / overwrite** while any active `TJGameState` exists — lounge, airport, during a flight, results, etc. Only the main menu / loading screen without a run cannot edit.
- **Load** any time, after two confirmations. Your current progress is copied to `before-load.tjsave` first.
- Still only **13 scalar fields** are stored in `TJ20PLUS_SAVE_V1`: `Money`, `Upgrades`, `RescueLines`, `Quota`, `QuotaEarned`, `FlightsLeft`, `Cycle`, `Day`, `HereBiome`, `HereSky`, `DaySky`, `SelectedContract`, `bFired`. Existing v4.0 saves remain compatible.
- Not stored: position, aircraft pose, passengers/cargo/doors, weather cells, contract contents, cosmetics, multiplayer state, phase or timers. Loading is a **checkpoint plus a fresh start at the saved day's airport**, not a rollback to the exact second in flight.

### Load flow

1. Confirm → write the current run to `before-load.tjsave` (abort if that fails).
2. Run the signed helper `TJ20Helper.exe leaveflight <GameMode> <GameState>`. After checking machine-code signatures and object relationships it calls the game's own `ReturnToLobby(GM, 0)` and `AirportRefresh(GM)`.
3. Clear the staging timers and write the 13 whitelisted values, with immediate read-back and rollback of the changed fields if a write fails.
4. Call `TJ20Helper.exe startday <GameMode> <GameState>`, which enters the game's own `BeginBoarding(GM)` to rebuild the airport for a day. The helper only calls fixed addresses whose signatures pass.
5. Verify the 13 values again; re-apply once if boarding changed a value. Success reports “Loaded save N: back at the airport on the saved day…”. If `leaveflight` fails, the current run is untouched. If a later step fails, the notice says so; the original progress remains in `before-load.tjsave`.

The UI is unchanged apart from button states: **F3 → Saves**, still in the Play / Saves / Look tabs. Disabled now means genuinely unavailable (no active run, empty slot for Load, all slots full for New).

### Limits

- Only tested game build `v1.0.0-27472029`. Other builds fail signature checks. Single-player is the supported path; multiplayer clients are not synced or teleported.
- **Uploaded as GitHub Release v4.1.0 with the user's explicit approval.** No restart, stop, injection, or input was sent to the running game during development; the user relaunched themselves and then confirmed “可以用了” (“it works now”). **Live confirmation (2026-12-27 22:54–22:56):** the installed `TJ20Plus.log` records `save created slot=1 build=1.0.0-27472029 mod=4.1.0` at 22:54:10, `save load begin slot=1 guard=before-load.tjsave mod=4.1.0` at 22:54:13, helper `leaveflight ok pid=31688 phase=0 staging=False day=2 money=328 quota=1500 earned=328`, `startday ok pid=31688 phase=1 staging=False day=2 money=328 quota=1500 earned=328`, and `save loaded slot=1 guard=before-load.tjsave phase=airport mod=4.1.0` at 22:54:20. A live Day 2 save was successfully loaded back to that day's airport with the key values intact. See `docs/TEST_REPORT.md` V41-6.
