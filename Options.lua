local _, ns = ...
local CreateFrame = ns.NewFrame   -- (Pad.lua)

local category
local panel

local function checkbox(parent, label, tip, get, set, anchor, yOff)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, yOff or -6)
    cb.label = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    cb.label:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    cb.label:SetText(label)
    cb:SetScript("OnShow", function(self) self:SetChecked(get()) end)
    cb:SetScript("OnClick", function(self) set(self:GetChecked() and true or false) end)
    if tip then
        cb:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(label)
            GameTooltip:AddLine(tip, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    return cb
end

local function presetLabel(key)
    for _, p in ipairs(ns.LinkPresets) do if p.key == key then return p.label end end
    return key
end

local function buildPanel()
    panel = CreateFrame("Frame")
    panel.name = ns.title

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(ns.title)

    local sub = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    local latest = ns.Phases[ns.LatestPhase()]
    sub:SetText("Current: " .. latest.label .. (latest.subtitle and (" - " .. latest.subtitle) or "")
        .. "  |  Data: " .. (latest.source or "?") .. ", checked " .. (latest.checked or "?"))

    local c1 = checkbox(panel, "Show BiS info on item tooltips", nil,
        function() return ns.db.showTooltip end,
        function(v) ns.db.showTooltip = v end, sub, -14)
    panel.first = c1
    local c2 = checkbox(panel, "Only show my own class on tooltips", nil,
        function() return ns.db.tooltipOwnClass end,
        function(v) ns.db.tooltipOwnClass = v end, c1)
    local c3 = checkbox(panel, "Show tooltip info during combat",
        "Off by default. In combat some item data is hidden from addons, so lines may be missing anyway.",
        function() return ns.db.tooltipInCombat end,
        function(v) ns.db.tooltipInCombat = v end, c2)
    local c3b = checkbox(panel, "Tooltips: include older phases",
        "Off: tooltips only list specs the item is BiS for in the current phase. On: also list older phases, tagged P1, P2...",
        function() return ns.db.tooltipPhases == "all" end,
        function(v) ns.db.tooltipPhases = v and "all" or "current" end, c3)
    local c3c = checkbox(panel, "Show \"BiS for you\" verdict for my spec",
        "Adds a green line when an item is on your own spec's BiS list. Your spec is the one picked in the browser for your class, otherwise your active specialization.",
        function() return ns.db.showVerdict end,
        function(v) ns.db.showVerdict = v end, c3b)
    local c3d = checkbox(panel, "Also show \"Not BiS\" and my BiS item on other gear",
        "On gear that isn't on your list, shows what your BiS item for that slot is (uncommon quality and above).",
        function() return ns.db.showNotBis end,
        function(v) ns.db.showNotBis = v end, c3c)
    local c4 = checkbox(panel, "Show minimap button", nil,
        function() return not ns.db.minimap.hide end,
        function(v) ns.db.minimap.hide = not v; ns.UpdateMinimap() end, c3d)
    local c5 = checkbox(panel, "Shrink the browser next to the character window",
        "When you open your character window, the browser gets narrower and moves beside it so you can compare your gear. It goes back to normal when you close the character window.",
        function() return ns.db.compactWithCharacter end,
        function(v) ns.db.compactWithCharacter = v; if ns.UpdateCompact then ns.UpdateCompact() end end, c4)
    local c5b = checkbox(panel, "Show the raid check next to the character window",
        "When you open your character window, the raid check panel opens beside it. You can also see it any time on the browser's Raid Check tab.",
        function() return ns.db.raidWithCharacter end,
        function(v) ns.db.raidWithCharacter = v; if ns.UpdateRaidCompanion then ns.UpdateRaidCompanion() end end, c5)

    local c5c = checkbox(panel, "Stone and gold window style (type /reload after changing)",
        "On: a stone window with gold corners, your spec's portrait and a dark page for the lists. Off: the game's plain window frame and tabs.",
        function() return ns.db.windowStyle ~= "classic" end,
        function(v) ns.db.windowStyle = v and "sleek" or "classic" end, c5b)
    local c5d = checkbox(panel, "Small window fades while you move",
        "Drag the browser's corner to make it narrow and it becomes a mini window, for browsing on the go. With this on, it goes see-through while you're running and comes back when you stop or point at it.",
        function() return ns.db.miniFade ~= false end,
        function(v) ns.db.miniFade = v; if ns.UpdateMiniFade then ns.UpdateMiniFade() end end, c5c)

    -- Holiday theme
    local HOLIDAY_LABELS = { auto = "Seasons (changes by date)", christmas = "Christmas", winter = "Winter",
        spring = "Spring", summer = "Summer", fall = "Fall", on = "Christmas", off = "Off" }
    local holidayHeader = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    holidayHeader:SetPoint("TOPLEFT", c5d, "BOTTOMLEFT", 0, -18)
    holidayHeader:SetText("Theme (Christmas, winter, spring, summer and fall decorations)")
    local holidayButton = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    holidayButton:SetSize(260, 24)
    holidayButton:SetPoint("TOPLEFT", holidayHeader, "BOTTOMLEFT", 0, -8)
    local function holidayText()
        holidayButton:SetText(HOLIDAY_LABELS[ns.db.holidayTheme or "auto"] or HOLIDAY_LABELS.auto)
    end
    holidayButton:SetScript("OnClick", function(self)
        ns.OpenMenu(self, function(_, root)
            for _, k in ipairs({ "auto", "christmas", "winter", "spring", "summer", "fall", "off" }) do
                root:CreateRadio(HOLIDAY_LABELS[k],
                    function() return (ns.db.holidayTheme or "auto") == k end,
                    function()
                        ns.db.holidayTheme = k
                        holidayText()
                        if ns.RefreshBrowser then ns.RefreshBrowser() end
                    end)
            end
        end)
    end)

    -- Link site
    local linkHeader = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    linkHeader:SetPoint("TOPLEFT", holidayButton, "BOTTOMLEFT", 0, -18)
    linkHeader:SetText("Copy-paste link")

    local siteButton = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    siteButton:SetSize(200, 24)
    siteButton:SetPoint("TOPLEFT", linkHeader, "BOTTOMLEFT", 0, -8)

    local tmplLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    tmplLabel:SetPoint("TOPLEFT", siteButton, "BOTTOMLEFT", 0, -12)
    tmplLabel:SetText("Custom template ({id} = item ID, {name} = item name):")

    local tmpl = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
    tmpl:SetSize(460, 22)
    tmpl:SetPoint("TOPLEFT", tmplLabel, "BOTTOMLEFT", 6, -4)
    tmpl:SetAutoFocus(false)

    local preview = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    preview:SetPoint("TOPLEFT", tmpl, "BOTTOMLEFT", -6, -8)
    preview:SetWidth(520)
    preview:SetJustifyH("LEFT")

    local function refresh()
        holidayText()
        siteButton:SetText(presetLabel(ns.db.linkPreset))
        tmpl:SetText(ns.db.customTemplate or "")
        if ns.db.linkPreset == "custom" then tmpl:Enable() else tmpl:Disable() end
        preview:SetText("Example: " .. ns.GetItemURL(13392, "The Postmaster's Seal"))
    end

    tmpl:SetScript("OnEnterPressed", function(self)
        ns.db.customTemplate = self:GetText()
        self:ClearFocus()
        refresh()
    end)
    tmpl:SetScript("OnEditFocusLost", function(self)
        ns.db.customTemplate = self:GetText()
        refresh()
    end)
    tmpl:SetScript("OnEscapePressed", function(self) self:ClearFocus(); refresh() end)

    siteButton:SetScript("OnClick", function(self)
        ns.OpenMenu(self, function(_, root)
            for _, p in ipairs(ns.LinkPresets) do
                root:CreateRadio(p.label,
                    function() return ns.db.linkPreset == p.key end,
                    function() ns.db.linkPreset = p.key; refresh() end)
            end
        end)
    end)

    -- Window size
    local scaleLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    scaleLabel:SetPoint("TOPLEFT", preview, "BOTTOMLEFT", 0, -20)
    scaleLabel:SetText("Browser window size")
    local prev = scaleLabel
    for i, s in ipairs({ { "Auto", "auto" }, { "Small", 0.9 }, { "Normal", 1 }, { "Large", 1.2 }, { "Huge", 1.4 } }) do
        local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        b:SetSize(64, 22)
        if i == 1 then b:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -8)
        else b:SetPoint("LEFT", prev, "RIGHT", 6, 0) end
        b:SetText(s[1])
        b:SetScript("OnClick", function()
            ns.db.windowScale = s[2]
            ns.SetBrowserScale(ns.WindowScale())
        end)
        prev = b
    end
    -- same as /bis reset or right-clicking the resize corner (handy on a controller)
    local resetBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    resetBtn:SetSize(120, 22)
    resetBtn:SetPoint("LEFT", prev, "RIGHT", 14, 0)
    resetBtn:SetText("Reset window")
    resetBtn:SetScript("OnClick", function() if ns.ResetWindow then ns.ResetWindow() end end)

    panel:SetScript("OnShow", refresh)
    return panel
end

function ns.InitOptions()
    local p = buildPanel()
    if Settings and Settings.RegisterCanvasLayoutCategory then
        category = Settings.RegisterCanvasLayoutCategory(p, ns.title)
        Settings.RegisterAddOnCategory(category)
    end
end

-- In the game's controller mode the settings open in a window of our own:
-- opening the game's Settings from an addon blocks the controller (Menu.lua).
local window
local WIN_W, WIN_H = 640, 800
local function openWindow()
    if not window then
        window = CreateFrame("Frame", "ForeverBiSOptionsFrame", UIParent, "BasicFrameTemplateWithInset")
        window:SetSize(WIN_W, WIN_H)
        window:SetPoint("CENTER")
        window:SetFrameStrata("HIGH")
        window:SetToplevel(true)
        window:EnableMouse(true)
        window:SetMovable(true)
        window:SetClampedToScreen(true)
        window:RegisterForDrag("LeftButton")
        window:SetScript("OnDragStart", window.StartMoving)
        window:SetScript("OnDragStop", window.StopMovingOrSizing)
        window:Hide()
        if type(window.CloseButton) == "table" then
            window.CloseButton:SetScript("OnClick", function() ns.CloseWindow(window) end)
        end
        ns.RegisterGamepadFrame(window)
        ns.PadFollow(window, { popup = true, first = function() return panel.first end })
    end
    local screen = UIParent:GetHeight() or 0
    window:SetScale(screen > 0 and math.min(1, (screen - 20) / WIN_H) or 1)
    -- (the game's Settings takes the page back by itself when it shows it)
    panel:SetParent(window)
    panel:ClearAllPoints()
    panel:SetPoint("TOPLEFT", 10, -28)
    panel:SetPoint("BOTTOMRIGHT", -10, 10)
    panel:Show()
    window:Show()
    window:Raise()
end

function ns.OpenOptions()
    if ns.GamepadUI() and panel then
        if not (window and window:IsShown()) then openWindow()
        elseif not ns.PadRegrab(window) then ns.CloseWindow(window) end
        return
    end
    if category and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(category:GetID())
    end
end
