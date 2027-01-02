--[[
    Leveling: how long until level 60.

    Every 10 seconds of play the addon reads your level and XP bar and works
    out your total XP since level 1, so no XP gain can be missed. Play is
    counted in 5-minute stretches, and only stretches where you earned XP
    count as leveling: time in town, crafting, at the auction house or AFK
    doesn't drag your pace down. Your pace is compared with a typical pace
    curve, and the curve, scaled to your pace, gives the time left.
]]
local ADDON, ns = ...
local CreateFrame = ns.NewFrame   -- (Pad.lua)

ns.MAX_LEVEL = 60

-- XP to go from level L to L+1 (Classic). If Forever's numbers differ, the
-- real figure for your current level (UnitXPMax) scales the rest.
local XP_TO_LEVEL = {
    400, 900, 1400, 2100, 2800, 3600, 4500, 5400, 6500, 7600,
    8800, 10100, 11400, 12900, 14400, 16000, 17700, 19400, 21300, 23200,
    25200, 27300, 29400, 31700, 34000, 36400, 38900, 41400, 44300, 47400,
    50800, 54500, 58600, 62800, 67100, 71600, 76100, 80800, 85700, 90700,
    95800, 101000, 106300, 111800, 117500, 123200, 129100, 135100, 141200, 147500,
    153900, 160400, 167100, 173900, 180800, 187900, 195000, 202300, 209800,
}
ns.XP_TO_LEVEL = XP_TO_LEVEL

-- Typical XP per hour of leveling (time spent earning XP, not time in town)
-- at a level: about 110 hours from 1 to 60, faster per hour as you level.
local function typicalRate(level)
    return 234.5 * (math.max(1, level) + 9) ^ 1.3
end
ns.TypicalXPRate = typicalRate

local TICK = 10              -- seconds between samples
local STRETCH = 300          -- play is judged in 5-minute stretches
local WINDOW = 4 * 3600      -- your pace is from your last 4 hours of leveling
local MIN_SEC = 900          -- 15 minutes of leveling before we trust your pace
local KEEP = 80              -- checkpoints kept

-- In dungeons and raids the game can hand addons "secret" values: they can
-- be passed around but not compared, added or turned into text. Treat one
-- as unknown instead of touching it.
local function plain(v)
    if v ~= nil and type(issecretvalue) == "function" and issecretvalue(v) then return nil end
    return v
end
ns.PlainValue = plain

function ns.PlayerLevel()
    local f = UnitLevel
    local l = type(f) == "function" and plain(f("player")) or nil
    if type(l) ~= "number" or l < 1 then return ns.MAX_LEVEL end
    return l
end

function ns.IsLeveling()
    return ns.PlayerLevel() < ns.MAX_LEVEL
end

local function num(f, ...)
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, ...)
    v = plain(v)
    if ok and type(v) == "number" and v == v then return v end
    return nil
end

local function store()
    if not ns.char then return nil end
    local s = ns.char.leveling
    if type(s) ~= "table" then s = {}; ns.char.leveling = s end
    if s.v ~= 2 then
        -- 1.13.0 counted XP from events and missed some: start the pace fresh
        s.v, s.buckets, s.cp, s.playSec, s.stretch = 2, nil, {}, 0, nil
    end
    if type(s.cp) ~= "table" then s.cp = {} end
    if type(s.levelSec) ~= "table" then s.levelSec = {} end
    if type(s.playSec) ~= "number" then s.playSec = 0 end
    return s
end

-- your total XP since level 1, in the table's units
function ns.TotalXP()
    local lvl = ns.PlayerLevel()
    local cum = 0
    for l = 1, math.min(lvl, ns.MAX_LEVEL) - 1 do cum = cum + XP_TO_LEVEL[l] end
    if lvl < ns.MAX_LEVEL then
        local xp, max = num(UnitXP, "player"), num(UnitXPMax, "player")
        if xp and max and max > 0 then cum = cum + XP_TO_LEVEL[lvl] * math.min(1, xp / max) end
    end
    return cum
end

local function scaleNow()
    local lvl = ns.PlayerLevel()
    local max = num(UnitXPMax, "player")
    if max and max > 0 and XP_TO_LEVEL[lvl] then return max / XP_TO_LEVEL[lvl] end
    return 1
end

----------------------------------------------------------------------
-- Tracking
----------------------------------------------------------------------
-- in town, at an inn, or busy with a profession, the auction house, mail or
-- the bank: if a stretch is mostly this and earns no XP, it isn't leveling
local BUSY_FRAMES = { "TradeSkillFrame", "ProfessionsFrame", "CraftFrame", "AuctionHouseFrame", "AuctionFrame",
    "MailFrame", "BankFrame" }
local function busyInTown()
    if type(IsResting) == "function" and plain(IsResting()) == true then return true end
    for _, name in ipairs(BUSY_FRAMES) do
        local f = _G[name]
        if type(f) == "table" and f.IsShown and f:IsShown() == true then return true end
    end
    return false
end

-- every 10 seconds of play (not AFK)
function ns.LevelingTick(sec)
    local s = store()
    if not s then return end
    local lvl = ns.PlayerLevel()
    if lvl >= ns.MAX_LEVEL then return end
    local afk = type(UnitIsAFK) == "function" and plain(UnitIsAFK("player"))
    if afk == true or afk == 1 then return end
    sec = sec or TICK
    s.levelSec[lvl] = (s.levelSec[lvl] or 0) + sec
    local cum = ns.TotalXP()
    local st = s.stretch
    if type(st) ~= "table" or type(st.cum) ~= "number" or cum < st.cum then
        st = { sec = 0, cum = cum, lvl = lvl }
        s.stretch = st
        if #s.cp == 0 then table.insert(s.cp, { sec = s.playSec, cum = cum, lvl = lvl }) end
    end
    st.sec = st.sec + sec
    if busyInTown() then st.idle = (st.idle or 0) + sec end
    if st.sec >= STRETCH then
        -- a stretch counts if it earned XP, or if it was spent out in the
        -- world: questing time often pays out later, all at once at turn-in
        if cum > st.cum or (st.idle or 0) < st.sec / 2 then
            s.playSec = s.playSec + st.sec
            local last = s.cp[#s.cp]
            if not last or last.cum ~= st.cum then
                -- XP while not counted (AFK) or a fresh start: restart the line here
                table.insert(s.cp, { sec = s.playSec - st.sec, cum = st.cum, lvl = st.lvl, gap = true })
            end
            table.insert(s.cp, { sec = s.playSec, cum = cum, lvl = st.lvl })
            while #s.cp > KEEP do table.remove(s.cp, 1) end
        end
        s.stretch = { sec = 0, cum = cum, lvl = lvl }
    end
end

-- kept for callers from 1.13.0; the tick does the work now
function ns.LevelingXPUpdate() end

----------------------------------------------------------------------
-- Estimate
----------------------------------------------------------------------
-- pace from the levels you finished since the addon started timing them
-- (the first one is skipped: it was only timed from part way through), and
-- the level you're on so far
local function historyPace(s)
    local hx, he, first = 0, 0, nil
    for l in pairs(s.levelSec) do if type(l) == "number" and (not first or l < first) then first = l end end
    local lvl = ns.PlayerLevel()
    for l, t in pairs(s.levelSec) do
        if type(l) == "number" and l ~= first and l < lvl and type(t) == "number" and t >= 300 and XP_TO_LEVEL[l] then
            hx = hx + XP_TO_LEVEL[l]
            he = he + t * typicalRate(l) / 3600
        end
    end
    local t = ns.TimeThisLevel and ns.TimeThisLevel()
    local xpNow, maxNow = num(UnitXP, "player"), num(UnitXPMax, "player")
    if hx > 0 and t and t >= 300 and xpNow and maxNow and maxNow > 0 and XP_TO_LEVEL[lvl] then
        hx = hx + XP_TO_LEVEL[lvl] * math.min(1, xpNow / maxNow)
        he = he + t * typicalRate(lvl) / 3600
    end
    if hx > 0 and he > 0 then return hx / he end
    return nil
end

local PACE_MIN, PACE_MAX = 0.4, 3     -- a cushion: one wild session can't swing it far
local BLEND_SEC = 2 * 3600            -- the live pace takes over fully after 2 hours

-- your pace against the typical curve (1 = typical, 2 = twice as fast);
-- how it's measured (true: live, "levels": recent levels, false: typical);
-- the leveling time behind the live part; and the XP per hour it means now
function ns.LevelingPace()
    local s = store()
    if not s then return 1, false, 0 end
    local xp, expect, sec = 0, 0, 0
    local cp = s.cp
    for i = #cp, 2, -1 do
        local b, a = cp[i], cp[i - 1]
        if s.playSec - b.sec >= WINDOW then break end
        local dt, dx = b.sec - a.sec, b.cum - a.cum
        if dt > 0 and dx >= 0 and not b.gap then
            xp, sec = xp + dx, sec + dt
            expect = expect + dt * typicalRate(a.lvl or 1) / 3600
        end
    end
    local hist = historyPace(s)
    local pace, how
    if sec >= MIN_SEC and xp > 0 and expect > 0 then
        local live = xp / expect
        if hist then
            -- lean on your recent levels at first, more on the live pace as it builds up
            local w = math.min(1, sec / BLEND_SEC)
            pace = hist * (1 - w) + live * w
        else
            pace = live
        end
        how = true
    elseif hist then
        pace, how = hist, "levels"
    else
        return 1, false, sec, typicalRate(ns.PlayerLevel()) * scaleNow()
    end
    pace = math.max(PACE_MIN, math.min(PACE_MAX, pace))
    return pace, how, sec, pace * typicalRate(ns.PlayerLevel()) * scaleNow()
end

-- seconds of leveling from now to the start of level `target`
function ns.LevelingTimeTo(target, pace)
    local lvl = ns.PlayerLevel()
    if lvl >= target then return 0 end
    pace = pace or ns.LevelingPace()
    local secs = 0
    for l = lvl, target - 1 do
        local left = XP_TO_LEVEL[l] or 0
        if l == lvl then
            local xp, max = num(UnitXP, "player"), num(UnitXPMax, "player")
            if xp and max and max > 0 then left = left * math.max(0, 1 - xp / max) end
        end
        secs = secs + left / (typicalRate(l) * pace) * 3600
    end
    return secs
end

-- share of all the XP from 1 to 60 you've earned
function ns.LevelingProgress()
    if not ns.IsLeveling() then return 1 end
    local total = 0
    for l = 1, ns.MAX_LEVEL - 1 do total = total + XP_TO_LEVEL[l] end
    return ns.TotalXP() / total
end

function ns.FormatPlayTime(sec)
    sec = math.floor((sec or 0) + 0.5)
    if sec < 60 then return "<1m" end
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    if h == 0 then return m .. "m" end
    if h >= 20 or m == 0 then return h .. "h" end
    return h .. "h " .. m .. "m"
end

local function formatDays(sec)
    local d = math.floor(sec / 86400)
    local h = math.floor((sec % 86400) / 3600)
    if d == 0 then return h .. "h" end
    return d .. "d " .. h .. "h"
end

-- the clock time `sec` from now on your computer, in the game clock's
-- 12 / 24 hour style ("10:45 AM", "22:45"), with "tomorrow" past midnight
function ns.ClockIn(sec)
    if type(date) ~= "function" or type(time) ~= "function" then return nil end
    local now = time()
    local at = now + math.floor(sec + 0.5)
    local mil = type(GetCVarBool) == "function" and GetCVarBool("timeMgrUseMilitaryTime")
    local s
    if mil == true or mil == 1 then
        s = date("%H:%M", at)
    else
        s = date("%I:%M %p", at):gsub("^0", "")
    end
    if date("%Y%j", at) ~= date("%Y%j", now) and at - now < 86400 then s = s .. " tomorrow" end
    return s
end

local function commas(n)
    local s = tostring(math.floor((n or 0) + 0.5))
    local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return (out:gsub("^,", ""))
end
ns.Commas = commas

----------------------------------------------------------------------
-- The Leveling tab: a small dashboard
----------------------------------------------------------------------
local GOLD, WHITE, GREY = { 1, 0.82, 0 }, { 1, 1, 1 }, { 0.84, 0.8, 0.71 }
local XP_PURPLE, RESTED_BLUE = { 0.58, 0.31, 0.86, 0.95 }, { 0.25, 0.5, 1, 0.55 }
local GREEN, ORANGE = { 0.2, 1, 0.2 }, { 1, 0.67, 0.2 }

local function solid(parent, layer, c, sub)
    local t = parent:CreateTexture(nil, layer, nil, sub or 0)
    t:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
    return t
end

local function font(parent, template, c)
    local fs = parent:CreateFontString(nil, "OVERLAY", template)
    fs:SetJustifyH("LEFT")
    if c then fs:SetTextColor(c[1], c[2], c[3]) end
    return fs
end

local function card(parent)
    local f = CreateFrame("Frame", nil, parent)
    if ns.Style and ns.Style.Panel then ns.Style.Panel(f)
    else f.bg = solid(f, "BACKGROUND", { 0.085, 0.085, 0.1, 0.92 }); f.bg:SetAllPoints() end
    return f
end

-- a bar: a dark track, a fill and an optional second fill (rested XP)
local function bar(parent, h, c)
    local b = CreateFrame("Frame", nil, parent)
    b:SetHeight(h)
    b.bg = solid(b, "BACKGROUND", { 0.03, 0.03, 0.04, 0.95 })
    b.bg:SetAllPoints()
    b.extra = solid(b, "BORDER", RESTED_BLUE)
    b.extra:SetPoint("TOP"); b.extra:SetPoint("BOTTOM")
    b.extra:Hide()
    b.fill = solid(b, "ARTWORK", c or XP_PURPLE)
    b.fill:SetPoint("TOPLEFT"); b.fill:SetPoint("BOTTOMLEFT")
    b.label = font(b, "GameFontHighlightSmall")
    b.label:SetPoint("LEFT", 4, 0)
    b.label:SetPoint("RIGHT", -4, 0)
    b.label:SetJustifyH("CENTER")
    if b.label.SetWordWrap then b.label:SetWordWrap(false) end
    function b:Set(width, part, extraPart)
        part = math.max(0, math.min(1, part or 0))
        self.fill:SetWidth(math.max(1, width * part))
        self.fill:SetShown(part > 0)
        if extraPart and extraPart > 0 then
            local from = width * part
            local w = math.min(width - from, width * extraPart)
            self.extra:ClearAllPoints()
            self.extra:SetPoint("TOPLEFT", self, "TOPLEFT", from, 0)
            self.extra:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", from, 0)
            self.extra:SetWidth(math.max(1, w))
            self.extra:Show()
        else
            self.extra:Hide()
        end
    end
    return b
end

local ALT_ROWS = 5
local MILESTONES = 4
local RECENT = 5
local PACE_ROWS = 4
local CARD_H = 132

local function build(pane)
    if pane.lvl then return pane.lvl end
    local v = CreateFrame("Frame", nil, pane.child)
    v:SetPoint("TOPLEFT", pane.child, "TOPLEFT", 0, 0)
    v:SetHeight(400)

    -- headline: the big number
    v.big = font(v, "GameFontNormalHuge", GOLD)
    v.big:SetPoint("TOPLEFT", 0, -2)
    v.bigSub = font(v, "GameFontHighlight", WHITE)
    v.bigSub:SetPoint("BOTTOMLEFT", v.big, "BOTTOMRIGHT", 10, 2)
    v.side = font(v, "GameFontHighlightSmall", GREY)
    v.side:SetPoint("TOPRIGHT", v, "TOPRIGHT", 0, -6)
    v.side:SetJustifyH("RIGHT")
    v.days = font(v, "GameFontHighlightSmall", GREY)
    v.days:SetPoint("TOPLEFT", v.big, "BOTTOMLEFT", 0, -4)
    -- keep a small tracker at the side of the screen
    v.trackBtn = CreateFrame("Button", nil, v, "UIPanelButtonTemplate")
    v.trackBtn:SetSize(130, 20)
    v.trackBtn:SetScript("OnClick", function()
        ns.SetLevelTracker(not (ns.db.levelTracker and ns.db.levelTracker.shown == true))
    end)
    v.trackBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine("Level tracker")
        GameTooltip:AddLine("A small panel with your XP bar, time to your next level and to 60, your pace and kills to level. It stays on screen with this window closed. Drag it where you like; click its header to fold it.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    v.trackBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    if ns.Style and ns.Style.Button then ns.Style.Button(v.trackBtn) end

    -- this level's XP bar (rested shown in blue, like the game's) and 1 to 60
    v.levelBar = bar(v, 18)
    v.levelBar:SetPoint("TOPLEFT", v.days, "BOTTOMLEFT", 0, -10)
    v.totalBar = bar(v, 10, { 1, 0.78, 0.25, 0.85 })
    v.totalBar:SetPoint("TOPLEFT", v.levelBar, "BOTTOMLEFT", 0, -6)
    v.totalLabel = font(v, "ForeverBiSMutedSmall")
    v.totalLabel:SetPoint("TOPLEFT", v.totalBar, "BOTTOMLEFT", 0, -3)

    -- milestone cards
    v.cards = {}
    for i = 1, MILESTONES do
        local c = card(v)
        c:SetHeight(66)
        c.icon = c:CreateTexture(nil, "ARTWORK")
        c.icon:SetSize(30, 30)
        c.icon:SetPoint("TOPLEFT", 8, -8)
        c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        c.title = font(c, "GameFontNormalSmall", GOLD)
        c.title:SetPoint("TOPLEFT", c.icon, "TOPRIGHT", 8, 0)
        c.value = font(c, "GameFontHighlightLarge", WHITE)
        c.value:SetPoint("TOPLEFT", c.title, "BOTTOMLEFT", 0, -3)
        c.sub = font(c, "ForeverBiSMutedSmall")
        c.sub:SetPoint("BOTTOMLEFT", c, "BOTTOMLEFT", 8, 7)
        c.sub:SetPoint("RIGHT", c, "RIGHT", -6, 0)   -- cut off at the card's edge, never into the next card
        if c.sub.SetWordWrap then c.sub:SetWordWrap(false) end
        v.cards[i] = c
    end

    -- pace card and recent levels card
    v.pace = card(v)
    v.pace:SetHeight(CARD_H)
    v.pace.title = font(v.pace, "GameFontNormalSmall", GOLD)
    v.pace.title:SetPoint("TOPLEFT", 10, -9)
    v.pace.title:SetText("YOUR PACE")
    -- label / value rows: pace for the estimate, this level, this session, kills
    v.pace.rows = {}
    for i = 1, PACE_ROWS do
        local r = {}
        r.label = font(v.pace, "GameFontHighlightSmall", GREY)
        r.label:SetPoint("TOPLEFT", v.pace, "TOPLEFT", 10, -12 - i * 18)
        r.value = font(v.pace, "GameFontHighlightSmall", WHITE)
        r.value:SetPoint("LEFT", r.label, "LEFT", 96, 0)
        v.pace.rows[i] = r
    end
    v.pace.value = v.pace.rows[1].value   -- the estimate's pace
    v.pace.vs = font(v.pace, "GameFontHighlightSmall", GREEN)
    v.pace.vs:SetPoint("LEFT", v.pace.rows[1].value, "RIGHT", 8, 0)
    v.pace.note = font(v.pace, "ForeverBiSMutedSmall")
    v.pace.note:SetPoint("BOTTOMLEFT", v.pace, "BOTTOMLEFT", 10, 8)
    v.pace.note:SetPoint("RIGHT", v.pace, "RIGHT", -10, 0)

    v.recent = card(v)
    v.recent:SetHeight(CARD_H)
    v.recent.title = font(v.recent, "GameFontNormalSmall", GOLD)
    v.recent.title:SetPoint("TOPLEFT", 10, -9)
    v.recent.title:SetText("RECENT LEVELS")
    v.recent.rows = {}
    for i = 1, RECENT do
        local r = {}
        r.name = font(v.recent, "GameFontHighlightSmall", WHITE)
        r.name:SetPoint("TOPLEFT", v.recent, "TOPLEFT", 10, -12 - i * 18)
        r.bar = bar(v.recent, 10, { 0.58, 0.31, 0.86, 0.8 })
        r.bar:SetPoint("LEFT", r.name, "LEFT", 62, 0)
        r.time = font(v.recent, "GameFontHighlightSmall", GREY)
        r.time:SetPoint("LEFT", r.bar, "RIGHT", 8, 0)
        v.recent.rows[i] = r
    end
    v.recent.empty = font(v.recent, "ForeverBiSMutedSmall")
    v.recent.empty:SetPoint("TOPLEFT", v.recent.title, "BOTTOMLEFT", 0, -8)
    v.recent.empty:SetPoint("RIGHT", v.recent, "RIGHT", -10, 0)
    v.recent.empty:SetText("Your time at each level shows here as you level up.")

    -- your characters: compare with your other characters at the same level
    v.alts = card(v)
    v.alts.title = font(v.alts, "GameFontNormalSmall", GOLD)
    v.alts.title:SetPoint("TOPLEFT", 10, -9)
    v.alts.title:SetText("YOUR CHARACTERS")
    v.alts.compare = font(v.alts, "GameFontHighlightSmall", WHITE)
    v.alts.compare:SetPoint("TOPLEFT", v.alts.title, "BOTTOMLEFT", 0, -6)
    v.alts.compare:SetPoint("RIGHT", v.alts, "RIGHT", -10, 0)
    v.alts.rows = {}
    for i = 1, ALT_ROWS do
        local r = font(v.alts, "GameFontHighlightSmall", GREY)
        r:SetPoint("TOPLEFT", v.alts.compare, "BOTTOMLEFT", 0, -6 - (i - 1) * 16)
        r:SetPoint("RIGHT", v.alts, "RIGHT", -10, 0)
        if r.SetWordWrap then r:SetWordWrap(false) end
        v.alts.rows[i] = r
    end

    pane.lvl = v
    return v
end

local function classColor(class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if type(c) == "table" and type(c.colorStr) == "string" then return "|c" .. c.colorStr end
    return "|cffffffff"
end

-- fill the Your characters card; returns its height
local function fillAlts(v, lvl)
    local a = v.alts
    local others = ns.OtherCharacters()
    local me = ns.LevelingEntry and ns.LevelingEntry()
    local myAt = me and me.reached[lvl]
    -- fastest of your other characters to this level
    local best
    for _, e in ipairs(others) do
        local t = type(e.reached) == "table" and e.reached[lvl]
        if type(t) == "number" and (not best or t < best.t) then best = { e = e, t = t } end
    end
    if best then
        local line = "Fastest to " .. lvl .. ": " .. classColor(best.e.class) .. best.e.name .. "|r at " .. formatDays(best.t) .. " played."
        if myAt then
            local d = myAt - best.t
            line = line .. "  You got here at " .. formatDays(myAt)
                .. (math.abs(d) < 600 and ", about the same." or (d < 0 and (", |cff33ff33" .. formatDays(-d) .. " faster|r.") or (", |cffffaa33" .. formatDays(d) .. " slower|r.")))
        end
        a.compare:SetText(line)
    elseif #others > 0 then
        a.compare:SetText("None of your other characters has a time for level " .. lvl .. " yet.")
    else
        a.compare:SetText("|cffd6cdb8Level your other characters with the addon on and you can compare them here. Times are noted from now on.|r")
    end
    local shown = 0
    for i, r in ipairs(a.rows) do
        local e = others[i]
        if e then
            local bit = classColor(e.class) .. e.name .. "|r  level " .. (e.level or "?")
            local at = type(e.reached) == "table" and e.reached[lvl]
            if at then bit = bit .. "  ·  reached " .. lvl .. " at " .. formatDays(at)
            elseif type(e.played) == "number" then bit = bit .. "  ·  " .. formatDays(e.played) .. " played" end
            r:SetText(bit)
            r:Show()
            shown = shown + 1
        else
            r:Hide()
        end
    end
    return 34 + (a.compare:GetStringHeight() or 14) + shown * 16 + 8
end

-- the other pages put the text back at the top
function ns.HideLevelingBar(pane)
    if pane and pane.lvl then
        pane.lvl:Hide()
        pane.text:ClearAllPoints()
        pane.text:SetPoint("TOPLEFT", 0, 0)
    end
end

function ns.ShowLevelingPage(pane)
    -- measured from the window: the page's own width lags behind while resizing
    local win = _G.ForeverBiSFrame
    local w = math.max(280, (win and win:GetWidth() or 640) - 60)
    local small = w < 560 or (ns.IsMiniWindow and ns.IsMiniWindow() == true)   -- two cards a row, cards stacked
    pane.child:SetWidth(w)
    pane.text:SetWidth(w)
    local v = build(pane)
    v:SetWidth(w)
    v:Show()

    local lvl = ns.PlayerLevel()
    local pace, measured, sec, rate = ns.LevelingPace()
    local to60 = ns.LevelingTimeTo(ns.MAX_LEVEL, pace)
    local xp, max = num(UnitXP, "player") or 0, num(UnitXPMax, "player")
    local rested = num(GetXPExhaustion) or 0

    -- headline
    v.big:SetText(ns.FormatPlayTime(to60))
    v.bigSub:SetText(small and "to level 60" or "of leveling to 60 (estimate)")
    v.side:SetText("Level " .. lvl .. "\n" .. math.floor(ns.LevelingProgress() * 100) .. "% of the way")
    v.side:SetShown(not small)   -- the bars below say the same, and it would sit on the headline
    local trackOn = ns.db.levelTracker and ns.db.levelTracker.shown == true
    v.trackBtn:SetText(small and (trackOn and "Hide tracker" or "Tracker") or (trackOn and "Hide tracker" or "Tracker on screen"))
    v.trackBtn:SetWidth(small and 90 or 130)
    v.trackBtn:ClearAllPoints()
    if small then v.trackBtn:SetPoint("TOPRIGHT", v, "TOPRIGHT", 0, -2)
    else v.trackBtn:SetPoint("TOPRIGHT", v.side, "TOPLEFT", -12, 0) end
    v.days:SetText("About " .. math.max(1, math.ceil(to60 / 7200)) .. " sessions of 2 hours"
        .. (measured == true and ", at your pace." or measured and ", at the pace of your recent levels." or ", at a typical pace."))

    -- bars
    v.levelBar:SetWidth(w)
    if max and max > 0 then
        v.levelBar:Set(w, xp / max, rested / max)
        local label = (small and "" or ("Level " .. lvl .. ":  ")) .. commas(xp) .. " / " .. commas(max) .. " XP"
        if rested > 0 then
            label = label .. (small and ("  |cff6fa8ff+" .. (rested >= 10000 and (math.floor(rested / 1000) .. "k") or commas(rested)) .. " rested|r")
                or ("   |cff6fa8ffrested " .. commas(rested) .. "|r"))
        end
        v.levelBar.label:SetText(label)
    else
        v.levelBar:Set(w, 0)
        v.levelBar.label:SetText("Level " .. lvl)
    end
    v.totalBar:SetWidth(w)
    v.totalBar:Set(w, ns.LevelingProgress())
    v.totalBar.label:SetText("")
    v.totalLabel:SetText("Level 1 to 60:  " .. math.floor(ns.LevelingProgress() * 1000) / 10 .. "% of the XP")

    -- milestones: next level, riding at 40, 50, 60 (the ones still ahead)
    local list = { { lvl + 1, "Level " .. (lvl + 1), "Interface\\Icons\\Spell_Holy_SurgeOfLight" } }
    if lvl + 1 < 40 then table.insert(list, { 40, "Riding at 40", "Interface\\Icons\\Ability_Mount_RidingHorse" }) end
    if lvl + 1 < 50 then table.insert(list, { 50, "Level 50", "Interface\\Icons\\Spell_Nature_TimeStop" }) end
    if lvl + 1 < 60 then table.insert(list, { 60, "Level 60", "Interface\\Icons\\INV_Crown_01" }) end
    local n = #list
    local gap = 8
    local cols = (small and n > 3) and 2 or n
    local cw = (w - gap * (cols - 1)) / cols
    local cardRows = math.ceil(n / cols)
    for i, c in ipairs(v.cards) do
        local m = list[i]
        c:ClearAllPoints()
        if m then
            local col, rowN = (i - 1) % cols, math.floor((i - 1) / cols)
            c:SetPoint("TOPLEFT", v.totalLabel, "BOTTOMLEFT", col * (cw + gap), -14 - rowN * (66 + gap))
            c:SetWidth(cw)
            c.icon:SetTexture(m[3])
            c.icon:SetShown(cw >= 130)   -- narrow cards: the text gets the room
            c.title:ClearAllPoints()
            if cw >= 130 then c.title:SetPoint("TOPLEFT", c.icon, "TOPRIGHT", 8, 0) else c.title:SetPoint("TOPLEFT", 8, -8) end
            c.title:SetText(m[2])
            local t = ns.LevelingTimeTo(m[1], pace)
            c.value:SetText(ns.FormatPlayTime(t))
            -- the clock time you'd get there if you keep leveling, for the near ones
            local clock = t <= 8 * 3600 and ns.ClockIn(t)
            if i == 1 and max and max > 0 then
                if small and clock then
                    -- the XP to go is on the bar above; the clock time is what fits
                    c.sub:SetText("|cffffd100by " .. clock .. "|r")
                else
                    c.sub:SetText(commas(max - xp) .. " XP to go" .. (clock and ("  |cffffd100·  by " .. clock .. "|r") or ""))
                end
            elseif clock then
                c.sub:SetText("|cffffd100by " .. clock .. "|r" .. (small and "" or "  if you keep leveling"))
            else
                local n = math.max(1, math.ceil(t / 7200))
                c.sub:SetText(n .. (n == 1 and " session" or " sessions"))
            end
            c:Show()
        else
            c:Hide()
        end
    end

    -- pace and recent levels side by side
    local half = small and w or (w - gap) / 2
    v.pace:ClearAllPoints()
    v.pace:SetPoint("TOPLEFT", v.totalLabel, "BOTTOMLEFT", 0, -14 - cardRows * (66 + gap) - 2)
    v.pace:SetWidth(half)
    v.recent:ClearAllPoints()
    if small then v.recent:SetPoint("TOPLEFT", v.pace, "BOTTOMLEFT", 0, -gap)
    else v.recent:SetPoint("TOPLEFT", v.pace, "TOPRIGHT", gap, 0) end
    v.recent:SetWidth(half)
    local function row(i, label, value)
        local r = v.pace.rows[i]
        r.label:SetText(label)
        r.value:SetText(value)
    end
    if measured then
        local live = measured == true
        row(1, "Estimate uses", commas(math.floor((rate or 0) / 100 + 0.5) * 100) .. " XP/h")
        local pct = math.floor(pace * 100 + 0.5)
        local c = (pct >= 110 and GREEN) or (pct <= 90 and ORANGE) or WHITE
        v.pace.vs:SetText(pct .. "% of typical")
        v.pace.vs:SetTextColor(c[1], c[2], c[3])
        if live then
            v.pace.note:SetText("From your last " .. ns.FormatPlayTime(sec) .. " of leveling"
                .. (sec < BLEND_SEC and ", blended with your recent levels" or "")
                .. ". Questing counts even before turn-in; town and crafting don't.")
        else
            v.pace.note:SetText("From your recent levels for now; your live pace takes over after "
                .. ns.FormatPlayTime(math.max(60, MIN_SEC - sec)) .. " more of leveling.")
        end
    else
        row(1, "Estimate uses", "a typical pace")
        v.pace.vs:SetText(half < 380 and "(learning yours)" or ("(learning yours: " .. ns.FormatPlayTime(sec) .. " of 15m)"))
        v.pace.vs:SetTextColor(GREY[1], GREY[2], GREY[3])
        v.pace.note:SetText("Only time spent earning XP counts. Assumes XP/h rises as you level.")
    end
    -- this level: XP so far over time at this level (from /played when we have it)
    local lvlTime, fromPlayed = ns.TimeThisLevel()
    if lvlTime and lvlTime >= 60 and xp > 0 then
        row(2, "This level", commas(xp / lvlTime * 3600) .. " XP/h   |cffd6cdb8" .. ns.FormatPlayTime(lvlTime)
            .. (fromPlayed and " played" or "") .. "|r")
    else
        row(2, "This level", "|cffd6cdb8-|r")
    end
    local sGain, sTime = ns.SessionXP()
    if sTime and sTime >= 60 and sGain > 0 then
        row(3, "This session", commas(sGain / sTime * 3600) .. " XP/h   |cffd6cdb8" .. ns.FormatPlayTime(sTime) .. "|r")
    else
        row(3, "This session", "|cffd6cdb8" .. (sTime and ns.FormatPlayTime(sTime) or "-") .. ", no XP yet|r")
    end
    local kill = ns.lastKillXP
    if kill and kill > 0 and max and max > 0 then
        row(4, "Kills to level", math.ceil((max - xp) / kill) .. "   |cffd6cdb8at " .. commas(kill) .. " XP each|r")
    else
        row(4, "Kills to level", "|cffd6cdb8kill something to see|r")
    end

    local s = store()
    local rows, longest = {}, 0
    if s then
        for l = lvl - 1, math.max(1, lvl - RECENT), -1 do
            local t = s.levelSec[l]
            if type(t) == "number" and t >= 60 then
                table.insert(rows, { l, t })
                longest = math.max(longest, t)
            end
        end
    end
    local barW = math.max(40, half - 62 - 20 - 60)
    for i, r in ipairs(v.recent.rows) do
        local row = rows[i]
        r.name:SetShown(row ~= nil); r.bar:SetShown(row ~= nil); r.time:SetShown(row ~= nil)
        if row then
            r.name:SetText("Level " .. row[1])
            r.bar:SetWidth(barW)
            r.bar:Set(barW, row[2] / longest)
            r.time:SetText(ns.FormatPlayTime(row[2]))
        end
    end
    v.recent.empty:SetShown(#rows == 0)

    -- footer
    local foot = {}
    if s and type(s.played) == "number" and s.played > 0 then
        table.insert(foot, "|cffffd100Played so far:|r " .. formatDays(s.played) .. "  |cffd6cdb8(as of your last /played)|r")
    end
    table.insert(foot, "|cffd6cdb8Raid Check and Bosses open at 60. The Gear, Enchants and Consumables tabs are the level 60 lists, there to plan ahead.|r")
    local altsH = fillAlts(v, lvl)
    v.alts:ClearAllPoints()
    v.alts:SetPoint("TOPLEFT", small and v.recent or v.pace, "BOTTOMLEFT", 0, -gap)
    v.alts:SetWidth(w)
    v.alts:SetHeight(altsH)
    pane.text:ClearAllPoints()
    pane.text:SetPoint("TOPLEFT", v.alts, "BOTTOMLEFT", 0, -12)
    pane.text:SetText(table.concat(foot, "\n"))
    local h = 110 + cardRows * (66 + gap) + CARD_H + (small and (CARD_H + gap) or 0) + gap + altsH
    v:SetHeight(h)
    pane.child:SetHeight(h + (pane.text:GetStringHeight() or 30) + 30)
end

----------------------------------------------------------------------
-- This session, this level, kills
----------------------------------------------------------------------
local session        -- { t = GetTime() at login, cum = total XP then }
local playedInfo     -- { level = seconds at this level, lvl, t = GetTime() then }

local function now() return num(GetTime) or 0 end

-- XP gained and seconds since you logged in (or reloaded)
function ns.SessionXP()
    if not session then return 0, nil end
    return math.max(0, (ns.TotalXP() - session.cum) * scaleNow()), now() - session.t
end

-- seconds played at this level: from /played if it's been asked this
-- session, else the addon's own timing (which leaves out AFK time)
function ns.TimeThisLevel()
    local lvl = ns.PlayerLevel()
    if playedInfo and playedInfo.lvl == lvl then return playedInfo.level + (now() - playedInfo.t), true end
    local s = store()
    local t = s and s.levelSec[lvl]
    if type(t) == "number" then return t, false end
    return nil
end

-- /played, asked once at login without printing to chat (the reply only
-- feeds this page; typing /played yourself still prints as normal)
local quietUntil = 0
local hooked
local function hookChat()
    if hooked ~= nil then return hooked end
    hooked = false
    local function wrap(tbl, key)
        local orig = type(tbl) == "table" and tbl[key]
        if type(orig) ~= "function" then return false end
        tbl[key] = function(...)
            if now() < quietUntil then return end
            return orig(...)
        end
        return true
    end
    hooked = wrap(_G, "ChatFrame_DisplayTimePlayed") or wrap(_G.ChatFrameUtil, "DisplayTimePlayed") or false
    return hooked
end

function ns.RequestPlayedQuietly()
    if type(RequestTimePlayed) ~= "function" or not hookChat() then return end
    quietUntil = now() + 5
    pcall(RequestTimePlayed)
end

----------------------------------------------------------------------
-- Your characters: how fast each one leveled (account-wide)
----------------------------------------------------------------------
local function charKey()
    local name = type(UnitName) == "function" and plain(UnitName("player")) or nil
    local realm = type(GetRealmName) == "function" and plain(GetRealmName()) or nil
    if type(name) ~= "string" then return nil end
    return name .. "-" .. (type(realm) == "string" and realm or "?"), name
end

local function history()
    if not ns.db then return nil end
    if type(ns.db.levelHistory) ~= "table" then ns.db.levelHistory = {} end
    return ns.db.levelHistory
end

-- this character's entry, kept up to date
local function myEntry()
    local h = history()
    local key, name = charKey()
    if not (h and key) then return nil end
    local e = h[key]
    if type(e) ~= "table" then e = { reached = {} }; h[key] = e end
    if type(e.reached) ~= "table" then e.reached = {} end
    e.name = name
    local class
    if type(UnitClass) == "function" then local _, c = UnitClass("player"); class = plain(c) end
    if type(class) == "string" then e.class = class end
    e.level = ns.PlayerLevel()
    local s = store()
    if s then e.levelSec = s.levelSec end
    return e
end
ns.LevelingEntry = myEntry

-- /played right now: the last reading plus the time since
local function playedNow()
    local s = store()
    if not (s and type(s.played) == "number") then return nil end
    if type(s.playedAt) == "number" and type(time) == "function" then return s.played + math.max(0, time() - s.playedAt) end
    return s.played
end
ns.PlayedNow = playedNow

-- note the /played you reached a level at
local function noteReached(level, total)
    local e = myEntry()
    if not (e and type(level) == "number" and type(total) == "number") then return end
    if not e.reached[level] or total < e.reached[level] then e.reached[level] = total end
    e.played = total
end
ns.NoteReachedLevel = noteReached

-- the others: { name, class, level, played, reached }, by level
function ns.OtherCharacters()
    local h = history()
    local mine = charKey()
    local out = {}
    for key, e in pairs(h or {}) do
        if key ~= mine and type(e) == "table" and type(e.name) == "string" then table.insert(out, e) end
    end
    table.sort(out, function(a, b) return (a.level or 0) > (b.level or 0) end)
    return out
end

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------
local function refreshIfOpen()
    local f = _G.ForeverBiSFrame
    if f and f:IsShown() and ns.RefreshBrowser then ns.RefreshBrowser() end
end

ns.On("PLAYER_ENTERING_WORLD", function(_, isLogin, isReload)
    if not session then
        session = { t = now(), cum = ns.TotalXP() }
        if ns.IsLeveling() and C_Timer and C_Timer.After then C_Timer.After(4, ns.RequestPlayedQuietly) end
    end
    if ns.char then
        local s = store()
        if s then s.stretch = nil end   -- a login or loading screen starts a new stretch
    end
    if not ns.levelTicker and C_Timer and C_Timer.NewTicker then
        -- if the game ever refuses a value here, skip that tick quietly rather
        -- than raising the same error every 10 seconds
        ns.levelTicker = C_Timer.NewTicker(TICK, function() pcall(ns.LevelingTick, TICK) end)
    end
end)

ns.On("PLAYER_XP_UPDATE", function()
    if ns.char and ns.char.listMode == "leveling" then refreshIfOpen() end
end)

local pendingDing
ns.On("PLAYER_LEVEL_UP", function(_, newLevel)
    -- note the /played you dinged at: ask the game quietly, or work it out
    -- from the last reading if it can't be asked without printing to chat
    if type(newLevel) == "number" then
        pendingDing = newLevel
        local est = playedNow()
        if est then noteReached(newLevel, est) end
        if C_Timer and C_Timer.After then C_Timer.After(2, ns.RequestPlayedQuietly) end
    end
    -- the tabs change at 60; the new level shows once the game has it
    if C_Timer and C_Timer.After then C_Timer.After(1, refreshIfOpen) end
    if ns.UpdateRaidCompanion and C_Timer and C_Timer.After then C_Timer.After(1, ns.UpdateRaidCompanion) end
end)

ns.On("TIME_PLAYED_MSG", function(_, total, level)
    local s = store()
    if s and type(total) == "number" then s.played = total; s.playedAt = time and time() or nil end
    if type(level) == "number" then playedInfo = { level = level, lvl = ns.PlayerLevel(), t = now() } end
    if type(total) == "number" then
        if pendingDing and type(level) == "number" then
            -- the reading right after a ding: the time at the new level is the time since it
            noteReached(pendingDing, total - level)
            pendingDing = nil
        else
            local e = myEntry()
            if e then e.played = total end
        end
    end
    -- the chat windows get this same event right after us: keep them quiet
    -- only if we asked
    if quietUntil > now() then quietUntil = now() + 0.2 end
end)

-- kill XP: "Highland Strider dies, you gain 167 experience." (the first number)
ns.On("CHAT_MSG_COMBAT_XP_GAIN", function(_, msg)
    if type(msg) ~= "string" then return end
    local digits = msg:match("(%d[%d,%.]*)")
    if not digits then return end
    local n = tonumber((digits:gsub("[,%.]", "")))
    -- a kill names a mob; quest and discovery XP lines don't say "dies"
    -- in English, so in other languages any XP line counts
    if n and n > 0 and (not msg:find("xperience", 1, true) or msg:find("dies", 1, true)) then ns.lastKillXP = n end
end)
