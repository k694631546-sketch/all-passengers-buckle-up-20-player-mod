# TJ20Plus v4.0.1 — 界面可用性修复 / UI Usability Fix

发布日期 / Released: 2026-12-27 · 作者 / Author: **HunNingTuu** · MIT License

适用于 `ALL PASSENGERS BUCKLE UP Demo` Steam 构建 `v1.0.0-27472029`（AppID `5734740`）。
加载器仍为随包内置的 RE-UE4SS v4.0.0；本版本只修复 TJ20Plus 的界面问题。**本版本仅保存到本地，未上传 GitHub。**

## 中文

### 修复

- **「界面大小」滑块在 v4.0.0 中无法用鼠标拖动**：原版的三张页面 Canvas 在标题栏控件之后创建，默认 ZOrder 更高，整页透明区域盖住了标题栏上的原生 Slider，点击被页面层吞掉。现在大小滑块固定在根面板的 ZOrder **1200**，高于所有页面 Canvas 和顶部透明点击热区（900+），因此在「联机 / 存档 / 外观」任一页都可以直接拖动；控件效果仍为 20%–300% 实时缩放。
- **存档页「可用 / 不可用」按钮区分不清晰**：重新设计浅色和深色两套操作状态令牌。禁用按钮统一为低存在感的透明中性材质，禁用文字为弱化灰；启用操作则使用各自明确的材质、文字与细描边：
  - 新建：实心主题蓝 + 白字；
  - 读取：主题蓝柔和填充 + 蓝色强调文字 + 蓝色细边；
  - 覆盖：更明显的中性实体填充 + 主文字 + 中性细边；
  - 删除：柔和警示红底 + 高对比红色文字 + 红色细边。
  - 每个启用操作都有独立的悬停、按下反馈；禁用态没有彩色描边，并在不可用时不再显示成“像可以点”的蓝色按钮。深色主题不是简单反相，而是单独调整了透明度、亮度与可读性。

### 兼容性与升级

- 配置键、存档格式与已有槽位**不变**，可直接覆盖升级。
- 由于用户正在正常游戏，本版本没有重启、停止、附加或向正在运行的游戏发送输入。**请在下一次自行启动游戏后体验新的修复**；仅已写入磁盘的模组文件为 v4.0.1，正在运行的进程仍是它启动时加载的版本。

### 验证

- Lua 语法检查通过；更新后的 UMG 引擎桩回归测试通过（`V401_REGRESSIONS_OK sliderZ=1200 uiScale=1.80 leftDelta=496.0`、`APPLEUI_LIVE_MOCK_OK objects=385`）。
- 回归测试断言大小 Slider 的 ZOrder=1200 高于三个页面 Canvas；原生 Slider 数值变化会驱动 `uiScale`、百分比标签与面板位置重排；两套主题中禁用材质与全部启用操作在背景、文字、描边上均不相同。
- 实机效果待用户下一次启动后确认；离线引擎桩不能替代真实像素与鼠标交互。详见 `docs/TEST_REPORT.md` 的 V401-1..V401-4。

## English

### Fixed

- **Interface size slider could not be dragged with the mouse in v4.0.0.** The three page canvases were created after the header controls with higher default ZOrder, so their full-page hit areas covered the native header Slider. The size slider is now pinned at root-panel ZOrder **1200**, above every page canvas and every transparent hit overlay (900+). It therefore accepts dragging on Play, Saves and Appearance while still scaling the whole panel from 20%–300%.
- **Enabled and disabled save actions were not visually distinct enough.** Added independently tuned Light and Dark action-state tokens. Disabled actions share a quiet neutral material with muted labels and no coloured rim. Enabled actions each have a clear material, label and hairline rim: solid accent New with white text, blue-tinted Load, stronger neutral Overwrite, and soft-red Delete with a high-contrast red label. Enabled actions have hover/pressed feedback; Dark is tuned separately for smoked glass rather than being an inversion.

### Upgrade notes

- No configuration or save-format changes. Existing saves and settings are preserved.
- The mod was **not** injected, restarted or given input while the game was running. Quit and relaunch the game when convenient to load v4.0.1 from disk. This update is local only and has not been uploaded to GitHub.

### Verification

- Lua syntax checks and the updated recording-UMG regression pass (`V401_REGRESSIONS_OK sliderZ=1200 uiScale=1.80 leftDelta=496.0`, `APPLEUI_LIVE_MOCK_OK objects=385`).
- The tests assert the header Slider is above every page canvas, native slider changes propagate to scale/label/layout, and all disabled/enabled token sets differ in both themes. Live pixel verification remains pending the next user-initiated restart; see V401 rows in `docs/TEST_REPORT.md`.
