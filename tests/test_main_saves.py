# -*- coding: utf-8 -*-
"""Offline integration harness for the v4.2.0 anytime-save / airport-restore
logic. Runs the real main.lua + SaveManager.lua under Lua 5.4 (lupa) with the
game objects, AppleUI and the native helper mocked. Does NOT touch the game."""
import os, shutil, sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
WORK = REPO.parent
SIM = Path("C:/Users/Public/TJ20Plus-sim-v41")
MODSRC = REPO / "mod/TJ20Plus"
if SIM.exists():
    shutil.rmtree(SIM)
(SIM / "TJ20Plus/Scripts").mkdir(parents=True)
(SIM / "TJ20Plus/Saves").mkdir(parents=True)
shutil.copy2(MODSRC / "Scripts/main.lua", SIM / "TJ20Plus/Scripts/main.lua")
shutil.copy2(MODSRC / "Scripts/SaveManager.lua", SIM / "TJ20Plus/Scripts/SaveManager.lua")
shutil.copy2(MODSRC / "config.txt", SIM / "TJ20Plus/config.txt")

for _p in (os.environ.get("TJ20_LUA_PATH"), str(WORK / "_work" / "pylibs"), str(REPO / "_work" / "pylibs")):
    if _p and Path(_p).is_dir() and _p not in sys.path:
        sys.path.insert(0, _p)
from lupa import LuaRuntime
lua = LuaRuntime(unpack_returned_tuples=True)

lua_script = r'''
-- Mocks for a RUNNING flight: the old v4.0.1 gate (bStaging == true) is false.
local views, fakeUI = {}, nil
fakeUI = {
  opts = nil, latest = nil, open = false,
  IsSupportedHotkey = function() return true end,
  DetectSystemTheme = function() return "dark" end,
  Init = function(opts) fakeUI.opts = opts; return true end,
  Refresh = function(view) views[#views + 1] = view; fakeUI.latest = view; return true end,
  SetInputValue = function() end, IsOpen = function() return fakeUI.open end,
  BeginKeyCapture = function() return true end, EndKeyCapture = function() end,
  PollCapturedKey = function() return nil end, SetKey = function() return true end,
}
package.loaded["AppleUI"] = fakeUI

local threads, async = {}, {}
LoopInGameThreadWithDelay = function(ms, fn) threads[#threads + 1] = {ms = ms, fn = fn} end
LoopAsync = function(ms, fn) async[#async + 1] = fn end

local session = { MaxPlayers = 20 }
function session:GetPropertyValue(k) return self[k] end
function session:SetPropertyValue(k, v) self[k] = v end
FindAllOf = function(cls) if cls == "GameSession" then return { session } end return {} end

-- Native helper behaviour. Every "native call" below is a mock, not code being
-- invoked in the real game.
local real_os_execute = os.execute
local exec_log, native_log = {}, {}
local native_mode = "ok"
local apply_exit = 0
local fail_field = nil
local game_create = true
local gm = { GetAddress = function() return 0x180001000 end }

local realgame = {
  bStaging = false, StartAt = 0, TurnAt = 0, Phase = 3,
  Money = 18337, Upgrades = 4, RescueLines = 2, Quota = 9300,
  QuotaEarned = 16567, FlightsLeft = 2, Cycle = 2, Day = 8,
  HereBiome = 2, HereSky = 1, DaySky = 12345, SelectedContract = 2,
  bFired = false, bGateOpen = true, bCheckingPassports = false,
}
function realgame:GetAddress() return 0x180000000 end
function realgame:GetPropertyValue(k) return self[k] end
function realgame:SetPropertyValue(k, v)
  if fail_field == k then error("simulated native write failure " .. k) end
  self[k] = v
end
FindFirstOf = function(cls)
  if not game_create then return nil end
  if cls == "TJGameState" then return realgame end
  if cls == "TJGameMode" then return gm end
  return nil
end

os.execute = function(cmd)
  cmd = tostring(cmd)
  if cmd:find("TJ20Helper.exe", 1, true) then
    exec_log[#exec_log + 1] = cmd
    local action = cmd:match("TJ20Helper%.exe\" ([%w]+)")
    if action == "apply" then return apply_exit end
    native_log[#native_log + 1] = action
    -- Both entry points are verified by the real helper; this mock emulates
    -- their POST-STATE as used by main.lua's checks.
    if action == "leaveflight" then
      if native_mode == "leavefail" then return 7 end
      realgame.Phase = 0
      realgame.bStaging = false
      realgame.StartAt = 0; realgame.TurnAt = 0
      realgame.bGateOpen = true; realgame.bCheckingPassports = false
      return 0
    elseif action == "startday" then
      if native_mode == "startfail" then return 7 end
      realgame.Phase = 1
      realgame.bStaging = false
      realgame.StartAt = 0; realgame.TurnAt = 0
      realgame.bGateOpen = true; realgame.bCheckingPassports = false
      if native_mode == "start_mutate" then realgame.Money = realgame.Money + 5 end
      return 0
    end
    return 7
  end
  return 0
end

local mainpath = "C:/Users/Public/TJ20Plus-sim-v41/TJ20Plus/Scripts/main.lua"
local chunk, loaderr = loadfile(mainpath)
assert(chunk, loaderr)
chunk()
assert(fakeUI.opts and fakeUI.latest, "main.lua did not initialise AppleUI")
local opts = fakeUI.opts
local function refresh() opts.onOpen() end
local function check(cond, msg) if not cond then error("ASSERT FAILED: " .. tostring(msg), 2) end end
local function notice_has(text) check(tostring(fakeUI.latest.saveNotice):find(text, 1, true) ~= nil,
  "notice should contain " .. text .. ", got: " .. tostring(fakeUI.latest.saveNotice)) end
local function count_native(action)
  local n = 0
  for _, a in ipairs(native_log) do if a == action then n = n + 1 end end
  return n
end
local function reset_confirm() opts.onPageChanged("multiplayer"); opts.onPageChanged("saves") end

refresh()
-- 0. Mid-flight state (Phase 3, bStaging=false): edit buttons are NOT gated.
check(realgame.Phase == 3 and realgame.bStaging == false, "fixture must be mid-flight")
check(fakeUI.latest.saveEnabled.new == true, "new enabled during mid-flight")
check(fakeUI.latest.saveEnabled.load == false, "load disabled for empty slot")
opts.onPageChanged("saves")
check(fakeUI.latest.saveSlots[1].title:find("空存档", 1, true) ~= nil, "slot1 starts empty")

-- 1. Create a save while cruising.
opts.onSaveAction("new")
local view = fakeUI.latest
notice_has("已新建存档 1")
check(view.saveSlots[1].title:find("第 8 天", 1, true) ~= nil, "slot1 day title: " .. view.saveSlots[1].title)
check(view.saveSlots[1].line:find("$18,337", 1, true) ~= nil, "slot1 money: " .. view.saveSlots[1].line)
check(view.saveSlots[1].line:find("剩余航班 2", 1, true) ~= nil, "slot1 flights")
check(count_native("leaveflight") == 0, "creating a save must not call native helper")
local sf = assert(io.open("C:/Users/Public/TJ20Plus-sim-v41/TJ20Plus/Saves/slot-01.tjsave", "rb"))
local stext = sf:read("*a"); sf:close()
check(not stext:find("Phase", 1, true) and not stext:find("bStaging", 1, true), "no transient phase/staging stored")
check(stext:find("money=18337", 1, true) and stext:find("day=8", 1, true), "scalar values stored")

-- 2. A failed leaveflight cancels the load without touching the current values.
realgame.Money = 777; realgame.Day = 12; realgame.Quota = 25; realgame.Upgrades = 9
native_mode = "leavefail"
opts.onSaveAction("load")
check(fakeUI.latest.saveLabels.load == "确认读取", "first load click only arms confirmation")
check(realgame.Money == 777, "arming confirmation must not mutate")
opts.onSaveAction("load")
view = fakeUI.latest
notice_has("读取已取消")
check(realgame.Money == 777 and realgame.Day == 12 and realgame.Quota == 25, "leaveflight failure leaves run unchanged")
check(count_native("leaveflight") == 1 and count_native("startday") == 0, "failed leaveflight must not start day")
local guardf = assert(io.open("C:/Users/Public/TJ20Plus-sim-v41/TJ20Plus/Saves/before-load.tjsave", "rb"))
local guardtext = guardf:read("*a"); guardf:close()
check(guardtext:find("money=777", 1, true) ~= nil, "guard holds current pre-load money 777")

-- 2b. Now a successful load: leave flight -> apply -> start saved day -> verify.
native_mode = "ok"
reset_confirm()
opts.onSaveAction("load")
opts.onSaveAction("load")
view = fakeUI.latest
notice_has("已读取存档 1")
check(realgame.Phase == 1 and realgame.bStaging == false, "load ends at airport Boarding", realgame.Phase)
check(realgame.StartAt == 0 and realgame.TurnAt == 0, "staging timers cleared")
check(realgame.Money == 18337 and realgame.Upgrades == 4 and realgame.RescueLines == 2 and
      realgame.Quota == 9300 and realgame.QuotaEarned == 16567 and realgame.FlightsLeft == 2 and
      realgame.Cycle == 2 and realgame.Day == 8 and realgame.HereBiome == 2 and realgame.HereSky == 1 and
      realgame.DaySky == 12345 and realgame.SelectedContract == 2 and realgame.bFired == false,
      "load restored all whitelisted fields")
check(count_native("leaveflight") == 2 and count_native("startday") == 1, "native order/count after successful load")
check(native_log[#native_log - 1] == "leaveflight" and native_log[#native_log] == "startday", "leaveflight before startday")
check(exec_log[#exec_log - 1]:find("leaveflight 0x180001000 0x180000000", 1, true) ~= nil, "leaveflight receives GM and GS addresses")
check(exec_log[#exec_log]:find("startday 0x180001000 0x180000000", 1, true) ~= nil, "startday receives GM and GS addresses")

-- 3. Overwrite confirmation, .bak and overwrite from another gameplay phase.
opts.onSaveAction("overwrite")
check(fakeUI.latest.saveLabels.overwrite == "确认覆盖", "first overwrite only arms confirmation")
realgame.Money = 2222; realgame.Day = 9; realgame.Phase = 6
reset_confirm()
opts.onSaveAction("overwrite")
check(fakeUI.latest.saveLabels.overwrite == "确认覆盖", "reset requires arming overwrite again")
opts.onSaveAction("overwrite")
view = fakeUI.latest
notice_has("已覆盖存档 1")
check(view.saveSlots[1].line:find("$2,222", 1, true) ~= nil, "slot1 shows overwritten money")
local bak = assert(io.open("C:/Users/Public/TJ20Plus-sim-v41/TJ20Plus/Saves/slot-01.tjsave.bak", "rb"))
local baktext = bak:read("*a"); bak:close()
check(baktext:find("money=18337", 1, true) ~= nil, ".bak keeps previous version money=18337")
check(count_native("leaveflight") == 2, "overwrite does not call native helper")

-- 3b. If BeginBoarding changes a saved field, post-start verification re-applies once.
realgame.Money = 1; realgame.Day = 1; realgame.Phase = 4; realgame.Upgrades = 0
native_mode = "start_mutate"
reset_confirm()
opts.onSaveAction("load"); opts.onSaveAction("load")
notice_has("已读取存档 1")
check(realgame.Money == 2222 and realgame.Upgrades == 4 and realgame.Day == 9, "post-start drift corrected by reapply")
check(realgame.Phase == 1, "still at airport after reapply")

-- 4. A write failure rolls back to the current run and best-effort rebuilds its day.
realgame.Money = 777; realgame.Day = 12; realgame.Quota = 25; realgame.Upgrades = 9; realgame.Phase = 3
native_mode = "ok"; fail_field = "Quota"
reset_confirm()
opts.onSaveAction("load"); opts.onSaveAction("load")
view = fakeUI.latest; fail_field = nil
notice_has("已回滚")
check(realgame.Money == 777 and realgame.Day == 12 and realgame.Upgrades == 9 and realgame.Quota == 25,
      "failed apply rolled back all earlier writes")
check(realgame.Phase == 1 and count_native("startday") >= 1, "best-effort recovery started previous run's airport")
local slot1 = assert(io.open("C:/Users/Public/TJ20Plus-sim-v41/TJ20Plus/Saves/slot-01.tjsave", "rb"))
local s1text = slot1:read("*a"); slot1:close()
check(s1text:find("money=2222", 1, true) ~= nil, "failed load leaves save file untouched")

-- 4b. A hard startday failure is reported as start failure.
realgame.Money = 555; realgame.Day = 13; native_mode = "startfail"
reset_confirm(); opts.onSaveAction("load"); opts.onSaveAction("load")
notice_has("重新进入当天机场时失败")
native_mode = "ok"

-- 5. Multiple slots can be created from any phase; six is the limit.
realgame.Phase = 6; realgame.Money = 3000; realgame.Day = 15
for i = 2, 6 do
  realgame.Money = 1000 + i; realgame.Day = 15 + i; realgame.Phase = 6
  reset_confirm(); opts.onSaveAction("new")
  check(tostring(fakeUI.latest.saveNotice):find("已新建存档 " .. i, 1, true) ~= nil, "created slot " .. i)
end
view = fakeUI.latest
check(view.saveEnabled.new == false, "new disabled when all six slots are full")
opts.onSaveAction("new"); notice_has("6 个存档槽已满")
check(view.saveSlots[6].line:find("$1,006", 1, true) ~= nil, "slot6 captures money")
check(view.saveSlots[6].title:find("第 21 天", 1, true) ~= nil, "slot6 captures day")

-- 6. Delete via confirmation frees a slot while the game is mid-flight.
opts.onSaveSelect(2)
check(fakeUI.latest.saveSelected == 2, "slot2 selected")
opts.onSaveAction("delete")
check(fakeUI.latest.saveLabels.delete == "确认删除", "first delete arms confirmation")
opts.onSaveAction("delete")
notice_has("已删除存档 2")
check(fakeUI.latest.saveSlots[2].title:find("空存档", 1, true) ~= nil, "slot2 empty after delete")
check(fakeUI.latest.saveEnabled.new == true, "delete makes room for new again")
local deleted_bak = assert(io.open("C:/Users/Public/TJ20Plus-sim-v41/TJ20Plus/Saves/slot-02.tjsave.bak", "rb"))
deleted_bak:close()

-- 7. No TJGameState at all: buttons disabled and a clear notice, no native call.
opts.onSaveSelect(1)
local before = #native_log
game_create = false
refresh()
view = fakeUI.latest
check(view.saveEnabled.new == false and view.saveEnabled.load == false and view.saveEnabled.overwrite == false,
      "edits disabled without a game state")
check(view.saveEnabled.delete == true, "existing slot can still be deleted without a game state")
opts.onSaveAction("new"); notice_has("当前没有可用的游戏进度")
opts.onSaveAction("load"); notice_has("当前没有可用的游戏进度")
check(#native_log == before, "no native helper calls without game state")
game_create = true
refresh()
check(fakeUI.latest.saveEnabled.new == true and fakeUI.latest.saveEnabled.load == true, "state resumes when game objects return")

-- 8. Corrupt slot view/overwrite still handled, and load stays refused.
local bad = assert(io.open("C:/Users/Public/TJ20Plus-sim-v41/TJ20Plus/Saves/slot-03.tjsave", "wb"))
bad:write("TJ20PLUS_SAVE_V1\nthis is garbage"); bad:close()
opts.onSaveSelect(3)
view = fakeUI.latest
check(view.saveSlots[3].title:find("已损坏", 1, true) ~= nil, "corrupt slot title: " .. view.saveSlots[3].title)
check(view.saveEnabled.load == false and view.saveEnabled.overwrite == true and view.saveEnabled.delete == true,
      "corrupt slot: load disabled, overwrite/delete enabled")
opts.onSaveAction("load"); notice_has("损坏")
realgame.Money = 4321; realgame.Day = 22; realgame.Phase = 3
opts.onSaveAction("overwrite")
check(fakeUI.latest.saveLabels.overwrite == "确认覆盖", "corrupt slot overwrite arms confirmation")
opts.onSaveAction("overwrite")
notice_has("已覆盖存档 3")

-- 9. Startup worker still runs harmlessly and only invokes "apply".
for _, th in ipairs(threads) do pcall(th.fn) end
local apply_calls = 0
for _, c in ipairs(exec_log) do if c:find(" apply ", 1, true) then apply_calls = apply_calls + 1 end end
check(apply_calls >= 1, "startup helper apply was invoked")

-- 10. Runtime resilience (v4.2.0): a failed helper must never freeze the render
-- tick or be retried every 3 seconds forever. Retries are async, bounded and
-- exponentially spaced; a manual Apply resets the cycle.
fakeUI.open = true
local tickFunc = threads[1].fn
check(threads[1].ms == 1000, "tick thread registered at 1000 ms")
local function applyCount()
  local n = 0
  for _, c in ipairs(exec_log) do if c:find(" apply ", 1, true) then n = n + 1 end end
  return n
end
local function runTick(n)
  for _ = 1, n do tickFunc() end
end
local function drainAsync()
  local n = 0
  while #async > 0 do
    local fn = table.remove(async, 1)
    fn()
    n = n + 1
  end
  return n
end
apply_exit = 3
drainAsync() -- older manual callbacks, if any
local c0 = applyCount()
opts.onApply("20")
check(#async == 1, "manual failure simulation accepted and queued")
check(applyCount() == c0, "manual apply is queued asynchronously, not run on caller thread")
check(drainAsync() == 1 and applyCount() == c0 + 1, "manual worker invoked helper once")
runTick(1) -- tick 2: UI reflects the worker result on the game thread
check(fakeUI.latest.statusTone == "danger", "failed helper reports danger status")

-- After the manual failure at tick 1: retries due at +5, +20, +60 seconds.
runTick(3) -- ticks 3..5: inside the first backoff window
check(applyCount() == c0 + 1, "no helper launched during backoff")
check(#async == 0, "no async retry scheduled early")
tickFunc() -- tick 6: schedule auto retry, but do not execute it on render thread
check(applyCount() == c0 + 1, "auto retry must not spawn helper synchronously in tick")
check(#async == 1, "auto retry was handed to async worker")
drainAsync()
check(applyCount() == c0 + 2, "first auto retry ran once in worker")
runTick(19) -- ticks 7..25
check(applyCount() == c0 + 2, "second retry waits 20 seconds (no 3s hammering)")
tickFunc() -- tick 26
check(applyCount() == c0 + 2 and #async == 1, "second retry scheduled off-thread")
drainAsync()
check(applyCount() == c0 + 3, "second auto retry ran once")
runTick(59) -- ticks 27..85
check(applyCount() == c0 + 3, "third retry waits 60 seconds")
tickFunc() -- tick 86
check(applyCount() == c0 + 3 and #async == 1, "third retry scheduled off-thread")
drainAsync()
check(applyCount() == c0 + 4, "third auto retry ran once")
runTick(60) -- ticks 87..146
check(applyCount() == c0 + 4 and #async == 0, "auto retry stops after three attempts")

-- Manual Apply remains available and success permanently stops probing.
apply_exit = 0
opts.onApply("18")
check(#async == 1, "manual Apply after exhaustion accepted and queued")
drainAsync()
check(applyCount() == c0 + 5, "manual Apply ran one helper call")
runTick(1) -- refresh UI on the game thread
check(fakeUI.latest.statusTone == "success" and fakeUI.latest.statusText:find("18", 1, true) ~= nil,
      "successful manual Apply restores ready status")
runTick(200)
check(applyCount() == c0 + 5 and #async == 0, "successful helper is never re-probed")
check(tostring(fakeUI.latest.applying) == "false" or fakeUI.latest.applying == false, "applying flag cleared")
print("MAIN_SAVE_V42_HARNESS_OK", #views, "views;", #exec_log, "helper invocations; retry backoff verified")
'''
try:
    lua.execute(lua_script)
except Exception as exc:
    print("MAIN_SAVE_V41_HARNESS_FAILED:", exc)
    sys.exit(1)
