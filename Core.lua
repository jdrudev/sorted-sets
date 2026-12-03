--[[ Sorted Sets: Core.lua

The shared table (ns) and safe helpers. Every file gets ns as the second value of "...".
]]

local _, ns = ...

ns.TITLE = "Sorted Sets"
ns.TAGLINE = "Shows which items are saved in an equipment set, as a column in Sorted."
ns.DESCRIPTION = "An unofficial plugin for the Sorted bag addon. Adds a Set column: items saved in an equipment set show the set icon."
ns.ADDON_ICON = "Interface\\Icons\\INV_Shield_06" -- keep in step with the .toc IconTexture
ns.CHAT_PREFIX = "|cffffd100" .. ns.TITLE .. ":|r "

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
