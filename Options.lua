--[[ Sorted Sets: Options.lua

The page under Options > AddOns > Sorted Sets: what the addon does, how to turn the
column on, and the Sets category to import into Sorted. Shared.lua adds it to the
game's options and opens it.
]]

local _, ns = ...

ns.RegisterOptions(function()
    local f = CreateFrame("Frame")
    local last = ns.OptionsHeader(f, ns.DESCRIPTION)

    last = ns.OptionsText(f, "GameFontNormal", last, -18, "Turning the column on")
    last = ns.OptionsText(f, "GameFontHighlight", last, -8,
        "Open your bags, right-click a column heading and tick |cffffd100Equipment Set (Set)|r under Columns.")

    -- the Sets category: Sorted can't take one from an addon, so the player imports it
    last = ns.OptionsText(f, "GameFontNormal", last, -18, "A Sets category for Sorted")
    local copy = ns.OptionsText(f, "GameFontHighlight", last, -8,
        "Copy this, then in Sorted's settings go to |cffffd100Categories > Import|r.")
    local box = ns.CopyBox(f, 420)
    box:SetPoint("TOPLEFT", copy, "BOTTOMLEFT", 6, -6) -- the box's border art reaches past its left edge
    ns.OptionsText(f, "GameFontHighlight", copy, -36,
        "Then move Sets above Armor and Weapons, and group your bags by Category.")
    return f
end)
