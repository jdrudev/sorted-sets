--[[ Sorted Sets: Core.lua

The shared table (ns) and safe helpers. Every file gets ns as the second value of "...".
]]

local _, ns = ...

ns.TITLE = "Sorted Sets"
ns.TAGLINE = "Shows which items are saved in an equipment set, as a column in Sorted."
ns.DESCRIPTION = "An unofficial plugin for the Sorted bag addon. Adds a Set column: items saved in an equipment set show the set icon."
ns.ADDON_ICON = "Interface\\Icons\\INV_Shield_06" -- keep in step with the .toc IconTexture
ns.CHAT_PREFIX = "|cffffd100" .. ns.TITLE .. ":|r "

-- A "Sets" category in Sorted's own export format (Tooltip Search for "Equipment Sets").
-- Sorted's API can't add a category, so players paste this into Sorted's Categories > Import.
-- "version" is the export format Sorted wrote it in, not Sorted's addon version.
ns.CATEGORY_STRING = [=[{["attributes"]={["TOOLTIP"]={[1]={["str"]="Equipment Sets"}}},["name"]="Sets",["icon"]="ability_dualwield",["version"]="2.3.5"}]=]

---------------------------------------------------------------------------
-- Safe helpers
---------------------------------------------------------------------------
-- Register events safely. Registering an event Forever doesn't have is an error,
-- so unknown ones are skipped. Returns how many were registered. The combat log
-- is protected and that error can't be caught: never pass it.
function ns.RegisterEvents(frame, ...)
    local valid = C_EventUtils and C_EventUtils.IsEventValid
    local n = 0
    for i = 1, select("#", ...) do
        local e = select(i, ...)
        if valid then
            if valid(e) then frame:RegisterEvent(e); n = n + 1 end
        elseif pcall(frame.RegisterEvent, frame, e) then
            n = n + 1
        end
    end
    return n
end

-- A value that's safe to compare or print: nil if the game keeps it secret
function ns.Plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

-- Calls a game function that may be missing, fail or return a secret value.
-- Returns its first result, or nil.
function ns.Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if not ok then return nil end
    return ns.Plain(v)
end

function ns.Print(text) print(ns.CHAT_PREFIX .. text) end

-- Runs code that isn't ours (a callback). If it fails, the error goes to the error
-- handler and this addon carries on. Returns true if it ran without error.
-- (Reference copies: the new-wow-addon skill's template/Core.lua.)
function ns.SafeCall(fn, ...)
    if type(fn) ~= "function" then return false end
    local ok, err = pcall(fn, ...)
    if not ok then geterrorhandler()(err) end
    return ok
end

-- Windows out of the way in combat: hidden when it starts, back when it ends.
-- Only for plain frames: a secure one can't be shown or hidden in combat.
local combatWatched, combatHidden = {}, {}
ns.HidingForCombat = false -- true while windows are being hidden for combat: OnHide handlers check it

-- Watch a window. onRestore(frame), optional, reopens it instead of frame:Show(), and
-- may choose not to. A window opened during combat stays open.
function ns.HideInCombat(frame, onRestore)
    if combatWatched[frame] then return end
    combatWatched[frame] = onRestore or true
    frame:HookScript("OnShow", function(self) combatHidden[self] = nil end) -- opened again: not tucked away
end

local combatEvents = CreateFrame("Frame")
ns.RegisterEvents(combatEvents, "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED")
combatEvents:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then
        ns.HidingForCombat = true
        for f in pairs(combatWatched) do
            if f:IsShown() then
                pcall(f.Hide, f)
                combatHidden[f] = true
            end
        end
        ns.HidingForCombat = false
        return
    end
    for f in pairs(combatHidden) do
        combatHidden[f] = nil
        local restore = combatWatched[f]
        if not f:IsShown() then
            if type(restore) == "function" then ns.SafeCall(restore, f) else f:Show() end
        end
    end
end)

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
