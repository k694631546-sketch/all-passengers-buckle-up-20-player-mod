# Changelog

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
