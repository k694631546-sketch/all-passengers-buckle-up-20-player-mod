# 源码与编译步骤 / Source & Build Instructions

**English** | [简体中文](#中文)

This document exists so that anyone — including Nexus Mods staff reviewing a
quarantined file — can rebuild every compiled artefact in TJ20Plus v4.2.0 from
public source, with no secrets and no hidden toolchain.

## What is compiled

| Artefact | Source | Language / toolchain |
|---|---|---|
| `mod\TJ20Plus\Scripts\bin\TJ20Helper.exe` | [`helper_src/TJ20Helper.cs`](../helper_src/TJ20Helper.cs) | C#, .NET Framework 4.x `csc.exe` (ships with Windows) |
| `TrashJet\Binaries\Win64\dwmapi.dll`, `ue4ss\UE4SS.dll` | [RE-UE4SS v4.0.0](https://github.com/UE4SS-RE/RE-UE4SS) (MIT) | Official upstream release; unmodified, redistributed with `LICENSE` |

Everything else (Lua scripts, config, docs, packaging scripts) is plain text
and can be read directly in the repository.

`TJ20Helper.exe` is a small, **fully offline** helper: it verifies machine-code
signatures for two known game builds and reads/writes a handful of in-memory
values or calls signature-checked game routines. It does not download or upload
anything, has no auto-updater, no telemetry and no network API calls. Unknown
builds are refused (exit code 3) by design.

## Build the helper (one command)

From the repository root on Windows 10/11:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1
```

`tools\build.ps1` is ASCII-only and works under non-ASCII paths. It locates
`%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe`, stages the C#
source in a short ASCII-only temp folder (avoids the `CS1567` Win32 resource
error under Chinese paths), and runs:

```text
csc.exe /nologo /optimize+ /target:exe /out:mod\TJ20Plus\Scripts\bin\TJ20Helper.exe TJ20Helper.cs
```

Verify the result:

```powershell
certutil -hashfile .\mod\TJ20Plus\Scripts\bin\TJ20Helper.exe SHA256
```

The SHA-256 of `TJ20Helper.exe` and other critical files is recorded in
`SHA256SUMS.txt` inside the GitHub release ZIP, and in `dist\nexus\SHA256SUMS.txt`.

## Rebuild the distribution packages

```powershell
# Standard GitHub installer release (offline, double-click Install.bat)
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\package.ps1

# Nexus Mods upload format (Full / Clean / Source) + SHA-256 sidecars
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\package-nexus.ps1
```

`tools\package-nexus.ps1` is the reproducible source of the Nexus layout. It:

1. extracts `redist\UE4SS_v4.0.0.zip` into `TrashJet\Binaries\Win64\` (so no
   nested archive ends up inside the upload),
2. copies `mod\TJ20Plus` into `ue4ss\Mods\TJ20Plus`,
3. writes `enabled.txt` and a `mods.txt` containing `TJ20Plus : 1` plus the
   UE4SS defaults,
4. places `README_INSTALL.txt`, `LICENSE.txt` and `CREDITS.txt` at the ZIP root,
5. builds standard ZIPs with `/` separators and no encryption,
6. builds the source-only kit with **no** exe/dll/nested archives,
7. writes `.sha256` sidecars and `SHA256SUMS.txt` outside the archives.

## Tests

```powershell
python -m unittest discover -s tests -v
```

`tests\test_main_saves.py`, `tests\test_savemanager.py` and
`tests\test_appleui_live_mock.py` run offline Lua harnesses. Full evidence is
in [`TEST_REPORT.md`](TEST_REPORT.md).

## Dependency licences

- RE-UE4SS v4.0.0 — MIT — [`redist/LICENSE-UE4SS.txt`](../redist/LICENSE-UE4SS.txt)
- ModMenu Framework v1.4.0 — MIT — `mod\TJ20Plus\Scripts\lib\ModMenu\LICENSE`
- TJ20Plus original code — MIT — [`LICENSE`](../LICENSE)
- Third-party details and local modifications — [`NOTICE.md`](../NOTICE.md)

---

## 中文

本文档用于让任何人（包括 N 网审查被隔离文件的管理员）都能从公开源码重建 TJ20Plus v4.2.0 的全部编译产物。

随包唯一由本项目编译的二进制是 `mod\TJ20Plus\Scripts\bin\TJ20Helper.exe`，源码为 `helper_src\TJ20Helper.cs`，用 Windows 自带的 .NET Framework 4.x `csc.exe` 编译；`dwmapi.dll` 与 `UE4SS.dll` 来自官方 RE-UE4SS v4.0.0（MIT），未修改并附带其 LICENSE。其余 Lua、配置、文档与打包脚本均为纯文本。

辅助程序完全离线：按两套已知游戏构建验签后读写内存中的少量数值或调用验签通过的游戏例程，不联网、不自动更新、不上传任何信息；未知构建直接拒绝（退出码 3）。

在仓库根目录执行 `powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1` 即可重编译辅助程序；执行 `.\tools\package-nexus.ps1` 即可重建 N 网上传包（Full / Clean / Source）与校验文件。该脚本先把 UE4SS 官方包解包（避免 N 网禁止的「包内嵌压缩包」），再按游戏根目录相对路径排版，写入 `enabled.txt` 与 `mods.txt`，并生成标准 ZIP。哈希用 `certutil -hashfile <文件> SHA256` 核对。离线回归测试见 `tests\` 与 `TEST_REPORT.md`。
