# TJ20Plus v3.2.1 — 修复界面大小滑块拖动反馈

> 这是 **v3.2.0（整体缩放 + 顶部拖动）** 的缺陷修复版。界面外观与 v3.2.0 相同，仅升级后替换即可。

## 修复内容

- **向左缩小不再瞬间弹到 300%**：按下「界面大小」滑块的瞬间记住起始轨道位置、长度、起始指针与比例；整个拖动过程沿用这条**固定轨道**计算新百分比，不再读取随着面板一起缩放的控件值，并持续回写原生滑块以屏蔽其过期反馈。
- **从高百分比连续缩小**：松手后短暂忽略原生滑块的滞后值并保存权威结果；`uiscale=` 仍会自动保存、重启恢复。
- **真实鼠标按住判定**：实测拖动原生 UMG `Slider` 时 `IsInputKeyDown(LeftMouseButton)` 为 `false`，因此新增 `Input.WidgetIsDown(slider)` 判据；`M.Close` 同时清理拖拽与鼠标捕获。

## 实机验证（2026-12-26，用户真实拖动）

| 场景 | 日志结果 |
|---|---|
| 从 100% 拖遍整个轨道 | 16:49:38 `start pointerX=1311.6 ... trackX=1242.0 width=236.0 value=1.00` → 16:49:46 `end value=1.04 changes=129 range=0.20..3.00` |
| 从 104% 向左缩小（原缺陷场景） | 16:49:50 `start ... trackX=1230.7 width=245.4 value=1.04` → 16:49:52 `end value=0.72 changes=17 range=0.71..1.04`，未跳到 300% |
| 持久化 | `config.txt` 写入 `uiscale=72`；无 `tick error` |

## 升级方式

1. 关闭游戏（Steam 内也退出，避免旧进程占用文件）。
2. 下载并解压 `TJ20Plus-v3.2.1.zip`，运行 `Install.bat`（或右键 `Install.ps1` → 使用 PowerShell 运行）。脚本会复用已安装的 UE4SS 并更新 TJ20Plus，保留你的容量、主题、语言、快捷键和 `uiscale`/`glassopacity` 设置。
3. 启动游戏，默认按 **F3** 打开面板。若此前手动把 `uiscale` 调得很大或拖到屏幕边缘，先点「重置」即可恢复 100%；也可直接编辑 `config.txt` 的 `uiscale=100`。
4. 想手动更新：把压缩包内 `mod\TJ20Plus\` 覆盖到 `<游戏>\TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\`，删除该目录下旧的 `Scripts\lib\lib`（若存在），重启游戏。

## 下载

- GitHub Release：`https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod/releases/tag/v3.2.1`
- 资产：`TJ20Plus-v3.2.1.zip`、`TJ20Plus-v3.2.1.zip.sha256`
- 校验值写在 Release 附件与最终交付说明中；打包后还会同步到 `docs/TEST_REPORT.md`。

## 诚实边界

- 滑块拖拽反馈问题已在真实游戏中由真实鼠标拖动验证修复，结果见上表与 `docs/TEST_REPORT.md` V321-1..V321-4。
- 多名**不同 Steam 账号**的 7–20 人联机与真正中途加入仍未在本机做端到端验证（本机只有一个 Steam 账号）。容量调整与中途加入沿用 v2.0.0 以来相同的两处原生上限扩展与游戏自身加入路径，不声称未实测的联机结果。
- 本模组为同好制作的**非官方** Mod，仅供学习、备份与朋友间联机使用；如果游戏更新导致签名不匹配，辅助程序会安全退出而不是修改错误内存。

完整英文说明见仓库 [README.md](../README.md)，中文见 [README.zh-CN.md](../README.zh-CN.md)。
