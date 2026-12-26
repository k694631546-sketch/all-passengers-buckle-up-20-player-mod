--[[
  多人模组 / Multiplayer Mod — TJ20Plus v2.0.0
  Author: HunNingTuu (https://github.com/k694631546-sketch)
  Source: https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod
  All Passengers Buckle Up Demo (Steam build 1.0.0-27472029)

  Feature summary
    * Raise the room limit to 20 (or anything from 6 to 20).
    * Keep the limit saved at startup and while a room exists.
    * Open a game-styled in-game panel with a rebindable hotkey (F3 by default).
    * Follow the game's language automatically, or choose Chinese/English manually.
    * Record the next key press directly in the panel to change the hotkey.

  The bundled helper only changes two immediate constants in this game build's
  in-memory session-limit code after verifying both signatures. It never writes
  the game executable or game files. The panel uses our vendored, locally
  patched ModMenu under Scripts/lib (MIT); see docs/ModMenu-LOCAL-CHANGES.md.
]]

local scriptSource = debug.getinfo(1, "S").source or ""
local scriptDir = scriptSource:match("^@(.*[\\/])") or scriptSource:match("^(.*[\\/])") or ".\\"
local modRoot = scriptDir .. "..\\"
local helperPath = scriptDir .. "bin\\TJ20Helper.exe"
local helperLogPath = scriptDir .. "bin\\TJ20Helper.log"
local configPath = modRoot .. "config.txt"
local ownLogPath = modRoot .. "TJ20Plus.log"

-- Put the vendored ModMenu package first in the lookup path.
package.path = scriptDir .. "lib\\?.lua;" .. scriptDir .. "lib\\?\\init.lua;" .. package.path

local MOD_VERSION = "2.0.0"
local MIN_LIMIT, MAX_LIMIT, DEFAULT_LIMIT = 6, 20, 20
local DEFAULT_HOTKEY = "F3"
local VALID_LANGUAGE_MODES = { auto = true, zh = true, en = true }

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
            end
        end
    end
    return result
end

local stored = readStoredConfig()

-- ModMenu must be required after package.path is set. If it is missing the
-- capacity features still run; only the in-game panel is unavailable.
local ModMenu, modmenuErr
do
    local ok, mod = pcall(require, "ModMenu.ModMenu")
    if ok then ModMenu = mod else modmenuErr = tostring(mod) end
end

if not (ModMenu and ModMenu.IsSupportedHotkey and ModMenu.IsSupportedHotkey(stored.hotkey)) then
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

local state = {
    target = stored.limit,
    languageMode = stored.language,
    hotkey = stored.hotkey,
    detectedLang = detectGameLanguage() or "en",
    detectedKnown = false,
    lang = "en",
    capturing = false,
    hotkeyNotice = nil,
    applying = false,
    helper_ok = false,
    last_helper_msg = "",
    statusKey = "starting",
    statusLimit = nil,
}

if detectGameLanguage() ~= nil then state.detectedKnown = true end

local function resolveLanguage()
    if state.languageMode == "zh" or state.languageMode == "en" then
        return state.languageMode
    end
    return state.detectedLang or "en"
end

state.lang = resolveLanguage()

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
        applyLabel = "应用",
        resetLabel = "恢复 20 人",
        statusStarting = "正在应用设置…",
        statusApplying = "正在应用设置，请稍候…",
        statusReady = "设置已生效：%d 人。",
        statusInvalid = "请输入 6 到 20 之间的整数。",
        statusFail = "应用失败。请查看日志，或重新安装模组后再试。",
        liveNone = "当前还没有创建房间。",
        liveFmt = "当前房间容量：%s 人。",
        hintCapacity = "应用后，当前房间的容量会立即更新。若房间已经创建，请先离开并重新创建一次，让房间列表显示新的容量。",
        settingsHeading = "界面与快捷键",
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
        hotkeySpace = "空格",
        hintSaved = "设置会自动保存，并在每次启动时自动生效。",
        hintHotkey = "点击“修改快捷键”后直接按下新按键，新快捷键立即生效。",
    },
    en = {
        title = "Multiplayer Mod",
        subtitle = "Up to 20 players · Join in progress",
        closeLabel = "Close",
        sectionTitle = "Room capacity",
        intro = "The vanilla limit is 6. Raise it here to as many as 20 players.",
        playerLimitLabel = "Player limit",
        applyLabel = "Apply",
        resetLabel = "Reset to 20",
        statusStarting = "Applying settings…",
        statusApplying = "Applying settings, please wait…",
        statusReady = "Active: %d players.",
        statusInvalid = "Enter a whole number from 6 to 20.",
        statusFail = "Could not apply the setting. Check the log or reinstall the mod, then try again.",
        liveNone = "No room has been created yet.",
        liveFmt = "Current room capacity: %s players.",
        hintCapacity = "The current room updates immediately. If a room already exists, leave it and create a new one so the room list shows the new capacity.",
        settingsHeading = "Interface & shortcut",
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
        hotkeySpace = "Space",
        hintSaved = "Settings are saved automatically and re-applied at every launch.",
        hintHotkey = "Click “Change shortcut”, then press the new key. It takes effect immediately.",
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
    f:write("limit=" .. tostring(state.target) .. "\n")
    f:write("language=" .. tostring(state.languageMode) .. "\n")
    f:write("hotkey=" .. tostring(state.hotkey) .. "\n")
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
        return false
    end
end

-- ---------------------------------------------------------------------------
-- Dynamic UI text (current language)
-- ---------------------------------------------------------------------------
local uiReady = false
local buildSection   -- forward declaration
local refreshUiForLanguage -- forward declaration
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

local function liveText(S)
    local parts = currentSessionLimits()
    if #parts == 0 then return S.liveNone end
    return string.format(S.liveFmt, table.concat(parts, " / "))
end

local function languageStatusText(S)
    if state.languageMode == "auto" then
        local name = (state.detectedLang == "zh") and S.langNameZh or S.langNameEn
        return string.format(S.langStatusAutoFmt, name)
    end
    local name = (state.languageMode == "zh") and S.langNameZh or S.langNameEn
    return string.format(S.langStatusManualFmt, name)
end

local function hotkeyStatusText(S)
    local key = hotkeyDisplay(state.hotkey)
    if state.capturing then return S.hotkeyPrompt end
    local notice = state.hotkeyNotice
    if notice then
        if notice.kind == "changed" then return string.format(S.hotkeyChangedFmt, key) end
        if notice.kind == "cancelled" then return string.format(S.hotkeyCancelledFmt, key) end
        if notice.kind == "unsupported" then return string.format(S.hotkeyUnsupportedFmt, key) end
    end
    return string.format(S.hotkeyStatusFmt, key)
end

local function updateUiTexts()
    if not uiReady or not ModMenu then return end
    local S = LOCALES[state.lang]
    pcall(function()
        ModMenu.SetLabel("CrewLimit", "status", statusText(S))
        ModMenu.SetLabel("CrewLimit", "live", liveText(S))
        ModMenu.SetLabel("CrewLimit", "langStatus", languageStatusText(S))
        ModMenu.SetLabel("CrewLimit", "hotkeyStatus", hotkeyStatusText(S))
        ModMenu.SetButtonLabel("CrewLimit", "hotkeyButton", state.capturing and S.hotkeyCancelButton or S.hotkeyButton)
        ModMenu.SetButtonActive("CrewLimit", "hotkeyButton", state.capturing)

        ModMenu.SetButtonLabel("CrewLimit", "langAuto", S.langAutoLabel)
        ModMenu.SetButtonLabel("CrewLimit", "langZh", S.langZhLabel)
        ModMenu.SetButtonLabel("CrewLimit", "langEn", S.langEnLabel)
        ModMenu.SetButtonActive("CrewLimit", "langAuto", state.languageMode == "auto")
        ModMenu.SetButtonActive("CrewLimit", "langZh", state.languageMode == "zh")
        ModMenu.SetButtonActive("CrewLimit", "langEn", state.languageMode == "en")
    end)
end

-- Button path: keep the game responsive while the external helper runs. The
-- helper itself is tiny (usually well under a second), but launching a child
-- process from the game thread can block rendering on some Windows systems.
-- LoopAsync runs os.execute off the render thread and stops when its callback
-- returns true (UE4SS contract), so this is a one-shot worker. The game-thread
-- tick then publishes the finished state back to the UI within one second.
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
                describeApplied(limit)
                log("applied limit=" .. tostring(limit))
            else
                local n = syncExistingSessions(limit)
                state.statusKey = "fail"
                state.statusLimit = limit
                log("helper failed for limit=" .. tostring(limit) .. " tail=" .. tostring(state.last_helper_msg) .. " synced=" .. tostring(n))
            end
        end)
        if not callOk then
            state.statusKey = "fail"
            state.statusLimit = limit
            log("UI apply worker error: " .. tostring(callErr))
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
    if not ModMenu or not uiReady then return end
    state.hotkeyNotice = nil
    if ModMenu.BeginKeyCapture() then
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
    if not ModMenu then return end
    if state.capturing then
        ModMenu.EndKeyCapture()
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
    local changed = newLang ~= state.lang
    state.lang = newLang
    saveConfig()
    log("ui language mode=" .. tostring(mode) .. " lang=" .. tostring(state.lang))
    if changed then
        refreshUiForLanguage()
    else
        updateUiTexts()
    end
end

buildSection = function()
    local S = LOCALES[state.lang]
    return {
        id = "CrewLimit",
        title = S.sectionTitle,
        items = {
            { type = "label", label = S.intro, tone = "normal" },
            { type = "label", id = "live", label = liveText(S), tone = "accent" },
            {
                type = "number",
                id = "maxPlayers",
                label = S.playerLimitLabel,
                default = state.target,
                min = MIN_LIMIT,
                max = MAX_LIMIT,
                integer = true,
                fill = false,
                fieldWidth = 112,
                debounceMs = 0,
            },
            {
                type = "row",
                items = {
                    {
                        type = "button",
                        id = "apply",
                        label = S.applyLabel,
                        variant = "primary",
                        onClick = function()
                            cancelCapture(false)
                            local value = ModMenu.Get("CrewLimit", "maxPlayers")
                            if applyLimitFromUi(value) then
                                log("UI applied value=" .. tostring(state.target))
                            end
                            updateUiTexts()
                        end,
                    },
                    {
                        type = "button",
                        id = "reset",
                        label = S.resetLabel,
                        variant = "secondary",
                        onClick = function()
                            cancelCapture(false)
                            pcall(function() ModMenu.Set("CrewLimit", "maxPlayers", 20) end)
                            applyLimitFromUi(20)
                            log("UI reset value=20")
                            updateUiTexts()
                        end,
                    },
                },
            },
            { type = "label", id = "status", label = statusText(S), tone = "status" },
            { type = "label", label = S.hintCapacity, tone = "muted" },
            { type = "separator" },
            { type = "label", label = S.settingsHeading, tone = "heading", fontSize = 19 },
            { type = "label", label = S.languageLabel, tone = "normal", bold = true, fontSize = 16 },
            {
                type = "row",
                items = {
                    {
                        type = "button",
                        id = "langAuto",
                        label = S.langAutoLabel,
                        variant = "secondary",
                        active = (state.languageMode == "auto"),
                        onClick = function() setLanguageMode("auto") end,
                    },
                    {
                        type = "button",
                        id = "langZh",
                        label = S.langZhLabel,
                        variant = "secondary",
                        active = (state.languageMode == "zh"),
                        onClick = function() setLanguageMode("zh") end,
                    },
                    {
                        type = "button",
                        id = "langEn",
                        label = S.langEnLabel,
                        variant = "secondary",
                        active = (state.languageMode == "en"),
                        onClick = function() setLanguageMode("en") end,
                    },
                },
            },
            { type = "label", id = "langStatus", label = languageStatusText(S), tone = "muted" },
            { type = "label", id = "hotkeyStatus", label = hotkeyStatusText(S), tone = "status" },
            {
                type = "row",
                items = {
                    {
                        type = "button",
                        id = "hotkeyButton",
                        label = state.capturing and S.hotkeyCancelButton or S.hotkeyButton,
                        variant = "secondary",
                        active = state.capturing,
                        onClick = function()
                            if state.capturing then
                                cancelCapture(true)
                            elseif ModMenu.IsOpen() then
                                beginCapture()
                            end
                        end,
                    },
                },
            },
            { type = "label", label = S.hintHotkey, tone = "muted" },
            { type = "separator" },
            { type = "label", label = S.hintSaved, tone = "muted" },
        },
    }
end

refreshUiForLanguage = function()
    if not (uiReady and ModMenu) then return end
    local S = LOCALES[state.lang]
    local ok, err = pcall(function()
        ModMenu.SetChrome({ title = S.title, subtitle = S.subtitle, closeLabel = S.closeLabel })
        ModMenu.Register(buildSection())
    end)
    if not ok then log("language UI rebuild failed: " .. tostring(err)) end
    updateUiTexts()
end

local function initUi()
    if not ModMenu then
        log("ModMenu failed to load: " .. tostring(modmenuErr))
        return
    end
    local S = LOCALES[state.lang]
    local ok, err = pcall(function()
        ModMenu.Init({
            title = S.title,
            subtitle = S.subtitle,
            closeLabel = S.closeLabel,
            showHint = false,
            showDock = false,
            instanceId = "TJ20Plus",
            key = Key.F3,
            keyHint = state.hotkey,
            keyName = state.hotkey,
            inputBackend = "engine",  -- game uses native Slate input; poll IsInputKeyDown
            cursorMode = "modmenu",    -- draw our own cursor above the panel
            cursorScale = 1.25,
            dock = "right",
            widthFrac = 0.34,
            topFrac = 0.07,
            theme = "game",
            fontScale = 1.0,
            fontTitle = 28,
            fontHint = 16,
            fontItem = 16,
            fontSection = 22,
            fontDropdown = 15,
            consoleCommand = "tj20plus",
            debug = false,
        })
        ModMenu.OnOpen(function()
            if state.capturing then cancelCapture(false) end
            state.hotkeyNotice = nil
            updateUiTexts()
        end)
        ModMenu.Register(buildSection())
    end)
    if not ok then
        log("ModMenu init/register failed: " .. tostring(err))
        return
    end
    uiReady = true
    updateUiTexts()
    log("UI ready (hotkey=" .. tostring(state.hotkey) .. ", language=" .. tostring(state.lang) .. ")")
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
-- retry the helper if needed, and follow TJSettings.ini language changes.
local tick = 0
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
        -- Retry a few times if the helper was unavailable at startup. Once it
        -- worked, never keep poking Steam input/state.
        if not state.helper_ok and not state.applying and tick % 3 == 0 then
            runHelperApply(state.target)
            if state.helper_ok then describeApplied(state.target) end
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
                    refreshUiForLanguage()
                end
            end
        end
    end

    if uiReady and (tick % 1 == 0) then
        updateUiTexts()
    end
end)

-- Hotkey recorder: runs on the game thread and polls only while recording.
LoopInGameThreadWithDelay(40, function()
    if not (uiReady and state.capturing and ModMenu) then return end
    if not ModMenu.IsOpen() then
        cancelCapture(false)
        return
    end
    local captured = ModMenu.PollCapturedKey()
    if captured == nil then return end
    if captured == "Escape" then
        cancelCapture(true)
        return
    end
    local oldKey = state.hotkey
    local accepted = ModMenu.SetKey(captured)
    ModMenu.EndKeyCapture()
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
