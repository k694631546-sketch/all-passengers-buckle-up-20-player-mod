--[[
  ModMenu widget: separator
]]

local Separator = {}
Separator.type = "separator"

function Separator.validate(_item, _sectionId, _index)
    -- no fields required
end

function Separator.build(ctx)
    local umg = ctx.umg
    local colors = ctx.config.colors
    local before = umg.AddSpacer(ctx.contentBox, ctx.namePrefix .. "_SepBefore", 6)
    local line = umg.Construct("/Script/UMG.Border", ctx.contentBox, ctx.namePrefix .. "_Line")
    pcall(function()
        line:SetBrushColor(colors.confirmDivider)
        line:SetPadding({ Left = 0, Top = 0, Right = 0, Bottom = 0 })
    end)
    local ink = umg.Construct("/Script/UMG.Spacer", line, ctx.namePrefix .. "_Ink")
    pcall(function()
        ink:SetSize({ X = 1, Y = 2 })
        line:SetContent(ink)
    end)
    local lineSlot = ctx.contentBox:AddChildToVerticalBox(line)
    pcall(function()
        lineSlot:SetHorizontalAlignment(0)
        lineSlot:SetSize({ SizeRule = 0, Value = 0.0 })
    end)
    umg.AddSpacer(ctx.contentBox, ctx.namePrefix .. "_SepAfter", 8)
end

return Separator
