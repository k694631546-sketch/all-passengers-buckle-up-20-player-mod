# TJ20Plus v4.2.0 — 新版游戏适配与卡顿修复 / New Game Build & Stutter Fix

适用游戏：Steam Demo **v1.0.0-69052845**（2027-01-01 更新，UE 5.8 CL 58210709）与旧版 **v1.0.0-27472029**  
模组版本：**4.2.0** · 作者：**HunNingTuu** · 许可：MIT · 发布日期：2027-01-01

## 中文

### 这次修复了什么

1. **游戏更新后模组失效**
   - 原因：`TJ20Helper.exe` 把旧版构建的 RVA 和机器码写死，新版游戏这些地址全部改变，辅助拒绝写入（退出码 3）。
   - 修复：辅助程序现在按构建号加载独立的 `BuildProfile`。新增 UE 5.8 构建配置，重新定位两处人数上限、返回大厅、机场刷新、开始登机共 5 处入口并逐处核对机器码；旧版配置完整保留。人数写入前同时核对两处上限签名，写入后回读；读档只调用通过三处入口验签的配置。未知构建仍拒绝，绝不盲写。

2. **更新后游戏异常卡顿**
   - 原因：人数补丁失败后，旧版 `main.lua` 每 3 秒在界面 `tick` 中同步执行一次 `os.execute("TJ20Helper.exe apply …")`。新版下每次都失败退出，而每次同步调用都会阻塞帧线程约 1–8 秒；无限重试使游戏不断冻结。
   - 修复：帧循环不再启动任何辅助进程。失败后只异步重试 **3 次**，间隔 **5 秒、20 秒、60 秒**；三次都失败就停止并用红色状态提示。手动点“应用设置”或手动成功后清除自动重试；成功后不再反复探测。面板关闭时不再每帧刷新界面绑定，减少空闲开销。

### 实机验证

- **人数上限在新版生效**：启动日志 `startup helper=true target=20 version=4.2.0`；辅助日志 `applied pid=32248 profile=ue58-58210709 limit=20`；只读 `status` 回读 `sessionLimit=20 gameSessionMaxPlayers=20 nativeSignatures=True`。F3 面板显示绿色“设置已生效：20 人”。
- **存档/读档在新版仍可用（用户实机操作）**：`save load begin slot=1 ... mod=4.2.0` → `leaveflight ok` → `startday ok` → `save loaded ... phase=airport mod=4.2.0`。只读截图显示回到机场且金钱为 $3,477，与存档一致。
- **自动回归**：`MAIN_SAVE_V42_HARNESS_OK 405 views; 15 helper invocations; retry backoff verified`，验证同步调用已从 `tick` 移除、重试次数和间隔精确、成功后不重探；AppleUI 与 SaveManager 回归通过。
- **限制**：本机只有一个 Steam 账号，仍未能做实机 20 个账号满员或第二账号中途加入的端到端测试。本次实机确认的是内存人数上限、界面、新构建存读档和正常运行；多人部分沿用“提高两处上限并保留进行中大厅空位”的机制，详见 README 与 `docs/TEST_REPORT.md`。
- **升级安装**：用最终成品 ZIP 在已有 UE4SS 的全新假游戏目录实测覆盖安装成功，保留旧 `config.txt`，安装的脚本哈希与包内一致。本机当前安全策略拒绝创建名为 `dwmapi.dll` 的文件，故未在本机重跑内置 UE4SS 的全新安装分支；正常已有本模组的环境不受影响。

### 安装 / 更新

1. 完全退出游戏。若已安装旧版，直接解压 v4.2.0 ZIP 并双击 `Install.bat` 覆盖即可；`Saves` 与个人配置会保留。
2. 启动游戏；启动日志应出现 `version=4.2.0`、`applied pid=… profile=ue58-58210709 limit=20`。
3. 按 **F3** 打开面板，右上状态应显示 20 人；若游戏将来再次更新，状态会提示不支持并在有限重试后停止，不会卡死游戏。
4. 本包为本地离线分发版，文件指纹见 `dist/TJ20Plus-v4.2.0.zip.sha256` 与包内 `SHA256SUMS.txt`。

## English

### Fixed

1. **Mod inactive after the game update.** The old helper only knew the previous build and refused to patch (exit code 3). v4.2.0 introduces build profiles: the new `1.0.0-69052845` profile relocates and signature-checks both capacity immediates plus `ReturnToLobby`, `AirportRefresh`, and `BeginBoarding`; the previous `1.0.0-27472029` profile is kept. Unknown builds are still refused.
2. **Abnormal stutter after the update.** On failure, the old frame `tick` synchronously called `os.execute("TJ20Helper.exe apply …")` every three seconds forever; each call blocked for seconds. v4.2.0 never launches a process from the frame loop. It retries asynchronously only three times at **5 s / 20 s / 60 s**, then stops with a red status message; manual Apply or success cancels the retry schedule. UI bindings refresh only while the panel is open.

### Evidence

- Live startup on the updated game: `applied pid=32248 profile=ue58-58210709 limit=20`; read-only status `sessionLimit=20 gameSessionMaxPlayers=20 nativeSignatures=True`; F3 green active status and `TJ20Plus v4.2.0`.
- User-driven live save/load: `leaveflight ok`, `startday ok`, `save loaded slot=1 ... phase=airport mod=4.2.0`; a read-only screenshot showed the airport with $3,477.
- Offline real-Lua harness: `MAIN_SAVE_V42_HARNESS_OK 405 views; 15 helper invocations; retry backoff verified`.
- No second Steam account is available locally, so a 20-player live lobby and second-account late-join E2E remain unverified. Capacity is verified by reading both patched memory limits back; live save/load and normal operation were exercised in the updated game.
- Upgrade install was smoke-tested with the final ZIP against a clean fake game directory that already had the loader markers: the installer kept the pre-existing config, wrote the enable flag, and installed scripts hashed identically to the package. Recreating the literal `dwmapi.dll` filename is denied by this machine's current security policy, so the bundled-loader fresh-install branch was not re-run here. Existing UE4SS remains untouched.

### Upgrade

Fully exit the game, extract the v4.2.0 archive, and run `Install.bat` over the existing installation; `Saves` and personal settings are preserved. Then launch through Steam and press F3.
