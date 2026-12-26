# TJ20Plus v3.2.0 — Resizable & Draggable Apple Glass UI

**发布日期 / Released:** 2026-12-26 · **游戏构建 / Game build:** v1.0.0-27472029 (Steam Demo, AppID 5734740)

## 简体中文

这是 v3.1.0 Apple 玻璃拟态面板的体验升级版：

- **整体缩放 20%–300%**：面板顶部新增「界面大小」滑块。右侧的框体、20–28px 圆角、真实背景模糊、线性图标、输入框、按钮和所有文字会一起缩放，顶部实时显示当前百分比；默认 **100%** 与 v3.1.0 完全一致。
- **拖动顶部移动**：按住面板顶部标题区域即可把面板拖到任意位置；拖动区域避开顶部快捷按钮与关闭按钮，不会误触。
- **更合理的边界保护**：面板整体放得进屏幕时，会完整保持在屏幕内（四周 16px 余量）；放大到超过屏幕尺寸时，仍保证顶部的「界面大小」滑条可达，随时可以缩小或再次拖动。
- **自动保存**：缩放比例写入 `config.txt` 的 `uiscale=`（20–300，默认 100），重启游戏后自动恢复；上一版的 `limit`、`language`、`hotkey`、`theme`、`glassopacity` 保持不变。
- **兼容升级**：直接双击新版压缩包里的 `Install.bat`，原有的 `config.txt` 会保留；安装后请完全退出并重新启动游戏，让新 Lua 生效。存档与游戏文件不会被修改。

### 本版验证

- 干净安装后在真实游戏中启动：日志 `size slider ready`、`built: 11 controls, 81 bindings`，无 `tick error`。
- 用户实际拖动滑块覆盖 24%、77%、118%、164% 等数值；`config.txt` 持久化 `uiscale=24/77`，重启自动恢复为 77%，界面正确显示 v3.2.0 页脚。
- 真实鼠标拖动标题栏移动面板成功，日志多次记录 `drag start → drag moving → drag end ... moved=true`。
- 边界钳制在首次真实拖动发现缺陷后已修正并重新加载；CUA 因用户正在操作返回 `USER_ACTIVE`，修正后的完整行为以静态审查与数值核算为准，详见 `docs/TEST_REPORT.md` V32-4。
- 6 人以上与中途加入仍需两个不同 Steam 账号才能做端到端联机验证；本机未改变这部分结论，详见 README 的「验证情况」。

## English

An experience upgrade for the v3.1.0 Apple-glass panel:

- **Whole-panel scaling from 20% to 300%** — a new **Interface size** slider sits in the top strip. The frame, 20–28 px corners, real backdrop blur, line icons, input field, buttons and all text scale together, with the live percentage shown above; **100%** is identical to v3.1.0.
- **Drag the header to move** — hold the top title area and drag the panel anywhere. The drag surface stops before the quick-action buttons and Close button, so they cannot be triggered accidentally.
- **Sensible bounds** — when the panel fits, it stays fully on-screen with 16 px margins; when zoomed beyond the screen size, the top size-slider strip remains reachable so you can always shrink or drag it back.
- **Autosave** — the scale is stored as `uiscale=` in `config.txt` (20–300, default 100) and restored after restart. Existing `limit`, `language`, `hotkey`, `theme` and `glassopacity` values are unchanged.
- **Compatible upgrade** — run `Install.bat` from the new ZIP; the existing `config.txt` is preserved. Fully exit and relaunch the game so the new Lua loads. Saves and game files are untouched.

### Verification in this release

- Clean install launched in the real game: `size slider ready`, `built: 11 controls, 81 bindings`, no `tick error`.
- Real user slider drags covered 24%, 77%, 118% and 164%; `uiscale=24/77` persisted to `config.txt`, and 77% restored on restart with the v3.2.0 footer.
- Real mouse drags moved the panel by the header; logs repeatedly show `drag start → drag moving → drag end ... moved=true`.
- The bounds clamp was tightened after the first real drags exposed a flaw, then reloaded. CUA could not perform a system drag because the user was active (`USER_ACTIVE`); the revised clamp is backed by code review and numeric checks; see `docs/TEST_REPORT.md` V32-4.
- The >6-player / late-join cross-account end-to-end test still requires two different Steam accounts and is not claimed here; see the README verification matrix.

---

**安装 / Install:** extract the release ZIP, run `Install.bat`, relaunch through Steam, press **F3**.  
**更新 / Update:** run the new `Install.bat` while the game is closed; settings and saves are preserved.  
**完整说明 / Full guide:** [README.zh-CN.md](../README.zh-CN.md) · [README.md](../README.md) · [TEST_REPORT.md](TEST_REPORT.md) · [CHANGELOG.md](../CHANGELOG.md)
