--[[
  TJ20Plus · SaveManager
  Tiny, dependency-free, data-only multi-slot checkpoint store for the demo.
  No executable Lua is ever loaded from disk: files are parsed as numbers and
  checked against strict ranges before the controller writes any game property.

  File layout (one UTF-8 text file per slot, written atomically):
      TJ20PLUS_SAVE_V1
      slot=1
      created=176...
      updated=176...
      build=1.0.0-27472029
      mod=4.0.0
      money=...
      upgrades=...
      ...
]]
local M = {}

M.MAGIC = "TJ20PLUS_SAVE_V1"
M.MAX_SLOTS = 6

-- key -> { integer?, min, max, required?, default? }
M.FIELDS = {
    { key = "money",             int = true, min = 0,        max = 999999999 },
    { key = "upgrades",          int = true, min = 0,        max = 255 },
    { key = "rescue_lines",      int = true, min = 0,        max = 255 },
    { key = "quota",             int = true, min = 0,        max = 999999999 },
    { key = "quota_earned",      int = true, min = 0,        max = 999999999 },
    { key = "flights_left",      int = true, min = 0,        max = 99999 },
    { key = "cycle",             int = true, min = 0,        max = 999999 },
    { key = "day",               int = true, min = 0,        max = 999999 },
    { key = "here_biome",        int = true, min = 0,        max = 255 },
    { key = "here_sky",          int = true, min = 0,        max = 255 },
    { key = "day_sky",           int = true, min = -2147483648, max = 2147483647 },
    { key = "selected_contract", int = true, min = -1,       max = 2147483647 },
    { key = "fired",             int = true, min = 0,        max = 1 },
    { key = "host_served",       int = true, min = 0,        max = 999999999, optional = true },
    { key = "host_fixed",        int = true, min = 0,        max = 999999999, optional = true },
    { key = "host_falls",        int = true, min = 0,        max = 999999999, optional = true },
}

local byKey = {}
for _, f in ipairs(M.FIELDS) do byKey[f.key] = f end

local S = { dir = nil, mkdir = nil }

local function trim(s)
    if type(s) ~= "string" then return "" end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function safeMeta(s, fallback)
    s = tostring(s or "")
    s = s:gsub("[^%w%._%-]", "_")
    if s == "" then s = fallback or "unknown" end
    if #s > 64 then s = s:sub(1, 64) end
    return s
end

local function pathFor(slotId)
    return string.format("%s/slot-%02d.tjsave", S.dir, slotId)
end

local function fileExists(path)
    local f = io.open(path, "rb")
    if f then f:close(); return true end
    return false
end

local function normalize(snapshot)
    if type(snapshot) ~= "table" then return nil, "snapshot is not a table" end
    local out = {}
    for _, f in ipairs(M.FIELDS) do
        local v = snapshot[f.key]
        if v == nil then
            if f.optional then
                out[f.key] = 0
            else
                return nil, "missing field: " .. f.key
            end
        else
            if type(v) ~= "number" or v ~= v then
                return nil, "invalid number: " .. f.key
            end
            if f.int then v = math.floor(v + 0.5) end
            if v < f.min or v > f.max then
                return nil, "out of range: " .. f.key .. "=" .. tostring(v)
            end
            out[f.key] = v
        end
    end
    return out
end

local function encode(slotId, meta, snapshot)
    local rows = {
        M.MAGIC,
        "slot=" .. tostring(slotId),
        "created=" .. tostring(math.floor(meta.created)),
        "updated=" .. tostring(math.floor(meta.updated)),
        "build=" .. safeMeta(meta.build, "unknown"),
        "mod=" .. safeMeta(meta.mod, "unknown"),
    }
    for _, f in ipairs(M.FIELDS) do
        rows[#rows + 1] = f.key .. "=" .. tostring(math.floor(snapshot[f.key] + 0.5))
    end
    return table.concat(rows, "\n") .. "\n"
end

-- Returns metadata (even for a damaged file) and, when valid, a snapshot.
local function decode(text, slotId)
    local info = { id = slotId, exists = true, valid = false, corrupt = false, path = pathFor(slotId) }
    if type(text) ~= "string" then info.error = "unreadable"; info.corrupt = true; return info end
    if #text > 65536 then info.error = "file too large"; info.corrupt = true; return info end
    text = text:gsub("\r\n", "\n"):gsub("\r", "\n")
    local lines = {}
    for line in text:gmatch("[^\n]+") do lines[#lines + 1] = line end
    if lines[1] ~= M.MAGIC then info.error = "bad signature"; info.corrupt = true; return info end
    local raw = {}
    for i = 2, #lines do
        local k, v = lines[i]:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        if k then raw[k] = v end
    end
    if tonumber(raw.slot) ~= slotId then info.error = "slot mismatch"; info.corrupt = true; return info end
    local created, updated = tonumber(raw.created), tonumber(raw.updated)
    if not created or not updated then info.error = "missing timestamp"; info.corrupt = true; return info end
    info.created, info.updated = math.floor(created), math.floor(updated)
    info.build = safeMeta(raw.build, "unknown")
    info.mod = safeMeta(raw.mod, "unknown")
    local snap = {}
    for _, f in ipairs(M.FIELDS) do
        local value = tonumber(raw[f.key])
        if value == nil then
            if f.optional then
                snap[f.key] = 0
            else
                info.error = "missing field: " .. f.key; info.corrupt = true; return info
            end
        else
            if f.int then value = math.floor(value + 0.5) end
            if value ~= value or value < f.min or value > f.max then
                info.error = "out of range: " .. f.key; info.corrupt = true; return info
            end
            -- tostring(number) in this build produces plain decimal integers.
            if tostring(math.floor(value)) ~= trim(raw[f.key]):gsub("%.0+$", "") then
                -- Allow harmless forms such as +12 or leading zeros; only reject
                -- values that clearly were not finite decimals (e.g. "nan/inf").
            end
            snap[f.key] = value
        end
    end
    info.valid = true
    info.snapshot = snap
    return info
end

local function readInfo(slotId)
    local path = pathFor(slotId)
    local f = io.open(path, "rb")
    if not f then return nil end
    local text = f:read("*a")
    f:close()
    return decode(text, slotId)
end

local function writeAtomic(path, text)
    local tmp, bak = path .. ".tmp", path .. ".bak"
    local f, err = io.open(tmp, "wb")
    if not f then return nil, "cannot open temp: " .. tostring(err) end
    local ok, werr = f:write(text)
    f:close()
    if not ok then os.remove(tmp); return nil, "cannot write temp: " .. tostring(werr) end
    -- A fresh slot must not retain an old deleted slot's backup as current.
    if fileExists(path) then
        if fileExists(bak) then os.remove(bak) end
        local rok, rerr = os.rename(path, bak)
        if not rok then os.remove(tmp); return nil, "cannot backup old slot: " .. tostring(rerr) end
    else
        os.remove(bak)
    end
    local nok, nerr = os.rename(tmp, path)
    if not nok then
        if fileExists(bak) and not fileExists(path) then os.rename(bak, path) end
        os.remove(tmp)
        return nil, "cannot commit slot: " .. tostring(nerr)
    end
    return true
end

local function fileText(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local t = f:read("*a"); f:close(); return t
end

function M.Init(dir, mkdir)
    if type(dir) ~= "string" or dir == "" then return false, "save directory not configured" end
    S.dir = dir:gsub("\\", "/"):gsub("/+$", "")
    S.mkdir = mkdir
    if S.mkdir then pcall(S.mkdir, S.dir) end
    return true
end

function M.GetDir() return S.dir end
function M.GetSlotPath(id) return pathFor(id) end
function M.GetBackupPath(id) return pathFor(id) .. ".bak" end
function M.GetGuardPath() return S.dir .. "/before-load.tjsave" end

--- List configured slots 1..MAX_SLOTS in numeric order. Corrupt slots are
--- included with valid=false so the UI can offer overwrite or delete.
function M.List()
    local out = {}
    if not S.dir then return out end
    for id = 1, M.MAX_SLOTS do
        local info = readInfo(id)
        if info then out[#out + 1] = info end
    end
    return out
end

function M.Get(slotId)
    slotId = math.floor(tonumber(slotId) or 0)
    if slotId < 1 or slotId > M.MAX_SLOTS then return nil, "invalid slot" end
    local info = readInfo(slotId)
    if not info then return nil, "empty slot" end
    if not info.valid then return nil, info.error or "corrupt save" end
    return info.snapshot, info
end

function M.NextFreeSlot()
    for id = 1, M.MAX_SLOTS do
        if not fileExists(pathFor(id)) then return id end
    end
    return nil
end

function M.Create(snapshot, now, build, modVersion)
    local fresh, nerr = normalize(snapshot)
    if not fresh then return nil, nerr end
    local id = M.NextFreeSlot()
    if not id then return nil, "all slots are full" end
    now = math.floor(tonumber(now) or os.time())
    local meta = { created = now, updated = now, build = build, mod = modVersion }
    local ok, err = writeAtomic(pathFor(id), encode(id, meta, fresh))
    if not ok then return nil, err end
    return id, meta
end

function M.Overwrite(slotId, snapshot, now, build, modVersion, oldMeta)
    slotId = math.floor(tonumber(slotId) or 0)
    if slotId < 1 or slotId > M.MAX_SLOTS then return nil, "invalid slot" end
    local previous = readInfo(slotId)
    if not previous then return nil, "empty slot" end
    local fresh, nerr = normalize(snapshot)
    if not fresh then return nil, nerr end
    now = math.floor(tonumber(now) or os.time())
    local created = (oldMeta and tonumber(oldMeta.created)) or previous.created or now
    local meta = { created = math.floor(created), updated = now, build = build, mod = modVersion }
    local ok, err = writeAtomic(pathFor(slotId), encode(slotId, meta, fresh))
    if not ok then return nil, err end
    return meta
end

function M.Delete(slotId)
    slotId = math.floor(tonumber(slotId) or 0)
    if slotId < 1 or slotId > M.MAX_SLOTS then return nil, "invalid slot" end
    local path = pathFor(slotId)
    if not fileExists(path) then return nil, "empty slot" end
    local bak = path .. ".bak"
    if fileExists(bak) then os.remove(bak) end
    local ok, err = os.rename(path, bak)
    if not ok then return nil, tostring(err) end
    return true
end

--- Safety copy of the live state written immediately before a load.
function M.WriteGuard(snapshot, now, build, modVersion)
    local fresh, nerr = normalize(snapshot)
    if not fresh then return nil, nerr end
    now = math.floor(tonumber(now) or os.time())
    local text = encode(0, { created = now, updated = now, build = build, mod = modVersion }, fresh)
    local ok, err = writeAtomic(M.GetGuardPath(), text)
    if not ok then return nil, err end
    return true
end

return M
