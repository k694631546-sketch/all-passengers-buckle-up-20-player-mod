# Contributing to TJ20Plus

Thank you for helping improve a small, friendly open-source mod for _ALL PASSENGERS BUCKLE UP_!

> **中文摘要：** 欢迎提交 Issue 和 PR。请先搜索已有 Issue；报告问题时附上游戏构建号、模组版本、`TJ20Plus.log`、`Scripts\bin\TJ20Helper.log` 和复现步骤，并删除 Steam 昵称、SteamID、路径中的用户名等隐私。提交代码请保持中英文文案同步、不提交游戏文件或 `dist/`，并确保你有权按 MIT 许可贡献代码。安全问题请走私密渠道，见 [SECURITY.md](SECURITY.md)。

## Ways to contribute

- **Bug reports** — use the repository’s bug-report issue form.
- **Compatibility reports** — tell us your game build, Windows version, UE4SS version, room size and whether late joining worked. Reports from a second Steam account are especially valuable.
- **Translations and wording** — English and Simplified Chinese are maintained in parallel. Keep the two panels consistent and game-themed.
- **Code and documentation** — help with the Lua panel, the C# helper, installers, tests or guides.

Please search existing issues and pull requests before opening a new one. For usage questions, include what you tried, what happened and what you expected.

## Reporting a bug or compatibility result

Please include:

1. **Environment** — game build string (for example `1.0.0-27472029`), Windows version, UE4SS version and TJ20Plus version.
2. **What you did** — for example: “set limit to 12, left the crew lounge, created a Public Flight, started the flight, friend searched for it mid-flight”.
3. **What happened** — exact on-screen wording and whether the panel showed “Active”.
4. **Logs** — attach `ue4ss\Mods\TJ20Plus\TJ20Plus.log`, `ue4ss\Mods\TJ20Plus\Scripts\bin\TJ20Helper.log` and, if relevant, the tail of `ue4ss\UE4SS.log`.
5. **Screenshots** — crop or redact Steam names, SteamIDs, invite tokens and real names.

**Never attach the game executable, game pak files, extracted game assets or object dumps.** They are copyrighted, and we do not need them to diagnose a mod issue. A few lines of memory/version information are enough.

If the same issue also occurs after running `Uninstall.bat`, say so; that helps separate vanilla game behaviour from a mod regression.

## Development setup

See [README.md](README.md#build-and-package-from-source) for end-user installation and release packaging. For development you need:

- Windows 10/11 x64;
- the Steam demo build you are testing against;
- RE-UE4SS v4.0.0 (bundled in `redist/`);
- Windows PowerShell 5.1 or PowerShell 7+ and the .NET Framework 4.x `csc.exe`;
- optionally, a text editor with Lua support.

Typical loop:

```powershell
# 1. Edit source in this repository
# 2. Rebuild the helper only if helper_src/TJ20Helper.cs changed
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1
# 3. Install the working copy into the game
powershell -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1
# 4. Fully exit and relaunch the game from Steam, then press F3
```

To test an updating installer against a disposable directory, create a fake folder containing `TrashJet\Binaries\Win64\TrashJet-Win64-Shipping.exe` and pass `-GameDir <that folder>` to `Install.ps1` / `Uninstall.ps1`. Never do destructive tests against your real saves.

## Coding guidelines

- **Runtime files are UTF-8 without BOM.** Lua loaders on Windows may choke on a BOM.
- **Keep Windows PowerShell scripts ASCII-safe** unless there is a strong reason; users may run Windows PowerShell 5.1 with a legacy code page.
- **Never hard-code absolute paths from your PC.** Resolve Steam, the game and logs dynamically.
- **Keep memory offsets and signatures in the helper**, not duplicated across Lua and C#. Update `docs/ARCHITECTURE.md` when a game build requires new RVAs or signatures.
- **Respect the signature guard.** Never turn an unknown-build mismatch into an unchecked write.
- **No test hooks in released Lua.** Useful debugging hooks may live in your local branch only; run `tools\package.ps1`, which rejects `dev_command` artifacts.
- **Keep UI localization in sync.** Every user-facing string must work in both `zh` and `en`; test automatic language detection and manual switching.
- **Preserve third-party license headers.** RE-UE4SS and ModMenu remain under their own MIT licenses; record local modifications under `docs/ModMenu-LOCAL-CHANGES.md`.
- **No game assets or proprietary files.** Do not commit the game exe, pak files, extracted models/textures/audio, or screenshots exposing another player’s private information.
- **Do not commit generated output or personal logs.** `dist/`, `*.log` and `dev_command.txt` are ignored.

Small, focused commits and pull requests are easier to review. By submitting a pull request you confirm that you wrote the contribution or have the right to submit it under this repository’s MIT License, and that you agree to follow [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## Pull requests

Use the pull-request template and describe:

- what changed and why;
- which parts were tested on the real game, with build number and result;
- which parts were only statically checked or not tested (be explicit);
- screenshots for UI changes, in both languages when applicable.

If you change the helper’s behaviour, include the compiled helper produced by `tools\build.ps1` (if it changed) and state its SHA-256. If you change a release artifact, update [CHANGELOG.md](CHANGELOG.md) and any affected docs.

## Release checklist (maintainers)

1. Update `CHANGELOG.md`, version strings and `docs/TEST_REPORT.md`.
2. Run `tools\build.ps1` only when the helper source changed.
3. Run `tools\package.ps1`; inspect the ZIP and record its SHA-256 in the release notes.
4. Commit, tag `vX.Y.Z`, and push the tag.
5. Create a GitHub Release, attach the ZIP and its `.sha256`, and publish.
6. Verify the public release URL and download the asset once to confirm it is the uploaded artifact.

## License

By contributing, you agree that your contributions to original TJ20Plus code and documentation are licensed under the [MIT License](LICENSE). Third-party components remain under their respective licenses — see [NOTICE.md](NOTICE.md).
