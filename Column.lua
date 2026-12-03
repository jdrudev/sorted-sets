--[[ Sorted Sets: Column.lua

Adds the Set column to Sorted through its public API (LibStub "Sorted.").

Each item's set names are read with C_Container.GetContainerItemEquipmentSetInfo
and kept on Sorted's own item data, so the column also works for alts and for
the bank while it's closed. Sorted reruns our data function when an item
changes; when sets change we ask it to rerun it for every slot.
]]

local _, ns = ...

-- From before the rename. Sorted saves which columns are on by this key, and the jdru* item
-- fields below are saved by Sorted too: changing either would lose them. Players never see them.
local KEY = "JDRU_SORTED_SETS"
local UNKNOWN_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"

local Sorted = LibStub and LibStub("Sorted.", true)
if not Sorted or not Sorted.AddItemColumn then
    ns.Print("needs Sorted, which isn't loaded.")
    return
end

local GetSetInfo = C_Container and C_Container.GetContainerItemEquipmentSetInfo
if not GetSetInfo then
    ns.Print("this game version can't tell which items are in a set.")
    return
end

local bankOpen = false

-- Set name -> icon, for this character's sets. Read once, then kept until the sets
-- change (EQUIPMENT_SETS_CHANGED below), rather than for every item on every refresh.
local icons

local function ReadIcons()
    icons = {}
    local ES = C_EquipmentSet
    if not (ES and ES.GetEquipmentSetIDs and ES.GetEquipmentSetInfo) then return end
    local ok, ids = pcall(ES.GetEquipmentSetIDs)
    if not ok or type(ids) ~= "table" then return end
    for _, id in ipairs(ids) do
        local ok2, setName, icon = pcall(ES.GetEquipmentSetInfo, id)
        setName, icon = ok2 and ns.Plain(setName), ok2 and ns.Plain(icon)
        if type(setName) == "string" and icon then icons[setName] = icon end
    end
end

local function SetIcon(name)
    if not icons then ReadIcons() end
    local icon = icons[name]
    if not next(icons) then icons = nil end -- none read yet (sets still loading): try again next time
    return icon
end

-- The set names in "A, B" as a list
local function SplitNames(list)
    local names = {}
    for name in list:gmatch("[^,]+") do
        name = strtrim(name)
        if name ~= "" then names[#names + 1] = name end
    end
    return names
end

-- Bags 0 to NUM_BAG_SLOTS can always be read; bank slots only while the bank is open
local function CanRead(bag)
    if type(bag) ~= "number" then return false end
    if bag >= 0 and bag <= (NUM_BAG_SLOTS or 4) then return true end
    return bankOpen
end

-- Fills in jdruSets (the names), jdruSetCount and jdruSetIcon on Sorted's item data
local function AddData(item)
    if not item or not CanRead(item.bag) or not item.slot then return end
    if not item.link then
        item.jdruSets, item.jdruSetCount, item.jdruSetIcon = nil, nil, nil
        return
    end
    local ok, inSet, list = pcall(GetSetInfo, item.bag, item.slot)
    inSet, list = ok and ns.Plain(inSet), ok and ns.Plain(list)
    if inSet ~= true or type(list) ~= "string" then
        item.jdruSets, item.jdruSetCount, item.jdruSetIcon = nil, nil, nil
        return
    end
    local names = SplitNames(list)
    if #names == 0 then
        item.jdruSets, item.jdruSetCount, item.jdruSetIcon = nil, nil, nil
        return
    end
    item.jdruSets = table.concat(names, ", ")
    item.jdruSetCount = #names
    item.jdruSetIcon = SetIcon(names[1]) or item.jdruSetIcon
end

local function CreateElement(f)
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetPoint("CENTER")
    f.icon:SetSize(16, 16)
    f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    f.more = f:CreateFontString(nil, "OVERLAY", "SortedFont")
    f.more:SetPoint("BOTTOMLEFT", f.icon, "BOTTOMRIGHT", 1, -1)
    f.more:SetTextColor(1, 0.82, 0)
end

local function UpdateElement(f, data)
    if not data.jdruSets then
        f.icon:Hide()
        f.more:SetText("")
        return
    end
    f.icon:SetTexture(data.jdruSetIcon or UNKNOWN_ICON)
    f.icon:SetDesaturated(data.filtered and true or false)
    f.icon:SetAlpha(data.filtered and 0.5 or 1)
    f.icon:Show()
    local extra = (data.jdruSetCount or 1) - 1
    f.more:SetText(extra > 0 and ("+" .. extra) or "")
end

local function UpdateIcon(f, iconSize)
    local size = math.max(10, math.floor((iconSize or 20) * 0.8))
    f.icon:SetSize(size, size)
end

local function SortBySet(asc, a, b)
    return Sorted.Sort(not asc, a.jdruSets, b.jdruSets, a, b)
end

local ok, err = pcall(function()
    Sorted:AddItemColumn(KEY, "Equipment Set (Set)", 32, CreateElement, UpdateElement, UpdateIcon)
    Sorted:AddSortMethod(KEY, "Set", SortBySet, true)
    Sorted:AddDataToItem(KEY, AddData)
end)
if not ok then
    ns.Print("couldn't add the column to Sorted: " .. tostring(err))
    return
end

-- Rerun AddData for every slot once things settle after a change
local pending = false
local function Refresh()
    if pending then return end
    pending = true
    C_Timer.After(0.3, function()
        pending = false
        local ok2, err2 = pcall(Sorted.UpdateColumn, KEY)
        if not ok2 then ns.Print("couldn't update the column: " .. tostring(err2)) end
    end)
end

local ev = CreateFrame("Frame")
ns.RegisterEvents(ev, "PLAYER_ENTERING_WORLD", "EQUIPMENT_SETS_CHANGED", "BANKFRAME_OPENED", "BANKFRAME_CLOSED")
ev:SetScript("OnEvent", function(_, event)
    if event == "BANKFRAME_OPENED" then
        bankOpen = true
    elseif event == "BANKFRAME_CLOSED" then
        bankOpen = false
        return
    elseif event == "EQUIPMENT_SETS_CHANGED" or event == "PLAYER_ENTERING_WORLD" then
        icons = nil -- read again on next use
    end
    Refresh()
end)
