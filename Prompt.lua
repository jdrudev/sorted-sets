--[[ Sorted Sets: Prompt.lua

Once per account, a few seconds after the first login with the addon: a small window
offering the Sets category to import into Sorted. Closing it in any way marks it seen
(SortedSetsDB.categoryPrompted); the options page keeps the string for later.
]]

local _, ns = ...

local SHOW_DELAY = 5 -- seconds after login, clear of the loading screen
local prompt

local function Seen()
    SortedSetsDB.categoryPrompted = true
end

local function Build()
    local f = CreateFrame("Frame", "SortedSetsPrompt", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    f:SetSize(420, 170)
    f:SetPoint("CENTER", 0, 140)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    if f.SetBackdrop then
        f:SetBackdrop({
            bgFile = "Interface\\FrameGeneral\\UI-Background-Rock",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 256, edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        f:SetBackdropBorderColor(1, 0.82, 0)
    end

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", 0, -14)
    title:SetText(ns.TITLE)

    local text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("TOPLEFT", 20, -36)
    text:SetPoint("RIGHT", -20, 0)
    text:SetJustifyH("LEFT")
    text:SetText("Want your set items grouped together in your bags? Copy this, then in Sorted's settings go to |cffffd100Categories > Import|r.")

    f.box = ns.CopyBox(f, 374)
    f.box:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 6, -8) -- the box's border art reaches past its left edge

    local after = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    after:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -38)
    after:SetPoint("RIGHT", -20, 0)
    after:SetJustifyH("LEFT")
    after:SetText("Then move Sets above Armor and Weapons, and group your bags by Category.")

    local done = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    done:SetSize(110, 22)
    done:SetPoint("BOTTOMRIGHT", -16, 14)
    done:SetText("Done")
    done:SetScript("OnClick", function() f:Hide() end)

    local options = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    options:SetSize(110, 22)
    options:SetPoint("RIGHT", done, "LEFT", -8, 0)
    options:SetText("Show options")
    options:SetScript("OnClick", function()
        f:Hide()
        if ns.OpenOptions then ns.OpenOptions() end
    end)

    -- Escape closes it, as it does other dialogs
    if UISpecialFrames then table.insert(UISpecialFrames, "SortedSetsPrompt") end
    f:SetScript("OnHide", function(self)
        -- also runs when the whole UI is hidden (Alt+Z, a cinematic) and when combat
        -- tucks it away: neither is closing it
        if not self:IsShown() and not ns.HidingForCombat then Seen() end
    end)
    f:Hide()
    ns.HideInCombat(f, function(frame)
        frame:Show()
        frame.box:SetFocus()
    end)
    return f
end

local function Show()
    if SortedSetsDB.categoryPrompted then return end
    prompt = prompt or Build()
    prompt:Show()
    prompt.box:SetFocus() -- selects the string, so Ctrl+C works straight away
end

local TryShow
local waiter = CreateFrame("Frame")
waiter:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    TryShow()
end)

function TryShow()
    if InCombatLockdown() then
        ns.RegisterEvents(waiter, "PLAYER_REGEN_ENABLED") -- after the fight
        return
    end
    local ok, err = pcall(Show)
    if not ok then ns.Print("couldn't show the Sets category window: " .. tostring(err)) end
end

local ev = CreateFrame("Frame")
ns.RegisterEvents(ev, "PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    if type(SortedSetsDB) ~= "table" then SortedSetsDB = {} end
    if SortedSetsDB.categoryPrompted then return end
    if C_Timer and C_Timer.After then C_Timer.After(SHOW_DELAY, TryShow) else TryShow() end
end)
