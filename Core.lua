local ADDON, ns = ...

ns.name = ADDON
ns.title = "Forever Best In Slot"

-- Link sites. {id} is replaced by the item ID, {name} by the URL-encoded item name.
ns.LinkPresets = {
    { key = "wowhead_forever", label = "Wowhead (Forever)", template = "https://www.wowhead.com/forever/item={id}" },
    { key = "custom",          label = "Custom template",   template = nil },
}

local accountDefaults = {
    showTooltip      = true,
    tooltipOwnClass  = false,
    tooltipInCombat  = false,
    tooltipPhases    = "current",
    showVerdict      = true,        -- "BiS for you" / "Not BiS for you" line for your own spec
    showNotBis       = true,        -- also show "Not BiS" + your BiS item on other equippable gear   -- "current" = latest phase only, "all" = every phase with tags
    minimap          = { hide = false, angle = 200 },
    linkPreset       = "wowhead_forever",
    customTemplate   = "https://www.wowhead.com/forever/item={id}",
    windowScale      = "auto",      -- or a number (Settings)
    compactWithCharacter = true,    -- shrink the browser next to the character window
    raidWithCharacter = true,       -- raid check panel next to the character window
    windowStyle      = "sleek",     -- "sleek" (stone and gold, Style.lua) or "classic" (the game's plain frame)
    holidayTheme     = "off",       -- "auto" (follows the seasons), a season's key, or "off"
    miniFade         = true,        -- the mini window (dragged narrow) fades while you move
}

local charDefaults = {
    selectedClass = nil,
    selectedSpec  = nil,
    selectedSlot  = "All",
    missingOnly   = false,
    showAlts      = true,
    listMode      = "ranked",       -- "ranked" (Gear tab: 1st / 2nd / 3rd place), "enchants", "consumables" or "raid"
                                    -- ("bis" and "realistic" still work but have no tab)
    expandedSlots = {},             -- Gear list: slots opened to show their 2nd / 3rd place
    gearView      = "podium",       -- Gear tab: "podium" (Top 3 cards) or "list" rows
    hideDone      = false,          -- hide slots where the BiS or Realistic item is owned
    savedSpecs    = {},             -- up to 5 "CLASS:Spec" picks for quick switching
    bankItems     = {},
    consumeTargets = {},            -- [itemID] = how many to keep on hand (else the recommendation)
}

local function applyDefaults(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            applyDefaults(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

-- Key bindings (Esc > Options > Keybindings > AddOns): a controller button can
-- be bound to these the same way as a key
BINDING_HEADER_FOREVERBIS = "Forever Best In Slot"
BINDING_NAME_FOREVERBIS_TOGGLE = "Open / close the browser"
BINDING_NAME_FOREVERBIS_RAID = "Open the raid check"
BINDING_NAME_FOREVERBIS_RESET = "Reset the window size and position"
function ForeverBiS_Toggle() if ns.ToggleBrowser then ns.ToggleBrowser() end end
function ForeverBiS_Raid() if ns.ToggleRaidCheck then ns.ToggleRaidCheck() end end
function ForeverBiS_Reset() if ns.ResetWindow then ns.ResetWindow() end end

-- Controller: when ConsolePort is installed, let its cursor move between the
-- buttons, checkboxes and rows of our windows. (With the game's own gamepad
-- cursor, the windows already work like with a mouse.)
function ns.RegisterGamepadFrame(f)
    if not f then return end
    local cp = _G.ConsolePort
    if cp and cp.AddInterfaceCursorFrame then
        pcall(cp.AddInterfaceCursorFrame, cp, f)
    end
end

function ns.Print(msg)
    print("|cff33ccffForever BiS:|r " .. tostring(msg))
end

local function urlEncode(s)
    s = tostring(s or "")
    return (s:gsub("([^%w%-_%.~])", function(c) return string.format("%%%02X", string.byte(c)) end))
end

-- Build the copy-paste URL for an item using the selected link site.
function ns.GetItemURL(itemID, itemName)
    local template
    if ns.db.linkPreset == "custom" then
        template = ns.db.customTemplate
    else
        for _, p in ipairs(ns.LinkPresets) do
            if p.key == ns.db.linkPreset then template = p.template end
        end
    end
    if not template or template == "" then
        template = ns.LinkPresets[1].template
    end
    local url = template:gsub("{id}", tostring(itemID))
    url = url:gsub("{name}", function() return urlEncode(itemName or "") end)
    return url
end

-- Simple event dispatcher
local events = CreateFrame("Frame")
local handlers = {}
function ns.On(event, fn)
    if not handlers[event] then
        handlers[event] = {}
        pcall(events.RegisterEvent, events, event)   -- an event this client lacks is skipped
    end
    table.insert(handlers[event], fn)
end
local function dispatch(event, ...)
    local list = handlers[event]
    if not list then return end
    for _, fn in ipairs(list) do fn(event, ...) end
end
events:SetScript("OnEvent", function(_, event, ...) dispatch(event, ...) end)
ns.FireEvent = dispatch   -- used by tools/uitest.lua

ns.On("ADDON_LOADED", function(_, name)
    if name ~= ADDON then return end
    ForeverBiSDB = applyDefaults(ForeverBiSDB or {}, accountDefaults)
    -- the stone and gold look (1.15.0) starts without the seasonal decorations:
    -- "auto" was the old default, so turn it off once. A season someone picked stays.
    if not ForeverBiSDB.stoneLook then
        ForeverBiSDB.stoneLook = true
        if ForeverBiSDB.holidayTheme == "auto" then ForeverBiSDB.holidayTheme = "off" end
    end
    -- the old default size (1) follows the UI scale now
    if not ForeverBiSDB.autoScale then
        ForeverBiSDB.autoScale = true
        if ForeverBiSDB.windowScale == 1 then ForeverBiSDB.windowScale = "auto" end
    end
    ForeverBiSCharDB = applyDefaults(ForeverBiSCharDB or {}, charDefaults)
    ns.db = ForeverBiSDB
    ns.char = ForeverBiSCharDB

    ns.BuildIndex()
    ns.InitTooltip()
    ns.InitOptions()
end)

ns.On("PLAYER_LOGIN", function()
    ns.InitMinimap()
    ns.RefreshOwned()
    ns.Print("loaded. Type |cffffff00/bis|r to open, |cffffff00/bis link <shift-click item>|r to copy any item's link.")
end)

SLASH_FOREVERBIS1 = "/bis"
SLASH_FOREVERBIS2 = "/fbis"
SlashCmdList["FOREVERBIS"] = function(msg)
    msg = msg or ""
    local cmd, rest = msg:match("^%s*(%S*)%s*(.-)%s*$")
    cmd = (cmd or ""):lower()

    if cmd == "" then
        ns.ToggleBrowser()
    elseif cmd == "settings" or cmd == "options" or cmd == "config" then
        ns.OpenOptions()
    elseif cmd == "link" then
        local id = tonumber(rest:match("item:(%d+)")) or tonumber(rest)
        if not id then
            ns.Print("Usage: /bis link <shift-click an item, or type an item ID>")
            return
        end
        ns.ShowLinkPopupForItem(id)
    elseif cmd == "reset" then
        ns.ResetWindow()
        if ns.ToggleBrowser and not (_G.ForeverBiSFrame and _G.ForeverBiSFrame:IsShown()) then ns.ToggleBrowser() end
    elseif cmd == "raid" or cmd == "check" then
        ns.ToggleRaidCheck()
    elseif cmd == "spec" then
        ns.DebugSpec()
    elseif cmd == "holiday" then
        -- /bis holiday: seasons, then each theme in turn, then off
        local order = { "auto", "christmas", "winter", "spring", "summer", "fall", "off" }
        local cur = ns.db.holidayTheme or "auto"
        if cur == "on" then cur = "christmas" end
        local nextMode = "auto"
        for i, k in ipairs(order) do if k == cur then nextMode = order[i % #order + 1] end end
        ns.db.holidayTheme = nextMode
        local th = ns.Theme()
        ns.Print("Theme: " .. (nextMode == "auto" and ("seasons (now " .. (th and th.name or "none") .. ")") or (th and th.name or "off")))
        if ns.RefreshBrowser then ns.RefreshBrowser() end
    elseif cmd == "tracker" then
        -- the level tracker at the side of the screen (under 60)
        if ns.SetLevelTracker then
            local on = not (ns.db.levelTracker and ns.db.levelTracker.shown == true)
            ns.SetLevelTracker(on)
            ns.Print("Level tracker " .. (on and "on" or "off") .. ((on and ns.IsLeveling and not ns.IsLeveling()) and " (it shows on characters under 60)" or "") .. ".")
        end
    elseif cmd == "santa" then
        -- send Santa across the footer now (holiday theme on, window open)
        if ns.SantaFlyBy then ns.SantaFlyBy() end
    elseif cmd == "minimap" then
        ns.db.minimap.hide = not ns.db.minimap.hide
        ns.UpdateMinimap()
    else
        ns.Print("Commands: /bis, /bis raid, /bis settings, /bis link <item>, /bis minimap, /bis holiday, /bis santa")
    end
end

-- Addon compartment (the addon dropdown next to the minimap)
function ForeverBiS_OnAddonCompartmentClick(_, button)
    if button == "RightButton" then ns.OpenOptions() else ns.ToggleBrowser() end
end
function ForeverBiS_OnAddonCompartmentEnter(_, frame)
    GameTooltip:SetOwner(frame, "ANCHOR_LEFT")
    GameTooltip:AddLine(ns.title)
    GameTooltip:AddLine("|cff9cd6deLeft-click|r: open browser", 1, 1, 1)
    GameTooltip:AddLine("|cff9cd6deRight-click|r: settings", 1, 1, 1)
    GameTooltip:Show()
end
function ForeverBiS_OnAddonCompartmentLeave()
    GameTooltip:Hide()
end
