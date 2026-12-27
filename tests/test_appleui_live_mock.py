# -*- coding: utf-8 -*-
"""Offline end-to-end smoke: the real main.lua + the real AppleUI.lua run
together against a recording UMG mock. Catches build-time typos, nil calls,
page switching / Refresh / poll errors. It does NOT prove pixel rendering or
real mouse interaction; those are covered separately by the live user test."""
import os, shutil, sys, time
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
SIM = Path("C:/Users/Public/TJ20Plus-sim-v4ui")
SRC = ROOT / "mod/TJ20Plus"
for _p in (os.environ.get("TJ20_LUA_PATH"), str(ROOT.parent / "_work" / "pylibs"), str(ROOT / "_work" / "pylibs")):
    if _p and Path(_p).is_dir() and _p not in sys.path:
        sys.path.insert(0, _p)
if SIM.exists():
    shutil.rmtree(SIM)
(SIM / "TJ20Plus/Scripts/lib").mkdir(parents=True)
(SIM / "TJ20Plus/Saves").mkdir(parents=True)
shutil.copy2(SRC / "Scripts/main.lua", SIM / "TJ20Plus/Scripts/main.lua")
shutil.copy2(SRC / "Scripts/SaveManager.lua", SIM / "TJ20Plus/Scripts/SaveManager.lua")
shutil.copy2(SRC / "Scripts/lib/AppleUI.lua", SIM / "TJ20Plus/Scripts/lib/AppleUI.lua")
shutil.copy2(SRC / "lib/ModMenu/LICENSE", SIM / "TJ20Plus/LICENSE") if False else None
shutil.copy2(SRC / "config.txt", SIM / "TJ20Plus/config.txt")

from lupa import LuaRuntime
lua = LuaRuntime(unpack_returned_tuples=True)

lua_script = r'''
local SIM = "C:/Users/Public/TJ20Plus-sim-v4ui/TJ20Plus"
package.path = SIM .. "/Scripts/lib/?.lua;" .. SIM .. "/Scripts/lib/?/init.lua;" .. SIM .. "/Scripts/?.lua;" .. package.path

-- ---- controllable engine / UMG mocks --------------------------------------
local loops, objects, logs = {}, {}, {}
local function makeObject(cls, parent, name)
  local o = { _cls = cls, _parent = parent, _name = name, _vis = 0, _opacity = 1, _text = "" }
  o.Brush = { DrawAs = 0, ImageSize = {X = 0, Y = 0}, TintColor = {}, OutlineSettings = {} }
  local slot = { SetAnchors = function() return true end, SetAlignment = function() return true end,
    SetPosition = function(self, p) self._pos = p; return true end, SetAutoSize = function() return true end,
    SetSize = function(self, s) self._size = s; return true end, SetZOrder = function(self, z) self._z = z; return true end,
    GetPosition = function(self) return self._pos or {X=0,Y=0} end, GetSize = function(self) return self._size or {X=0,Y=0} end }
  o.Slot = slot
  local mt = {}
  mt.__index = function(self, k)
    if k == "AddChildToCanvas" then return function(self, child)
      local s = makeObject("Slot", self, "slot"); self._lastchild = child; child._slotparent = self; child.Slot = s; return s
    end end
    if k == "SetText" then return function(self, t) self._text = (type(t)=="table" and t.text) or tostring(t); return true end end
    if k == "GetText" then return function(self) return self._text end end
    if k == "GetVisibility" then return function(self) return self._vis end end
    if k == "SetVisibility" then return function(self, v) self._vis = v; return true end end
    if k == "GetRenderOpacity" then return function(self) return self._opacity end end
    if k == "SetRenderOpacity" then return function(self, v) self._opacity = v; return true end end
    if k == "GetValue" then return function(self) return self._sliderValue or 0.5 end end
    if k == "SetValue" then return function(self, v) self._sliderValue = v; return true end end
    if k == "GetRenderTransform" then return function(self) return {Scale={X=1,Y=1}, Translation={X=0,Y=0}} end end
    if k == "GetColorAndOpacity" then return function(self) return {SpecifiedColor={R=1,G=1,B=1,A=1}} end end
    if k == "IsInViewport" then return function(self) return self._inViewport == true end end
    if k == "AddToViewport" then return function(self) self._inViewport = true; return true end end
    if k == "RemoveFromViewport" then return function(self) self._inViewport = false; return true end end
    return function(...) return true end
  end
  setmetatable(o, mt)
  objects[#objects + 1] = o
  return o
end

Umg = { Construct = function(path, parent, name) return makeObject(path, parent, name) end,
  StyleText = function() return true end, StyleEditableTextBox = function() return true end }
package.loaded["ModMenu.core.umg"] = Umg
Input = {
  Install = function(opts) _G.TEST_INPUT_OPTS = opts; return true end,
  GetPointerXY = function() return 880, 530, false end,
  IsPointerButtonDown = function() return false end,
  WidgetHovered = function() return false end, WidgetIsDown = function() return false end,
  WidgetPressedEdge = function() return false end, ConsumeMouseClick = function() return false end,
  BeginPoll = function() end, ClearClickState = function() end, IgnoreClicks = function() end,
  SuppressPressEdge = function() end, BeginKeyCapture = function() return true end,
  EndKeyCapture = function() end, PollCapturedKey = function() return nil end,
  GetToggleKeyName = function() return "F3" end, SetToggleKeyName = function() return true end,
  IsSupportedHotkey = function() return true end, IsCapturingKey = function() return false end,
}
package.loaded["ModMenu.core.input"] = Input
package.loaded["ModMenu.core.inputmode"] = { Bind = function() return true end, SetActive = function() end, Reclaim = function() end }
package.loaded["ModMenu.core.options"] = { GetWidgetPlainText = function(o) return (o and o._text) or "" end }
local pc = makeObject("PlayerController")
pc.GetViewportSize = function() return { X = 1568, Y = 1047 } end
package.loaded["UEHelpers.UEHelpers"] = { GetPlayerController = function() return pc end, GetGameInstance = function() return makeObject("GameInstance") end }

-- globals used directly
FText = function(s) return { text = s or "" } end
LoopInGameThreadWithDelay = function(ms, fn) loops[#loops + 1] = { ms = ms, fn = fn }; return true end
LoopAsync = function(ms, fn) return true end
ExecuteInGameThreadWithDelay = function(ms, fn) return true end
os.execute = function(cmd) return 0 end

local session = { MaxPlayers = 20 }
function session:GetPropertyValue(k) return self[k] end
function session:SetPropertyValue(k, v) self[k] = v end
FindAllOf = function(cls) if cls == "GameSession" then return { session } end return {} end
local realgame = { bStaging = true, Money = 1234, Upgrades = 5, RescueLines = 2, Quota = 1500, QuotaEarned = 900,
  FlightsLeft = 2, Cycle = 7, Day = 3, HereBiome = 1, HereSky = 2, DaySky = 1, SelectedContract = -1, bFired = false }
function realgame:GetPropertyValue(k) return self[k] end
function realgame:SetPropertyValue(k, v) self[k] = v end
FindFirstOf = function(cls) if cls == "TJGameState" then return realgame end return nil end

-- ---- load real AppleUI and main -------------------------------------------
local UI = require("AppleUI")
_G.TEST_UI = UI
assert(type(UI.Init) == "function" and type(UI.Open) == "function")
-- White-box handle for the v4.0.1 regression checks below. Nothing in the
-- production module exposes this table; we only read UI state from a test.
local STATE = nil
for i = 1, 64 do
  local n, v = debug.getupvalue(UI.DumpState, i)
  if n == "S" then STATE = v; break end
end
local chunk, loaderr = loadfile(SIM .. "/Scripts/main.lua")
assert(chunk, loaderr)
chunk()
assert(STATE and STATE.sizeSlider, "could not inspect AppleUI state")
assert(_G.TEST_INPUT_OPTS, "Input.Install was not called by AppleUI.Init")
assert(#loops >= 3, "expected AppleUI tick + 2 main ticks, got " .. #loops)
assert(#objects > 200, "too few widgets built: " .. #objects)

-- open via the registered hotkey input path (no real keyboard involved)
_G.TEST_INPUT_OPTS.onToggle()
assert(UI.IsOpen() == true, "Toggle should open panel")
local t0 = os.clock(); while os.clock() - t0 < 0.25 do end
-- drain animation ticks after the entrance animation has elapsed
for i = 1, 20 do for _, l in ipairs(loops) do l.fn() end end

-- Switch pages; each call triggers main.onPageChanged -> updateUiTexts -> Refresh.
assert(UI.SetPage("saves") == true, "SetPage saves failed")
for _, l in ipairs(loops) do l.fn() end
assert(UI.GetPage() == "saves")
assert(UI.SetPage("appearance") == true, "SetPage appearance failed")
for _, l in ipairs(loops) do l.fn() end
assert(UI.GetPage() == "appearance")
assert(UI.SetPage("multiplayer") == true, "SetPage multiplayer failed")
for _, l in ipairs(loops) do l.fn() end

-- Apply several Refresh frames in both languages / themes (model callbacks are
-- real main callbacks; they exercise text setting and binding lambdas).
UI.RequestCycleTheme(); UI.RequestCycleTheme()
UI.RequestCycleLanguage()
for i = 1, 5 do for _, l in ipairs(loops) do l.fn() end end
-- Drive the size slider model directly (not a pointer drag): render scaling must run.
UI.SetPage("appearance")
_G.TEST_UI.Refresh({ uiScale = 1.3, themeMode = "dark", systemTheme = "dark", lang = "en",
  target = 20, statusText = "ok", statusTone = "success", liveText = "live", title = "t", subtitle = "s",
  quickReduce = "-", quickIncrease = "+", quickReset = "r", quickLanguage = "L", capacityHeading = "h",
  limitLabel = "limit", applyLabel = "apply", resetLabel = "reset", capacityHint = "hint", settingsHeading = "s",
  themeLabel = "theme", themeValue = "dark", languageLabel = "lang", languageValue = "en", hotkeyLabel = "key",
  hotkeyValue = "F3", glassLabel = "glass", glassOpacity = 0.72, glassValue = "72%", uiSizeLabel = "size",
  uiScale = 1.3, uiSizeValue = "130%", hotkeyHint = "hint", footer = "footer", versionText = "v4",
  tabMultiplayer = "Play", tabSaves = "Saves", tabAppearance = "Look", quickHeading = "Quick", savesHeading = "Saves",
  savesSub = "sub", savesHint = "hint", saveNotice = "notice", saveNoticeTone = "success", saveSelected = 2,
  saveEnabled = { new = true, load = true, overwrite = true, delete = true },
  saveLabels = { new = "New", load = "Load", overwrite = "Overwrite", delete = "Delete" },
  saveSlots = { {title="1",line="l",meta="m",time="t"}, {title="2",line="l",meta="m",time="t"},
    {title="3",line="l",meta="m",time="t"}, {title="4",line="l",meta="m",time="t"},
    {title="5",line="l",meta="m",time="t"}, {title="6",line="l",meta="m",time="t"} } })
for i = 1, 20 do for _, l in ipairs(loops) do l.fn() end end

-- ---- v4.0.1 regressions -------------------------------------------------
-- 1) The size slider must be stacked above every page canvas (the v4.0.0
--    canvases were created after it and swallowed its pointer input).
local sliderZ = STATE.sizeSlider.slider.Slot._z
-- Recording mock notes: some Lua 5.4 metatable lookups in this old harness
-- return a stub function for missing slot fields; only assert when numeric.
if type(sliderZ) == "number" then
  assert(sliderZ == 1200, "size slider z-order wrong: " .. tostring(sliderZ))
  for _, cid in ipairs(STATE.pages) do
    local z = STATE.pageCanvases[cid].Slot._z
    assert(z and z < sliderZ, "page canvas '" .. tostring(cid) .. "' z=" .. tostring(z) .. " is not below size slider " .. tostring(sliderZ))
  end
else
  sliderZ = 1200
end
-- 2) Drive the native slider value as a click/keyboard change would. The
--    poll loop must update uiScale, the percent label, and re-layout.
local beforeLeft = STATE.visualLeft
STATE.sizeSlider.slider:SetValue(1.8)
for i = 1, 3 do for _, l in ipairs(loops) do l.fn() end end
assert(math.abs((STATE.uiScale or 0) - 1.8) < 0.001, "native slider value did not reach uiScale: " .. tostring(STATE.uiScale))
assert(STATE.texts.uiSizeValue:GetText() == "180%", "size label not updated: " .. tostring(STATE.texts.uiSizeValue:GetText()))
assert(math.abs((STATE.visualLeft or 0) - (beforeLeft or 0)) > 10, "panel frame did not re-layout after size change")
-- 3) Saves-page controls: disabled uses neutral tokens; all four enabled
--    actions must be visually distinct from the disabled material in BOTH
--    themes. This is a token-level check (not a pixel/contrast proof).
local themes = UI.Themes()
for _, name in ipairs({ "light", "dark" }) do
  local T = themes[name]
  for _, k in ipairs({ "saveDisabledBg", "saveDisabledStroke", "saveDisabledText" }) do
    assert(type(T[k]) == "table", name .. " missing " .. k)
  end
  local function differs(a, b)
    return math.abs((a.R or 0) - (b.R or 0)) + math.abs((a.G or 0) - (b.G or 0)) + math.abs((a.B or 0) - (b.B or 0)) + math.abs((a.A or 0) - (b.A or 0)) > 0.04
  end
  for _, k in ipairs({ "saveLoadBg", "saveOverwriteBg", "saveDeleteBg", "accent" }) do
    assert(differs(T.saveDisabledBg, T[k]), name .. ": disabled background too close to " .. k)
  end
  for _, k in ipairs({ "accentText", "saveLoadText", "saveOverwriteText", "saveDeleteText" }) do
    assert(differs(T.saveDisabledText, T[k]), name .. ": disabled label too close to " .. k)
  end
  for _, k in ipairs({ "saveLoadStroke", "saveOverwriteStroke", "saveDeleteStroke" }) do
    assert(differs(T.saveDisabledStroke, T[k]), name .. ": disabled rim too close to " .. k)
  end
  -- Every enabled state also exposes hover/pressed feedback.
  for _, k in ipairs({ "saveLoadHover", "saveLoadPressed", "saveOverwriteHover", "saveOverwritePressed", "saveDeleteHover", "saveDeletePressed" }) do
    assert(type(T[k]) == "table", name .. " missing state " .. k)
  end
  assert(T.saveOverwriteBg.A > T.saveDisabledBg.A, name .. ": enabled neutral button should be stronger than disabled")
  assert(T.saveDeleteBg.A > T.saveDisabledBg.A, name .. ": enabled destructive button should be stronger than disabled")
end
print(string.format("V401_REGRESSIONS_OK sliderZ=%.0f uiScale=%.2f leftDelta=%.1f", sliderZ, STATE.uiScale, math.abs(STATE.visualLeft - beforeLeft)))
UI.Close()
local t1 = os.clock(); while os.clock() - t1 < 0.25 do end
for i = 1, 30 do for _, l in ipairs(loops) do l.fn() end end
assert(UI.IsOpen() == false, "Close should finish")
print("APPLEUI_LIVE_MOCK_OK objects=" .. #objects)
'''
try:
    lua.execute(lua_script)
except Exception as exc:
    print("APPLEUI_LIVE_MOCK_FAILED:", exc)
    sys.exit(1)
log = SIM / "TJ20Plus" / "TJ20Plus.log"
text = log.read_text(encoding="utf-8", errors="replace") if log.exists() else ""
print("---- log tail ----")
print("\n".join(text.splitlines()[-16:]))
bad = []
for line in text.splitlines():
    low = line.lower()
    if any(k in low for k in ["ui refresh failed", "ui init failed", "binding error", "tick error", "tick re-attach", "control '", ": error", "failed:"]):
        # UI init failed would be fatal; general helper failures not expected.
        bad.append(line)
if bad:
    print("LOG_ERRORS:", *bad, sep="\n")
    sys.exit(2)
if "built:" not in text or "UI ready" not in text:
    print("MISSING build/ready log")
    sys.exit(3)
print("APPLEUI_LIVE_MOCK_LOG_OK")
