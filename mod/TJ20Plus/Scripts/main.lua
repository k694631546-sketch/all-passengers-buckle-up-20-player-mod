--[[
  多人模组 / Multiplayer Mod — TJ20Plus v4.2.0
  Author: HunNingTuu (https://github.com/k694631546-sketch)
  Source: https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod
  All Passengers Buckle Up Demo (Steam: original build 1.0.0-27472029
  and the 2027-01-01 update, UE 5.8 CL 58210709)

  Feature summary
    * Raise the room limit to 20 (or anything from 6 to 20).
    * Keep the limit saved at startup and while a room exists.
    * Open a glass, Apple-inspired in-game panel with a rebindable hotkey (F3 by default).
    * Follow the game's language automatically, or choose Chinese/English manually.
    * Record the next key press directly in the panel to change the hotkey.
    * Follow the Windows app theme, or switch between the Light and Dark glass themes.
    * Resize the entire panel and its text together from 20% to 300%, and drag
      the header to reposition it without losing access to the size slider.
    * Page-based glass UI: Play / Saves / Look, so controls stay uncluttered.
    * Integrated multi-slot progress saves (6 slots): create, load, overwrite and
      delete from the Saves page, whether at the airport or in flight. Loading
      backs up the current run, returns to the airport and rebuilds that saved
      day with the saved money, quota, upgrades and other run numbers.
      Saves store numeric run progress only; see README for exact scope.

  The bundled helper changes two immediate constants in this game build's
  in-memory session-limit code after verifying their signatures. For loading a
  save it also verifies three further signatures and invokes the game's own
  return-to-airport / begin-boarding routines. It never writes the game
  executable or game files. The panel uses our vendored, locally patched
  ModMenu under Scripts/lib (MIT); see docs/ModMenu-LOCAL-CHANGES.md.
]]

local scriptSource = debug.getinfo(1, "S").source or ""
local scriptDir = scriptSource:match("^@(.*[\\/])") or scriptSource:match("^(.*[\\/])") or ".\\"
local modRoot = scriptDir .. "..\\"
local helperPath = scriptDir .. "bin\\TJ20Helper.exe"
local helperLogPath = scriptDir .. "bin\\TJ20Helper.log"
local configPath = modRoot .. "config.txt"
local ownLogPath = modRoot .. "TJ20Plus.log"

-- Put the vendored ModMenu package first in the lookup path.
package.path = scriptDir .. "?.lua;" .. scriptDir .. "lib\\?.lua;" .. scriptDir .. "lib\\?\\init.lua;" .. package.path

local MOD_VERSION = "4.2.0"
-- Informational metadata in save headers. Loading accepts saves from older
-- game builds because the saved run fields use the stable reflected API.
local GAME_BUILD = "1.0.0-69052845" -- Steam build shown in-game (UE 5.8 CL 58210709)
local SAVE_SLOT_COUNT = 6
local MIN_LIMIT, MAX_LIMIT, DEFAULT_LIMIT = 6, 20, 20
local DEFAULT_HOTKEY = "F3"
local VALID_LANGUAGE_MODES = { auto = true, zh = true, en = true }
local VALID_THEME_MODES = { auto = true, light = true, dark = true }

local function log(msg)
    local line = os.date("%Y-%m-%d %H:%M:%S") .. " " .. tostring(msg) .. "\r\n"
    local f = io.open(ownLogPath, "a")
    if f then f:write(line); f:close() end
    pcall(function() print("[TJ20Plus] " .. tostring(msg)) end)
end

local function trim(s)
    if type(s) ~= "string" then return "" end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function clampLimit(value)
    local n = tonumber(value)
    if not n then return nil end
    n = math.floor(n + 0.5)
    if n < MIN_LIMIT then n = MIN_LIMIT end
    if n > MAX_LIMIT then n = MAX_LIMIT end
    return n
end

-- Legacy v1 config.txt was just "20". v2 adds language and hotkey lines while
-- remaining a simple, hand-editable UTF-8 key=value file.
local function readStoredConfig()
    local result = {
        limit = DEFAULT_LIMIT,
        language = "auto",
        hotkey = DEFAULT_HOTKEY,
        theme = "auto",
        glassopacity = 72,
        uiscale = 100,
    }
    local f = io.open(configPath, "r")
    if not f then return result end
    local text = f:read("*a")
    f:close()
    local numeric = tonumber(trim(text or ""))
    if numeric then
        result.limit = clampLimit(numeric) or DEFAULT_LIMIT
        return result
    end
    for line in tostring(text or ""):gmatch("[^\r\n]+") do
        local key, value = line:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        if key then
            local lk = string.lower(key)
            if lk == "limit" then
                result.limit = clampLimit(value) or result.limit
            elseif lk == "language" then
                local mode = string.lower(trim(value))
                if VALID_LANGUAGE_MODES[mode] then result.language = mode end
            elseif lk == "hotkey" then
                local candidate = trim(value)
                if candidate ~= "" then result.hotkey = candidate end
            elseif lk == "theme" then
                local mode = string.lower(trim(value))
                if VALID_THEME_MODES[mode] then result.theme = mode end
            elseif lk == "glassopacity" then
                local pct = tonumber(trim(value))
                if pct then
                    pct = math.floor(pct + 0.5)
                    if pct < 35 then pct = 35 end
                    if pct > 95 then pct = 95 end
                    result.glassopacity = pct
                end
            elseif lk == "uiscale" then
                local pct = tonumber(trim(value))
                if pct then
                    pct = math.floor(pct + 0.5)
                    if pct < 20 then pct = 20 end
                    if pct > 300 then pct = 300 end
                    result.uiscale = pct
                end
            end
        end
    end
    return result
end

local stored = readStoredConfig()

-- AppleUI reuses ModMenu's input backend but paints its own glass interface.
local AppleUI, uiErr
do
    local ok, mod = pcall(require, "AppleUI")
    if ok then AppleUI = mod else uiErr = tostring(mod) end
end

-- Pure-Lua, whitelist-based save store. It never executes save contents.
local SaveManager, saveErr
do
    local ok, mod = pcall(require, "SaveManager")
    if ok then SaveManager = mod else saveErr = tostring(mod) end
end

if not (AppleUI and AppleUI.IsSupportedHotkey and AppleUI.IsSupportedHotkey(stored.hotkey)) then
    stored.hotkey = DEFAULT_HOTKEY
end

-- ---------------------------------------------------------------------------
-- Game language detection
-- TJSettings.ini is a flat key=value file. Language is the zero-based index of
-- the game's language list (0 = 简体中文, 8 = English; the other entries are
-- localized by the game). The mod currently ships Simplified Chinese and
-- English, so Language=0 -> zh and every other index -> en. If the file or
-- key is not present yet (first ever launch), English is used as a safe
-- fallback; the next poll picks up the file as soon as the game writes it.
-- ---------------------------------------------------------------------------
local localAppData = os.getenv("LOCALAPPDATA")
if not localAppData or localAppData == "" then
    local profile = os.getenv("USERPROFILE")
    if profile and profile ~= "" then
        localAppData = profile .. "\\AppData\\Local"
    end
end
local gameSettingsPath = nil
if localAppData then
    gameSettingsPath = localAppData .. "\\TrashJet\\Saved\\Config\\TJSettings.ini"
end

local function detectGameLanguage()
    if not gameSettingsPath then return nil end
    local f = io.open(gameSettingsPath, "r")
    if not f then return nil end
    local text = f:read("*a")
    f:close()
    if not text then return nil end
    local value = text:match("[\r\n]%s*Language%s*=%s*(%d+)")
    if not value then value = text:match("^%s*Language%s*=%s*(%d+)") end
    local index = tonumber(value)
    if index == nil then return nil end
    if index == 0 then return "zh" end
    return "en"
end

local tick = 0
-- A failed helper is retried OFF the game thread with exponential spacing,
-- then left for a manual Apply. Never spawn a process from the render tick.
local AUTO_RETRY_DELAYS = { 5, 20, 60 }
local state = {
    target = stored.limit,
    languageMode = stored.language,
    hotkey = stored.hotkey,
    themeMode = stored.theme,
    glassOpacity = (stored.glassopacity or 72) / 100,
    uiScale = (stored.uiscale or 100) / 100,
    systemTheme = "light",
    detectedLang = detectGameLanguage() or "en",
    detectedKnown = false,
    lang = "en",
    capturing = false,
    hotkeyNotice = nil,
    applying = false,
    helper_ok = false,
    retry_count = 0,
    next_retry_tick = nil,
    last_helper_msg = "",
    statusKey = "starting",
    statusLimit = nil,
    save = { selected = 1, noticeKey = "saveNoticeDefault", noticeTone = "info", noticeArg = nil, confirm = nil },
}

if detectGameLanguage() ~= nil then state.detectedKnown = true end
if AppleUI and AppleUI.DetectSystemTheme then
    state.systemTheme = AppleUI.DetectSystemTheme()
end

local function resolveLanguage()
    if state.languageMode == "zh" or state.languageMode == "en" then
        return state.languageMode
    end
    return state.detectedLang or "en"
end

state.lang = resolveLanguage()

local saveDir = modRoot .. "Saves"
local saveReady = false
if SaveManager then
    local ok, initErr = pcall(SaveManager.Init, saveDir, function(dir)
        local win = dir:gsub("/", "\\")
        os.execute('cmd /c if not exist "' .. win .. '" mkdir "' .. win .. '" >nul 2>nul')
    end)
    if ok then
        saveReady = true
        log("save manager ready dir=" .. tostring(SaveManager.GetDir()))
        local okList, list = pcall(SaveManager.List)
        if okList and type(list) == "table" then
            for _, info in ipairs(list) do
                if info.valid then state.save.selected = info.id; break end
            end
        end
    else
        log("save manager init failed: " .. tostring(initErr))
    end
else
    log("SaveManager failed to load: " .. tostring(saveErr))
end

-- ---------------------------------------------------------------------------
-- Localized UI copy. The panel is rebuilt on language changes, so every visible
-- word comes from this table. No hard-coded ModMenu English chrome is shown.
-- ---------------------------------------------------------------------------
local LOCALES = {
    zh = {
        title = "多人模组",
        subtitle = "最多 20 人 · 支持中途加入",
        closeLabel = "关闭",
        sectionTitle = "房间人数",
        intro = "原版上限为 6 人，可在此调整至最多 20 人。",
        playerLimitLabel = "人数上限",
        applyLabel = "应用设置",
        resetLabel = "恢复 20 人",
        quickReduce = "减少",
        quickIncrease = "增加",
        quickReset = "重置",
        quickLanguage = "语言",
        statusStarting = "正在应用设置…",
        statusApplying = "正在应用设置，请稍候…",
        statusReady = "设置已生效：%d 人。",
        statusInvalid = "请输入 6 到 20 之间的整数。",
        statusFail = "应用失败。请查看日志，或重新安装模组后再试。",
        liveNone = "当前还没有创建房间。",
        liveFmt = "当前房间容量：%s 人。",
        hintCapacity = "应用后，当前房间的容量会立即更新。若房间已经创建，请先离开并重新创建一次，让房间列表显示新的容量。",
        settingsHeading = "界面与快捷键",
        themeLabel = "外观主题",
        themeAutoShort = "自动",
        themeLightLabel = "浅色",
        themeDarkLabel = "深色",
        themeAutoLight = "自动 · 浅色",
        themeAutoDark = "自动 · 深色",
        languageLabel = "界面语言",
        langAutoLabel = "自动",
        langZhLabel = "简体中文",
        langEnLabel = "英文",
        langNameZh = "简体中文",
        langNameEn = "英文",
        langStatusAutoFmt = "当前：自动（跟随游戏：%s）",
        langStatusManualFmt = "当前：%s（手动）",
        hotkeyStatusFmt = "当前快捷键：%s",
        hotkeyPrompt = "请按下新的快捷键…（按 Esc 取消）",
        hotkeyChangedFmt = "快捷键已更新为 %s，设置已保存。",
        hotkeyCancelledFmt = "已取消修改，快捷键仍为 %s。",
        hotkeyUnsupportedFmt = "不支持这个按键，快捷键仍为 %s。请按 F1–F12、字母、数字或空格键。",
        hotkeyButton = "修改快捷键",
        hotkeyCancelButton = "取消修改",
        hotkeyLabel = "快捷键",
        glassLabel = "玻璃透明度",
        uiSizeLabel = "界面大小",
        hotkeyListening = "请按键…",
        hotkeySpace = "空格",
        hintSaved = "拖动顶部可移动 · 设置会自动保存并生效。",
        hintHotkey = "点击“修改快捷键”后直接按下新按键，新快捷键立即生效。",
        tabMultiplayer = "联机",
        tabSaves = "存档",
        tabAppearance = "外观",
        quickHeading = "快捷调整",
        savesHeading = "进度存档",
        savesSub = "随时把当前进度存入存档槽；读取会回到存档当天的机场，并先备份当前进度。",
        saveNoticeDefault = "选择存档后，可新建、读取、覆盖或删除。",
        saveNoticeNoGame = "当前没有可用的游戏进度；进入休息室、机场或航班后即可存档或读档。",
        saveNoticeAirportFail = "读取已取消：无法切换到机场状态，当前进度没有改变。请查看模组日志。",
        saveNoticeStartFail = "存档数值已写入，但重新进入当天机场时失败。请查看模组日志后再试。",
        saveNoticeNoSave = "存档模块尚未加载，请检查安装日志。",
        saveNoticeSelected = "已选择存档 %d。",
        saveNoticeSaved = "已新建存档 %d。",
        saveNoticeOverwritten = "已覆盖存档 %d，旧版本已备份为 .bak。",
        saveNoticeLoaded = "已读取存档 %d：回到存档当天的机场，并以保存的进度重新开始当天。",
        saveNoticeDeleted = "已删除存档 %d，备份仍保留为 .bak。",
        saveNoticeConfirmLoad = "再次点击“确认读取”将回到存档 %d 当天的机场，并用它替换当前关键进度。",
        saveNoticeConfirmOverwrite = "再次点击“确认覆盖”将覆盖存档 %d（旧版本会备份）。",
        saveNoticeConfirmDelete = "再次点击“确认删除”将删除存档 %d。",
        saveNoticeCancelled = "已取消。",
        saveNoticeEmpty = "该存档槽为空。",
        saveNoticeInvalid = "该存档损坏或版本不兼容，无法读取。",
        saveNoticeFull = "6 个存档槽已满，请先覆盖或删除一个旧存档。",
        saveNoticeNoSnapshot = "无法读取当前进度，请稍后再试。",
        saveNoticeApplyFail = "读取失败：写入校验不一致，已回滚到原进度并尽量返回机场。请查看模组日志。",
        saveNoticeGuardFail = "无法备份当前进度，已取消读取。",
        saveNoticeWriteFail = "写入存档失败，请检查模组日志。",
        saveSlotLabel = "存档 %d",
        saveNewLabel = "新建存档",
        saveLoadLabel = "读取",
        saveLoadConfirm = "确认读取",
        saveOverwriteLabel = "覆盖",
        saveOverwriteConfirm = "确认覆盖",
        saveDeleteLabel = "删除",
        saveDeleteConfirm = "确认删除",
        saveSlotTitleFmt = "%s · 第 %d 天",
        saveSlotLineFmt = "$%s · 剩余航班 %d",
        saveSlotMetaFmt = "升级 %d · 救援 %d · $%s / $%s",
        saveSlotEmptyTitle = "%s · 空存档",
        saveSlotEmptyLine = "点击“新建存档”把当前进度保存在这里。",
        saveSlotCorruptTitle = "%s · 已损坏",
        saveSlotCorruptLine = "无法读取；可覆盖为新存档或删除。",
        saveTimeFmt = "保存于 %s",
        savesHint = "随时可保存或读取；仅保存金钱、天数、配额、升级等关键数值，不保存合同列表、机内场景或角色位置。读取会回到存档当天的机场并重新开始当天。",
    },
    en = {
        title = "Multiplayer Mod",
        subtitle = "Up to 20 players · Join in progress",
        closeLabel = "Close",
        sectionTitle = "Room capacity",
        intro = "The vanilla limit is 6. Raise it here to as many as 20 players.",
        playerLimitLabel = "Player limit",
        applyLabel = "Apply settings",
        resetLabel = "Reset to 20",
        quickReduce = "Decrease",
        quickIncrease = "Increase",
        quickReset = "Reset",
        quickLanguage = "Language",
        statusStarting = "Applying settings…",
        statusApplying = "Applying settings, please wait…",
        statusReady = "Active: %d players.",
        statusInvalid = "Enter a whole number from 6 to 20.",
        statusFail = "Could not apply the setting. Check the log or reinstall the mod, then try again.",
        liveNone = "No room has been created yet.",
        liveFmt = "Current room capacity: %s players.",
        hintCapacity = "The current room updates immediately. If a room already exists, leave it and create a new one so the room list shows the new capacity.",
        settingsHeading = "Interface & shortcut",
        themeLabel = "Appearance",
        themeAutoShort = "Auto",
        themeLightLabel = "Light",
        themeDarkLabel = "Dark",
        themeAutoLight = "Auto · Light",
        themeAutoDark = "Auto · Dark",
        languageLabel = "Interface language",
        langAutoLabel = "Auto",
        langZhLabel = "Chinese",
        langEnLabel = "English",
        langNameZh = "Chinese",
        langNameEn = "English",
        langStatusAutoFmt = "Current: Auto (game language: %s)",
        langStatusManualFmt = "Current: %s (manual)",
        hotkeyStatusFmt = "Current shortcut: %s",
        hotkeyPrompt = "Press a new shortcut… (Esc to cancel)",
        hotkeyChangedFmt = "Shortcut updated to %s and saved.",
        hotkeyCancelledFmt = "Change cancelled. The shortcut is still %s.",
        hotkeyUnsupportedFmt = "That key is not supported. Still %s. Use F1–F12, a letter, a digit, or Space.",
        hotkeyButton = "Change shortcut",
        hotkeyCancelButton = "Cancel change",
        hotkeyLabel = "Shortcut",
        glassLabel = "Glass opacity",
        uiSizeLabel = "Interface size",
        hotkeyListening = "Press a key…",
        hotkeySpace = "Space",
        hintSaved = "Drag top to move · Settings save and apply automatically.",
        hintHotkey = "Click “Change shortcut”, then press the new key. It takes effect immediately.",
        tabMultiplayer = "Play",
        tabSaves = "Saves",
        tabAppearance = "Look",
        quickHeading = "Quick controls",
        savesHeading = "Progress saves",
        savesSub = "Save your current run at any time. Loading backs it up first, then returns to the airport on the saved day.",
        saveNoticeDefault = "Select a slot to create, load, overwrite or delete a save.",
        saveNoticeNoGame = "No active run was found. Save and load become available once you are in the lounge, airport or a flight.",
        saveNoticeAirportFail = "Load cancelled: the game could not switch to the airport state, so your current run is unchanged. Check the mod log.",
        saveNoticeStartFail = "The saved numbers were written, but rebuilding the airport for that day failed. Check the mod log and try again.",
        saveNoticeNoSave = "The save module did not load. Check the mod log.",
        saveNoticeSelected = "Slot %d selected.",
        saveNoticeSaved = "Created save in slot %d.",
        saveNoticeOverwritten = "Overwrote slot %d. The previous version was kept as .bak.",
        saveNoticeLoaded = "Loaded save %d: back at the airport on the saved day, starting it with the saved progress.",
        saveNoticeDeleted = "Deleted slot %d. Its .bak backup is kept.",
        saveNoticeConfirmLoad = "Click “Confirm load” again to return to the airport on the saved day and replace your current key progress with slot %d.",
        saveNoticeConfirmOverwrite = "Click “Confirm overwrite” again to overwrite slot %d (old version becomes .bak).",
        saveNoticeConfirmDelete = "Click “Confirm delete” again to delete slot %d.",
        saveNoticeCancelled = "Cancelled.",
        saveNoticeEmpty = "This slot is empty.",
        saveNoticeInvalid = "This save is corrupt or incompatible.",
        saveNoticeFull = "All 6 slots are full. Overwrite or delete a save first.",
        saveNoticeNoSnapshot = "Could not read the current progress. Please try again.",
        saveNoticeApplyFail = "Load failed: verification failed. Your previous values were rolled back and the game tried to return to the airport. Check the mod log.",
        saveNoticeGuardFail = "Could not back up the current progress, so loading was cancelled.",
        saveNoticeWriteFail = "Could not write the save. Check the mod log.",
        saveSlotLabel = "Save %d",
        saveNewLabel = "New save",
        saveLoadLabel = "Load",
        saveLoadConfirm = "Confirm load",
        saveOverwriteLabel = "Overwrite",
        saveOverwriteConfirm = "Confirm overwrite",
        saveDeleteLabel = "Delete",
        saveDeleteConfirm = "Confirm delete",
        saveSlotTitleFmt = "%s · Day %d",
        saveSlotLineFmt = "$%s · %d flights left",
        saveSlotMetaFmt = "Upg %d · Rescue %d · $%s / $%s",
        saveSlotEmptyTitle = "%s · Empty",
        saveSlotEmptyLine = "Use “New save” to store your current run here.",
        saveSlotCorruptTitle = "%s · Damaged",
        saveSlotCorruptLine = "Cannot load. Overwrite it or delete it.",
        saveTimeFmt = "Saved %s",
        savesHint = "Save or load at any time. Only key numbers are stored (money, day, quota, upgrades and the other listed run values) — not the contract list, in-flight scene or character position. Loading returns to the airport on the saved day and restarts that day.",
    },
}

local DIGIT_NAMES = {
    Zero = "0", One = "1", Two = "2", Three = "3", Four = "4",
    Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9",
}

local function hotkeyDisplay(key)
    if key == "SpaceBar" then
        return LOCALES[state.lang].hotkeySpace
    end
    return DIGIT_NAMES[key] or tostring(key)
end

-- ---------------------------------------------------------------------------
-- Saving, helper execution, and capacity state
-- ---------------------------------------------------------------------------
local function saveConfig()
    local f, err = io.open(configPath, "w")
    if not f then
        log("config write failed: " .. tostring(err))
        return false
    end
    -- Keep comments ASCII so the file is readable in any Windows editor.
    -- Use "\n" only: Lua's Windows text mode already expands it to CRLF.
    f:write("# Multiplayer Mod (TJ20Plus) settings\n")
    f:write("# limit: 6-20 | language: auto, zh, en | hotkey: F1-F12, A-Z, 0-9, SpaceBar\n")
    f:write("# theme: auto (follow Windows), light or dark\n")
    f:write("# glassopacity: 35-95 (glass panel opacity percent)\n")
    f:write("# uiscale: 20-300 (panel and font scale percent; 100 = default size)\n")
    f:write("limit=" .. tostring(state.target) .. "\n")
    f:write("language=" .. tostring(state.languageMode) .. "\n")
    f:write("hotkey=" .. tostring(state.hotkey) .. "\n")
    f:write("theme=" .. tostring(state.themeMode) .. "\n")
    f:write("glassopacity=" .. tostring(math.floor(state.glassOpacity * 100 + 0.5)) .. "\n")
    f:write("uiscale=" .. tostring(math.floor(state.uiScale * 100 + 0.5)) .. "\n")
    f:close()
    return true
end

local function lastHelperLogLine()
    local f = io.open(helperLogPath, "r")
    if not f then return "" end
    local last = ""
    for line in f:lines() do last = line end
    f:close()
    return last
end

-- FindGame only returns OK when BOTH code signatures were validated and read back.
local function helperCommand(args)
    local inner = '"' .. helperPath .. '" ' .. args
    return 'cmd /c "' .. inner .. '"'
end

local function setAppliedHelperResult(ok)
    state.helper_ok = ok
    state.last_helper_msg = lastHelperLogLine()
end

local function runHelperApply(limit)
    local cmd = helperCommand("apply " .. tostring(limit))
    log("helper: " .. cmd)
    local a, b, c = os.execute(cmd)
    local code = c
    if code == nil then
        if type(a) == "number" then code = a elseif a == true then code = 0 else code = -1 end
    elseif a == true then
        code = 0
    end
    local ok = (a == true) or (a == 0)
    if not ok and type(code) == "number" then ok = (code == 0) end
    log("helper result: a=" .. tostring(a) .. " b=" .. tostring(b) .. " c=" .. tostring(c) .. " ok=" .. tostring(ok))
    setAppliedHelperResult(ok)
    return ok
end

-- Native save-load bridge. The helper verifies three additional game-code
-- signatures before calling the airport routines from its own short thread.
-- It returns only an exit code; details are written to TJ20Helper.log.
local function runHelperNative(action, gm, gs)
    local okGm, gmAddr = pcall(function() return gm:GetAddress() end)
    local okGs, gsAddr = pcall(function() return gs:GetAddress() end)
    if not (okGm and okGs and type(gmAddr) == "number" and type(gsAddr) == "number") then
        log("helper native " .. tostring(action) .. " address unavailable")
        return false, "address"
    end
    local cmd = helperCommand(string.format("%s 0x%X 0x%X", action, gmAddr, gsAddr))
    log("helper native: " .. cmd)
    local a, b, c = os.execute(cmd)
    local code = c
    if code == nil then
        if type(a) == "number" then code = a elseif a == true then code = 0 end
    end
    local ok = (a == true) or (a == 0)
    if not ok and type(code) == "number" then ok = (code == 0) end
    state.last_helper_msg = lastHelperLogLine()
    log("helper native " .. tostring(action) .. " result: a=" .. tostring(a) .. " b=" .. tostring(b) ..
        " c=" .. tostring(c) .. " ok=" .. tostring(ok) .. " tail=" .. tostring(state.last_helper_msg))
    return ok, code
end

local function syncExistingSessions(limit)
    local updated = 0
    local okList, list = pcall(FindAllOf, "GameSession")
    if okList and list then
        for _, obj in ipairs(list) do
            local okGet, current = pcall(function() return obj:GetPropertyValue("MaxPlayers") end)
            if okGet and type(current) == "number" then
                if current ~= limit then
                    local okSet = pcall(function() obj:SetPropertyValue("MaxPlayers", limit) end)
                    if okSet then updated = updated + 1 end
                else
                    updated = updated + 1
                end
            end
        end
    end
    return updated
end

local function currentSessionLimits()
    local parts = {}
    local okList, list = pcall(FindAllOf, "GameSession")
    if okList and list then
        for _, obj in ipairs(list) do
            local okGet, current = pcall(function() return obj:GetPropertyValue("MaxPlayers") end)
            if okGet and type(current) == "number" then
                parts[#parts + 1] = tostring(math.floor(current + 0.5))
            end
        end
    end
    return parts
end

local function describeApplied(limit)
    local sessionCount = syncExistingSessions(limit)
    state.statusKey = "ready"
    state.statusLimit = limit
    return sessionCount
end

-- Bounded, off-thread recovery for a transient startup failure (for example a
-- helper file still being read while the game is loading). An unsupported
-- build is permanent, so do not keep probing it every few seconds.
local function scheduleHelperRetry()
    local nextAttempt = state.retry_count + 1
    local delay = AUTO_RETRY_DELAYS[nextAttempt]
    if not delay then
        state.next_retry_tick = nil
        log("helper auto-retry exhausted; use Apply after updating the mod")
        return false
    end
    state.retry_count = nextAttempt
    state.next_retry_tick = tick + delay
    log("helper auto-retry scheduled attempt=" .. tostring(nextAttempt) ..
        " delay=" .. tostring(delay) .. "s")
    return true
end

local function applyLimit(rawLimit, fromUser)
    local limit = clampLimit(rawLimit)
    if not limit then
        state.statusKey = "invalid"
        state.statusLimit = nil
        return false
    end
    state.target = limit
    if fromUser then saveConfig() end
    state.applying = true
    local ok = runHelperApply(limit)
    state.applying = false
    if ok then
        saveConfig()
        describeApplied(limit)
        log("applied limit=" .. tostring(limit))
        return true
    else
        -- Partial fallback for an already-existing GameSession actor. The
        -- advertised Steam capacity is not trusted until the helper succeeds.
        local n = syncExistingSessions(limit)
        state.statusKey = "fail"
        state.statusLimit = limit
        log("helper failed for limit=" .. tostring(limit) .. " tail=" .. tostring(state.last_helper_msg) .. " synced=" .. tostring(n))
        scheduleHelperRetry()
        return false
    end
end

-- ---------------------------------------------------------------------------
-- Dynamic UI text (current language)
-- ---------------------------------------------------------------------------
local uiReady = false
local cancelCapture -- forward declaration

local function statusText(S)
    if state.statusKey == "ready" then
        return string.format(S.statusReady, state.statusLimit or state.target)
    elseif state.statusKey == "applying" then
        return S.statusApplying
    elseif state.statusKey == "invalid" then
        return S.statusInvalid
    elseif state.statusKey == "fail" then
        return S.statusFail
    end
    return S.statusStarting
end

local function statusTone()
    if state.statusKey == "ready" and state.helper_ok then return "success" end
    if state.statusKey == "invalid" or state.statusKey == "fail" then return "danger" end
    return "accent"
end

local function liveText(S)
    local parts = currentSessionLimits()
    if #parts == 0 then return S.liveNone end
    return string.format(S.liveFmt, table.concat(parts, " / "))
end

local function themeValueText(S)
    if state.themeMode == "light" then return S.themeLightLabel end
    if state.themeMode == "dark" then return S.themeDarkLabel end
    if state.systemTheme == "dark" then return S.themeAutoDark end
    return S.themeAutoLight
end

local function languageValueText(S)
    local name = state.lang == "zh" and S.langZhLabel or S.langEnLabel
    if state.languageMode == "auto" then
        return S.langAutoLabel .. " · " .. name
    end
    return name
end

-- The line below the menu rows shows the hotkey hint, or the most recent
-- capture result.  The row itself always shows the current key.
local function hotkeyHintText(S)
    local key = hotkeyDisplay(state.hotkey)
    if state.capturing then return S.hotkeyPrompt end
    local notice = state.hotkeyNotice
    if notice then
        if notice.kind == "changed" then return string.format(S.hotkeyChangedFmt, key) end
        if notice.kind == "cancelled" then return string.format(S.hotkeyCancelledFmt, key) end
        if notice.kind == "unsupported" then return string.format(S.hotkeyUnsupportedFmt, key) end
    end
    return S.hintHotkey
end


-- ---------------------------------------------------------------------------
-- Progress saves: capture/apply the scalar run progress of TJGameState.
-- The whitelist deliberately excludes arrays, world actors and player position.
-- Saving works in every gameplay phase. Loading writes the saved numbers at the
-- airport (after the game's own return-to-lobby routine), then rebuilds that
-- day's airport boarding state. Every mutation is verified and rolled back if
-- verification fails.
-- ---------------------------------------------------------------------------
local SAVE_FIELDS = {
    { key = "money", prop = "Money" },
    { key = "upgrades", prop = "Upgrades" },
    { key = "rescue_lines", prop = "RescueLines" },
    { key = "quota", prop = "Quota" },
    { key = "quota_earned", prop = "QuotaEarned" },
    { key = "flights_left", prop = "FlightsLeft" },
    { key = "cycle", prop = "Cycle" },
    { key = "day", prop = "Day" },
    { key = "here_biome", prop = "HereBiome" },
    { key = "here_sky", prop = "HereSky" },
    { key = "day_sky", prop = "DaySky" },
    { key = "selected_contract", prop = "SelectedContract" },
    { key = "fired", prop = "bFired", boolean = true },
}

local function displayInt(n)
    n = math.floor(tonumber(n) or 0)
    local negative = n < 0
    n = math.abs(n)
    local s = tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    if negative then return "-" .. s end
    return s
end

local function normalizeSaveValue(v, field)
    if field.boolean then
        if type(v) == "boolean" then return v and 1 or 0 end
        if type(v) == "number" and v == v then return (v ~= 0) and 1 or 0 end
        return nil
    end
    if type(v) ~= "number" or v ~= v then return nil end
    return math.floor(v + 0.5)
end

local function getSaveGame()
    if not SaveManager then return nil, "no_save" end
    local ok, gs = pcall(FindFirstOf, "TJGameState")
    if not ok or not gs then return nil, "not_in_game" end
    local okAddr, addr = pcall(function() return gs:GetAddress() end)
    if not okAddr or type(addr) ~= "number" or addr == 0 then return nil, "not_in_game" end
    return gs, "ok"
end

local function captureRunSnapshot()
    if not SaveManager then return nil, "no_save" end
    local gs, reason = getSaveGame()
    if not gs then return nil, reason end
    local snapshot = {}
    for _, field in ipairs(SAVE_FIELDS) do
        local ok, value = pcall(function() return gs:GetPropertyValue(field.prop) end)
        local normalized = ok and normalizeSaveValue(value, field) or nil
        if normalized == nil then return nil, "capture_fail" end
        snapshot[field.key] = normalized
    end
    return snapshot, "ok"
end

local function rollbackSaveFields(gs, changed)
    for i = #changed, 1, -1 do
        local item = changed[i]
        local ok, err = pcall(function() gs:SetPropertyValue(item.field.prop, item.value) end)
        if not ok then log("save load rollback failed for " .. tostring(item.field.prop) .. ": " .. tostring(err)) end
    end
end

local function applyRunSnapshot(gs, snapshot)
    local original, changed = {}, {}
    for _, field in ipairs(SAVE_FIELDS) do
        local ok, value = pcall(function() return gs:GetPropertyValue(field.prop) end)
        local current = ok and normalizeSaveValue(value, field) or nil
        if current == nil then
            rollbackSaveFields(gs, changed)
            return false, "read " .. field.prop
        end
        original[field.key] = value
        local target = normalizeSaveValue(snapshot[field.key], field)
        if target == nil then
            rollbackSaveFields(gs, changed)
            return false, "snapshot missing " .. field.prop
        end
        if current ~= target then
            local desired
            if field.boolean then desired = (target ~= 0) else desired = target end
            local wok, werr = pcall(function() gs:SetPropertyValue(field.prop, desired) end)
            if not wok then
                rollbackSaveFields(gs, changed)
                return false, "write " .. field.prop .. ": " .. tostring(werr)
            end
            changed[#changed + 1] = { field = field, value = value }
        end
    end
    local bad = {}
    for _, field in ipairs(SAVE_FIELDS) do
        local ok, value = pcall(function() return gs:GetPropertyValue(field.prop) end)
        local current = ok and normalizeSaveValue(value, field) or nil
        local target = normalizeSaveValue(snapshot[field.key], field)
        if current == nil or target == nil or current ~= target then bad[#bad + 1] = field.prop end
    end
    if #bad > 0 then
        rollbackSaveFields(gs, changed)
        return false, "verify " .. table.concat(bad, ",")
    end
    return true
end

local function verifyRunSnapshot(gs, snapshot)
    local bad = {}
    for _, field in ipairs(SAVE_FIELDS) do
        local ok, value = pcall(function() return gs:GetPropertyValue(field.prop) end)
        local current = ok and normalizeSaveValue(value, field) or nil
        local target = normalizeSaveValue(snapshot[field.key], field)
        if current == nil or target == nil or current ~= target then bad[#bad + 1] = field.prop end
    end
    return #bad == 0, table.concat(bad, ",")
end

-- ReturnToLobby leaves the old staging timer value in place. The game normally
-- clears it when moving to the next day; after loading we must clear it before
-- calling the BeginBoarding entry so the saved day starts in the airport.
local function clearAirportPhaseState(gs)
    local ok = true
    local wanted = { { "bStaging", false }, { "StartAt", 0 }, { "TurnAt", 0 } }
    for _, item in ipairs(wanted) do
        local setOk, setErr = pcall(function() gs:SetPropertyValue(item[1], item[2]) end)
        if not setOk then
            ok = false
            log("airport reset: could not clear " .. item[1] .. ": " .. tostring(setErr))
        end
    end
    for _, item in ipairs(wanted) do
        local getOk, value = pcall(function() return gs:GetPropertyValue(item[1]) end)
        local expected = item[2]
        local matches = getOk and ((type(expected) == "boolean" and value == expected)
            or (type(expected) == "number" and type(value) == "number" and value == 0))
        if not matches then
            ok = false
            log("airport reset: readback mismatch " .. item[1] .. "=" .. tostring(value))
        end
    end
    if ok then log("airport reset: bStaging=false, StartAt=0, TurnAt=0") end
    return ok
end

local function findSaveInfo(id)
    if not SaveManager then return nil end
    local ok, list = pcall(SaveManager.List)
    if not ok or type(list) ~= "table" then return nil end
    for _, info in ipairs(list) do
        if info.id == id then return info end
    end
    return nil
end

local function setSaveNotice(key, tone, arg)
    state.save.noticeKey = key
    state.save.noticeTone = tone or "info"
    state.save.noticeArg = arg
end

local function resetSaveConfirm()
    state.save.confirm = nil
    if state.save.noticeKey == "saveNoticeConfirmLoad" or state.save.noticeKey == "saveNoticeConfirmOverwrite"
        or state.save.noticeKey == "saveNoticeConfirmDelete" then
        state.save.noticeKey = "saveNoticeDefault"
        state.save.noticeTone = "info"
        state.save.noticeArg = nil
    end
end

local function saveUnavailableNotice(S, reason)
    if reason == "no_save" then return S.saveNoticeNoSave, "warning" end
    return S.saveNoticeNoGame, "info"
end

local function buildSaveView(S)
    local byId = {}
    if SaveManager then
        local ok, list = pcall(SaveManager.List)
        if ok and type(list) == "table" then
            for _, info in ipairs(list) do byId[info.id] = info end
        end
    end
    local selected = math.floor(tonumber(state.save.selected) or 1)
    if selected < 1 or selected > SAVE_SLOT_COUNT then selected = 1 end
    state.save.selected = selected
    local selectedInfo = byId[selected]
    local _, reason = getSaveGame()
    local canEdit = (reason == "ok")
    local freeSlot = SaveManager and SaveManager.NextFreeSlot() or nil
    local enabled = {
        new = (canEdit and freeSlot ~= nil),
        load = (canEdit and selectedInfo ~= nil and selectedInfo.valid == true),
        overwrite = (canEdit and selectedInfo ~= nil),
        delete = (selectedInfo ~= nil),
    }
    local labels = { new = S.saveNewLabel, load = S.saveLoadLabel, overwrite = S.saveOverwriteLabel, delete = S.saveDeleteLabel }
    local confirm = state.save.confirm
    if confirm and confirm.slot == selected then
        if confirm.action == "load" then labels.load = S.saveLoadConfirm end
        if confirm.action == "overwrite" then labels.overwrite = S.saveOverwriteConfirm end
        if confirm.action == "delete" then labels.delete = S.saveDeleteConfirm end
    end

    local notice, tone
    if state.save.noticeKey == "saveNoticeDefault" then
        if reason == "no_save" then notice, tone = S.saveNoticeNoSave, "warning"
        elseif reason ~= "ok" then notice, tone = S.saveNoticeNoGame, "info"
        elseif freeSlot == nil then notice, tone = S.saveNoticeFull, "warning"
        else notice, tone = S.saveNoticeDefault, "info" end
    else
        local template = S[state.save.noticeKey] or S.saveNoticeDefault
        if state.save.noticeArg ~= nil then
            local okFmt, text = pcall(string.format, template, state.save.noticeArg)
            notice = okFmt and text or template
        else
            notice = template
        end
        tone = state.save.noticeTone or "info"
    end

    local slots = {}
    for id = 1, SAVE_SLOT_COUNT do
        local info = byId[id]
        local slotName = string.format(S.saveSlotLabel, id)
        if not info then
            slots[id] = {
                title = string.format(S.saveSlotEmptyTitle, slotName),
                line = S.saveSlotEmptyLine, meta = "", time = "",
            }
        elseif not info.valid then
            slots[id] = {
                title = string.format(S.saveSlotCorruptTitle, slotName),
                line = S.saveSlotCorruptLine, meta = "", time = "",
            }
        else
            local snap = info.snapshot
            slots[id] = {
                title = string.format(S.saveSlotTitleFmt, slotName, math.floor(tonumber(snap.day) or 0)),
                line = string.format(S.saveSlotLineFmt, displayInt(snap.money), math.floor(tonumber(snap.flights_left) or 0)),
                meta = string.format(S.saveSlotMetaFmt, math.floor(tonumber(snap.upgrades) or 0),
                    math.floor(tonumber(snap.rescue_lines) or 0), displayInt(snap.quota_earned), displayInt(snap.quota)),
                time = string.format(S.saveTimeFmt, os.date("%Y-%m-%d %H:%M", math.floor(tonumber(info.updated) or 0))),
            }
        end
    end
    return { slots = slots, enabled = enabled, labels = labels, notice = notice, tone = tone }
end

local function updateUiTexts()
    if not (uiReady and AppleUI) then return end
    local S = LOCALES[state.lang]
    local ok, err = pcall(function()
        local sv = buildSaveView(S)
        AppleUI.Refresh({
            lang = state.lang,
            themeMode = state.themeMode,
            systemTheme = state.systemTheme,
            target = state.target,
            applying = state.applying,
            capturing = state.capturing,
            statusText = statusText(S),
            statusTone = statusTone(),
            liveText = liveText(S),
            title = S.title,
            subtitle = S.subtitle,
            quickReduce = S.quickReduce,
            quickIncrease = S.quickIncrease,
            quickReset = S.quickReset,
            quickLanguage = S.quickLanguage,
            capacityHeading = S.sectionTitle,
            limitLabel = S.playerLimitLabel,
            applyLabel = S.applyLabel,
            resetLabel = S.resetLabel,
            capacityHint = S.hintCapacity,
            settingsHeading = S.settingsHeading,
            themeLabel = S.themeLabel,
            themeValue = themeValueText(S),
            languageLabel = S.languageLabel,
            languageValue = languageValueText(S),
            hotkeyLabel = S.hotkeyLabel,
            hotkeyValue = state.capturing and S.hotkeyListening or hotkeyDisplay(state.hotkey),
            glassLabel = S.glassLabel,
            glassOpacity = state.glassOpacity,
            glassValue = (math.floor(state.glassOpacity * 100 + 0.5)) .. "%",
            uiSizeLabel = S.uiSizeLabel,
            uiScale = state.uiScale,
            uiSizeValue = tostring(math.floor(state.uiScale * 100 + 0.5)) .. "%",
            hotkeyHint = hotkeyHintText(S),
            footer = S.hintSaved,
            versionText = "TJ20Plus · v" .. MOD_VERSION,
            tabMultiplayer = S.tabMultiplayer,
            tabSaves = S.tabSaves,
            tabAppearance = S.tabAppearance,
            quickHeading = S.quickHeading,
            savesHeading = S.savesHeading,
            savesSub = S.savesSub,
            savesHint = S.savesHint,
            saveNotice = sv.notice,
            saveNoticeTone = sv.tone,
            saveSelected = state.save.selected,
            saveEnabled = sv.enabled,
            saveLabels = sv.labels,
            saveSlots = sv.slots,
        })
    end)
    if not ok then log("UI refresh failed: " .. tostring(err)) end
end

-- Button path: keep the game responsive while the external helper runs. The
-- helper itself is tiny, but launching a child process from the game thread
-- can block rendering on some Windows systems. LoopAsync runs os.execute off
-- the render thread and stops when its callback returns true (one-shot worker).
local function applyLimitFromUi(rawLimit)
    if state.applying then return false end
    local limit = clampLimit(rawLimit)
    if not limit then
        state.statusKey = "invalid"
        state.statusLimit = nil
        updateUiTexts()
        return false
    end
    state.target = limit
    saveConfig()
    state.next_retry_tick = nil
    state.retry_count = 0
    state.applying = true
    state.statusKey = "applying"
    state.statusLimit = limit
    updateUiTexts()
    log("UI requested limit=" .. tostring(limit))
    LoopAsync(1, function()
        local callOk, callErr = pcall(function()
            local ok = runHelperApply(limit)
            if ok then
                saveConfig()
                state.next_retry_tick = nil
                state.retry_count = 0
                describeApplied(limit)
                log("applied limit=" .. tostring(limit))
            else
                local n = syncExistingSessions(limit)
                state.statusKey = "fail"
                state.statusLimit = limit
                log("helper failed for limit=" .. tostring(limit) .. " tail=" .. tostring(state.last_helper_msg) .. " synced=" .. tostring(n))
                scheduleHelperRetry()
            end
        end)
        if not callOk then
            state.statusKey = "fail"
            state.statusLimit = limit
            log("UI apply worker error: " .. tostring(callErr))
            scheduleHelperRetry()
        end
        state.applying = false
        return true
    end)
    return true
end

-- ---------------------------------------------------------------------------
-- UI callbacks
-- ---------------------------------------------------------------------------
local function beginCapture()
    if not uiReady or not AppleUI then return end
    state.hotkeyNotice = nil
    if AppleUI.BeginKeyCapture() then
        state.capturing = true
        log("hotkey capture started")
    else
        state.capturing = false
        state.hotkeyNotice = { kind = "unsupported" }
        log("hotkey capture could not start")
    end
    updateUiTexts()
end

cancelCapture = function(withNotice)
    if not AppleUI then return end
    if state.capturing then
        AppleUI.EndKeyCapture()
        state.capturing = false
        if withNotice ~= false then state.hotkeyNotice = { kind = "cancelled" } end
        log("hotkey capture cancelled")
        updateUiTexts()
    end
end

local function setLanguageMode(mode)
    if not VALID_LANGUAGE_MODES[mode] then return end
    cancelCapture(false)
    state.hotkeyNotice = nil
    state.languageMode = mode
    local detected = detectGameLanguage()
    if detected ~= nil then
        state.detectedLang = detected
        state.detectedKnown = true
    end
    local newLang = resolveLanguage()
    state.lang = newLang
    saveConfig()
    log("ui language mode=" .. tostring(mode) .. " lang=" .. tostring(state.lang))
    updateUiTexts()
end

local function cycleLanguageMode()
    local order = { "auto", "zh", "en" }
    local nextMode = "auto"
    for i, mode in ipairs(order) do
        if state.languageMode == mode then
            nextMode = order[(i % #order) + 1]
            break
        end
    end
    setLanguageMode(nextMode)
end

local function setThemeMode(mode)
    if not VALID_THEME_MODES[mode] then return end
    state.themeMode = mode
    saveConfig()
    log("ui theme mode=" .. tostring(mode) .. " target=" .. ((mode == "auto") and state.systemTheme or mode))
    updateUiTexts()
end

local function cycleThemeMode()
    local order = { "auto", "light", "dark" }
    local nextMode = "auto"
    for i, mode in ipairs(order) do
        if state.themeMode == mode then
            nextMode = order[(i % #order) + 1]
            break
        end
    end
    setThemeMode(nextMode)
end


-- ---------------------------------------------------------------------------
-- Save page callbacks. New is immediate; Load, Overwrite and Delete require a
-- second click on the same selected slot (button label switches to "Confirm …").
-- Any page change, slot change, Close or F3 resets a pending confirmation.
-- ---------------------------------------------------------------------------
local function onSavePageChanged(pageId)
    if pageId ~= "saves" then resetSaveConfirm() end
end

local function onSaveSelect(slotId)
    slotId = math.floor(tonumber(slotId) or 0)
    if slotId < 1 or slotId > SAVE_SLOT_COUNT then return end
    state.save.selected = slotId
    state.save.confirm = nil
    setSaveNotice("saveNoticeSelected", "info", slotId)
    updateUiTexts()
end

local function onSaveAction(action)
    if not (action == "new" or action == "load" or action == "overwrite" or action == "delete") then return end
    local S = LOCALES[state.lang]
    local selected = state.save.selected
    if not SaveManager then
        state.save.confirm = nil
        setSaveNotice("saveNoticeNoSave", "danger", nil)
        updateUiTexts()
        return
    end

    if action == "delete" then
        local info = findSaveInfo(selected)
        if not info then
            state.save.confirm = nil
            setSaveNotice("saveNoticeEmpty", "warning", nil)
            updateUiTexts()
            return
        end
        local confirm = state.save.confirm
        if not (confirm and confirm.action == "delete" and confirm.slot == selected) then
            state.save.confirm = { action = "delete", slot = selected }
            setSaveNotice("saveNoticeConfirmDelete", "warning", selected)
            updateUiTexts()
            return
        end
        local okDel, errDel = SaveManager.Delete(selected)
        state.save.confirm = nil
        if okDel then
            setSaveNotice("saveNoticeDeleted", "success", selected)
            log("save deleted slot=" .. tostring(selected))
        else
            setSaveNotice("saveNoticeWriteFail", "danger", nil)
            log("save delete failed slot=" .. tostring(selected) .. " err=" .. tostring(errDel))
        end
        updateUiTexts()
        return
    end

    local gs, reason = getSaveGame()
    if not gs then
        state.save.confirm = nil
        local notice, tone = saveUnavailableNotice(S, reason)
        local key = (reason == "no_save") and "saveNoticeNoSave" or "saveNoticeNoGame"
        setSaveNotice(key, tone, nil)
        updateUiTexts()
        return
    end

    if action == "new" then
        state.save.confirm = nil
        local snapshot, captureReason = captureRunSnapshot()
        if not snapshot then
            local key = (captureReason == "no_save") and "saveNoticeNoSave" or "saveNoticeNoSnapshot"
            setSaveNotice(key, "warning", nil)
            log("save create aborted: " .. tostring(captureReason))
            updateUiTexts()
            return
        end
        local id, metaOrErr = SaveManager.Create(snapshot, os.time(), GAME_BUILD, MOD_VERSION)
        if not id then
            local key = (metaOrErr == "all slots are full") and "saveNoticeFull" or "saveNoticeWriteFail"
            setSaveNotice(key, "warning", nil)
            log("save create failed err=" .. tostring(metaOrErr))
        else
            state.save.selected = id
            setSaveNotice("saveNoticeSaved", "success", id)
            log("save created slot=" .. tostring(id) .. " build=" .. GAME_BUILD .. " mod=" .. MOD_VERSION)
        end
        updateUiTexts()
        return
    end

    local info = findSaveInfo(selected)
    if not info then
        state.save.confirm = nil
        setSaveNotice("saveNoticeEmpty", "warning", nil)
        updateUiTexts()
        return
    end
    if action == "load" and not info.valid then
        state.save.confirm = nil
        setSaveNotice("saveNoticeInvalid", "danger", nil)
        updateUiTexts()
        return
    end

    local confirm = state.save.confirm
    if not (confirm and confirm.action == action and confirm.slot == selected) then
        state.save.confirm = { action = action, slot = selected }
        setSaveNotice(action == "load" and "saveNoticeConfirmLoad" or "saveNoticeConfirmOverwrite", "warning", selected)
        updateUiTexts()
        return
    end

    if action == "overwrite" then
        local snapshot, captureReason = captureRunSnapshot()
        if not snapshot then
            state.save.confirm = nil
            local key = (captureReason == "no_save") and "saveNoticeNoSave" or "saveNoticeNoSnapshot"
            setSaveNotice(key, "warning", nil)
            log("save overwrite aborted: " .. tostring(captureReason))
            updateUiTexts()
            return
        end
        local meta, err = SaveManager.Overwrite(selected, snapshot, os.time(), GAME_BUILD, MOD_VERSION, info)
        state.save.confirm = nil
        if meta then
            setSaveNotice("saveNoticeOverwritten", "success", selected)
            log("save overwritten slot=" .. tostring(selected))
        else
            setSaveNotice("saveNoticeWriteFail", "danger", nil)
            log("save overwrite failed slot=" .. tostring(selected) .. " err=" .. tostring(err))
        end
        updateUiTexts()
        return
    end

    -- action == "load": read and validate the target, back up the current run,
    -- ask the game to return to the airport, write the saved numbers, then ask
    -- the game to begin that saved day in the airport. Any write failure is
    -- rolled back by applyRunSnapshot and best-effort recovered to the airport.
    local snapshot, infoOrErr = SaveManager.Get(selected)
    if not snapshot then
        state.save.confirm = nil
        setSaveNotice("saveNoticeInvalid", "danger", nil)
        log("save read failed slot=" .. tostring(selected) .. " err=" .. tostring(infoOrErr))
        updateUiTexts()
        return
    end
    local okGm, gmObj = pcall(FindFirstOf, "TJGameMode")
    if not (okGm and gmObj) then
        state.save.confirm = nil
        setSaveNotice("saveNoticeNoGame", "warning", nil)
        log("save load aborted: TJGameMode is not available")
        updateUiTexts()
        return
    end
    local current, currentReason = captureRunSnapshot()
    if not current then
        state.save.confirm = nil
        setSaveNotice(currentReason == "no_save" and "saveNoticeNoSave" or "saveNoticeNoSnapshot", "warning", nil)
        log("save load aborted before guard: " .. tostring(currentReason))
        updateUiTexts()
        return
    end
    local guardOk, guardErr = SaveManager.WriteGuard(current, os.time(), GAME_BUILD, MOD_VERSION)
    if not guardOk then
        state.save.confirm = nil
        setSaveNotice("saveNoticeGuardFail", "danger", nil)
        log("save load aborted: guard write failed: " .. tostring(guardErr))
        updateUiTexts()
        return
    end
    state.save.confirm = nil
    log("save load begin slot=" .. tostring(selected) .. " guard=before-load.tjsave mod=" .. MOD_VERSION)
    local okLeave, leaveCode = runHelperNative("leaveflight", gmObj, gs)
    if not okLeave then
        setSaveNotice("saveNoticeAirportFail", "danger", nil)
        log("save load cancelled: leaveflight helper failed code=" .. tostring(leaveCode) .. " current run unchanged")
        updateUiTexts()
        return
    end

    -- Find the actors again after the native transition instead of relying on
    -- pre-transition wrappers. The native helper also checks GM+0x308 == GS.
    local okGs2, gs2 = pcall(FindFirstOf, "TJGameState")
    local okGm2, gm2 = pcall(FindFirstOf, "TJGameMode")
    if not (okGs2 and gs2 and okGm2 and gm2) then
        setSaveNotice("saveNoticeStartFail", "danger", nil)
        log("save load failed: game objects unavailable after leaveflight")
        updateUiTexts()
        return
    end
    if not clearAirportPhaseState(gs2) then
        setSaveNotice("saveNoticeStartFail", "danger", nil)
        log("save load failed: could not reset staging timers after leaveflight")
        updateUiTexts()
        return
    end
    local okApply, applyErr = applyRunSnapshot(gs2, snapshot)
    if not okApply then
        -- applyRunSnapshot already rolled back its writes to the pre-load values.
        -- Rebuild the airport with those previous values if possible.
        clearAirportPhaseState(gs2)
        local okRecover, recoverCode = runHelperNative("startday", gm2, gs2)
        setSaveNotice("saveNoticeApplyFail", "danger", nil)
        log("save load apply failed slot=" .. tostring(selected) .. " err=" .. tostring(applyErr) ..
            " recoveryStart=" .. tostring(okRecover) .. " recoveryCode=" .. tostring(recoverCode))
        updateUiTexts()
        return
    end
    clearAirportPhaseState(gs2) -- keep staging clear before BeginBoarding
    local okStart, startCode = runHelperNative("startday", gm2, gs2)
    if not okStart then
        setSaveNotice("saveNoticeStartFail", "danger", nil)
        log("save load startday failed slot=" .. tostring(selected) .. " code=" .. tostring(startCode))
        updateUiTexts()
        return
    end
    local okVerify, badFields = verifyRunSnapshot(gs2, snapshot)
    if not okVerify then
        log("save load post-start mismatch slot=" .. tostring(selected) .. " fields=" .. tostring(badFields) .. "; reapplying snapshot once")
        local okReapply, reErr = applyRunSnapshot(gs2, snapshot)
        local okVerify2, badFields2 = verifyRunSnapshot(gs2, snapshot)
        if not okReapply or not okVerify2 then
            setSaveNotice("saveNoticeStartFail", "danger", nil)
            log("save load post-start reapply failed err=" .. tostring(reErr) .. " fields=" .. tostring(badFields2))
            updateUiTexts()
            return
        end
    end
    setSaveNotice("saveNoticeLoaded", "success", selected)
    log("save loaded slot=" .. tostring(selected) .. " guard=before-load.tjsave phase=airport mod=" .. MOD_VERSION)
    updateUiTexts()
end

local function initUi()
    if not AppleUI then
        log("AppleUI failed to load: " .. tostring(uiErr))
        return
    end
    local ok, err = pcall(function()
        AppleUI.Init({
            hotkey = state.hotkey,
            uiScale = state.uiScale,
            page = "multiplayer",
            log = log,
            onPageChanged = function(pageId)
                onSavePageChanged(pageId)
                log("UI page=" .. tostring(pageId))
                updateUiTexts()
            end,
            onSaveSelect = onSaveSelect,
            onSaveAction = onSaveAction,
            onOpen = function()
                if state.capturing then cancelCapture(false) end
                state.hotkeyNotice = nil
                resetSaveConfirm()
                updateUiTexts()
            end,
            onClose = function()
                if state.capturing then cancelCapture(false) end
                state.hotkeyNotice = nil
                resetSaveConfirm()
            end,
            onApply = function(rawText)
                if applyLimitFromUi(rawText) then
                    log("UI apply requested value=" .. tostring(clampLimit(rawText)))
                end
                updateUiTexts()
            end,
            onReset = function()
                cancelCapture(false)
                state.hotkeyNotice = nil
                AppleUI.SetInputValue(20)
                applyLimitFromUi(20)
                log("UI reset value=20")
                updateUiTexts()
            end,
            onCycleLanguage = function()
                cycleLanguageMode()
            end,
            onCycleTheme = function()
                cycleThemeMode()
            end,
            onHotkeyButton = function()
                if state.capturing then
                    cancelCapture(true)
                else
                    beginCapture()
                end
            end,
            onGlassOpacityChanged = function(v)
                if v == nil then return end
                if v < 0.35 then v = 0.35 elseif v > 0.95 then v = 0.95 end
                state.glassOpacity = v
                saveConfig()
                updateUiTexts()
            end,
            onUiScaleChanged = function(v)
                if v == nil then return end
                if v < 0.2 then v = 0.2 elseif v > 3.0 then v = 3.0 end
                state.uiScale = v
                saveConfig()
                updateUiTexts()
            end,
            onInputChanged = function()
                updateUiTexts()
            end,
        })
    end)
    if not ok then
        log("AppleUI init failed: " .. tostring(err))
        return
    end
    uiReady = true
    updateUiTexts()
    log("UI ready (hotkey=" .. tostring(state.hotkey) .. ", language=" .. tostring(state.lang) ..
        ", theme=" .. tostring(state.themeMode) .. "/" .. tostring(state.systemTheme) .. ")")
end

-- ---------------------------------------------------------------------------
-- Startup
-- ---------------------------------------------------------------------------
local startupOk = applyLimit(state.target, false)
log("startup helper=" .. tostring(startupOk) .. " target=" .. tostring(state.target) ..
    " version=" .. MOD_VERSION .. " languageMode=" .. tostring(state.languageMode) ..
    " detected=" .. tostring(state.detectedLang) .. " hotkey=" .. tostring(state.hotkey))
initUi()

-- Game-thread tick: keep existing GameSession actors and UI status in sync,
-- and follow TJSettings.ini language changes. Helper processes NEVER run on
-- this thread: a slow/failing helper used to freeze rendering for seconds.
LoopInGameThreadWithDelay(1000, function()
    tick = tick + 1
    if state.target then
        local okList, list = pcall(FindAllOf, "GameSession")
        if okList and list and #list > 0 then
            for _, obj in ipairs(list) do
                local okGet, current = pcall(function() return obj:GetPropertyValue("MaxPlayers") end)
                if okGet and type(current) == "number" and current ~= state.target then
                    pcall(function() obj:SetPropertyValue("MaxPlayers", state.target) end)
                end
            end
        end
        -- Retry a few times with growing gaps if the helper was unavailable
        -- at startup. The process is launched in an async worker so the
        -- render thread is never blocked. Once it worked, never poke again.
        if not state.helper_ok and not state.applying and state.next_retry_tick
            and tick >= state.next_retry_tick then
            local retryLimit = state.target
            state.next_retry_tick = nil
            state.applying = true
            state.statusKey = "applying"
            state.statusLimit = retryLimit
            log("helper auto-retry start attempt=" .. tostring(state.retry_count) .. " limit=" .. tostring(retryLimit))
            LoopAsync(1, function()
                local callOk, callErr = pcall(function()
                    local ok = runHelperApply(retryLimit)
                    if ok then
                        saveConfig()
                        state.next_retry_tick = nil
                        state.retry_count = 0
                        describeApplied(retryLimit)
                        log("applied limit=" .. tostring(retryLimit) .. " (auto retry)")
                    else
                        local n = syncExistingSessions(retryLimit)
                        state.statusKey = "fail"
                        state.statusLimit = retryLimit
                        log("helper auto-retry failed limit=" .. tostring(retryLimit) .. " tail=" .. tostring(state.last_helper_msg) .. " synced=" .. tostring(n))
                        scheduleHelperRetry()
                    end
                end)
                if not callOk then
                    state.statusKey = "fail"
                    log("helper auto-retry worker error: " .. tostring(callErr))
                    scheduleHelperRetry()
                end
                state.applying = false
                return true
            end)
        end
    end

    -- Automatic language detection (once per second; cheap flat file).
    local detected = detectGameLanguage()
    if detected ~= nil then
        if detected ~= state.detectedLang or not state.detectedKnown then
            local old = state.detectedLang
            state.detectedLang = detected
            state.detectedKnown = true
            if state.languageMode == "auto" then
                local newLang = resolveLanguage()
                if newLang ~= state.lang then
                    cancelCapture(false)
                    state.lang = newLang
                    log("game language changed (" .. tostring(old) .. " -> " .. tostring(detected) .. "); UI follows " .. state.lang)
                    updateUiTexts()
                end
            end
        end
    end

    if uiReady and AppleUI and AppleUI.IsOpen() then
        updateUiTexts()
    end
end)

-- Hotkey recorder: runs on the game thread and polls only while recording.
LoopInGameThreadWithDelay(40, function()
    if not (uiReady and state.capturing and AppleUI) then return end
    if not AppleUI.IsOpen() then
        cancelCapture(false)
        return
    end
    local captured = AppleUI.PollCapturedKey()
    if captured == nil then return end
    if captured == "Escape" then
        cancelCapture(true)
        return
    end
    local oldKey = state.hotkey
    local accepted = AppleUI.SetKey(captured)
    AppleUI.EndKeyCapture()
    state.capturing = false
    if accepted then
        state.hotkey = captured
        state.hotkeyNotice = { kind = "changed" }
        saveConfig()
        log("hotkey changed from " .. tostring(oldKey) .. " to " .. tostring(captured))
    else
        state.hotkeyNotice = { kind = "unsupported" }
        log("hotkey rejected: " .. tostring(captured))
    end
    updateUiTexts()
end)
