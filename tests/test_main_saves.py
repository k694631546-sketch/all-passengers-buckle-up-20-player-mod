# -*- coding: utf-8 -*-
"""Offline integration harness: runs the real main.lua + SaveManager.lua under
Lua 5.4 (lupa), with UE4SS and AppleUI mocked. Validates the capture/apply,
confirmation flow, rollback and save-slot view generation without touching the
running game."""
import os, shutil, sys, textwrap
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SIM = Path("C:/Users/Public/TJ20Plus-sim-v4")
MODSRC = ROOT / "mod/TJ20Plus"
if SIM.exists():
    shutil.rmtree(SIM)
(SIM / "TJ20Plus/Scripts").mkdir(parents=True)
(SIM / "TJ20Plus/Saves").mkdir(parents=True)
shutil.copy2(MODSRC / "Scripts/main.lua", SIM / "TJ20Plus/Scripts/main.lua")
shutil.copy2(MODSRC / "Scripts/SaveManager.lua", SIM / "TJ20Plus/Scripts/SaveManager.lua")
shutil.copy2(MODSRC / "config.txt", SIM / "TJ20Plus/config.txt")

from lupa import LuaRuntime
lua = LuaRuntime(unpack_returned_tuples=True)

lua_script = r'''
-- ---- mocks -----------------------------------------------------------------
local real_os_execute = os.execute
local exec_log = {}
os.execute = function(cmd)
  exec_log[#exec_log + 1] = tostring(cmd)
  if tostring(cmd):lower():find("mkdir", 1, true) then
    -- simulated mkdir: the directory is prepared by Python for this harness
  end
  return 0
end

local views = {}
local fakeUI
fakeUI = {
  opts = nil, latest = nil, open = false, now = 0,
  IsSupportedHotkey = function() return true end,
  DetectSystemTheme = function() return "dark" end,
  Init = function(opts) fakeUI.opts = opts; return true end,
  Refresh = function(view) views[#views + 1] = view; fakeUI.latest = view; return true end,
  SetInputValue = function() end,
  IsOpen = function() return fakeUI.open end,
  BeginKeyCapture = function() return true end,
  EndKeyCapture = function() end,
  PollCapturedKey = function() return nil end,
  SetKey = function() return true end,
}
package.loaded["AppleUI"] = fakeUI

local threads, async = {}, {}
LoopInGameThreadWithDelay = function(ms, fn) threads[#threads + 1] = {ms = ms, fn = fn} end
LoopAsync = function(ms, fn) async[#async + 1] = fn end

local session = { MaxPlayers = 20, sets = 0 }
function session:GetPropertyValue(k) return self[k] end
function session:SetPropertyValue(k, v) self[k] = v; self.sets = self.sets + 1 end
FindAllOf = function(cls) if cls == "GameSession" then return { session } end return {} end

local fail_field = nil
local realgame = nil
local game_create = true
FindFirstOf = function(cls)
  if cls == "TJGameState" then
    if not game_create then return nil end
    if not realgame then
      realgame = {
        bStaging = true, Money = 1234, Upgrades = 5, RescueLines = 2, Quota = 1500,
        QuotaEarned = 900, FlightsLeft = 2, Cycle = 7, Day = 3, HereBiome = 1,
        HereSky = 2, DaySky = 1, SelectedContract = -1, bFired = false,
      }
      function realgame:GetPropertyValue(k) return self[k] end
      function realgame:SetPropertyValue(k, v)
        if fail_field == k then error("simulated write failure " .. k) end
        self[k] = v
      end
    end
    return realgame
  end
  return nil
end

-- ---- load the real module --------------------------------------------------
local mainpath = "C:/Users/Public/TJ20Plus-sim-v4/TJ20Plus/Scripts/main.lua"
local chunk, loaderr = loadfile(mainpath)
assert(chunk, loaderr)
chunk()
assert(fakeUI.opts, "AppleUI.Init was not called")
assert(fakeUI.latest, "initial Refresh was not called")
local opts = fakeUI.opts
local function refresh() opts.onOpen() end
local function check(cond, msg) if not cond then error("ASSERT FAILED: " .. tostring(msg), 2) end end

refresh()
check(fakeUI.latest.tabSaves == "存档" or fakeUI.latest.tabSaves == "Saves", "tabs text exists")
check(fakeUI.latest.saveSlots and #fakeUI.latest.saveSlots == 6, "six save slots")
check(fakeUI.latest.saveEnabled.new == true, "new enabled in lounge")
check(fakeUI.latest.saveEnabled.load == false, "load disabled for empty slot")
opts.onPageChanged("saves")
check(fakeUI.latest.saveSlots[1].title:find("空存档", 1, true) ~= nil, "slot1 empty title")

-- 1. new save -> slot 1
opts.onSaveAction("new")
local view = fakeUI.latest
check(view.saveNotice:find("已新建存档 1", 1, true) ~= nil, "new save notice: " .. tostring(view.saveNotice))
check(view.saveSlots[1].title:find("第 3 天", 1, true) ~= nil, "slot1 title day: " .. tostring(view.saveSlots[1].title))
check(view.saveSlots[1].line:find("$1,234", 1, true) ~= nil, "slot1 money formatted: " .. tostring(view.saveSlots[1].line))
check(view.saveSlots[1].line:find("剩余航班 2", 1, true) ~= nil, "slot1 flights: " .. tostring(view.saveSlots[1].line))
check(view.saveEnabled.load == true and view.saveEnabled.overwrite == true and view.saveEnabled.delete == true, "slot1 enabled after create")

-- 2. mutate live state, first load click only arms confirmation
realgame.Money = 1; realgame.Upgrades = 0; realgame.Flats = 999
opts.onSaveAction("load")
view = fakeUI.latest
check(view.saveLabels.load == "确认读取" or view.saveLabels.load == "Confirm load", "first load arms confirm: " .. tostring(view.saveLabels.load))
check(realgame.Money == 1, "first load click must not mutate")
check(view.saveNotice:find("再次点击", 1, true) ~= nil, "confirm notice")
-- page away clears pending confirmation
opts.onPageChanged("multiplayer")
opts.onPageChanged("saves")
view = fakeUI.latest
check(view.saveLabels.load ~= "确认读取" and view.saveLabels.load ~= "Confirm load", "page change resets confirmation")
check(realgame.Money == 1, "still not mutated after reset")
-- now actually load
opts.onSaveAction("load")
opts.onSaveAction("load")
view = fakeUI.latest
check(view.saveNotice:find("已读取存档 1", 1, true) ~= nil, "load success notice: " .. tostring(view.saveNotice))
check(realgame.Money == 1234 and realgame.Upgrades == 5 and realgame.SelectedContract == -1 and realgame.bFired == false, "load restored values")
local sf = assert(io.open("C:/Users/Public/TJ20Plus-sim-v4/TJ20Plus/Saves/slot-01.tjsave", "rb")); local stext = sf:read("*a"); sf:close()
check(not stext:find("Flats", 1, true), "unknown field was not captured")
realgame.Flats = nil
local f = assert(io.open("C:/Users/Public/TJ20Plus-sim-v4/TJ20Plus/Saves/before-load.tjsave", "rb"))
local guard = f:read("*a"); f:close()
check(guard:find("money=1", 1, true) ~= nil, "guard captured pre-load money=1")

-- 3. overwrite -> .bak + new money
realgame.Money = 2222; realgame.Day = 4
opts.onSaveAction("overwrite")
view = fakeUI.latest
check(view.saveLabels.overwrite == "确认覆盖", "first overwrite arms confirm")
check((fakeUI.latest.saveSlots[1].line:find("$1,234", 1, true)) ~= nil, "slot1 unchanged after first overwrite click")
opts.onSaveAction("overwrite")
view = fakeUI.latest
check(view.saveNotice:find("已覆盖存档 1", 1, true) ~= nil, "overwrite notice: " .. tostring(view.saveNotice))
check(view.saveSlots[1].line:find("$2,222", 1, true) ~= nil, "slot1 now 2222: " .. tostring(view.saveSlots[1].line))
local bak = assert(io.open("C:/Users/Public/TJ20Plus-sim-v4/TJ20Plus/Saves/slot-01.tjsave.bak", "rb"))
local baktext = bak:read("*a"); bak:close()
check(baktext:find("money=1234", 1, true) ~= nil, ".bak holds old money=1234")

-- 4. new again -> slot 2
realgame.Money = 3333; realgame.Day = 5
opts.onSaveAction("new")
view = fakeUI.latest
check(view.saveNotice:find("已新建存档 2", 1, true) ~= nil, "new save goes to slot 2: " .. tostring(view.saveNotice))
check(view.saveSlots[2].line:find("$3,333", 1, true) ~= nil, "slot2 money")

-- 5. fill remaining 4 slots -> new disabled, full warning after overwriting? Create quickly
for i = 3, 6 do realgame.Money = 1000 + i; opts.onSaveAction("new") end
view = fakeUI.latest
check(view.saveEnabled.new == false, "new disabled when all six slots used")
check(view.saveNotice:find("已新建存档 6", 1, true) ~= nil, "slot6 created")
opts.onSaveAction("new")
view = fakeUI.latest
check(view.saveNotice:find("6 个存档槽已满", 1, true) ~= nil, "full notice: " .. tostring(view.saveNotice))

-- 6. select slot 2 then delete with two clicks
opts.onSaveSelect(2)
view = fakeUI.latest
check(view.saveSelected == 2, "slot2 selected")
check(view.saveEnabled.delete == true, "delete enabled slot2")
opts.onSaveAction("delete")
view = fakeUI.latest
check(view.saveLabels.delete == "确认删除", "first delete arms confirm")
opts.onSaveAction("delete")
view = fakeUI.latest
check(view.saveNotice:find("已删除存档 2", 1, true) ~= nil, "delete notice: " .. tostring(view.saveNotice))
check(view.saveSlots[2].title:find("空存档", 1, true) ~= nil, "slot2 empty after delete")
check(view.saveEnabled.new == true, "new enabled again after delete")
local deletedBak = io.open("C:/Users/Public/TJ20Plus-sim-v4/TJ20Plus/Saves/slot-02.tjsave.bak", "rb")
check(deletedBak ~= nil, "delete keeps .bak"); if deletedBak then deletedBak:close() end

-- 7. rollback on write failure: select slot1 (2222/day4); arm load, make live 2222 -> then mutate to777 and fail on Quota write
realgame.Money = 2222; realgame.Day = 4; realgame.Upgrades = 5; realgame.SelectedContract = -1
opts.onSaveSelect(1)
-- corrupt slot1 slightly so it loads? No: snapshot in slot1 currently after overwrite (2222/day4). Instead mutate live to different state, load.
realgame.Money = 777; realgame.Day = 8; realgame.Upgrades = 9; realgame.Quota = 10
fail_field = "Quota"
opts.onSaveAction("load")
opts.onSaveAction("load")
view = fakeUI.latest
fail_field = nil
check(view.saveNotice:find("读取失败", 1, true) ~= nil, "rollback failure notice: " .. tostring(view.saveNotice))
check(realgame.Money == 777 and realgame.Day == 8 and realgame.Upgrades == 9 and realgame.Quota == 10, "rollback restores original live values")
check(view.saveSlots[1].line:find("$2,222", 1, true) ~= nil, "save file itself unaffected by failed apply")

-- 8. out of lounge: new/load/overwrite disabled, delete remains possible, notice explains
realgame.bStaging = false
refresh()
view = fakeUI.latest
check(view.saveEnabled.new == false and view.saveEnabled.load == false and view.saveEnabled.overwrite == false, "edit disabled outside lounge")
check(view.saveEnabled.delete == true, "delete still allowed outside lounge")
opts.onSaveAction("new")
view = fakeUI.latest
check(view.saveNotice:find("机组休息室", 1, true) ~= nil, "not-in-lounge notice: " .. tostring(view.saveNotice))
opts.onSaveAction("load")
view = fakeUI.latest
check(view.saveNotice:find("机组休息室", 1, true) ~= nil, "blocked load notice")

-- 9. corrupt slot view
realgame.bStaging = true
local bad = io.open("C:/Users/Public/TJ20Plus-sim-v4/TJ20Plus/Saves/slot-03.tjsave", "wb")
bad:write("TJ20PLUS_SAVE_V1\nthis is garbage"); bad:close()
opts.onSaveSelect(3)
view = fakeUI.latest
check(view.saveSlots[3].title:find("已损坏", 1, true) ~= nil, "corrupt slot title: " .. tostring(view.saveSlots[3].title))
check(view.saveEnabled.load == false and view.saveEnabled.overwrite == true and view.saveEnabled.delete == true, "corrupt slot load disabled, overwrite/delete enabled")
opts.onSaveAction("load")
view = fakeUI.latest
check(view.saveNotice:find("损坏", 1, true) ~= nil, "corrupt load notice")
opts.onSaveAction("overwrite")
check(fakeUI.latest.saveLabels.overwrite == "确认覆盖", "corrupt slot can be overwritten after confirm")
opts.onSaveAction("overwrite")
view = fakeUI.latest
check(view.saveSlots[3].line:find("$777", 1, true) ~= nil, "overwritten corrupt slot uses live 777: " .. tostring(view.saveSlots[3].line))

-- 10. legacy English mode + start-up thread still runs safely
opts.onCycleLanguage(); opts.onCycleLanguage(); opts.onCycleLanguage()
for _, th in ipairs(threads) do pcall(th.fn) end
check(#exec_log >= 1, "startup helper invoked")
print("MAIN_SAVE_HARNESS_OK", #views, "views;", #exec_log, "exec calls")
'''
try:
    lua.execute(lua_script)
except Exception as exc:
    print("MAIN_SAVE_HARNESS_FAILED:", exc)
    sys.exit(1)
