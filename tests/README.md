# TJ20Plus offline developer tests

These three scripts exercise the **real release Lua files** without starting or touching the game. They are optional developer tools, included in the source/release ZIP under `tests/`; `Install.ps1` installs only the runtime `mod/TJ20Plus` folder, so tests are not required on an end-user PC.

Requirements on Windows: Python 3.11+ and Lupa (Lua 5.4 embedded in Python):

```powershell
python -m pip install lupa
```

From the repository package root (the folder containing `mod/`, `tests/`, `tools/`):

```powershell
python tests/test_savemanager.py
python tests/test_main_saves.py
python tests/test_appleui_live_mock.py
```

Expected final markers for v4.1.0:

```text
savemanager tests OK
MAIN_SAVE_V41_HARNESS_OK 56 views; 10 helper invocations
V401_REGRESSIONS_OK sliderZ=1200 uiScale=1.80 leftDelta=496.0
APPLEUI_LIVE_MOCK_OK objects=385
APPLEUI_LIVE_MOCK_LOG_OK
```

On the authoring PC Lupa is available in the workspace’s `_work/pylibs`; from the workspace root run with `PYTHONPATH=_work/pylibs python TJ20Plus/tests/test_savemanager.py` or simply `python tests/test_savemanager.py` after installing Lupa.

- `test_savemanager.py` uses a real temporary folder under `C:/Users/Public/TJ20Plus-test-saves` to test file validation, slot allocation, overwrite/delete backups, corrupt slots and guards.
- `test_main_saves.py` loads the real `mod/TJ20Plus/Scripts/main.lua` and `SaveManager.lua` with mocked UE4SS/AppleUI/native helper and writes only under `C:/Users/Public/TJ20Plus-sim-v4`. It checks v4.1.0 anytime saving, confirmations, `leaveflight → startday` ordering and arguments, clearing stale boarding timers, restoring/verifying the 13 whitelisted values, rollback when a write fails, no value change when switching fails, full/empty/corrupt slots and deletions. It invokes the helper only through the offline mock, never the real game.
- `test_appleui_live_mock.py` loads the real `main.lua`, `AppleUI.lua` and `SaveManager.lua` against a recording UMG widget engine stub (no game process). It builds every page (multiplayer, saves, appearance), exercises v4.0.1/v4.1.0 regressions (size-slider ZOrder, enabled/disabled action tokens, confirmation states), switches tabs/language/theme and opens/closes the panel; output goes to `C:/Users/Public/TJ20Plus-sim-v4ui`. These are model/token-level checks, not pixel or real-mouse evidence.

**Important:** these are offline engine/file-system simulations, not a substitute for the in-game visual and click-through check documented in `docs/TEST_REPORT.md` (V4-9). The game must be restarted to load a new Lua build.
