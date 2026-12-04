--[[ Shared.lua: the same file in every Jdru addon. Don't edit it in an addon:
change jdru-template/template/Shared.lua, then run jdru-template/sync.ps1.

Loaded first. Gives ns the addon's title, tagline, icon and version (read from
the .toc), the safe helpers, and the options page plumbing.
]]

local addonName, ns = ...

---------------------------------------------------------------------------
-- Who we are, from the .toc
---------------------------------------------------------------------------
local GetMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
local function Meta(field)
    local ok, v = pcall(GetMetadata, addonName, field)
    if ok and type(v) == "string" and v ~= "" then return v end
end

ns.TITLE = Meta("Title") or addonName
ns.TAGLINE = Meta("Notes") or ""
ns.ADDON_ICON = Meta("IconTexture") or "Interface\\Icons\\INV_Misc_QuestionMark"
ns.CHAT_PREFIX = "|cffffd100" .. ns.TITLE .. ":|r "

-- The release tag, e.g. "v0.1.0"; a local copy still has the packager's placeholder, so it's "dev"
do
    local version = Meta("Version")
    ns.VERSION = version and (version:find("@") and "dev" or "v" .. version:gsub("^v", "")) or nil
end
-- The title with the version after it, in grey
ns.TITLE_VERSION = ns.TITLE .. (ns.VERSION and "  |cff999999" .. ns.VERSION .. "|r" or "")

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

-- The same for one unit's events (UNIT_AURA, UNIT_HEALTH...): the game drops other
-- units' events before they reach Lua, which is far cheaper than filtering them.
function ns.RegisterUnitEvents(frame, unit, ...)
    local valid = C_EventUtils and C_EventUtils.IsEventValid
    local n = 0
    for i = 1, select("#", ...) do
        local e = select(i, ...)
        if (not valid or valid(e)) and pcall(frame.RegisterUnitEvent, frame, e, unit) then n = n + 1 end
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

-- Runs another addon's code (an LDB tooltip or click, a callback). If it fails, the
-- error goes to the error handler, so it's reported against that code, not this
-- addon, and this addon carries on. Returns true if it ran without error.
function ns.SafeCall(fn, ...)
    if type(fn) ~= "function" then return false end
    local ok, err = pcall(fn, ...)
    if not ok then geterrorhandler()(err) end
    return ok
end

---------------------------------------------------------------------------
-- Windows out of the way in combat: hidden when it starts, back when it ends.
-- Only for plain frames: a secure one can't be shown or hidden in combat.
---------------------------------------------------------------------------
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
-- The options page, under Options > AddOns. Options.lua builds it and hands
-- the builder to ns.RegisterOptions; every way in goes through ns.OpenOptions.
---------------------------------------------------------------------------
local category, buildOptions

-- A line of text under anchor. Returns it, to anchor the next one.
function ns.OptionsText(parent, font, anchor, y, text)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, y)
    fs:SetPoint("RIGHT", parent, "RIGHT", -24, 0)
    fs:SetJustifyH("LEFT")
    fs:SetText(text)
    return fs
end

-- The top of the page: icon, title and version, tagline, and the description if
-- given. Returns the last line, to anchor what follows.
function ns.OptionsHeader(f, description)
    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetSize(40, 40)
    icon:SetPoint("TOPLEFT", 16, -16)
    icon:SetTexture(ns.ADDON_ICON)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, -2)
    title:SetText(ns.TITLE_VERSION)
    local tagline = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    tagline:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    tagline:SetText(ns.TAGLINE)

    if description then return ns.OptionsText(f, "GameFontHighlight", icon, -14, description) end
    return icon
end

-- build() returns the page's frame. It runs once, at login.
function ns.RegisterOptions(build) buildOptions = build end

function ns.OpenOptions()
    if not category then return end
    if InCombatLockdown() then -- opening the panel is restricted in combat
        ns.Print("the options can't open in combat.")
        return
    end
    if Settings and Settings.OpenToCategory and category.GetID then
        Settings.OpenToCategory(category:GetID())
    elseif InterfaceOptionsFrame_OpenToCategory then
        InterfaceOptionsFrame_OpenToCategory(category)
        InterfaceOptionsFrame_OpenToCategory(category) -- the old panel needs it twice
    end
end

local optionsEvents = CreateFrame("Frame")
ns.RegisterEvents(optionsEvents, "PLAYER_LOGIN")
optionsEvents:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    if not buildOptions then return end
    local ok, err = pcall(function()
        local panel = buildOptions()
        panel.name = ns.TITLE
        if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
            category = Settings.RegisterCanvasLayoutCategory(panel, ns.TITLE)
            Settings.RegisterAddOnCategory(category)
        elseif InterfaceOptions_AddCategory then
            InterfaceOptions_AddCategory(panel)
            category = panel
        end
    end)
    if not ok then ns.Print("couldn't add the options page: " .. tostring(err)) end
end)
