--[[
    Leveling: how long until level 60.

    While a character under 60 plays, this keeps a log of XP gained per few
    minutes of play (time spent AFK doesn't count), saved per character. Your
    pace is compared with a typical pace curve, and the curve, scaled to your
    pace, gives the time left to the next level, to 40 and to 60.
]]
local ADDON, ns = ...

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

-- Typical XP per hour of play at a level: about 150 hours (6 days /played)
-- from 1 to 60, faster per hour as you level.
local function typicalRate(level)
    return 172 * (math.max(1, level) + 9) ^ 1.3
end
ns.TypicalXPRate = typicalRate

local TICK = 10              -- seconds between play-time samples
local BUCKET_SEC = 300       -- one log entry per 5 minutes of play
local KEEP_BUCKETS = 48      -- your pace is from the last 4 hours of play
local MIN_SEC = 900          -- 15 minutes of play before we trust your pace

function ns.PlayerLevel()
    local f = UnitLevel
    local l = type(f) == "function" and f("player") or nil
    if type(l) ~= "number" or l < 1 then return ns.MAX_LEVEL end
    return l
end

function ns.IsLeveling()
    return ns.PlayerLevel() < ns.MAX_LEVEL
end

local function num(f, ...)
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, ...)
    if ok and type(v) == "number" then return v end
    return nil
end

local function store()
    if not ns.char then return nil end
    local s = ns.char.leveling
    if type(s) ~= "table" then s = {}; ns.char.leveling = s end
    if type(s.buckets) ~= "table" then s.buckets = {} end
    if type(s.levelSec) ~= "table" then s.levelSec = {} end
    return s
end

-- the open log entry for this level (a new one every 5 minutes of play)
local function bucket(s, level)
    local b = s.buckets[#s.buckets]
    if type(b) ~= "table" or b.lvl ~= level or (b.sec or 0) >= BUCKET_SEC then
        b = { lvl = level, xp = 0, sec = 0 }
        table.insert(s.buckets, b)
        while #s.buckets > KEEP_BUCKETS do table.remove(s.buckets, 1) end
    end
    return b
end

-- how much XP a level takes, scaled to Forever's real figure when we know it
local function need(level, scale)
    return (XP_TO_LEVEL[level] or 0) * (scale or 1)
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
local last   -- { lvl, xp, max } at the last XP update

local function resync()
    local lvl = ns.PlayerLevel()
    last = { lvl = lvl, xp = num(UnitXP, "player") or 0, max = num(UnitXPMax, "player") or need(lvl) }
end

-- add the XP gained since the last update to the log
function ns.LevelingXPUpdate()
    local s = store()
    if not s then return end
    if not last then resync() return end
    local lvl = ns.PlayerLevel()
    local xp = num(UnitXP, "player") or 0
    local max = num(UnitXPMax, "player") or need(lvl)
    local gained, nextLvl, nextMax = 0, lvl, max
    if lvl == last.lvl and xp >= last.xp then
        gained = xp - last.xp
    elseif lvl > last.lvl then
        -- the rest of the old level, any whole levels in between, and this one so far
        gained = math.max(0, last.max - last.xp) + xp
        for l = last.lvl + 1, lvl - 1 do gained = gained + need(l, scaleNow()) end
    elseif lvl == last.lvl then
        -- XP went down without the level going up yet: a level-up whose new
        -- level hasn't reached us. Count the wrap and expect the next level.
        gained = math.max(0, last.max - last.xp) + xp
        nextLvl = lvl + 1
        nextMax = need(nextLvl, scaleNow())
    end
    if lvl < ns.MAX_LEVEL and gained > 0 and gained < 1e6 then
        local b = bucket(s, math.min(last.lvl, lvl))
        b.xp = b.xp + gained
    end
    last = { lvl = nextLvl, xp = xp, max = nextMax }
end

-- every 10 seconds of play (not AFK) counts toward your pace
function ns.LevelingTick(sec)
    local s = store()
    if not s then return end
    local lvl = ns.PlayerLevel()
    if lvl >= ns.MAX_LEVEL then return end
    local afk = type(UnitIsAFK) == "function" and UnitIsAFK("player")
    if afk == true or afk == 1 then return end
    sec = sec or TICK
    local b = bucket(s, lvl)
    b.sec = b.sec + sec
    s.levelSec[lvl] = (s.levelSec[lvl] or 0) + sec
end

----------------------------------------------------------------------
-- Estimate
----------------------------------------------------------------------
-- your pace against the typical curve (1 = typical, 2 = twice as fast)
function ns.LevelingPace()
    local s = store()
    if not s then return 1, false, 0 end
    local xp, expect, sec = 0, 0, 0
    for _, b in ipairs(s.buckets) do
        if type(b) == "table" and type(b.sec) == "number" and b.sec > 0 then
            xp = xp + (b.xp or 0)
            sec = sec + b.sec
            expect = expect + b.sec * typicalRate(b.lvl or 1) / 3600
        end
    end
    if sec < MIN_SEC or xp <= 0 or expect <= 0 then return 1, false, sec end
    local pace = xp / expect
    pace = math.max(0.25, math.min(4, pace))
    return pace, true, sec, xp / sec * 3600
end

-- seconds of play from now to the start of level `target`
function ns.LevelingTimeTo(target, pace)
    local lvl = ns.PlayerLevel()
    if lvl >= target then return 0 end
    pace = pace or ns.LevelingPace()
    local scale = scaleNow()
    local xp = num(UnitXP, "player") or 0
    local secs = 0
    for l = lvl, target - 1 do
        local left = need(l, scale)
        if l == lvl then
            local max = num(UnitXPMax, "player")
            left = math.max(0, (max and max > 0 and max or left) - xp)
        end
        secs = secs + left / (typicalRate(l) * pace) * 3600
    end
    return secs
end

-- share of all the XP from 1 to 60 you've earned
function ns.LevelingProgress()
    local lvl = ns.PlayerLevel()
    if lvl >= ns.MAX_LEVEL then return 1 end
    local total, done = 0, 0
    for l = 1, ns.MAX_LEVEL - 1 do
        total = total + XP_TO_LEVEL[l]
        if l < lvl then done = done + XP_TO_LEVEL[l] end
    end
    local max = num(UnitXPMax, "player")
    local xp = num(UnitXP, "player") or 0
    if max and max > 0 then done = done + XP_TO_LEVEL[lvl] * math.min(1, xp / max) end
    return done / total
end

function ns.FormatPlayTime(sec)
    sec = math.floor((sec or 0) + 0.5)
    if sec < 60 then return "under a minute" end
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    if h == 0 then return m .. "m" end
    if h >= 100 then return h .. "h" end
    if m == 0 then return h .. "h" end
    return h .. "h " .. m .. "m"
end

local function formatDays(sec)
    local d = math.floor(sec / 86400)
    local h = math.floor((sec % 86400) / 3600)
    if d == 0 then return h .. "h" end
    return d .. "d " .. h .. "h"
end

----------------------------------------------------------------------
-- The Leveling tab
----------------------------------------------------------------------
local function progressBar(pane)
    if pane.lvlBar then return pane.lvlBar end
    local bar = CreateFrame("Frame", nil, pane.child)
    bar:SetHeight(20)
    bar:SetPoint("TOPLEFT", pane.child, "TOPLEFT", 0, -26)
    bar.bg = bar:CreateTexture(nil, "BACKGROUND")
    bar.bg:SetAllPoints()
    bar.bg:SetColorTexture(0.08, 0.08, 0.1, 0.9)
    bar.fill = bar:CreateTexture(nil, "ARTWORK")
    bar.fill:SetPoint("TOPLEFT")
    bar.fill:SetPoint("BOTTOMLEFT")
    bar.fill:SetColorTexture(0.58, 0.31, 0.86, 0.9)   -- the XP bar's purple
    bar.label = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.label:SetPoint("CENTER")
    bar.title = pane.child:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    bar.title:SetPoint("BOTTOMLEFT", bar, "TOPLEFT", 0, 6)
    bar.title:SetJustifyH("LEFT")
    pane.lvlBar = bar
    return bar
end

-- the other pages put the text back at the top
function ns.HideLevelingBar(pane)
    if pane and pane.lvlBar then
        pane.lvlBar:Hide()
        pane.lvlBar.title:Hide()
        pane.text:ClearAllPoints()
        pane.text:SetPoint("TOPLEFT", 0, 0)
    end
end

function ns.ShowLevelingPage(pane)
    local w = math.max(300, (pane:GetWidth() or 640) - 60)
    pane.child:SetWidth(w)
    pane.text:SetWidth(w)
    local G, W, D, OK = "|cffffd100", "|cffffffff", "|cffaaaaaa", "|cff33ff33"
    local lvl = ns.PlayerLevel()
    local out = {}
    local function add(s) table.insert(out, s) end

    local pace, measured, sec, rate = ns.LevelingPace()
    local to60 = ns.LevelingTimeTo(ns.MAX_LEVEL, pace)
    local progress = ns.LevelingProgress()

    local bar = progressBar(pane)
    bar:SetWidth(w)
    bar:Show()
    bar.title:Show()
    bar.title:SetText("Level " .. lvl .. "  >  60:  about " .. ns.FormatPlayTime(to60) .. " of play")
    bar.fill:SetWidth(math.max(1, w * progress))
    bar.label:SetText(math.floor(progress * 100) .. "% of the XP from 1 to 60")
    pane.text:ClearAllPoints()
    pane.text:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -14)

    -- milestones
    add(G .. "Time to go|r")
    local xp, max = num(UnitXP, "player") or 0, num(UnitXPMax, "player")
    local nextLine = W .. "Level " .. (lvl + 1) .. "|r:  " .. ns.FormatPlayTime(ns.LevelingTimeTo(lvl + 1, pace))
    if max and max > 0 then
        nextLine = nextLine .. D .. "   (" .. (max - xp) .. " XP to go)|r"
    end
    add(nextLine)
    if lvl < 40 then
        add(W .. "Level 40|r:  " .. ns.FormatPlayTime(ns.LevelingTimeTo(40, pace)) .. D .. "   (riding)|r")
    end
    if lvl < 50 and lvl + 1 < 50 then
        add(W .. "Level 50|r:  " .. ns.FormatPlayTime(ns.LevelingTimeTo(50, pace)))
    end
    add(W .. "Level 60|r:  " .. ns.FormatPlayTime(to60))
    add(D .. "At 2 hours a day: about " .. math.max(1, math.ceil(to60 / 7200)) .. " days.  At 4 hours a day: about "
        .. math.max(1, math.ceil(to60 / 14400)) .. " days.|r")
    add(" ")

    -- your pace
    add(G .. "Your pace|r")
    if measured then
        add(W .. math.floor((rate or 0) / 100 + 0.5) * 100 .. " XP per hour|r" .. D .. " lately, from your last "
            .. ns.FormatPlayTime(sec) .. " of play.|r")
        local pct = math.floor(pace * 100 + 0.5)
        if pct >= 110 then add(OK .. pct .. "% of a typical pace: faster than most.|r")
        elseif pct <= 90 then add(W .. pct .. "% of a typical pace.|r")
        else add(W .. "About a typical pace.|r") end
        add(D .. "Times above are your pace carried forward. Higher levels give more XP per hour, and that's counted in.|r")
    else
        add(W .. "Learning your pace...|r" .. D .. " (" .. ns.FormatPlayTime(sec) .. " of play logged so far; it takes about 15 minutes).|r")
        add(D .. "Until then the times above are for a typical pace: about 6 days of /played from 1 to 60.|r")
    end
    add(D .. "Time spent AFK isn't counted.|r")
    local rested = num(GetXPExhaustion)
    if rested and rested > 0 then
        add(OK .. "Rested: " .. rested .. " XP.|r" .. D .. " Kills give double XP until it's used up, so the next stretch goes faster.|r")
    end
    add(" ")

    -- how long recent levels took
    local s = store()
    if s then
        local rows = {}
        for l = lvl - 1, math.max(1, lvl - 5), -1 do
            local t = s.levelSec[l]
            if type(t) == "number" and t >= 60 then
                table.insert(rows, W .. "Level " .. l .. "|r:  " .. ns.FormatPlayTime(t))
            end
        end
        if #rows > 0 then
            add(G .. "Recent levels|r" .. D .. "  (play time at each level)|r")
            for _, r in ipairs(rows) do add(r) end
            add(" ")
        end
        if type(s.played) == "number" and s.played > 0 then
            add(G .. "Played so far|r")
            add(W .. formatDays(s.played) .. "|r" .. D .. "  (as of your last /played; type /played to update)|r")
            add(" ")
        end
    end

    add(D .. "Raid Check and Bosses open at level 60. Gear, enchants and consumables are the level 60 lists, there to plan ahead.|r")
    pane.text:SetText(table.concat(out, "\n"))
    pane.child:SetHeight((pane.text:GetStringHeight() or 400) + 80)
end

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------
local function refreshIfOpen()
    local f = _G.ForeverBiSFrame
    if f and f:IsShown() and ns.RefreshBrowser then ns.RefreshBrowser() end
end

ns.On("PLAYER_ENTERING_WORLD", function()
    resync()
    if not ns.levelTicker and C_Timer and C_Timer.NewTicker then
        ns.levelTicker = C_Timer.NewTicker(TICK, function() ns.LevelingTick(TICK) end)
    end
end)

ns.On("PLAYER_XP_UPDATE", function()
    ns.LevelingXPUpdate()
    if ns.char and ns.char.listMode == "leveling" then refreshIfOpen() end
end)

ns.On("PLAYER_LEVEL_UP", function()
    -- the tabs change at 60; the new level shows once the game has it
    if C_Timer and C_Timer.After then C_Timer.After(1, refreshIfOpen) end
    if ns.UpdateRaidCompanion and C_Timer and C_Timer.After then C_Timer.After(1, ns.UpdateRaidCompanion) end
end)

ns.On("TIME_PLAYED_MSG", function(_, total)
    local s = store()
    if s and type(total) == "number" then s.played = total; s.playedAt = time and time() or nil end
end)
