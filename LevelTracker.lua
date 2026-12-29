--[[
    Level tracker: a small panel you can keep at the side of the screen while
    you level, without the big window open. It shows your XP bar, the time to
    your next level (and the clock time you'd ding), the time to 60, your XP
    per hour and kills to level. Click the header to fold it down to the bar;
    drag it where you like; right-click the header to lock, fold or hide it.
    It goes away by itself at 60.
]]
local ADDON, ns = ...

local W = 210
local tracker

local function cfg()
    if type(ns.db.levelTracker) ~= "table" then ns.db.levelTracker = {} end
    return ns.db.levelTracker
end

local function num(f, ...)
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, ...)
    v = ns.PlainValue and ns.PlainValue(v) or v
    if ok and type(v) == "number" and v == v then return v end
    return nil
end

local function savePos(f)
    local point, _, rel, x, y = f:GetPoint(1)
    local c = cfg()
    c.point, c.rel, c.x, c.y = point, rel, x, y
end

local function menu(owner)
    if not (MenuUtil and MenuUtil.CreateContextMenu) then return end
    MenuUtil.CreateContextMenu(owner, function(_, root)
        root:CreateTitle("Level tracker")
        root:CreateCheckbox("Lock in place", function() return cfg().locked == true end,
            function() cfg().locked = not cfg().locked end)
        root:CreateCheckbox("Folded", function() return cfg().collapsed == true end,
            function() cfg().collapsed = not cfg().collapsed; ns.UpdateLevelTracker() end)
        root:CreateButton("Open the Leveling tab", function()
            ns.char.listMode = "leveling"
            if ns.ToggleBrowser and not (_G.ForeverBiSFrame and _G.ForeverBiSFrame:IsShown()) then ns.ToggleBrowser()
            elseif ns.RefreshBrowser then ns.RefreshBrowser() end
        end)
        root:CreateButton("Hide", function() ns.SetLevelTracker(false) end)
    end)
end

local function build()
    local f = CreateFrame("Frame", "ForeverBiSLevelTracker", UIParent)
    tracker = f
    f:SetSize(W, 100)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) if cfg().locked ~= true then self:StartMoving() end end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); savePos(self) end)
    if ns.Style and ns.Style.Panel then ns.Style.Panel(f)
    else
        local bg = f:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.06, 0.06, 0.08, 0.85)
    end
    local c = cfg()
    f:ClearAllPoints()
    if c.point then f:SetPoint(c.point, UIParent, c.rel or c.point, c.x or 0, c.y or 0)
    else f:SetPoint("RIGHT", UIParent, "RIGHT", -40, 120) end

    -- header: click to fold, right-click for the menu
    local head = CreateFrame("Button", nil, f)
    head:SetPoint("TOPLEFT", 0, 0); head:SetPoint("TOPRIGHT", 0, 0); head:SetHeight(20)
    f.head = head
    head:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    head:RegisterForDrag("LeftButton")
    head:SetScript("OnDragStart", function() if cfg().locked ~= true then f:StartMoving() end end)
    head:SetScript("OnDragStop", function() f:StopMovingOrSizing(); savePos(f) end)
    head:SetScript("OnClick", function(self, button)
        if button == "RightButton" then menu(self) return end
        cfg().collapsed = not cfg().collapsed
        ns.UpdateLevelTracker()
    end)
    head:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Level tracker")
        GameTooltip:AddLine("Click: fold / unfold", 0.2, 1, 0.2)
        GameTooltip:AddLine("Drag: move" .. (cfg().locked and " (locked)" or ""), 0.2, 1, 0.2)
        GameTooltip:AddLine("Right-click: lock, open the Leveling tab, hide", 0.2, 1, 0.2)
        GameTooltip:Show()
    end)
    head:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.title = head:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.title:SetPoint("LEFT", 8, -1)
    f.right = head:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.right:SetPoint("RIGHT", -8, -1)

    -- the XP bar: this level, rested in blue
    local bar = CreateFrame("Frame", nil, f)
    bar:SetPoint("TOPLEFT", 8, -22); bar:SetPoint("TOPRIGHT", -8, -22); bar:SetHeight(12)
    bar.bg = bar:CreateTexture(nil, "BACKGROUND"); bar.bg:SetAllPoints(); bar.bg:SetColorTexture(0.03, 0.03, 0.04, 0.95)
    bar.rest = bar:CreateTexture(nil, "BORDER"); bar.rest:SetColorTexture(0.25, 0.5, 1, 0.55)
    bar.fill = bar:CreateTexture(nil, "ARTWORK"); bar.fill:SetColorTexture(0.58, 0.31, 0.86, 0.95)
    bar.fill:SetPoint("TOPLEFT"); bar.fill:SetPoint("BOTTOMLEFT")
    bar.text = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.text:SetPoint("CENTER", 0, 0)
    if bar.text.SetFont then
        local font, _, flags = bar.text:GetFont()
        if font then bar.text:SetFont(font, 9, flags) end
    end
    f.bar = bar

    f.lines = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.lines:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -6)
    f.lines:SetPoint("RIGHT", f, "RIGHT", -8, 0)
    f.lines:SetJustifyH("LEFT")
    f.lines:SetSpacing(3)
    if f.lines.SetWordWrap then f.lines:SetWordWrap(false) end
    return f
end

function ns.UpdateLevelTracker()
    if not tracker then return end
    if cfg().shown ~= true or not ns.IsLeveling() then tracker:Hide() return end
    tracker:Show()
    local lvl = ns.PlayerLevel()
    local xp, max = num(UnitXP, "player") or 0, num(UnitXPMax, "player")
    local rested = num(GetXPExhaustion) or 0
    local pace, measured, _, rate = ns.LevelingPace()
    local toNext = ns.LevelingTimeTo(lvl + 1, pace)
    local to60 = ns.LevelingTimeTo(ns.MAX_LEVEL, pace)

    tracker.title:SetText("Level " .. lvl .. "  |cffaaaaaa>|r  " .. (lvl + 1))
    tracker.right:SetText(math.floor(ns.LevelingProgress() * 100) .. "% to 60")
    local w = W - 16
    local part = (max and max > 0) and math.min(1, xp / max) or 0
    tracker.bar.fill:SetWidth(math.max(1, w * part))
    tracker.bar.fill:SetShown(part > 0)
    if max and max > 0 and rested > 0 then
        local from = w * part
        tracker.bar.rest:ClearAllPoints()
        tracker.bar.rest:SetPoint("TOPLEFT", tracker.bar, "TOPLEFT", from, 0)
        tracker.bar.rest:SetPoint("BOTTOMLEFT", tracker.bar, "BOTTOMLEFT", from, 0)
        tracker.bar.rest:SetWidth(math.max(1, math.min(w - from, w * rested / max)))
        tracker.bar.rest:Show()
    else
        tracker.bar.rest:Hide()
    end
    tracker.bar.text:SetText((max and max > 0) and (math.floor(part * 1000) / 10 .. "%" .. (rested > 0 and "  |cff6fa8ffrested|r" or "")) or "")

    local clock = ns.ClockIn and ns.ClockIn(toNext)
    local nextLine = "|cffffd100Next level|r  " .. ns.FormatPlayTime(toNext) .. (clock and ("  |cffaaaaaaby " .. clock .. "|r") or "")
    local out = { nextLine }
    if cfg().collapsed ~= true then
        table.insert(out, "|cffffd100Level 60|r  " .. ns.FormatPlayTime(to60) .. (measured and "" or "  |cffaaaaaa(typical pace)|r"))
        if measured then table.insert(out, "|cffffd100Pace|r  " .. ns.Commas(math.floor((rate or 0) / 100 + 0.5) * 100) .. " XP/h") end
        if ns.lastKillXP and ns.lastKillXP > 0 and max and max > 0 then
            table.insert(out, "|cffffd100Kills to level|r  " .. math.ceil((max - xp) / ns.lastKillXP))
        end
    end
    tracker.lines:SetText(table.concat(out, "\n"))
    tracker:SetHeight(22 + 12 + 6 + (tracker.lines:GetStringHeight() or (#out * 14)) + 8)
end

-- turn the tracker on or off (remembered)
function ns.SetLevelTracker(on)
    cfg().shown = on and true or false
    if on and not tracker then build() end
    ns.UpdateLevelTracker()
    if ns.RefreshBrowser and _G.ForeverBiSFrame and _G.ForeverBiSFrame:IsShown() and ns.char and ns.char.listMode == "leveling" then
        ns.RefreshBrowser()
    end
end

function ns.LevelTrackerShown() return tracker ~= nil and tracker:IsShown() end

ns.On("PLAYER_ENTERING_WORLD", function()
    if cfg().shown == true and not tracker then build() end
    ns.UpdateLevelTracker()
    -- the clock time and the times creep along between XP gains
    if not ns.trackerTicker and C_Timer and C_Timer.NewTicker then
        ns.trackerTicker = C_Timer.NewTicker(15, function() pcall(ns.UpdateLevelTracker) end)
    end
end)
ns.On("PLAYER_XP_UPDATE", function() pcall(ns.UpdateLevelTracker) end)
ns.On("PLAYER_LEVEL_UP", function()
    if C_Timer and C_Timer.After then C_Timer.After(1, function() pcall(ns.UpdateLevelTracker) end) end
end)
ns.On("CHAT_MSG_COMBAT_XP_GAIN", function()
    if C_Timer and C_Timer.After then C_Timer.After(0, function() pcall(ns.UpdateLevelTracker) end) end
end)
