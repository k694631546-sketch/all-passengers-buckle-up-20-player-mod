--[[
  TJ20Plus · AppleUI
  A small, dependency-light UIKit built on Unreal UMG for UE4SS Lua.

  Design language: iOS context menus / Control Center glass.
  Everything is token driven, so Light, Dark and intermediate animation
  frames use the same component code.  No browser, WebView or HTML/CSS is
  involved: this is a native UMG implementation for the game.
]]

local UEHelpers = require("UEHelpers.UEHelpers")
local Umg = require("ModMenu.core.umg")
local Input = require("ModMenu.core.input")
local InputMode = require("ModMenu.core.inputmode")
local Options = require("ModMenu.core.options")

local M = {}
local S = {
    built = false,
    open = false,
    closing = false,
    controls = {},
    byId = {},
    bindings = {},
    texts = {},
    z = 20,
    buttonSerial = 0,
    nameSerial = 0,
    hudScale = 1.0,
    fitScale = 1.0,
    baseScale = 1.0,
    glassOpacity = 0.72,
    glassSlider = nil,
    uiScale = 1.0,
    sizeSlider = nil,
    hasMoved = false,
    customX = 0,
    customY = 0,
    visualLeft = 0,
    visualTop = 0,
    dragging = false,
    page = "multiplayer",
    buildingPage = nil,
    pageCanvases = {},
    pages = { "multiplayer", "saves", "appearance" },
    saveSelected = 1,
    saveEnabled = {},
    saveNoticeTone = "info",
}

---------------------------------------------------------------------------
-- Design tokens
---------------------------------------------------------------------------

local function rgb(hex, alpha)
    hex = hex:gsub("#", "")
    return {
        R = tonumber(hex:sub(1, 2), 16) / 255,
        G = tonumber(hex:sub(3, 4), 16) / 255,
        B = tonumber(hex:sub(5, 6), 16) / 255,
        A = alpha == nil and 1 or alpha,
    }
end

local function rgba(r, g, b, a)
    return { R = r / 255, G = g / 255, B = b / 255, A = a }
end

local WHITE = rgb("#FFFFFF")
local BLACK = { R = 0, G = 0, B = 0, A = 1 }

local THEMES = {
    -- Pearl white / silver glass.
    light = {
        mode = "light",
        glass = rgba(255, 255, 255, 0.72),
        glassStroke = rgba(255, 255, 255, 0.68),
        textPrimary = rgb("#1D1D1F"),
        textSecondary = rgb("#86868B"),
        textTertiary = rgba(134, 134, 139, 0.72),
        divider = rgba(60, 60, 67, 0.15),
        iconBg = rgba(120, 120, 128, 0.12),
        iconHover = rgba(120, 120, 128, 0.20),
        rowHover = rgba(120, 120, 128, 0.11),
        rowFill = rgba(120, 120, 128, 0.0),
        cardFill = rgba(255, 255, 255, 0.38),
        fieldFill = rgba(255, 255, 255, 0.64),
        fieldStroke = rgba(60, 60, 67, 0.16),
        accent = rgb("#007AFF"),
        accentHover = rgb("#0A84FF"),
        accentPressed = rgb("#0066D6"),
        accentText = rgb("#FFFFFF"),
        accentSoft = rgba(0, 122, 255, 0.12),
        buttonSecondary = rgba(120, 120, 128, 0.15),
        buttonSecondaryHover = rgba(120, 120, 128, 0.24),
        buttonSecondaryText = rgb("#1D1D1F"),
        -- Saves-page action states. Disabled controls are deliberately neutral
        -- and quiet; every enabled control has a saturated, distinct material.
        saveDisabledBg = rgba(120, 120, 128, 0.085),
        saveDisabledStroke = rgba(60, 60, 67, 0.10),
        saveDisabledText = rgb("#86868B"),
        saveLoadBg = rgba(0, 122, 255, 0.16),
        saveLoadHover = rgba(0, 122, 255, 0.24),
        saveLoadPressed = rgba(0, 122, 255, 0.31),
        saveLoadStroke = rgba(0, 122, 255, 0.55),
        saveLoadText = rgb("#0051C3"),
        saveOverwriteBg = rgba(120, 120, 128, 0.22),
        saveOverwriteHover = rgba(120, 120, 128, 0.32),
        saveOverwritePressed = rgba(120, 120, 128, 0.16),
        saveOverwriteStroke = rgba(60, 60, 67, 0.28),
        saveOverwriteText = rgb("#1D1D1F"),
        saveDeleteBg = rgba(255, 59, 48, 0.14),
        saveDeleteHover = rgba(255, 59, 48, 0.23),
        saveDeletePressed = rgba(255, 59, 48, 0.31),
        saveDeleteStroke = rgba(255, 59, 48, 0.46),
        saveDeleteText = rgb("#D70015"),
        successDot = rgb("#34C759"),
        successText = rgb("#248A3D"),
        successTint = rgba(52, 199, 89, 0.14),
        warningDot = rgb("#FF9F0A"),
        warningText = rgb("#B25000"),
        warningTint = rgba(255, 159, 10, 0.16),
        dangerDot = rgb("#FF3B30"),
        dangerText = rgb("#D70015"),
        dangerTint = rgba(255, 59, 48, 0.13),
        shadowStrength = 1.0,
        blurStrength = 22,
        inputBg = rgba(0, 0, 0, 0.0),
    },
    -- Deep space grey / smoked glass.  Tuned independently from Light.
    dark = {
        mode = "dark",
        glass = rgba(35, 35, 38, 0.78),
        glassStroke = rgba(255, 255, 255, 0.16),
        textPrimary = rgb("#F5F5F7"),
        textSecondary = rgb("#A1A1A6"),
        textTertiary = rgba(161, 161, 166, 0.7),
        divider = rgba(255, 255, 255, 0.12),
        iconBg = rgba(255, 255, 255, 0.08),
        iconHover = rgba(255, 255, 255, 0.16),
        rowHover = rgba(255, 255, 255, 0.075),
        rowFill = rgba(255, 255, 255, 0.0),
        cardFill = rgba(255, 255, 255, 0.045),
        fieldFill = rgba(255, 255, 255, 0.085),
        fieldStroke = rgba(255, 255, 255, 0.18),
        accent = rgb("#0A84FF"),
        accentHover = rgb("#369EFF"),
        accentPressed = rgb("#0070E0"),
        accentText = rgb("#FFFFFF"),
        accentSoft = rgba(10, 132, 255, 0.20),
        buttonSecondary = rgba(255, 255, 255, 0.10),
        buttonSecondaryHover = rgba(255, 255, 255, 0.18),
        buttonSecondaryText = rgb("#F5F5F7"),
        -- Dark-theme states are independently tuned for smoked glass; disabled
        -- controls recede into the surface while enabled controls stay legible.
        saveDisabledBg = rgba(255, 255, 255, 0.045),
        saveDisabledStroke = rgba(255, 255, 255, 0.065),
        saveDisabledText = rgb("#77777E"),
        saveLoadBg = rgba(10, 132, 255, 0.28),
        saveLoadHover = rgba(10, 132, 255, 0.38),
        saveLoadPressed = rgba(10, 132, 255, 0.49),
        saveLoadStroke = rgba(100, 181, 255, 0.76),
        saveLoadText = rgb("#64B5FF"),
        saveOverwriteBg = rgba(255, 255, 255, 0.17),
        saveOverwriteHover = rgba(255, 255, 255, 0.27),
        saveOverwritePressed = rgba(255, 255, 255, 0.12),
        saveOverwriteStroke = rgba(255, 255, 255, 0.30),
        saveOverwriteText = rgb("#F5F5F7"),
        saveDeleteBg = rgba(255, 69, 58, 0.22),
        saveDeleteHover = rgba(255, 69, 58, 0.33),
        saveDeletePressed = rgba(255, 69, 58, 0.43),
        saveDeleteStroke = rgba(255, 117, 108, 0.62),
        saveDeleteText = rgb("#FF8A80"),
        successDot = rgb("#30D158"),
        successText = rgb("#5DE07C"),
        successTint = rgba(48, 209, 88, 0.16),
        warningDot = rgb("#FFD60A"),
        warningText = rgb("#FFD60A"),
        warningTint = rgba(255, 214, 10, 0.14),
        dangerDot = rgb("#FF453A"),
        dangerText = rgb("#FF6961"),
        dangerTint = rgba(255, 69, 58, 0.18),
        shadowStrength = 1.15,
        blurStrength = 22,
        inputBg = rgba(0, 0, 0, 0.0),
    },
}

local function log(msg)
    if S.log then
        pcall(S.log, "[AppleUI] " .. tostring(msg))
    end
end

local function clamp(x, lo, hi)
    if x < lo then return lo end
    if x > hi then return hi end
    return x
end

local function easeOutCubic(t)
    local inv = 1 - t
    return 1 - inv * inv * inv
end

local function easeInCubic(t)
    return t * t * t
end

local function deepCopy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = deepCopy(x) end
    return out
end

local function mix(a, b, t)
    if type(a) == "number" and type(b) == "number" then
        return a + (b - a) * t
    end
    if type(a) == "table" and type(b) == "table" then
        local out = {}
        for k, bv in pairs(b) do out[k] = mix(a[k], bv, t) end
        return out
    end
    return b
end

local function withAlpha(c, a)
    return { R = c.R, G = c.G, B = c.B, A = a }
end

local function brighter(c, f)
    return { R = clamp(c.R * f, 0, 1), G = clamp(c.G * f, 0, 1), B = clamp(c.B * f, 0, 1), A = c.A }
end

local function colorValue(c)
    if type(c) == "function" then return c(S.tokens) end
    if type(c) == "string" then return S.tokens[c] end
    return c
end

function M.DetectSystemTheme()
    local ok, result = pcall(function()
        local p = io.popen('reg query "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize" /v AppsUseLightTheme 2>nul')
        if not p then return nil end
        local out = p:read("*a") or ""
        p:close()
        local value = out:match("AppsUseLightTheme%s+REG_DWORD%s+0x([%da-fA-F]+)")
        if value then
            return tonumber(value, 16) == 1 and "light" or "dark"
        end
        return nil
    end)
    if ok and (result == "light" or result == "dark") then return result end
    return "light"
end

---------------------------------------------------------------------------
-- UMG primitives
---------------------------------------------------------------------------

local function nextName(prefix)
    S.nameSerial = S.nameSerial + 1
    return string.format("TJApple_%s_%d", prefix, S.nameSerial)
end

local function construct(cls, parent)
    return Umg.Construct("/Script/UMG." .. cls, parent, nextName(cls))
end

local function nextZ()
    S.z = S.z + 1
    return S.z
end

local function canvasAdd(parent, child, x, y, w, h, z, autoSize, alignment)
    local slot = parent:AddChildToCanvas(child)
    if not slot then return nil end
    slot:SetAnchors({ Minimum = { X = 0, Y = 0 }, Maximum = { X = 0, Y = 0 } })
    slot:SetAlignment(alignment or { X = 0, Y = 0 })
    slot:SetPosition({ X = x, Y = y })
    if autoSize then
        slot:SetAutoSize(true)
    else
        slot:SetAutoSize(false)
        slot:SetSize({ X = w, Y = h })
    end
    if z then slot:SetZOrder(z) end
    return slot
end

local function setRenderScale(widget, s)
    pcall(function() widget:SetRenderScale({ X = s, Y = s }) end)
end

local function setCenterPivot(widget)
    pcall(function() widget:SetRenderTransformPivot({ X = 0.5, Y = 0.5 }) end)
end

local function setImageColor(widget, c)
    pcall(function() widget:SetColorAndOpacity(c) end)
end

local function setTextColor(widget, c)
    pcall(function() widget:SetColorAndOpacity({ SpecifiedColor = c, ColorUseRule = 0 }) end)
end

local function setText(widget, text)
    if not widget then return end
    pcall(function() widget:SetText(FText(tostring(text or ""))) end)
end

-- Rounded UMG images, without replacing the engine-owned FSlateBrush.
-- Replacing it with a plain Lua table is not ABI-safe in UE4SS, so we mutate
-- the existing reflected brush struct (verified in build 27472029) in place.
-- Every call is guarded; if a future game build changes the struct, addImage
-- falls back to a flat image rather than breaking the menu.
local function applyRoundedGeometry(img, radius, outlineColor)
    local r = math.max(0, tonumber(radius) or 0)
    pcall(function()
        local b = img.Brush
        b.DrawAs = 4 -- ESlateBrushDrawType::RoundedBox
        b.ImageSize = { X = 32, Y = 32 }
        local o = b.OutlineSettings
        o.CornerRadii = { X = r, Y = r, Z = r, W = r }
        o.RoundingType = 0 -- ERoundingType::FixedRadius (0=rounded rect, 1=pill/oval)
        if outlineColor then
            o.Width = 1
            o.Color = { SpecifiedColor = outlineColor, ColorUseRule = 0 }
            o.bUseBrushTransparency = true
            b.TintColor = { SpecifiedColor = { R = 1, G = 1, B = 1, A = 0 }, ColorUseRule = 0 }
        else
            o.Width = 0
            b.TintColor = { SpecifiedColor = { R = 1, G = 1, B = 1, A = 1 }, ColorUseRule = 0 }
        end
    end)
end

local function tintOutline(img, color)
    pcall(function()
        img.Brush.OutlineSettings.Color = { SpecifiedColor = color, ColorUseRule = 0 }
        img.Brush.TintColor = { SpecifiedColor = { R = 1, G = 1, B = 1, A = 0 }, ColorUseRule = 0 }
    end)
end

local function registerBinding(fn)
    S.bindings[#S.bindings + 1] = fn
end

local function applyBindings(T)
    if not T then return end
    for i = 1, #S.bindings do
        local ok, err = pcall(S.bindings[i], T)
        if not ok then
            if not S.bindingError then
                S.bindingError = true
                log("binding error: " .. tostring(err))
            end
        end
    end
end

--- Add a flat rounded surface.
--- color can be a token name, a function(T)->color, or a color table.
local function addImage(parent, x, y, w, h, radius, color, zOrder)
    local img = construct("Image", parent)
    applyRoundedGeometry(img, radius, nil)
    setImageColor(img, colorValue(color))
    canvasAdd(parent, img, x, y, w, h, zOrder or nextZ())
    pcall(function() img:SetVisibility(3) end) -- HitTestInvisible
    registerBinding(function(T)
        setImageColor(img, colorValue(color))
    end)
    return img
end

--- A transparent, rounded hairline that fills with the same colour as the
--- glass tint only when the brush succeeds. Keeps a fallback so themes never
--- crash on a game update.
local function addOutline(parent, x, y, w, h, radius, color, zOrder)
    local img = construct("Image", parent)
    canvasAdd(parent, img, x, y, w, h, zOrder or nextZ())
    pcall(function() img:SetVisibility(3) end)
    applyRoundedGeometry(img, radius, colorValue(color))
    registerBinding(function(T)
        local c = colorValue(color)
        if c then tintOutline(img, c) end
    end)
    return img
end

--- Fixed-size text block. Returns the UTextBlock.
local function addText(parent, x, y, w, h, text, size, color, opts)
    opts = opts or {}
    local tb = construct("TextBlock", parent)
    canvasAdd(parent, tb, x, y, w, h, nextZ())
    Umg.StyleText(tb, size or 15, colorValue(color), opts.bold == true)
    if opts.center then pcall(function() tb:SetJustification(1) end) end
    if opts.right then pcall(function() tb:SetJustification(2) end) end
    if opts.wrap then pcall(function() tb:SetAutoWrapText(true) end) end
    setText(tb, text)
    pcall(function() tb:SetVisibility(3) end)
    registerBinding(function(T)
        setTextColor(tb, colorValue(color))
    end)
    return tb
end

--- Auto-sized text centred at a point. Ideal for glyphs and button labels.
local function addCenterText(parent, cx, cy, text, size, color, bold)
    local tb = construct("TextBlock", parent)
    canvasAdd(parent, tb, cx, cy, 0, 0, nextZ(), true, { X = 0.5, Y = 0.5 })
    Umg.StyleText(tb, size or 15, colorValue(color), bold == true)
    setText(tb, text)
    pcall(function() tb:SetVisibility(3) end)
    registerBinding(function(T)
        setTextColor(tb, colorValue(color))
    end)
    return tb
end

--- Transparent full-row/capsule hit target. The visible widgets are painted
--- separately, giving complete control over material and pressed animation.
local function addHit(id, x, y, w, h, onClick, opts)
    opts = opts or {}
    local btn = construct("Button", S.panel)
    pcall(function() btn:SetBackgroundColor({ R = 0, G = 0, B = 0, A = 0 }) end)
    pcall(function() btn:SetClickMethod(1) end) -- precise on mouse up inside
    pcall(function() btn:SetTouchMethod(1) end)
    pcall(function() btn:SetRenderTransformPivot({ X = 0.5, Y = 0.5 }) end)
    S.buttonSerial = S.buttonSerial + 1
    canvasAdd(S.panel, btn, x, y, w, h, 900 + S.buttonSerial)
    local ctrl = {
        id = id,
        widget = btn,
        onClick = onClick,
        enabled = opts.enabled,
        hover = false,
        down = false,
        wasPressed = false,
        pressAt = nil,
        scaleWidgets = opts.scaleWidgets or {},
        pressedScale = opts.pressedScale or 1,
        released = true,
        clickable = opts.clickable ~= false,
        page = opts.page or S.buildingPage,
    }
    S.controls[#S.controls + 1] = ctrl
    S.byId[id] = ctrl
    return ctrl
end

local function refreshHover(ctrl)
    applyBindings(S.tokens)
end

local function fireControl(ctrl)
    if not ctrl or not ctrl.clickable then return end
    if ctrl.enabled and not ctrl.enabled() then return end
    Input.SuppressPressEdge(ctrl)
    Input.IgnoreClicks(2)
    ctrl.pressAt = os.clock()
    local ok, err = pcall(ctrl.onClick or function() end)
    if not ok then log("control '" .. tostring(ctrl.id) .. "' error: " .. tostring(err)) end
    InputMode.Reclaim()
    ExecuteInGameThreadWithDelay(180, function()
        if M.IsOpen() then InputMode.Reclaim() end
    end)
end

local function pollControls()
    if not S.built then return end
    S.pollSerial = (S.pollSerial or 0) + 1
    -- Touch mode needs Input.BeginPoll, mouse mode does not.  Harmless either way.
    if (S.pollSerial % 4) == 1 then pcall(Input.BeginPoll, S.controls) end
    for i = 1, #S.controls do
        local ctrl = S.controls[i]
        local onActivePage = (not ctrl.page) or ctrl.page == S.page
        if not onActivePage then
            ctrl.hover = false
            ctrl.down = false
            ctrl.wasPressed = false
        end
        local enabled = onActivePage and ((not ctrl.enabled) or ctrl.enabled())
        local hover = enabled and Input.WidgetHovered(ctrl.widget) or false
        if hover ~= ctrl.hover then
            ctrl.hover = hover
            refreshHover(ctrl)
        end
        local down = enabled and Input.WidgetIsDown(ctrl.widget) or false
        ctrl.down = down
        if enabled and Input.WidgetPressedEdge(ctrl, ctrl.widget, "wasPressed") then
            fireControl(ctrl)
        end
    end
    if Input.ConsumeMouseClick() then
        for i = #S.controls, 1, -1 do
            local ctrl = S.controls[i]
            if ctrl.clickable and ((not ctrl.page) or ctrl.page == S.page)
                and Input.WidgetHovered(ctrl.widget) and ((not ctrl.enabled) or ctrl.enabled()) then
                fireControl(ctrl)
                break
            end
        end
    end
end

local function updateButtonVisuals(now)
    for i = 1, #S.controls do
        local ctrl = S.controls[i]
        local scale = 1
        if ctrl.pressAt then
            local t = (now - ctrl.pressAt) / 0.16
            if ctrl.down then
                scale = ctrl.pressedScale
            elseif t < 1 then
                scale = ctrl.pressedScale + (1 - ctrl.pressedScale) * easeOutCubic(clamp(t, 0, 1))
            else
                ctrl.pressAt = nil
            end
        elseif ctrl.down and ctrl.clickable then
            scale = ctrl.pressedScale
        end
        if scale ~= ctrl.lastScale then
            ctrl.lastScale = scale
            for _, w in ipairs(ctrl.scaleWidgets) do setRenderScale(w, scale) end
        end
    end
end

local function refreshSliderVisual(gs)
    if not gs or not gs.fill or not gs.thumb then return end
    local frac = (gs.value - gs.min) / (gs.max - gs.min)
    frac = clamp(frac, 0, 1)
    local w = math.max(3, gs.sw * frac)
    pcall(function() gs.fill.Slot:SetSize({ X = w, Y = 6 }) end)
    pcall(function() gs.thumb.Slot:SetPosition({ X = gs.sx + gs.sw * frac - 13, Y = gs.trackY - 13 }) end)
end

local function refreshGlassSliderVisual()
    refreshSliderVisual(S.glassSlider)
end

local function pollGlassSlider(now)
    local gs = S.glassSlider
    if not gs or not gs.slider or S.page ~= "appearance" then return end
    local v = gs.value
    pcall(function() v = gs.slider:GetValue() end)
    v = tonumber(v)
    if v == nil then return end
    v = clamp(v, gs.min, gs.max)
    if math.abs(v - gs.value) > 0.0005 then
        gs.value = v
        S.glassOpacity = v
        if S.glass then
            local g = S.tokens.glass or { R = 1, G = 1, B = 1, A = 1 }
            setImageColor(S.glass, { R = g.R or 1, G = g.G or 1, B = g.B or 1, A = v })
        end
        setText(S.texts.glassValue, (math.floor(v * 100 + 0.5)) .. "%")
        refreshGlassSliderVisual()
        now = now or os.clock()
        if (gs.firedValue == nil or math.abs(v - gs.firedValue) >= 0.01)
            and (now - (gs.lastFired or 0)) >= 0.15 then
            gs.lastFired = now
            gs.firedValue = v
            if S.onGlassOpacityChanged then pcall(S.onGlassOpacityChanged, v) end
        end
    end
end

--- The top-strip size slider drives a whole-panel RenderScale, so the frame,
--- its text, rounded shapes and every control scale together. The placement
--- clamp keeps this slider itself on-screen at every percentage.
---
--- A self-scaling slider must never read its own rendered geometry while the
--- pointer is down: shrinking the panel also shortens and moves the track,
--- which a native UMG Slider would then interpret as a huge new value. That
--- feedback loop made a leftward drag snap straight to 300%. During a drag we
--- therefore snapshot the track rectangle once, in viewport pixels, at press
--- time and map the pointer against that immutable rectangle. The native
--- Slider is still there for clicks/keyboard, but its intermediate values are
--- ignored and overwritten with our authoritative value every tick.
local function quantizeUiScale(us, v)
    v = clamp(tonumber(v) or us.value or 1.0, us.min, us.max)
    return clamp(math.floor(v * 100 + 0.5) / 100, us.min, us.max)
end

local function uiTrackGeometry(us)
    local base = S.baseScale or 1.0
    local left = (S.visualLeft or 0) + us.sx * base
    local top = (S.visualTop or 0) + (us.trackY - 15) * base
    return left, top, math.max(1, us.sw * base), 30 * base
end

local function writeNativeUiSlider(us)
    if us.slider then
        pcall(function() us.slider:SetValue(us.value) end)
    end
end

local function rememberUiScale(us, now, force)
    if force or ((us.firedValue == nil or math.abs(us.value - us.firedValue) >= 0.01)
        and (now - (us.lastFired or 0)) >= 0.12) then
        us.lastFired = now
        us.firedValue = us.value
        if S.onUiScaleChanged then pcall(S.onUiScaleChanged, us.value) end
    end
end

local function presentUiScale(us, v, now)
    v = quantizeUiScale(us, v)
    if math.abs(v - us.value) > 0.0005 or math.abs(v - (S.uiScale or v)) > 0.0005 then
        us.value = v
        S.uiScale = v
        setText(S.texts.uiSizeValue, (math.floor(v * 100 + 0.5)) .. "%")
        refreshSliderVisual(us)
        S.updatePlacement(true)
    end
    rememberUiScale(us, now or os.clock(), false)
end

local function updateUiSizeDrag(us, now, px)
    local frac = clamp((px - us.dragLeft) / us.dragWidth, 0, 1)
    local v = quantizeUiScale(us, us.min + frac * (us.max - us.min))
    if math.abs(v - us.value) > 0.0005 then
        us.dragChanges = (us.dragChanges or 0) + 1
        us.dragMin = math.min(us.dragMin or v, v)
        us.dragMax = math.max(us.dragMax or v, v)
        us.value = v
        S.uiScale = v
        setText(S.texts.uiSizeValue, (math.floor(v * 100 + 0.5)) .. "%")
        refreshSliderVisual(us)
        S.updatePlacement(true)
    end
    -- Neutralise the native slider's geometry-based value immediately.
    writeNativeUiSlider(us)
    rememberUiScale(us, now, false)
end

local function beginUiSizeDrag(us, now, px, py)
    local left, top, width, height = uiTrackGeometry(us)
    us.dragging = true
    us.dragLeft, us.dragWidth = left, width
    us.dragPointerX, us.dragPointerY = px, py
    us.dragStartValue = us.value
    us.dragChanges = 0
    us.dragMin, us.dragMax = us.value, us.value
    us.guardUntil = 0
    -- Finish any entrance animation so the visual scale equals S.baseScale.
    S.animStart = now - 1
    log(string.format("ui size drag start pointerX=%.1f pointerY=%.1f trackX=%.1f width=%.1f value=%.2f",
        px, py or -1, left, width, us.value))
end

local function endUiSizeDrag(us, now, px)
    if px then updateUiSizeDrag(us, now, px) end
    local changes = us.dragChanges or 0
    local mn = us.dragMin or us.value
    local mx = us.dragMax or us.value
    us.dragging = false
    us.dragLeft, us.dragWidth = nil, nil
    us.dragPointerX, us.dragPointerY = nil, nil
    -- A native UMG Slider may run its own release calculation just after the
    -- button is lifted. Ignore that one stale value; ours is already final.
    us.guardUntil = now + 0.25
    writeNativeUiSlider(us)
    rememberUiScale(us, now, true)
    log(string.format("ui size drag end value=%.2f changes=%d range=%.2f..%.2f",
        us.value, changes, mn, mx))
end

local function pollUiSizeSlider(now)
    local us = S.sizeSlider
    if not us or not us.slider then return end
    now = now or os.clock()
    local px, py = nil, nil
    if Input.GetPointerXY then
        local ok, x, y = pcall(Input.GetPointerXY)
        if ok then px, py = tonumber(x), tonumber(y) end
    end
    local rawDown = false
    local rawApi = Input.IsPointerButtonDown ~= nil
    if rawApi then
        local ok, d = pcall(Input.IsPointerButtonDown, "LeftMouseButton")
        if ok then rawDown = d == true end
    end
    -- Fallback for UE4SS builds/module copies without the raw-button export,
    -- or games that do not include mouse buttons in IsInputKeyDown.  The
    -- native slider owns mouse capture while it is being dragged, so this
    -- also gives us a reliable "button still held" signal during the drag.
    local widgetDown = false
    if us.slider then
        local ok, d = pcall(Input.WidgetIsDown, us.slider)
        if ok then widgetDown = d == true end
    end
    local down = rawDown or widgetDown
    if us.dragging then
        -- If the raw API reported the press at drag start, trust it for the
        -- release edge. Otherwise (or if it never fired) use the widget state.
        local active = rawDown or ((not us.rawReliable) and widgetDown)
        if active then
            if px then
                updateUiSizeDrag(us, now, px)
            else
                writeNativeUiSlider(us)
            end
        else
            endUiSizeDrag(us, now, px)
        end
        return
    end
    -- Start only when a raw left-button press lands in the rendered hit area
    -- of the slider. Once started, a drag continues until the button is lifted
    -- even if the pointer leaves the track or the panel moves.
    if down and px and py then
        local left, top, width, height = uiTrackGeometry(us)
        local pad = math.max(6, 10 * (S.baseScale or 1))
        if px >= left - pad and px <= left + width + pad and py >= top and py <= top + height then
            us.rawReliable = rawDown == true
            beginUiSizeDrag(us, now, px, py)
            if not us.rawProbeLogged then
                us.rawProbeLogged = true
                log(string.format("ui size drag input rawApi=%s rawDown=%s widgetDown=%s",
                    tostring(rawApi), tostring(rawDown), tostring(widgetDown)))
            end
            updateUiSizeDrag(us, now, px)
            return
        end
    end
    -- Not dragging: honour normal clicks/keyboard on the native Slider.
    local v = nil
    pcall(function() v = us.slider:GetValue() end)
    v = tonumber(v)
    if v == nil then return end
    v = clamp(v, us.min, us.max)
    if us.guardUntil and now < us.guardUntil then
        if math.abs(v - us.value) > 0.0005 then writeNativeUiSlider(us) end
        return
    end
    us.guardUntil = nil
    presentUiScale(us, v, now)
end

--- Drag-to-move: a transparent UButton over the header supplies a stable
--- hover/press target (and mouse capture while held); the pointer delta is
--- read in viewport pixels so motion tracks the cursor 1:1 at every scale.
local function pollDrag()
    local drag = S.byId and S.byId.drag
    if not drag then return end
    local down = false
    pcall(function() down = Input.WidgetIsDown(drag.widget) == true end)
    local px, py = nil, nil
    if Input.GetPointerXY then
        local ok, x, y = pcall(Input.GetPointerXY)
        if ok then px, py = tonumber(x), tonumber(y) end
    end
    if down and not S.dragging then
        if not px or not py or px < -4 or py < -4 or px > (S.vw or 0) + 4 or py > (S.vh or 0) + 4 then
            if not S.dragPointerWarned then
                S.dragPointerWarned = true
                log(string.format("drag pointer unavailable/invalid (%s,%s)", tostring(px), tostring(py)))
            end
            return
        end
        S.dragging = true
        S.dragPointerX, S.dragPointerY = px, py
        S.dragStartX, S.dragStartY = S.visualLeft, S.visualTop
        S.dragMoved = false
        pcall(Input.IgnoreClicks, 3)
        log(string.format("drag start pointer=(%.1f,%.1f) panel=(%.1f,%.1f)", px, py, S.visualLeft, S.visualTop))
    elseif down and S.dragging then
        if not px or not py then return end
        local dx, dy = px - S.dragPointerX, py - S.dragPointerY
        if math.abs(dx) > 0.01 or math.abs(dy) > 0.01 then
            S.hasMoved = true
            S.customX, S.customY = S.dragStartX + dx, S.dragStartY + dy
            S.updatePlacement(true)
            if not S.dragMoved then
                S.dragMoved = true
                log("drag moving")
            end
        end
    elseif not down and S.dragging then
        S.dragging = false
        pcall(Input.IgnoreClicks, 1)
        log(string.format("drag end panel=(%.1f,%.1f) moved=%s", S.visualLeft or 0, S.visualTop or 0, tostring(S.dragMoved == true)))
    end
end

---------------------------------------------------------------------------
-- Build the menu once
---------------------------------------------------------------------------

local W, H = 620, 832
local PAD = 28
local INNER = W - PAD * 2
local BASE_R = 28

local SAFE_PALETTE = {
    success = { bg = "successTint", dot = "successDot", text = "successText" },
    warning = { bg = "warningTint", dot = "warningDot", text = "warningText" },
    danger = { bg = "dangerTint", dot = "dangerDot", text = "dangerText" },
    accent = { bg = "accentSoft", dot = "accent", text = "accent" },
}

local function statusPalette(T)
    local tone = (S.view and S.view.statusTone) or "accent"
    local keys = SAFE_PALETTE[tone] or SAFE_PALETTE.accent
    return { bg = T[keys.bg], dot = T[keys.dot], text = T[keys.text] }
end

local function rowHovered(id)
    local c = S.byId[id]
    return c and c.hover
end

local function enabledApply()
    return not (S.view and S.view.applying)
end

local SAVE_TONE_KEYS = { info = "accent", success = "success", warning = "warning", danger = "danger" }
local function saveNoticePalette(T)
    local keys = SAFE_PALETTE[SAVE_TONE_KEYS[S.saveNoticeTone or "info"] or "accent"]
    return { bg = T[keys.bg], dot = T[keys.dot], text = T[keys.text] }
end

local function applyPage()
    for id, canvas in pairs(S.pageCanvases or {}) do
        pcall(function() canvas:SetVisibility(id == S.page and 0 or 1) end)
    end
    for i = 1, #S.controls do
        local ctrl = S.controls[i]
        if ctrl.page and ctrl.page ~= S.page then
            ctrl.hover = false
            ctrl.down = false
            ctrl.wasPressed = false
        end
    end
    if S.byId then
        if S.byId.drag then S.byId.drag.hover = false end
    end
end

local function build()
    if S.built then return end
    log("building UMG menu")
    S.tokens = deepCopy(THEMES[S.targetTheme or "light"])
    S.displayTheme = S.targetTheme or "light"
    local gi = UEHelpers.GetGameInstance()
    local root = construct("UserWidget", gi)
    local tree = construct("WidgetTree", root)
    local rootCanvas = construct("CanvasPanel", tree)
    S.root = root
    S.tree = tree
    S.rootCanvas = rootCanvas
    -- Attach the widget tree to the UserWidget; without this AddToViewport
    -- renders an empty shell (the whole menu stays invisible).
    root.WidgetTree = tree
    tree.RootWidget = rootCanvas
    log("root/tree ready")
    S.panel = construct("CanvasPanel", rootCanvas)
    rootCanvas:AddChildToCanvas(S.panel)
    local ps = S.panel.Slot
    ps:SetAnchors({ Minimum = { X = 0, Y = 0 }, Maximum = { X = 0, Y = 0 } })
    ps:SetAlignment({ X = 0, Y = 0 })
    ps:SetPosition({ X = 0, Y = 0 })
    ps:SetAutoSize(false)
    ps:SetSize({ X = W, Y = H })
    ps:SetZOrder(10)
    setCenterPivot(S.panel)
    S.panel:SetRenderOpacity(0)
    S.panel:SetRenderScale({ X = 0.96, Y = 0.96 })
    log("menu canvas ready")

    -- 1) Layered, low-opacity rounded shadows.  They are ordinary UMG images
    --    so they work with every renderer; no custom shader is required.
    local shadowSpec = {
        { 4, 3, 0.032 },
        { 9, 6, 0.028 },
        { 15, 9, 0.024 },
        { 22, 12, 0.019 },
        { 31, 15, 0.014 },
        { 42, 18, 0.010 },
        { 56, 22, 0.006 },
    }
    for _, layer in ipairs(shadowSpec) do
        local e, dy, a = layer[1], layer[2], layer[3]
        log("shadow layer construct " .. tostring(e))
        local img = construct("Image", S.panel)
        log("shadow layer image made")
        applyRoundedGeometry(img, BASE_R + e, nil)
        log("shadow layer brush set")
        canvasAdd(S.panel, img, -e, -e + dy, W + 2 * e, H + 2 * e, 2)
        log("shadow layer slot set")
        pcall(function() img:SetVisibility(3) end)
        setImageColor(img, { R = 0, G = 0, B = 0, A = a })
        registerBinding(function(T)
            local strength = type(T.shadowStrength) == "number" and T.shadowStrength or 1
            setImageColor(img, { R = 0.015, G = 0.02, B = 0.035, A = clamp(a * strength, 0, 0.45) })
        end)
        log("shadow layer done " .. tostring(e))
    end
    log("shadows ready")

    -- 2) Real backdrop blur, tinted glass, and the inner rim light.
    local blur = construct("BackgroundBlur", S.panel)
    canvasAdd(S.panel, blur, 0, 0, W, H, 10)
    pcall(function() blur:SetPadding({ Left = 0, Top = 0, Right = 0, Bottom = 0 }) end)
    pcall(function() blur:SetCornerRadius({ X = BASE_R, Y = BASE_R, Z = BASE_R, W = BASE_R }) end)
    pcall(function() blur:SetBlurStrength(S.tokens.blurStrength) end)
    pcall(function() blur:SetApplyAlphaToBlur(false) end)
    pcall(function() blur:SetVisibility(3) end)
    S.blur = blur
    log("blur ready")

    S.glass = addImage(S.panel, 0, 0, W, H, BASE_R, function(T)
        local g = T.glass or { R = 1, G = 1, B = 1, A = 1 }
        return { R = g.R or 1, G = g.G or 1, B = g.B or 1, A = S.glassOpacity or 0.72 }
    end, 11)
    addOutline(S.panel, 0, 0, W, H, BASE_R, "glassStroke", 12)
    log("glass ready")

    -- Header ---------------------------------------------------------------
    S.texts.title = addText(S.panel, PAD, 22, 480, 42, "", 30, "textPrimary", { bold = true })
    S.texts.subtitle = addText(S.panel, PAD, 61, 480, 20, "", 15, "textSecondary", {})

    local closeX, closeY, closeD = 554, 22, 38
    local closeBg = addImage(S.panel, closeX, closeY, closeD, closeD, 19, function(T)
        local c = S.byId.close
        if c and c.down then return brighter(T.iconHover, 0.86) end
        if c and c.hover then return T.iconHover end
        return T.iconBg
    end)
    local closeGlyph = addCenterText(S.panel, closeX + closeD / 2, closeY + closeD / 2 - 1, "×", 25, "textPrimary", false)
    addHit("close", closeX, closeY, closeD, closeD, function() M.Close() end, {
        scaleWidgets = { closeBg, closeGlyph }, pressedScale = 0.94,
    })
    log("header ready")

    local panelRoot = S.panel

    -- Segmented page tabs -------------------------------------------------
    -- Three user goals live on separate pages so the panel stays calm:
    --   联机 = capacity + quick actions, 存档 = checkpoint library, 外观 = theme/language/hotkey/glass.
    S.page = "multiplayer"
    local TAB_DEFS = {
        { id = "multiplayer", key = "tabMultiplayer" },
        { id = "saves", key = "tabSaves" },
        { id = "appearance", key = "tabAppearance" },
    }
    for i, tab in ipairs(TAB_DEFS) do
        local tx = PAD + (i - 1) * 104
        local bg = addImage(S.panel, tx, 94, 96, 42, 21, function(T)
            if S.page == tab.id then return T.accentSoft end
            local c = S.byId["page_" .. tab.id]
            if c and c.down then return brighter(T.iconHover, 0.9) end
            if c and c.hover then return T.iconHover end
            return T.rowFill
        end)
        local label = addCenterText(S.panel, tx + 48, 114, "", 14, function(T)
            if S.page == tab.id then return T.accent end
            local c = S.byId["page_" .. tab.id]
            if c and (c.hover or c.down) then return T.textPrimary end
            return T.textSecondary
        end, true)
        S.texts["tab_" .. tab.id] = label
        addHit("page_" .. tab.id, tx, 94, 96, 42, function() M.SetPage(tab.id) end, {
            scaleWidgets = { bg, label }, pressedScale = 0.95,
        })
    end
    log("tabs ready")

    -- Global interface-size slider. It is always visible on every page.
    do
        local ux, uw = 348, 226
        S.texts.uiSizeTitle = addText(S.panel, ux, 94, 150, 20, "", 13, "textSecondary", {})
        S.texts.uiSizeValue = addText(S.panel, W - PAD - 56, 94, 56, 20, "", 13, "textSecondary", { right = true })
        local trackY = 134
        addImage(S.panel, ux, trackY - 3, uw, 6, 3, "divider")
        local fill = addImage(S.panel, ux, trackY - 3, 3, 6, 3, "accent")
        local thumb = addImage(S.panel, ux, trackY - 13, 26, 26, 13, "accent")
        local slider = nil
        local sok = pcall(function() slider = construct("Slider", S.panel) end)
        if sok and slider then
            -- Keep this native Slider ABOVE the three page canvases that are
            -- created later with nextZ(). Those full-page canvases otherwise
            -- sit on top of the header strip and swallow its mouse input.
            -- 1200 is also above all transparent addHit overlays (900 + serial).
            canvasAdd(S.panel, slider, ux, 120, uw, 30, 1200)
            pcall(function() slider:SetMinValue(0.2) end)
            pcall(function() slider:SetMaxValue(3.0) end)
            pcall(function() slider:SetStepSize(0.01) end)
            pcall(function() slider:SetValue(S.uiScale or 1.0) end)
            pcall(function() slider:SetLocked(false) end)
            pcall(function() slider:SetIndentHandle(true) end)
            pcall(function() slider:SetSliderBarColor({ R = 0, G = 0, B = 0, A = 0 }) end)
            pcall(function() slider:SetSliderHandleColor({ R = 0, G = 0, B = 0, A = 0 }) end)
        end
        S.sizeSlider = {
            slider = slider, fill = fill, thumb = thumb,
            sx = ux, sw = uw, trackY = trackY,
            min = 0.2, max = 3.0, value = S.uiScale or 1.0,
            firedValue = S.uiScale or 1.0, lastFired = 0,
            dragging = false,
        }
        setText(S.texts.uiSizeValue, (math.floor((S.uiScale or 1.0) * 100 + 0.5)) .. "%")
        refreshSliderVisual(S.sizeSlider)
        log("size slider ready")
    end
    addImage(S.panel, PAD, 156, INNER, 1, 0, "divider")

    -- One CanvasPanel per page, all created once. Coordinate space of every
    -- page is still the familiar 620x832 design canvas.
    S.pageCanvases = {}
    for _, id in ipairs(S.pages) do
        local canvas = construct("CanvasPanel", S.panel)
        canvasAdd(S.panel, canvas, 0, 0, W, H, nextZ())
        pcall(function() canvas:SetVisibility((id == "multiplayer") and 0 or 1) end)
        S.pageCanvases[id] = canvas
    end

    -- =====================================================================
    -- PAGE 1 · 联机 / MULTIPLAYER
    -- =====================================================================
    S.buildingPage = "multiplayer"
    S.panel = S.pageCanvases.multiplayer

    -- Capacity -------------------------------------------------------------
    S.texts.section1 = addText(S.panel, PAD, 168, INNER, 24, "", 17, "textSecondary", { bold = true })

    local groupY, groupH = 196, 78
    addImage(S.panel, PAD, groupY, INNER, groupH, 20, "cardFill")
    addOutline(S.panel, PAD, groupY, INNER, groupH, 20, "fieldStroke")
    addImage(S.panel, PAD + 12, groupY + 19, 40, 40, 20, "iconBg")
    local groupGlyph = addCenterText(S.panel, PAD + 32, groupY + 39, "人", 17, "textPrimary", false)
    if not groupGlyph then log("capacity glyph unavailable") end
    S.texts.capacityTitle = addText(S.panel, PAD + 66, groupY + 12, 330, 24, "", 16, "textPrimary", { bold = true })
    S.texts.capacitySub = addText(S.panel, PAD + 66, groupY + 39, 360, 22, "", 14, "textSecondary", {})

    local FX, FY, FW, FH = W - PAD - 14 - 104, groupY + 19, 104, 40
    S.fieldBg = addImage(S.panel, FX, FY, FW, FH, 13, function(T)
        local edit = S.edit
        local focused = false
        if edit then pcall(function() focused = edit:HasKeyboardFocus() end) end
        if focused then return brighter(T.fieldFill, 1.03) end
        return T.fieldFill
    end)
    addOutline(S.panel, FX, FY, FW, FH, 13, "fieldStroke")

    local edit = construct("EditableTextBox", S.panel)
    S.edit = edit
    pcall(function() edit:SetText(FText("20")) end)
    pcall(function() edit:SetJustification(1) end)
    Umg.StyleEditableTextBox(edit, 19)
    pcall(function() edit:SetForegroundColor(S.tokens.textPrimary) end)
    -- A slim, centred numeric field: all chrome is painted by our images.
    pcall(function()
        local st = edit.WidgetStyle
        if st and st.TextStyle and st.TextStyle.Font then
            st.TextStyle.Font.Size = 19
            edit.WidgetStyle = st
        end
    end)
    canvasAdd(S.panel, edit, FX + 6, FY + 6, FW - 12, FH - 12, nextZ())
    registerBinding(function(T)
        pcall(function() edit:SetForegroundColor(T.textPrimary) end)
    end)
    log("capacity field ready")

    -- Primary / secondary actions -----------------------------------------
    local AX, AY, AW, AH = PAD, 284, 186, 46
    S.applyBg = addImage(S.panel, AX, AY, AW, AH, 15, function(T)
        local c = S.byId.apply
        if not enabledApply() then return withAlpha(T.accent, 0.48) end
        if c and c.down then return T.accentPressed end
        if c and c.hover then return T.accentHover end
        return T.accent
    end)
    local applyLabel = addCenterText(S.panel, AX + AW / 2, AY + AH / 2, "", 15, "accentText", true)
    S.texts.applyLabel = applyLabel
    addHit("apply", AX, AY, AW, AH, function() M.RequestApply() end, {
        enabled = enabledApply,
        scaleWidgets = { S.applyBg, applyLabel }, pressedScale = 0.965,
    })

    local RX, RY, RW, RH = AX + AW + 10, AY, 156, AH
    S.resetBg = addImage(S.panel, RX, RY, RW, RH, 15, function(T)
        local c = S.byId.reset
        if c and c.down then return T.buttonSecondaryHover end
        if c and c.hover then return T.buttonSecondaryHover end
        return T.buttonSecondary
    end)
    local resetLabel = addCenterText(S.panel, RX + RW / 2, RY + RH / 2, "", 15, "buttonSecondaryText", true)
    S.texts.resetLabel = resetLabel
    addHit("reset", RX, RY, RW, RH, function() M.RequestReset() end, {
        scaleWidgets = { S.resetBg, resetLabel }, pressedScale = 0.965,
    })
    log("primary actions ready")

    -- Status capsule -------------------------------------------------------
    local SY, SH = 340, 40
    addImage(S.panel, PAD, SY, INNER, SH, SH / 2, function(T) return statusPalette(T).bg end)
    addImage(S.panel, PAD + 17, SY + 16, 8, 8, 4, function(T) return statusPalette(T).dot end)
    S.texts.status = addText(S.panel, PAD + 36, SY + 9, INNER - 52, 22, "", 14, function(T) return statusPalette(T).text end, {})
    S.texts.capacityHint = addText(S.panel, PAD + 2, 390, INNER - 4, 38, "", 13, "textSecondary", { wrap = true })

    -- Quick actions live with room capacity instead of cluttering the header.
    S.texts.quickHeading = addText(S.panel, PAD, 444, INNER, 22, "", 15, "textSecondary", { bold = true })
    local quick = {
        { id = "reduce", glyph = "−", textKey = "quickReduce", onClick = function() M.AdjustInput(-1) end },
        { id = "increase", glyph = "+", textKey = "quickIncrease", onClick = function() M.AdjustInput(1) end },
        { id = "reset", glyph = "↺", textKey = "quickReset", onClick = function() M.RequestReset() end },
        { id = "language", glyph = "文", textKey = "quickLanguage", onClick = function() M.RequestCycleLanguage() end },
    }
    local QY, QD = 474, 44
    local qx = { 32, 110, 188, 266 }
    for i, q in ipairs(quick) do
        local x = qx[i]
        local bg = addImage(S.panel, x, QY, QD, QD, QD / 2, function(T)
            local c = S.byId[q.id]
            if c and c.down then return brighter(T.iconHover, 0.86) end
            if c and c.hover then return T.iconHover end
            return T.iconBg
        end)
        local glyph = addCenterText(S.panel, x + QD / 2, QY + QD / 2 - 1, q.glyph, q.id == "language" and 20 or 23, "textPrimary", true)
        local cap = addText(S.panel, x - 12, QY + QD + 5, QD + 24, 18, "", 12, function(T)
            local c = S.byId[q.id]
            if c and (c.hover or c.down) then return T.textPrimary end
            return T.textSecondary
        end, { center = true })
        S.texts["quick_" .. q.id] = cap
        addHit(q.id, x, QY, QD, QD, q.onClick, {
            scaleWidgets = { bg, glyph }, pressedScale = 0.93,
        })
    end
    log("multiplayer page ready")

    -- =====================================================================
    -- PAGE 3 · 外观 / APPEARANCE
    -- =====================================================================
    S.buildingPage = "appearance"
    S.panel = S.pageCanvases.appearance
    S.texts.section2 = addText(S.panel, PAD, 168, INNER, 24, "", 17, "textSecondary", { bold = true })

    local rowY = { theme = 198, language = 264, hotkey = 330 }
    local function buildRow(id, y, glyph, iconSize, onClick)
        local isCapture = id == "hotkey"
        local bg = addImage(S.panel, PAD, y, INNER, 60, 18, function(T)
            local c = S.byId[id]
            if isCapture and S.view and S.view.capturing then
                if c and c.hover then return T.accentSoft end
                return withAlpha(T.accent, 0.16)
            end
            if c and (c.hover or c.down) then return T.rowHover end
            return T.rowFill
        end)
        local iconBg = addImage(S.panel, PAD + 12, y + 11, 38, 38, 19, function(T)
            local c = S.byId[id]
            if isCapture and S.view and S.view.capturing then return T.accentSoft end
            if c and (c.hover or c.down) then return T.iconHover end
            return T.iconBg
        end)
        local icon = addCenterText(S.panel, PAD + 31, y + 30, glyph, iconSize or 18, function(T)
            if isCapture and S.view and S.view.capturing then return T.accent end
            return T.textPrimary
        end, isCapture and false or false)
        local title = addText(S.panel, PAD + 62, y + 18, 310, 24, "", 16, "textPrimary", {})
        local value = addText(S.panel, W - PAD - 210, y + 19, 176, 24, "", 15, function(T)
            local c = S.byId[id]
            if isCapture and S.view and S.view.capturing then return T.accent end
            if c and c.hover then return T.textPrimary end
            return T.textSecondary
        end, { right = true })
        local chevron = addCenterText(S.panel, W - PAD - 17, y + 30, "›", 24, function(T)
            local c = S.byId[id]
            if c and c.hover then return T.textPrimary end
            return T.textTertiary
        end, false)
        addHit(id, PAD, y, INNER, 60, onClick, {})
        return { bg = bg, iconBg = iconBg, icon = icon, title = title, value = value, chevron = chevron }
    end

    local rTheme = buildRow("theme", rowY.theme, "◐", 20, function() M.RequestCycleTheme() end)
    local rLang = buildRow("language", rowY.language, "文", 17, function() M.RequestCycleLanguage() end)
    local rKey = buildRow("hotkey", rowY.hotkey, "键", 15, function() M.RequestHotkey() end)
    S.texts.themeTitle = rTheme.title
    S.texts.themeValue = rTheme.value
    S.texts.languageTitle = rLang.title
    S.texts.languageValue = rLang.value
    S.texts.hotkeyTitle = rKey.title
    S.texts.hotkeyValue = rKey.value

    -- Glass opacity slider ------------------------------------------------
    do
        local gy = 396
        addImage(S.panel, PAD, gy, INNER, 60, 18, "rowFill")
        addImage(S.panel, PAD + 12, gy + 11, 38, 38, 19, "iconBg")
        addCenterText(S.panel, PAD + 31, gy + 30, "雾", 16, "textPrimary", false)
        S.texts.glassTitle = addText(S.panel, PAD + 62, gy + 18, 140, 24, "", 16, "textPrimary", {})
        local sx, sw = PAD + 206, INNER - 206 - 62
        local trackY = gy + 28
        addImage(S.panel, sx, trackY - 3, sw, 6, 3, "divider")
        local fill = addImage(S.panel, sx, trackY - 3, 3, 6, 3, "accent")
        local thumb = addImage(S.panel, sx, trackY - 13, 26, 26, 13, "accent")
        local slider = nil
        local sok = pcall(function() slider = construct("Slider", S.panel) end)
        if sok and slider then
            canvasAdd(S.panel, slider, sx, gy + 13, sw, 30, nextZ())
            pcall(function() slider:SetMinValue(0.35) end)
            pcall(function() slider:SetMaxValue(0.95) end)
            pcall(function() slider:SetStepSize(0.01) end)
            pcall(function() slider:SetValue(S.glassOpacity or 0.72) end)
            pcall(function() slider:SetLocked(false) end)
            pcall(function() slider:SetIndentHandle(true) end)
            pcall(function() slider:SetSliderBarColor({ R = 0, G = 0, B = 0, A = 0 }) end)
            pcall(function() slider:SetSliderHandleColor({ R = 0, G = 0, B = 0, A = 0 }) end)
        end
        S.texts.glassValue = addText(S.panel, W - PAD - 56, gy + 19, 42, 24, "", 14, "textSecondary", { right = true })
        S.glassSlider = {
            slider = slider, fill = fill, thumb = thumb,
            sx = sx, sw = sw, trackY = trackY,
            min = 0.35, max = 0.95, value = S.glassOpacity or 0.72,
            firedValue = nil, lastFired = 0,
        }
        setText(S.texts.glassValue, (math.floor((S.glassOpacity or 0.72) * 100 + 0.5)) .. "%")
        refreshGlassSliderVisual()
        log("glass slider ready")
    end

    log("appearance page ready")

    S.texts.hotkeyHint = addText(S.panel, PAD + 2, 466, INNER - 4, 38, "", 13, "textSecondary", { wrap = true })
    -- =====================================================================
    -- PAGE 2 · 存档 / SAVES
    -- =====================================================================
    S.buildingPage = "saves"
    S.panel = S.pageCanvases.saves
    S.texts.savesHeading = addText(S.panel, PAD, 168, INNER, 24, "", 17, "textSecondary", { bold = true })
    S.texts.savesSub = addText(S.panel, PAD, 194, INNER, 36, "", 13, "textSecondary", { wrap = true })

    -- Notice capsule doubles as the confirmation prompt and last-result line.
    addImage(S.panel, PAD, 234, INNER, 38, 19, function(T) return saveNoticePalette(T).bg end)
    addImage(S.panel, PAD + 16, 249, 8, 8, 4, function(T) return saveNoticePalette(T).dot end)
    S.texts.saveNotice = addText(S.panel, PAD + 34, 242, INNER - 48, 24, "", 13,
        function(T) return saveNoticePalette(T).text end, {})

    S.texts.saveSlotTitle, S.texts.saveSlotLine, S.texts.saveSlotMeta, S.texts.saveSlotTime = {}, {}, {}, {}
    local CW, CH, CG = 276, 116, 12
    S.texts.saveSlotTitles, S.texts.saveSlotLines, S.texts.saveSlotMetas, S.texts.saveSlotTimes = {}, {}, {}, {}
    for slot = 1, 6 do
        local col, row = (slot - 1) % 2, math.floor((slot - 1) / 2)
        local sx, sy = PAD + col * (CW + CG), 280 + row * (CH + 6)
        local id = "save_slot_" .. slot
        addImage(S.panel, sx, sy, CW, CH, 20, function(T)
            if S.saveSelected == slot then return withAlpha(T.accent, 0.115) end
            local c = S.byId[id]
            if c and (c.hover or c.down) then return T.rowHover end
            return T.cardFill
        end)
        addOutline(S.panel, sx, sy, CW, CH, 20, "fieldStroke")
        addImage(S.panel, sx, sy + 22, 4, CH - 44, 2, function(T)
            local c = T.accent
            if S.saveSelected == slot then return c end
            return { R = c.R, G = c.G, B = c.B, A = 0 }
        end)
        addImage(S.panel, sx + 20, sy + 15, 20, 20, 10, function(T)
            if S.saveSelected == slot then return withAlpha(T.accent, 0.18) end
            return T.iconBg
        end)
        addImage(S.panel, sx + 26, sy + 21, 8, 8, 4, function(T)
            if S.saveSelected == slot then return T.accent end
            return T.textTertiary
        end)
        local title = addText(S.panel, sx + 48, sy + 12, CW - 62, 22, "", 15, "textPrimary", { bold = true })
        local line = addText(S.panel, sx + 22, sy + 40, CW - 40, 20, "", 13, "textSecondary", {})
        local meta = addText(S.panel, sx + 22, sy + 60, CW - 40, 18, "", 12, "textTertiary", {})
        local time = addText(S.panel, sx + 22, sy + 84, CW - 40, 18, "", 11, "textTertiary", {})
        S.texts.saveSlotTitles[slot], S.texts.saveSlotLines[slot] = title, line
        S.texts.saveSlotMetas[slot], S.texts.saveSlotTimes[slot] = meta, time
        addHit(id, sx, sy, CW, CH, function() M.RequestSelectSave(slot) end, { pressedScale = 0.995 })
    end

    local SBW, SBH, SBY = 132, 46, 658
    local saveDefs = {
        { id = "new", labelKey = "saveNewLabel" },
        { id = "load", labelKey = "saveLoadLabel" },
        { id = "overwrite", labelKey = "saveOverwriteLabel" },
        { id = "delete", labelKey = "saveDeleteLabel" },
    }
    local function saveOn(id)
        return S.saveEnabled and S.saveEnabled[id] == true
    end
    for i, def in ipairs(saveDefs) do
        local id = def.id
        local bx = PAD + (i - 1) * (SBW + 12)
        local bg = addImage(S.panel, bx, SBY, SBW, SBH, 15, function(T)
            local c = S.byId["save_" .. id]
            if not saveOn(id) then
                return T.saveDisabledBg
            end
            if id == "new" then
                if c and c.down then return T.accentPressed end
                if c and c.hover then return T.accentHover end
                return T.accent
            elseif id == "load" then
                if c and c.down then return T.saveLoadPressed end
                if c and c.hover then return T.saveLoadHover end
                return T.saveLoadBg
            elseif id == "overwrite" then
                if c and c.down then return T.saveOverwritePressed end
                if c and c.hover then return T.saveOverwriteHover end
                return T.saveOverwriteBg
            else
                if c and c.down then return T.saveDeletePressed end
                if c and c.hover then return T.saveDeleteHover end
                return T.saveDeleteBg
            end
        end)
        -- A hairline rim makes every enabled action read as a real button even
        -- over bright or coloured gameplay; disabled actions have no accent rim.
        local rim = addOutline(S.panel, bx, SBY, SBW, SBH, 15, function(T)
            if not saveOn(id) then return T.saveDisabledStroke end
            if id == "new" then return withAlpha(T.accent, 0.0) end
            if id == "load" then return T.saveLoadStroke end
            if id == "overwrite" then return T.saveOverwriteStroke end
            return T.saveDeleteStroke
        end)
        local label = addCenterText(S.panel, bx + SBW / 2, SBY + SBH / 2, "", 14, function(T)
            if not saveOn(id) then return T.saveDisabledText end
            if id == "new" then return T.accentText end
            if id == "load" then return T.saveLoadText end
            if id == "overwrite" then return T.saveOverwriteText end
            return T.saveDeleteText
        end, true)
        S.texts[def.labelKey] = label
        addHit("save_" .. id, bx, SBY, SBW, SBH, function() M.RequestSaveAction(id) end, {
            enabled = function() return saveOn(id) end,
            scaleWidgets = { bg, rim, label }, pressedScale = 0.96,
        })
    end
    S.texts.savesHint = addText(S.panel, PAD, 712, INNER, 50, "", 12, "textTertiary", { wrap = true })

    -- Footer + header drag live on the root panel, above all three pages.
    S.buildingPage = nil
    S.panel = panelRoot
    addImage(S.panel, PAD, 790, INNER, 1, 0, "divider")
    S.texts.footer = addText(S.panel, PAD + 2, 796, INNER - 150, 16, "", 12, "textTertiary", {})
    S.texts.version = addText(S.panel, W - PAD - 175, 796, 173, 16, "TJ20Plus · v4.0.1", 12, "textTertiary", { right = true })

    -- Header drag surface: title/subtitle area, stopping before the close
    -- button and the quick-action strip. invisible to the eye, not to input.
    addHit("drag", 0, 0, W - 78, 90, function() end, { clickable = false })

    root:AddToViewport(1005)
    root:SetVisibility(1) -- collapsed until the first open
    log("root added to viewport")
    S.built = true
    S.lastTarget = nil
    applyPage()
    log("initial page=" .. tostring(S.page))
    S.updatePlacement()
    applyBindings(S.tokens)
    log(string.format("built: %d controls, %d bindings, viewport %dx%d", #S.controls, #S.bindings,
        math.floor(tonumber(S.vw) or 0), math.floor(tonumber(S.vh) or 0)))
end

---------------------------------------------------------------------------
-- Runtime helpers exposed to the controller
---------------------------------------------------------------------------

local function getViewport()
    local vw, vh = 1568, 1047
    local ok, res = pcall(function()
        local pc = UEHelpers.GetPlayerController()
        return pc:GetViewportSize()
    end)
    if ok and res and type(res.X) == "number" and type(res.Y) == "number" and res.X > 0 and res.Y > 0 then
        vw, vh = res.X, res.Y
    end
    return vw, vh
end

--- Read the game's own text-size setting so the panel scales with it.
--- TJSettings.ini lives under %LOCALAPPDATA%\TrashJet\Saved\Config\TJSettings.ini
--- and exposes a plain `HudScale` float (default 1.0).
local function readHudScale()
    local ok, scale = pcall(function()
        local base = os.getenv("LOCALAPPDATA")
        if not base or base == "" then return 1.0 end
        local path = base .. "\\TrashJet\\Saved\\Config\\TJSettings.ini"
        local f = io.open(path, "rb")
        if not f then return 1.0 end
        local txt = f:read("*a")
        f:close()
        local n = tonumber(txt:match("HudScale%s*=%s*([%d%.]+)"))
        if not n or n <= 0 then return 1.0 end
        if n > 4 then n = 4 end
        return n
    end)
    if not ok then return 1.0 end
    return scale
end

--- Baseline fit (native resolution + game HudScale) times the user's size
--- slider. The top slider strip (x 338..590, y up to 156) is clamped to stay
--- completely on-screen at any scale; the rest of the panel may overflow and
--- can be explored by dragging the header.
function S.updatePlacement(quiet)
    if not S.built then return end
    local vw, vh = getViewport()
    S.vw, S.vh = vw, vh
    local margin = vw >= 1400 and 44 or math.max(12, vw * 0.025)
    local fit = math.min(1, (vh - 20) / H, (vw - margin * 2) / W)
    if fit < 0.2 then fit = 0.2 end
    local hud = S.hudScale or readHudScale()
    S.hudScale = hud
    S.fitScale = fit
    local ui = clamp(tonumber(S.uiScale) or 1.0, 0.2, 3.0)
    S.uiScale = ui
    local base = fit * hud * ui
    S.baseScale = base
    -- Keep the entire panel on-screen whenever it fits. Only once it is larger
    -- than the viewport (roughly >247% wide / >124% tall here) fall back to
    -- guaranteeing that the top size-slider strip remains reachable.
    local spanW, spanH = W * base, H * base
    local leftMin, leftMax, topMin, topMax
    if spanW <= vw - 32 then
        leftMin, leftMax = 16, vw - 16 - spanW
    else
        leftMin = 16 - 338 * base
        leftMax = math.max(leftMin, vw - 16 - 590 * base)
    end
    if spanH <= vh - 16 then
        topMin, topMax = 16, vh - 16 - spanH
    else
        topMin = 0
        topMax = math.max(topMin, vh - 156 * base)
    end
    local left, top
    if S.hasMoved then
        left, top = S.customX, S.customY
    else
        left = vw - margin - W * base
        top = vh / 2 - (H * base) / 2
    end
    left = clamp(left, leftMin, leftMax)
    top = clamp(top, topMin, topMax)
    if S.hasMoved then
        S.customX, S.customY = left, top
    end
    S.visualLeft, S.visualTop = left, top
    local slot = S.panel.Slot
    if slot then
        -- Render scale pivots at the centre (0.5, 0.5); compensate the slot
        -- so (left, top) is the true visual top-left at the resting scale.
        slot:SetPosition({ X = left - W / 2 + (W * base) / 2, Y = top - H / 2 + (H * base) / 2 })
        slot:SetSize({ X = W, Y = H })
    end
    if not quiet then
        log(string.format("viewport %dx%d, fit %.3f hud %.3f ui %.2f scale %.3f, top-left (%.1f,%.1f) moved=%s",
            vw, vh, fit, hud, ui, base, left, top, tostring(S.hasMoved)))
    end
end

function M.SetPage(id, quiet)
    if not id or not S.pageCanvases or not S.pageCanvases[id] then return false end
    local changed = S.page ~= id
    S.page = id
    applyPage()
    if changed and not quiet and S.onPageChanged then pcall(S.onPageChanged, id) end
    return true
end

function M.GetPage() return S.page end

function M.RequestSelectSave(id)
    if S.onSaveSelect then pcall(S.onSaveSelect, math.floor(tonumber(id) or 0)) end
end

function M.RequestSaveAction(id)
    if id ~= "new" and id ~= "load" and id ~= "overwrite" and id ~= "delete" then return end
    if S.onSaveAction then pcall(S.onSaveAction, id) end
end

function M.SetInputValue(n)
    if not S.built or not S.edit then return end
    local text = tostring(n)
    setText(S.edit, text)
    S.lastTarget = tonumber(n)
end

function M.GetInputValue()
    if not S.built or not S.edit then return "" end
    local ok, text = pcall(Options.GetWidgetPlainText, S.edit)
    if not ok then return "" end
    return text
end

function M.AdjustInput(delta)
    local raw = M.GetInputValue()
    local n = tonumber(raw and raw:match("-?%d+") or "")
    if not n then n = (S.view and S.view.target) or 20 end
    n = clamp(math.floor(n + 0.5) + delta, 6, 20)
    M.SetInputValue(n)
    if S.view then S.view.target = n end
    -- Do not apply automatically: the user can keep adjusting and then press Apply.
    -- Update the status capsule to feel responsive without touching the helper.
    if S.onInputChanged then S.onInputChanged(n) end
end

function M.RequestApply()
    if S.onApply then S.onApply(M.GetInputValue()) end
end

function M.RequestReset()
    if S.onReset then S.onReset() end
end

function M.RequestCycleLanguage()
    if S.onCycleLanguage then S.onCycleLanguage() end
end

function M.RequestCycleTheme()
    if S.onCycleTheme then S.onCycleTheme() end
end

function M.RequestHotkey()
    if S.onHotkeyButton then S.onHotkeyButton() end
end

function M.IsOpen()
    return S.open or S.closing
end

function M.IsCapturing()
    return Input.IsCapturingKey()
end

function M.SetKey(name)
    if not Input.IsSupportedHotkey(name) then return false end
    Input.SetToggleKeyName(name)
    return true
end

function M.IsSupportedHotkey(name) return Input.IsSupportedHotkey(name) end
function M.BeginKeyCapture() return Input.BeginKeyCapture() end
function M.EndKeyCapture() return Input.EndKeyCapture() end
function M.PollCapturedKey() return Input.PollCapturedKey() end
function M.GetKeyName() return Input.GetToggleKeyName() end

local function fmtNum(x)
    if type(x) == "number" then return string.format("%.3f", x) end
    return tostring(x)
end

local function dumpWidget(name, w)
    local parts = {}
    parts[#parts + 1] = "valid=" .. tostring(w ~= nil and w ~= false)
    if w then
        pcall(function() parts[#parts + 1] = "vis=" .. tostring(w:GetVisibility()) end)
        pcall(function() parts[#parts + 1] = "isVis=" .. tostring(w:IsVisible()) end)
        pcall(function() parts[#parts + 1] = "opacity=" .. fmtNum(w:GetRenderOpacity()) end)
        pcall(function()
            local rt = w:GetRenderTransform()
            parts[#parts + 1] = "scale=" .. fmtNum(rt.Scale.X) .. "," .. fmtNum(rt.Scale.Y)
        end)
        pcall(function()
            local slot = w.Slot
            if slot then
                local p = slot:GetPosition()
                local s = slot:GetSize()
                parts[#parts + 1] = "pos=" .. fmtNum(p.X) .. "," .. fmtNum(p.Y) .. " size=" .. fmtNum(s.X) .. "x" .. fmtNum(s.Y)
            end
        end)
    end
    return name .. "{" .. table.concat(parts, " ") .. "}"
end

function M.DumpState()
    log(dumpWidget("root", S.root))
    log(dumpWidget("panel", S.panel))
    if S.texts and S.texts.title then
        local txt = "?"
        pcall(function() txt = tostring(S.texts.title:GetText()) end)
        local color = "?"
        pcall(function()
            local c = S.texts.title:GetColorAndOpacity()
            if c and c.SpecifiedColor then
                color = string.format("rgb(%.2f,%.2f,%.2f,%.2f)", c.SpecifiedColor.R or 0, c.SpecifiedColor.G or 0, c.SpecifiedColor.B or 0, c.SpecifiedColor.A or 0)
            end
        end)
        log("title{" .. dumpWidget("", S.texts.title):gsub("^{", ""):gsub("}$", "") .. " text='" .. tostring(txt) .. "' color=" .. color .. "}")
    end
    log(dumpWidget("glass", S.glass))
end

function M.Open()
    if S.open then return end
    S.closing = false
    S.open = true
    S.built = S.built or false
    if not S.built then build() end
    S.updatePlacement()
    S.animStart = os.clock()
    S.openFromAlpha = 0.8
    -- The game tears down its own menu layer during screen transitions. A
    -- UUserWidget that was attached in the main menu can be removed from the
    -- viewport when a flight starts; re-attach on every open before showing.
    local inViewport = nil
    pcall(function() inViewport = S.root:IsInViewport() end)
    log("open inViewport=" .. tostring(inViewport))
    if inViewport ~= true then
        pcall(function() S.root:RemoveFromViewport() end)
        local ok, err = pcall(function() S.root:AddToViewport(1005) end)
        if not ok then log("re-attach failed: " .. tostring(err)) end
    end
    applyPage()
    S.root:SetVisibility(0)
    -- Show immediately (never rely solely on the 16 ms tick for visibility),
    -- then let the tick ease the small-scale/slide/fade in.
    S.alpha = 0.8
    pcall(function()
        S.panel:SetRenderOpacity(0.8)
        local sc = (S.baseScale or 1) * 0.96
        S.panel:SetRenderScale({ X = sc, Y = sc })
        S.panel:SetRenderTranslation({ X = 0, Y = 14 })
    end)
    InputMode.SetActive(true)
    InputMode.Reclaim()
    if S.onOpen then pcall(S.onOpen) end
    if not S.dumped then
        S.dumped = true
        M.DumpState()
    end
    log("opened")
end

function M.Close()
    if not S.open then return end
    S.open = false
    S.closing = true
    S.closeStart = os.clock()
    S.closeFromAlpha = S.alpha or 1
    if S.dragging and S.byId and S.byId.drag then
        pcall(function() S.byId.drag.widget:ReleaseMouseCapture() end)
    end
    S.dragging = false
    local us = S.sizeSlider
    if us and us.dragging then
        us.dragging = false
        us.dragLeft, us.dragWidth = nil, nil
        us.dragPointerX, us.dragPointerY = nil, nil
        us.guardUntil = os.clock() + 0.25
        writeNativeUiSlider(us)
        if us.slider then
            pcall(function() us.slider:ReleaseMouseCapture() end)
        end
    end
    pcall(Input.ClearClickState)
    if S.onClose then pcall(S.onClose) end
    log("closing")
end

function M.Toggle()
    if M.IsOpen() then M.Close() else M.Open() end
end

--- view: {
---   lang, themeMode, systemTheme, target, applying, capturing,
---   statusText, statusTone, liveText, hotkeyKey, hotkeyHint, versionText
--- } plus localized strings by key.
function M.Refresh(view)
    if not view then return end
    S.view = view
    if view.uiScale ~= nil then
        local u = tonumber(view.uiScale)
        if u == nil then u = 1.0 end
        u = clamp(u, 0.2, 3.0)
        if math.abs(u - (S.uiScale or 1.0)) > 0.0005 then
            S.uiScale = u
            if S.sizeSlider then
                pcall(function() S.sizeSlider.slider:SetValue(u) end)
                S.sizeSlider.value = u
                S.sizeSlider.firedValue = u
                refreshSliderVisual(S.sizeSlider)
            end
            if S.built then S.updatePlacement(true) end
        end
    end
    if view.glassOpacity ~= nil then
        local g = tonumber(view.glassOpacity)
        if g == nil then g = 0.72 end
        g = clamp(g, 0.35, 0.95)
        if math.abs(g - (S.glassOpacity or 0.72)) > 0.0005 then
            S.glassOpacity = g
            if S.glassSlider then
                pcall(function() S.glassSlider.slider:SetValue(g) end)
                S.glassSlider.value = g
                S.glassSlider.firedValue = g
                refreshGlassSliderVisual()
            end
        end
    end
    if S.applyCallbacksSet then
        S.applyCallbacksSet = false
    end
    if not S.built then
        local target = view.themeMode == "auto" and (view.systemTheme or "light") or view.themeMode
        if THEMES[target] then S.targetTheme = target end
    end
    if S.built then
        -- Theme mode -> effective theme.  Auto follows the detected OS theme.
        local target = view.themeMode == "auto" and (view.systemTheme or "light") or view.themeMode
        if not THEMES[target] then target = "light" end
        if target ~= S.targetTheme then
            S.themeFrom = S.tokens
            S.themeTo = THEMES[target]
            S.themeStarted = os.clock()
            S.themeAnimating = true
            S.targetTheme = target
        end
        -- Sync the actual editable text only when the controller's applied
        -- target changed.  Never overwrite what the player is typing.
        if view.target ~= nil and S.lastTarget ~= view.target then
            M.SetInputValue(view.target)
            S.lastTarget = view.target
        end
        S.texts.title:SetText(FText(view.title or "TJ20Plus"))
        setText(S.texts.subtitle, view.subtitle)
        setText(S.texts.quick_reduce, view.quickReduce)
        setText(S.texts.quick_increase, view.quickIncrease)
        setText(S.texts.quick_reset, view.quickReset)
        setText(S.texts.quick_language, view.quickLanguage)
        setText(S.texts.section1, view.capacityHeading)
        setText(S.texts.capacityTitle, view.limitLabel)
        setText(S.texts.capacitySub, view.liveText)
        setText(S.texts.applyLabel, view.applyLabel)
        setText(S.texts.resetLabel, view.resetLabel)
        setText(S.texts.status, view.statusText)
        setText(S.texts.capacityHint, view.capacityHint)
        setText(S.texts.section2, view.settingsHeading)
        setText(S.texts.themeTitle, view.themeLabel)
        setText(S.texts.themeValue, view.themeValue)
        setText(S.texts.languageTitle, view.languageLabel)
        setText(S.texts.languageValue, view.languageValue)
        setText(S.texts.hotkeyTitle, view.hotkeyLabel)
        setText(S.texts.hotkeyValue, view.hotkeyValue)
        setText(S.texts.uiSizeTitle, view.uiSizeLabel)
        setText(S.texts.uiSizeValue, view.uiSizeValue)
        setText(S.texts.glassTitle, view.glassLabel)
        setText(S.texts.glassValue, view.glassValue)
        setText(S.texts.hotkeyHint, view.hotkeyHint)
        setText(S.texts.footer, view.footer)
        if view.versionText then setText(S.texts.version, view.versionText) end
        -- Save page (optional fields keep this module usable with older views).
        setText(S.texts.tab_multiplayer, view.tabMultiplayer or "Play")
        setText(S.texts.tab_saves, view.tabSaves or "Saves")
        setText(S.texts.tab_appearance, view.tabAppearance or "Look")
        if S.texts.quickHeading then setText(S.texts.quickHeading, view.quickHeading or "") end
        if S.texts.savesHeading then setText(S.texts.savesHeading, view.savesHeading or "") end
        if S.texts.savesSub then setText(S.texts.savesSub, view.savesSub or "") end
        if S.texts.saveNotice then setText(S.texts.saveNotice, view.saveNotice or "") end
        S.saveNoticeTone = view.saveNoticeTone or "info"
        if view.saveSelected ~= nil then S.saveSelected = math.floor(tonumber(view.saveSelected) or 1) end
        S.saveEnabled = view.saveEnabled or {}
        if S.texts.saveNewLabel then
            local sm = view.saveLabels or {}
            setText(S.texts.saveNewLabel, sm.new or "")
            setText(S.texts.saveLoadLabel, sm.load or "")
            setText(S.texts.saveOverwriteLabel, sm.overwrite or "")
            setText(S.texts.saveDeleteLabel, sm.delete or "")
            setText(S.texts.savesHint, view.savesHint or "")
            for i = 1, 6 do
                local d = view.saveSlots and view.saveSlots[i] or {}
                setText(S.texts.saveSlotTitles[i], d.title or "")
                setText(S.texts.saveSlotLines[i], d.line or "")
                setText(S.texts.saveSlotMetas[i], d.meta or "")
                setText(S.texts.saveSlotTimes[i], d.time or "")
            end
        end
        applyBindings(S.tokens)
    end
end

--- Install input and schedule the animation/poll loop.
--- callbacks: onOpen, onClose, onApply(text), onReset, onCycleLanguage,
---            onCycleTheme, onHotkeyButton, onInputChanged(n), log
function M.Init(opts)
    opts = opts or {}
    S.log = opts.log
    S.onOpen = opts.onOpen
    S.onClose = opts.onClose
    S.onApply = opts.onApply
    S.onReset = opts.onReset
    S.onCycleLanguage = opts.onCycleLanguage
    S.onCycleTheme = opts.onCycleTheme
    S.onHotkeyButton = opts.onHotkeyButton
    S.onGlassOpacityChanged = opts.onGlassOpacityChanged
    S.onUiScaleChanged = opts.onUiScaleChanged
    S.onUiPositionChanged = opts.onUiPositionChanged
    S.onInputChanged = opts.onInputChanged
    S.onPageChanged = opts.onPageChanged
    S.onSaveSelect = opts.onSaveSelect
    S.onSaveAction = opts.onSaveAction
    S.uiScale = clamp(tonumber(opts.uiScale) or 1.0, 0.2, 3.0)
    S.hotkey = opts.hotkey or "F3"
    pcall(InputMode.Bind, {
        getMenuRoot = function() return S.root end,
        getIgnoreLook = function() return false end,
        isMenuOpen = function() return S.open end,
        getCursorMode = function() return "engine" end,
    })
    local ok, err = pcall(Input.Install, {
        backend = "engine",
        keyName = S.hotkey,
        consoleCommand = "tj20plus",
        onToggle = function() M.Toggle() end,
        onOpen = function() M.Open() end,
        onClose = function() M.Close() end,
        isMenuOpen = function() return S.open or S.closing end,
    })
    if not ok then log("Input.Install failed: " .. tostring(err)) end
    -- Build immediately so the first F3 press has no construction hitch.
    S.page = opts.page or S.page or "multiplayer"
    if not S.pageCanvases[S.page] then S.page = "multiplayer" end
    S.targetTheme = THEMES.dark and "light" or "light"
    if not S.built then build() end
    S.root:SetVisibility(1)

    -- 16 ms in-game tick: animation, theme interpolation, pressed feedback.
    LoopInGameThreadWithDelay(16, function()
        local ok, err = pcall(function()
            local now = os.clock()
            if not S.tickAliveLogged then
                S.tickAliveLogged = true
                log("tick alive")
            end
            -- Follow the game's text-size setting and window size while the
            -- panel is open, so the glass UI rescales live with both.
            if S.open then
                -- If the game swaps its menu layer while the panel is open
                -- (e.g. menu -> in-flight airport), put our widget back.
                local vpCheck = S.lastVpCheck or 0
                if now - vpCheck >= 0.5 then
                    S.lastVpCheck = now
                    local inVp = nil
                    pcall(function() inVp = S.root:IsInViewport() end)
                    if inVp == false then
                        local okAttach, errAttach = pcall(function() S.root:AddToViewport(1005) end)
                        log("tick re-attach " .. tostring(okAttach) .. " " .. tostring(errAttach))
                    end
                end
                local check = S.lastHudCheck or 0
                if now - check >= 0.5 then
                    S.lastHudCheck = now
                    local hud = readHudScale()
                    local vw, vh = getViewport()
                    if hud ~= S.hudScale or vw ~= S.vw or vh ~= S.vh then
                        S.hudScale = hud
                        S.updatePlacement()
                    end
                end
            end
            if S.themeAnimating and S.themeTo then
                local t = clamp((now - S.themeStarted) / 0.24, 0, 1)
                local e = easeOutCubic(t)
                S.tokens = mix(S.themeFrom, S.themeTo, e)
                applyBindings(S.tokens)
                if S.built and S.blur then
                    pcall(function() S.blur:SetBlurStrength(S.tokens.blurStrength) end)
                end
                if t >= 1 then
                    S.tokens = deepCopy(S.themeTo)
                    S.themeAnimating = false
                    applyBindings(S.tokens)
                end
            end
            if S.open and not S.closing then
                pollControls()
                pollGlassSlider(now)
                pollUiSizeSlider(now)
                pollDrag()
                local t = clamp((now - S.animStart) / 0.22, 0, 1)
                local e = easeOutCubic(t)
                local sc = (S.baseScale or 1) * (0.96 + 0.04 * e)
                S.alpha = 0.8 + 0.2 * e
                S.panel:SetRenderOpacity(S.alpha)
                S.panel:SetRenderScale({ X = sc, Y = sc })
                S.panel:SetRenderTranslation({ X = 0, Y = 14 * (1 - e) })
            elseif S.closing then
                local t = clamp((now - S.closeStart) / 0.16, 0, 1)
                local e = easeInCubic(t)
                local sc = (S.baseScale or 1) * (1 - 0.035 * e)
                local alpha = (S.closeFromAlpha or 1) * (1 - e)
                S.alpha = alpha
                S.panel:SetRenderOpacity(alpha)
                S.panel:SetRenderScale({ X = sc, Y = sc })
                S.panel:SetRenderTranslation({ X = 0, Y = 6 * e })
                if t >= 1 then
                    S.closing = false
                    S.open = false
                    S.alpha = 0
                    S.root:SetVisibility(1)
                    S.panel:SetRenderOpacity(0)
                    for i = 1, #S.controls do
                        S.controls[i].hover = false
                        S.controls[i].down = false
                    end
                    applyBindings(S.tokens)
                    InputMode.SetActive(false, 0)
                    log("closed")
                end
            end
            updateButtonVisuals(now)
        end)
        if not ok then log("tick error: " .. tostring(err)) end
    end)
    log("init done, hotkey=" .. tostring(S.hotkey))
end

-- Return a copy for diagnostics/tests.
function M.Themes()
    return deepCopy(THEMES)
end

return M
