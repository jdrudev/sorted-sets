--[[ Sorted Sets: Core.lua

This addon's own setup: the description, the Sets category string and the copy box.
The shared helpers (ns.RegisterEvents, ns.Plain, ns.OpenOptions...) and the title,
tagline and icon from the .toc are in Shared.lua, which loads first. Every file gets
ns as the second value of "...".
]]

local _, ns = ...

-- The .toc's Notes (the tagline) already say it's an unofficial plugin for Sorted
ns.DESCRIPTION = "Adds a Set column to Sorted's bags: items saved in an equipment set show the set icon."

-- A "Sets" category in Sorted's own export format (Tooltip Search for "Equipment Sets").
-- Sorted's API can't add a category, so players paste this into Sorted's Categories > Import.
-- "version" is the export format Sorted wrote it in, not Sorted's addon version.
ns.CATEGORY_STRING = [=[{["attributes"]={["TOOLTIP"]={[1]={["str"]="Equipment Sets"}}},["name"]="Sets",["icon"]="ability_dualwield",["version"]="2.3.5"}]=]

---------------------------------------------------------------------------
-- The copy box: a read-only box holding ns.CATEGORY_STRING. Clicking it selects
-- the whole string, ready for Ctrl+C; anything typed puts the string back.
---------------------------------------------------------------------------
function ns.CopyBox(parent, width)
    local ok, box = pcall(CreateFrame, "EditBox", nil, parent, "InputBoxTemplate")
    if not ok then
        box = CreateFrame("EditBox", nil, parent)
        box:SetFontObject(ChatFontNormal)
    end
    box:SetSize(width, 22)
    box:SetAutoFocus(false)
    local function Reset(self)
        self:SetText(ns.CATEGORY_STRING)
        self:SetCursorPosition(0)
    end
    Reset(box)
    box:SetScript("OnTextChanged", function(self, userInput)
        if userInput then Reset(self); self:HighlightText() end
    end)
    box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    box:SetScript("OnEditFocusLost", function(self) self:HighlightText(0, 0) end)
    box:SetScript("OnMouseUp", function(self) self:HighlightText() end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    return box
end
