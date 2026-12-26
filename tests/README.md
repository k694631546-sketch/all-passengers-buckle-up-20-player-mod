# TJ20Plus offline developer tests

These three scripts exercise the **real release Lua files** without starting or touching the game.
They are optional developer tools and are **not** copied into the end-user install ZIP.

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

Expected final markers:

```text
savemanager tests OK
MAIN_SAVE_HARNESS_OK 34 views; 2 exec calls
APPLEUI_LIVE_MOCK_OK objects=377
APPLEUI_LIVE_MOCK_LOG_OK
```

- `test_savemanager.py` uses a real temporary folder under `C:/Users/Public/TJ20Plus-test-saves` to test file validation, slot allocation, overwrite/delete backups, corrupt slots and guards.
- `test_main_saves.py` loads the real `mod/TJ20Plus/Scripts/main.lua` and `SaveManager.lua` with mocked UE4SS/AppleUI/native helper and writes only under `C:/Users/Public/TJ20Plus-sim-v4`. It checks the save UI state machine, confirmations, backups and rollback.
- `test_appleui_live_mock.py` loads the real `main.lua`, `AppleUI.lua` and `SaveManager.lua` against a recording UMG widget engine stub (no game process). It builds every page, switches tabs, switches language/theme and opens/closes the panel; output goes to `C:/Users/Public/TJ20Plus-sim-v4ui`.

**Important:** these are offline engine/file-system simulations, not a substitute for the in-game visual and click-through check documented in `docs/TEST_REPORT.md` (V4-9). The game must be restarted to load a new Lua build.
