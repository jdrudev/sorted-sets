--[[ Sorted Sets: Options.lua

The page under Options > AddOns > Sorted Sets: what the addon does, how to
turn the column on, and the Sets category to import into Sorted. Uses the Settings API when the client has it, else the old
Interface Options.
]]

local addonName, ns = ...

local category -- Settings category, for ns.OpenOptions

local function Text(parent, font, anchor, y, text)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, y)
    fs:SetJustifyH("LEFT")
    fs:SetText(text)
    return fs
end

local function Build()
    local f = CreateFrame("Frame")
    f.name = ns.TITLE

    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetSize(40, 40)
    icon:SetPoint("TOPLEFT", 16, -16)
    icon:SetTexture(ns.ADDON_ICON)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, -2)
    local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local version = get and get(addonName, "Version")
    -- the release tag, e.g. "v0.1.0"; a local copy still has the packager's placeholder
    version = version and (version:find("@") and "dev" or "v" .. version:gsub("^v", ""))
    title:SetText(ns.TITLE .. (version and ("  |cff999999" .. version .. "|r") or ""))
    Text(f, "GameFontDisableSmall", title, -4, ns.TAGLINE)

    local desc = Text(f, "GameFontHighlight", icon, -14, ns.DESCRIPTION)
    desc:SetPoint("RIGHT", f, "RIGHT", -24, 0)

    local how = Text(f, "GameFontNormal", desc, -18, "Turning the column on")
    local column = Text(f, "GameFontHighlight", how, -8,
        "Open your bags, right-click a column heading and tick |cffffd100Equipment Set (Set)|r under Columns.")

    -- the Sets category: Sorted can't take one from an addon, so the player imports it
    local cat = Text(f, "GameFontNormal", column, -18, "A Sets category for Sorted")
    local copy = Text(f, "GameFontHighlight", cat, -8,
        "Copy this, then in Sorted's settings go to |cffffd100Categories > Import|r.")
    local box = ns.CopyBox(f, 420)
    box:SetPoint("TOPLEFT", copy, "BOTTOMLEFT", 6, -6) -- the box's border art reaches past its left edge
    local after = Text(f, "GameFontHighlight", copy, -36,
        "Then move Sets above Armor and Weapons, and group your bags by Category.")
    after:SetPoint("RIGHT", f, "RIGHT", -24, 0)
    return f
end

local function Register()
    local panel = Build()
    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        category = Settings.RegisterCanvasLayoutCategory(panel, ns.TITLE)
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
        category = panel
    end
end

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

local ev = CreateFrame("Frame")
ns.RegisterEvents(ev, "PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    local ok, err = pcall(Register)
    if not ok then ns.Print("couldn't add the options page: " .. tostring(err)) end
end)
