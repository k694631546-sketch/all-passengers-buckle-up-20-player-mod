==========================================================================
 TJ20Plus v4.2.0  --  ALL PASSENGERS BUCKLE UP Demo (Steam)
 Nexus Mods package / NEXUS MODS 上传包
 Author: HunNingTuu  |  Licence: MIT  |  Build: 2027-01-01
==========================================================================

 Read this file first. Installation takes about one minute.
 请先读本文件，安装约一分钟，无需任何安装器或管理器。


--------------------------------------------------------------------------
 0. WHAT THIS MOD DOES / 这个模组做什么
--------------------------------------------------------------------------
 EN: Raises the room limit from the vanilla 6 to 6-20 (default 20) from an
     in-game panel, and keeps in-progress flights with free seats joinable.
     Also adds a 6-slot save manager, bilingual UI, rebindable hotkey,
     glass theme and 20%-300% panel scaling. Press F3 in game.

 中文：游戏内按 F3 打开面板，把原本 6 人的房间上限调到 6-20 人（默认 20），
       并保留进行中航班的空位让朋友中途加入。另带六槽位存档、中英双语、
       改快捷键、玻璃拟态外观、20%-300% 整体缩放。


--------------------------------------------------------------------------
 1. WHICH FILE DID YOU DOWNLOAD? / 你下的是哪个包？
--------------------------------------------------------------------------
 * TJ20Plus-v4.2.0-NexusFull-UE4SS.zip
   -> Use this if you have NEVER installed UE4SS. It already contains the
      complete RE-UE4SS v4.0.0 loader (no extra download needed).
   -> 没装过 UE4SS 就用这个，已自带完整 RE-UE4SS v4.0.0，不用另外下载。

 * TJ20Plus-v4.2.0-NexusClean.zip
   -> Use this only if you ALREADY have RE-UE4SS v4.0.0 installed in
      TrashJet\Binaries\Win64. It contains the mod folder only.
   -> 已装好 RE-UE4SS v4.0.0 才用这个，只含模组本体。

 Both files install the SAME mod. Download ONE of them, never both.
 两个包装的是同一个模组，只下载其中一个即可。


--------------------------------------------------------------------------
 2. INSTALL / 安装（三步）
--------------------------------------------------------------------------
 EN:
  1) Fully exit the game (close TrashJet-Win64-Shipping.exe).
  2) Extract this ZIP to ANY normal folder, e.g. your Desktop.
     DO NOT extract it directly into the game folder.
  3) Copy the "TrashJet" folder from the extracted files INTO your game
     root folder and let Windows MERGE / REPLACE when prompted.
     Game root = the folder that already contains a "TrashJet" folder, e.g.
       C:\Program Files (x86)\Steam\steamapps\common\ALL PASSENGERS BUCKLE UP Demo\
     The result must look like this:
       ...\ALL PASSENGERS BUCKLE UP Demo\TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\Scripts\main.lua
  4) Launch the game through Steam and press F3. Done.

 中文：
  1) 完全退出游戏（关闭 TrashJet-Win64-Shipping.exe）。
  2) 把本 ZIP 解压到任意普通文件夹（例如桌面），不要直接解压进游戏目录。
  3) 把解压出来的 "TrashJet" 文件夹复制进游戏根目录，Windows 提示
     "合并/替换" 时确认。游戏根目录就是本来就含有 TrashJet 文件夹的那一层：
       ...\steamapps\common\ALL PASSENGERS BUCKLE UP Demo\
     装好后应能看到：
       ...\TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\Scripts\main.lua
  4) 通过 Steam 启动游戏，按 F3 打开面板即可。

 IMPORTANT for existing UE4SS users / 已装其他 UE4SS 模组的用户必读：
  The ZIP contains ue4ss\Mods\mods.txt with the line "TJ20Plus : 1" plus
  UE4SS defaults. If you already have other UE4SS mods enabled, BACK UP your
  ...\ue4ss\Mods\mods.txt before merging, then add your other mod lines back
  afterwards (or copy only the "TJ20Plus" folder and add "TJ20Plus : 1"
  to your existing mods.txt by hand). The empty "enabled.txt" inside the
  TJ20Plus folder also enables the mod.
  包内自带 ue4ss\Mods\mods.txt（含 "TJ20Plus : 1" 与 UE4SS 默认项）。
  如果你已启用其他 UE4SS 模组，合并前先备份自己的 mods.txt，合并后把原来的
  模组行补回去；也可以只复制 TJ20Plus 文件夹，再手动在 mods.txt 加一行
  "TJ20Plus : 1"。TJ20Plus 文件夹里的空文件 enabled.txt 同样用于启用模组。


--------------------------------------------------------------------------
 3. HOW TO USE / 怎么用
--------------------------------------------------------------------------
 EN:
  - F3 (default) opens/closes the panel. Tabs: Play / Saves / Appearance.
  - PLAY: type an integer 6-20 in the player-limit box, click Apply.
         "Reset to 20" restores the maximum.
  - To make the new limit visible on Steam, the host must LEAVE the current
    room and create a NEW Public Flight afterwards. An existing lobby is not
    re-published in place. Friends then use "Find Flight" to join mid-flight.
  - SAVES: six slots, New / Load / Overwrite / Delete (two clicks to confirm).
    Load backs up the current run first, then restarts the saved day at the
    airport with the saved key values. Only 13 numeric progress values are
    stored - it is NOT a full world snapshot.
  - APPEARANCE: Auto/Light/Dark theme, 简体中文/English, Change hotkey
    (F1-F12, A-Z, 0-9, Space), Glass opacity slider.
  - HEADER: "Interface size" slider 20%-300% scales everything; drag the
    title/header area to move the panel. Settings auto-save to config.txt.

 中文：
  - 默认 F3 开关面板。三个分页：联机 / 存档 / 外观。
  - 联机：输入 6-20 的整数后点「应用设置」，「重置为 20」恢复最大值。
  - 要让新上限在 Steam 上生效，房主需先离开当前房间，再重新创建「公开航班」；
    已存在的大厅不会原地更新。朋友之后用「查找航班」即可中途加入。
  - 存档：六个槽位，新建/读取/覆盖/删除（需连续点两次确认）。读取前自动备份
    当前进度，再回到存档当天的机场并恢复关键数值；只保存 13 个数值，
    不是完整场景快照。
  - 外观：自动/浅色/深色主题、中英文、修改快捷键、玻璃透明度。
  - 顶部：「界面大小」滑块 20%-300% 整体缩放；按住标题栏拖动可移动面板。
    设置自动写入 config.txt。


--------------------------------------------------------------------------
 4. UNINSTALL / 卸载
--------------------------------------------------------------------------
 EN: Close the game. Delete
       ...\TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\
     and the line "TJ20Plus : 1" from ...\ue4ss\Mods\mods.txt.
     If you installed the Full package and use no other UE4SS mod, you may
     also delete ...\Win64\ue4ss\ and ...\Win64\dwmapi.dll.
     Copy ...\Mods\TJ20Plus\Saves\ somewhere first if you want to keep saves.

 中文：退出游戏后删除 ...\TrashJet\Binaries\Win64\ue4ss\Mods\TJ20Plus\，
     并从 ...\ue4ss\Mods\mods.txt 删掉 "TJ20Plus : 1" 这一行。
     若用的是 Full 包且没有其他 UE4SS 模组，可再删除 ...\Win64\ue4ss\
     和 ...\Win64\dwmapi.dll。想保留存档请先备份 Saves 文件夹。


--------------------------------------------------------------------------
 5. TROUBLESHOOTING / 常见问题
--------------------------------------------------------------------------
 EN / 中文:
  - F3 does nothing: check that TJ20Plus\enabled.txt exists and that
    "TJ20Plus : 1" is in mods.txt; fully restart the game.
    F3 无反应：确认 enabled.txt 存在、mods.txt 有 "TJ20Plus : 1"，并彻底重启游戏。
  - Red "unsupported build" status: the game was updated. The helper refuses
    to patch unknown memory by design; get a matching TJ20Plus release.
    红色「不支持的构建」提示：游戏已更新，辅助程序有意拒绝盲写，请等待适配版本。
  - Antivirus removed TJ20Helper.exe: it is a local, offline helper. Its full
    C# source and build steps are on the GitHub page linked below.
    杀毒软件删了 TJ20Helper.exe：它是纯本地离线辅助程序，源码与编译步骤见下方 GitHub。
  - This mod never changes the game .exe, .pak files or official saves.
    本模组不修改游戏 exe、pak 与官方存档。


--------------------------------------------------------------------------
 6. REQUIREMENTS & COMPATIBILITY / 适用版本与前置
--------------------------------------------------------------------------
  - ALL PASSENGERS BUCKLE UP - Steam Demo, Windows 10/11 x64
  - Tested game builds: v1.0.0-69052845 (2027-01-01 update, UE 5.8,
    CL 58210709) and v1.0.0-27472029. Other builds are NOT signature-matched.
  - Loader: RE-UE4SS v4.0.0 (MIT). Included in the Full package only.
  - Multiplayer: the host must have TJ20Plus; everyone in a 6+ player room
    is strongly advised to use the same mod and game version. Try 8-10
    players before organising a 20-player flight. The game itself is only
    officially tested for 6 players.


--------------------------------------------------------------------------
 7. SECURITY, LICENCE & CREDITS / 安全、许可与致谢
--------------------------------------------------------------------------
  - 100% offline: no network calls, no telemetry, no auto-updater, no
    password-protected or nested archives. Files can be previewed/scanned.
  - TJ20Helper.exe (compiled C#, MIT): source at helper_src\TJ20Helper.cs
    and build instructions in docs\SOURCE_AND_BUILD.md on GitHub.
  - SHA-256 of each downloadable ZIP is in the GitHub Release and in the
    ".sha256" sidecar file. Verify with: certutil -hashfile <file> SHA256
  - MIT Licence: see LICENSE.txt. Third-party credits & AI disclosure:
    see CREDITS.txt (RE-UE4SS v4.0.0 MIT, ModMenu Framework v1.4.0 MIT).
  - Unofficial fan-made mod, not affiliated with the game's developers,
    Valve/Steam, Nexus Mods, Thunderstore or r2modman.

  Source, issues, full documentation and all releases / 源码、反馈、完整文档：
  https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod

==========================================================================
