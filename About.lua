local _, ns = ...
local CreateFrame = ns.NewFrame or CreateFrame   -- (Pad.lua, when it's there)

-- The About tab: version and link on top, then what's new by version, with how
-- current the lists are and the commands beside it (below it in a narrow window).

local PAGE_URL = "https://www.curseforge.com/wow/addons/wow-forever-bis-gear"
local GOLD, GREEN = "|cffffd100", "|cff8fd88f"
local PAD, GAP = 12, 12
local OLDER_SHOWN = 6      -- older versions listed before "Show all versions"

local COMMANDS = {
    { "/bis", "open or close this window" },
    { "/bis raid", "Raid Check" },
    { "/fc", "profession guides" },
    { "/bis tracker", "level tracker on or off (under 60)" },
    { "/bis link", "copy the web link of any item" },
    { "/bis settings", "settings" },
    { "/bis reset", "put the window back to its normal size and place" },
    { "/bis holiday", "switch the seasonal decorations" },
    { "/bis minimap", "minimap button on or off" },
}

---------------------------------------------------------------------------
-- Patch notes, the short version
---------------------------------------------------------------------------
local function capital(s) return (s:gsub("^%l", string.upper)) end
local function plain(s) return (s:gsub("%*%*", ""):gsub("`(.-)`", GOLD .. "%1|r")) end

-- the first sentence (not the dot in "wowtbc.gg" or "3.5s")
local function firstSentence(s)
    local from = 1
    while true do
        local a, b = s:find("[%.!?][\"%)]?%s+", from)
        if not a then return s end
        if s:sub(b + 1, b + 1):match("[%u%d\"`/%(]") then return (s:sub(1, b):gsub("%s+$", "")) end
        from = b + 1
    end
end

-- A note from CHANGELOG.md, "**Title:** what changed. More.", as its title and
-- its first sentence, and the mark between them. Without a title: nil and the
-- sentence.
function ns.PatchNoteParts(note)
    local title, rest = note:match("^%*%*(.-)%*%*(.*)$")
    if not title then return nil, plain(firstSentence(note)) end
    if not title:match("[:%.!?]%s*$") and rest:match("%S") then
        -- the bold part runs on into the sentence
        return nil, plain(firstSentence(title .. rest))
    end
    local mark = title:match("([%.!?])%s*$") or ":"
    title = title:gsub("[:%.!?]%s*$", ""):gsub("`", "")
    rest = rest:gsub("^%s+", "")
    return title, rest ~= "" and capital(plain(firstSentence(rest))) or nil, mark
end

-- The note as it shows on the page
function ns.PatchNoteText(note)
    local title, text, mark = ns.PatchNoteParts(note)
    if not title then return text end
    return (title:match("^Fixed") and GREEN or GOLD) .. title .. (text and mark .. "|r " .. text or "|r")
end

-- A closed version's line: how many fixes, and the other notes' titles
function ns.PatchSummary(v)
    local out, fixes = {}, 0
    for _, n in ipairs(v.notes) do
        local title, text = ns.PatchNoteParts(n)
        if title and title:match("^Fixed") then fixes = fixes + 1
        else table.insert(out, ((title or text):gsub("[,%.] .*$", ""):gsub("%.$", ""))) end
    end
    if fixes > 0 then table.insert(out, 1, fixes == 1 and "1 fix" or fixes .. " fixes") end
    return table.concat(out, ", ")
end

function ns.AddonVersion()
    local meta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local version = meta and meta(ns.name, "Version") or "?"
    -- (not the packager's whole keyword: it would be swapped for the version here too)
    if version:sub(1, 1) == "@" then version = "development build" end
    return version
end

---------------------------------------------------------------------------
-- Building blocks
---------------------------------------------------------------------------
local function text(parent, template)
    local fs = parent:CreateFontString(nil, "OVERLAY", template)
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    return fs
end

local function card(parent, title)
    local c = CreateFrame("Frame", nil, parent)
    ns.Style.Panel(c)
    c.title = text(c, "GameFontNormal")
    c.title:SetPoint("TOPLEFT", PAD, -10)
    c.title:SetText(title)
    return c
end

-- the n-th font string of a list, made when first needed
local function line(list, i, parent, template)
    local fs = list[i]
    if not fs then
        fs = text(parent, template)
        fs:SetSpacing(2)
        list[i] = fs
    end
    fs:Show()
    return fs
end
local function hideFrom(list, i) for k = i, #list do list[k]:Hide() end end
local function height(fs, least) return math.max(least or 12, fs:GetStringHeight() or 0) end

local function versionRow(v)
    local b = CreateFrame("Button", nil, v.news)
    b:SetHeight(24)
    b.rule = ns.Style.Solid(b, "BACKGROUND", ns.Style.C.line)
    b.rule:SetPoint("TOPLEFT"); b.rule:SetPoint("TOPRIGHT"); b.rule:SetHeight(1)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 0.82, 0, 0.08)
    b.sign = b:CreateTexture(nil, "ARTWORK")
    b.sign:SetSize(14, 14)
    b.sign:SetPoint("LEFT", 0, 0)
    b.name = text(b, "GameFontNormal")
    b.name:SetPoint("LEFT", 20, 0)
    b.sum = text(b, "ForeverBiSMutedSmall")
    b.sum:SetPoint("LEFT", 72, 0)
    b.sum:SetPoint("RIGHT", -2, 0)
    b.sum:SetWordWrap(false)
    b:SetScript("OnClick", function(self)
        v.open[self.version] = not v.open[self.version]
        ns.RefreshBrowser()
    end)
    return b
end

local function build(pane)
    if pane.about then return pane.about end
    local v = CreateFrame("Frame", nil, pane.child)
    v:SetPoint("TOPLEFT", 0, 0)
    v.open = {}

    v.icon = v:CreateTexture(nil, "ARTWORK")
    v.icon:SetSize(40, 40)
    v.icon:SetPoint("TOPLEFT", 3, -3)
    v.icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
    v.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    ns.Style.IconBorder(v, v.icon, 3)
    v.name = text(v, "GameFontNormalLarge")
    v.name:SetPoint("TOPLEFT", 56, -4)
    v.name:SetText("Forever Best In Slot")
    v.version = text(v, "GameFontHighlight")
    v.version:SetPoint("TOPLEFT", 56, -26)
    v.page = CreateFrame("Button", nil, v, "UIPanelButtonTemplate")
    v.page:SetSize(140, 24)
    v.page:SetText("CurseForge page")
    v.page:SetScript("OnClick", function() ns.ShowLinkPopup("Forever Best In Slot on CurseForge", PAGE_URL) end)
    if ns.Style.Enabled() then ns.Style.Button(v.page) end
    v.help = text(v, "ForeverBiSMutedSmall")
    v.help:SetText("Found a wrong item or a bug? Leave a comment on the CurseForge page.")

    v.news = card(v, "What's new")
    v.notes, v.rows = {}, {}
    v.more = CreateFrame("Button", nil, v.news, "UIPanelButtonTemplate")
    v.more:SetSize(150, 22)
    v.more:SetScript("OnClick", function() v.all = not v.all; ns.RefreshBrowser() end)
    if ns.Style.Enabled() then ns.Style.Button(v.more) end

    v.lists = card(v, "How current the lists are")
    v.what, v.when, v.from = {}, {}, {}
    v.covers, v.client = text(v.lists, "ForeverBiSMutedSmall"), text(v.lists, "ForeverBiSMutedSmall")
    v.covers:SetSpacing(2); v.client:SetSpacing(2)

    v.cmds = card(v, "Commands")
    v.cmd, v.does = {}, {}

    pane.about = v
    return v
end

---------------------------------------------------------------------------
-- Filling it in: each part returns its height
---------------------------------------------------------------------------
local function fillNews(v, w)
    local y, used = 34, 0
    for i, ver in ipairs(ns.PatchNotes or {}) do
        local row = v.rows[i]
        if i > OLDER_SHOWN + 1 and not v.all then
            if row then row:Hide() end
        else
            if not row then row = versionRow(v); v.rows[i] = row end
            row.version = ver.version
            if v.open[ver.version] == nil then v.open[ver.version] = i == 1 end   -- the newest starts open
            local open = v.open[ver.version]
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", PAD, -y)
            row:SetWidth(w - PAD * 2)
            row.name:SetText(ver.version)
            row.sign:SetTexture(open and "Interface\\Buttons\\UI-MinusButton-Up" or "Interface\\Buttons\\UI-PlusButton-Up")
            row.sum:SetText(open and "" or ns.PatchSummary(ver))
            row:Show()
            y = y + 26
            if open then
                for _, n in ipairs(ver.notes) do
                    used = used + 1
                    local fs = line(v.notes, used, v.news, "GameFontHighlight")
                    fs:ClearAllPoints()
                    fs:SetPoint("TOPLEFT", PAD + 20, -y)
                    fs:SetWidth(w - PAD * 2 - 20)
                    fs:SetText(ns.PatchNoteText(n))
                    y = y + height(fs) + 7
                end
                y = y + 5
            end
        end
    end
    hideFrom(v.notes, used + 1)
    local extra = #(ns.PatchNotes or {}) - OLDER_SHOWN - 1
    v.more:SetShown(extra > 0)
    if extra > 0 then
        v.more:SetText(v.all and "Show fewer" or "Show all versions")
        v.more:ClearAllPoints()
        v.more:SetPoint("TOPLEFT", PAD, -(y + 4))
        y = y + 30
    end
    return y + 8
end

local function fillLists(v, w)
    local info, y = ns.DataInfo or {}, 32
    local inner = w - PAD * 2
    local function wrapped(fs, s, gap)
        fs:SetShown(s ~= nil)
        if not s then return end
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", PAD, -y)
        fs:SetWidth(inner)
        fs:SetText(s)
        y = y + height(fs) + gap
    end
    wrapped(v.covers, info.covers, 10)
    for i, l in ipairs(info.lists or {}) do
        local when = line(v.when, i, v.lists, "GameFontNormalSmall")
        when:ClearAllPoints()
        when:SetPoint("TOPRIGHT", -PAD, -y)
        when:SetText(l.date)
        local what = line(v.what, i, v.lists, "GameFontHighlightSmall")
        what:ClearAllPoints()
        what:SetPoint("TOPLEFT", PAD, -y)
        what:SetWidth(math.max(80, inner - (when:GetStringWidth() or 80) - 10))
        what:SetText(l.what)
        y = y + height(what) + 2
        wrapped(line(v.from, i, v.lists, "ForeverBiSMutedSmall"), l.source .. (l.note and " (" .. l.note .. ")" or ""), 8)
    end
    local client = ns.ClientVersionText and ns.ClientVersionText()
    wrapped(v.client, client and ("Your game: " .. client .. ". After a big patch, some picks may be out of date.") or nil, 4)
    return y + 8
end

local function fillCommands(v, w)
    local y = 32
    for i, c in ipairs(COMMANDS) do
        local cmd = line(v.cmd, i, v.cmds, "GameFontNormalSmall")
        cmd:ClearAllPoints()
        cmd:SetPoint("TOPLEFT", PAD, -y)
        cmd:SetText(c[1])
        local does = line(v.does, i, v.cmds, "GameFontHighlightSmall")
        does:ClearAllPoints()
        does:SetPoint("TOPLEFT", PAD + 88, -y)
        does:SetWidth(w - PAD * 2 - 88)
        does:SetText(c[2])
        y = y + height(does) + 6
    end
    return y + 6
end

function ns.ShowAboutPage(pane)
    -- measured from the window: the page's own width lags behind while resizing
    local win = _G.ForeverBiSFrame
    local w = math.max(300, (win and win:GetWidth() or 640) - 60)
    local wide = w >= 620
    local fresh = not (pane.about and pane.about:IsShown())
    local v = build(pane)
    pane.text:SetText("")
    pane.child:SetWidth(w)
    v:SetWidth(w)
    v:Show()

    v.version:SetText("Version " .. ns.AddonVersion() .. ", made by Zaibrax")
    v.page:ClearAllPoints()
    v.help:ClearAllPoints()
    v.help:SetPoint("TOPLEFT", 0, -56)
    v.help:SetWidth(w)
    local top = 56 + height(v.help) + 10
    if wide then
        v.page:SetPoint("TOPRIGHT", 0, -10)
    else
        v.page:SetPoint("TOPLEFT", 0, -top)
        top = top + 34
    end

    local newsW = wide and math.floor((w - GAP) * 0.58) or w
    local sideW = wide and (w - GAP - newsW) or w
    local newsH, listsH, cmdsH = fillNews(v, newsW), fillLists(v, sideW), fillCommands(v, sideW)
    local function place(c, x, y, cw, ch)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", v, "TOPLEFT", x, -y)
        c:SetSize(cw, ch)
    end
    place(v.news, 0, top, newsW, newsH)
    local sideX, sideY = wide and newsW + GAP or 0, wide and top or top + newsH + GAP
    place(v.lists, sideX, sideY, sideW, listsH)
    place(v.cmds, sideX, sideY + listsH + GAP, sideW, cmdsH)
    local h = math.max(top + newsH, sideY + listsH + GAP + cmdsH) + 12
    v:SetHeight(h)
    pane.child:SetHeight(h)
    -- back to the top when the tab opens, not when a version is opened or the window refreshes
    if fresh and pane.scroll and pane.scroll.SetVerticalScroll then pane.scroll:SetVerticalScroll(0) end
end

-- the other pages in this spot
function ns.HideAboutPage(pane)
    if pane and pane.about then pane.about:Hide() end
end
