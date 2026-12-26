# 内置 ModMenu 的本地改动说明

`mod/TJ20Plus/Scripts/lib/ModMenu/` 来自 MIT 许可的 **ModMenu v1.4.0** 框架（原作者 Matthew “arvidson”，来源与版权见目录中的 `LICENSE`、`README.md`、根目录 `NOTICE.md`）。为满足「多人模组」的游戏同款外观、完整本地化与在面板内录制新快捷键，**HunNingTuu** 对该本地副本做了以下有限改动；原框架的文件夹入口、注册、布局、点击与持久化主干保持不动。

## UI 主题与样式

- `core/theme.lua`：新增 `GAME` 主题和 `PAD.game` 紧凑间距；加入游戏采样色（海军蓝面板、珊瑚橙强调、暖金状态提示、深蓝输入框、暗蓝分隔线）。`Normalize`/`Preset` 接受 `"game"`。
- `core/config.lua`：`Init` 新增可选 `subtitle`、`closeLabel`、`showHint`、`showDock`，默认保持原值。
- `shell/build.lua`：标题增加粗体与主题色；渲染本地化副标题；关闭按钮文案可通过 `closeLabel` 指定；`showHint=false`、`showDock=false` 时隐藏默认的英文提示条与停靠栏；分组标题使用橙色粗体。
- `core/umg.lua`：`StyleText` 支持 `bold`；按钮文字使用粗体。
- `widgets/label.lua`：支持 `tone`（`normal`/`muted`/`heading`/`accent`/`status`）、`colorToken`、`fontSize`、`bold`，文字默认自动换行。
- `widgets/separator.lua`：改为 1–2px 的可见主题分隔线（原实现透明）。

## 快捷键录制

- `core/input.lua`：
  - `engine` 后端将切换键由局部变量提升为模块级变量，`SetToggleKeyName` 可在运行时改键。
  - 新增候选集：F1–F12、A–Z、数字行 `Zero`–`Nine`、`SpaceBar`；`Escape` 仅用于取消录制，不进入允许绑定的集合。
  - 新增 `IsSupportedHotkey`、`SetToggleKeyName`、`GetToggleKeyName`、`BeginKeyCapture`、`EndKeyCapture`、`IsCapturingKey`、`PollCapturedKey`。
  - 录制期间暂停切换键触发，不再用旧键开关面板；按键使用游戏线程轮询 `PlayerController:IsInputKeyDown` 的上升沿识别；改键后设置 `togglePrevDown=true`，避免按住新键时立刻把面板关掉。
  - 鼠标点击、悬停与触摸路径未改动（仍为框架的 `UButton:IsPressed` + 引擎鼠标位置）。
  - 导出既有内部函数 `M.GetPointerXY()`（v3.2.0 起），让原创 `AppleUI.lua` 的顶部拖动表面复用框架已经校准的引擎指针坐标，不新增依赖或全局状态。
- `ModMenu.lua`：导出 `SetChrome`、`SetKey`、`GetKeyName`、`BeginKeyCapture`、`EndKeyCapture`、`PollCapturedKey`、`IsCapturingKey`、`IsSupportedHotkey`，供宿主面板调用。

## 许可

修改后的 ModMenu 仍按 MIT 许可分发；原始版权（© 2026 Matthew arvidson）与许可文本随包保留。TJ20Plus 的本地新增与修改部分 © 2026 HunNingTuu。以上改动仅作用于本项目的本地副本，不代表上游 ModMenu 的官方版本。
