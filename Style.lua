local _, ns = ...

----------------------------------------------------------------------
-- One look for every window: flat dark panels, thin borders, flat
-- buttons, and tabs that join the window when selected. Used by the gear
-- window (Browser.lua) and the Profession Guides (Campfire/UI).
----------------------------------------------------------------------
local S = {}
ns.Style = S

S.C = {
    bg         = { 0.055, 0.055, 0.065, 0.97 },   -- window
    panel      = { 0.085, 0.085, 0.1, 0.92 },     -- boxes inside a window
    panelHi    = { 0.11, 0.105, 0.12, 0.95 },
    edge       = { 0.24, 0.23, 0.26, 1 },         -- window and box borders
    line       = { 0.17, 0.17, 0.19, 1 },         -- separators
    title      = { 0.1, 0.095, 0.11, 1 },         -- title bar
    button     = { 0.14, 0.135, 0.155, 1 },
    buttonEdge = { 0.3, 0.29, 0.32, 1 },
    tab        = { 0.07, 0.07, 0.08, 0.97 },
    accent     = { 1, 0.78, 0.25, 1 },             -- gold
    text       = { 0.9, 0.9, 0.92 },
    muted      = { 0.55, 0.55, 0.6 },
}
local C = S.C

-- the classic stone frames instead, if the player picked them in Settings
function S.Enabled()
    return not (ns.db and ns.db.windowStyle == "classic")
end

function S.Solid(parent, layer, c, sub)
    local t = parent:CreateTexture(nil, layer, nil, sub or 0)
    t:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
    return t
end

-- 1px lines on all four sides, inset by `inset`; returns them so they can be recoloured
function S.Outline(parent, c, inset, layer)
    inset = inset or 0
    local lines = {}
    local function line() local t = S.Solid(parent, layer or "BORDER", c); table.insert(lines, t); return t end
    local top = line()
    top:SetPoint("TOPLEFT", inset, -inset); top:SetPoint("TOPRIGHT", -inset, -inset); top:SetHeight(1)
    local bottom = line()
    bottom:SetPoint("BOTTOMLEFT", inset, inset); bottom:SetPoint("BOTTOMRIGHT", -inset, inset); bottom:SetHeight(1)
    local left = line()
    left:SetPoint("TOPLEFT", inset, -inset); left:SetPoint("BOTTOMLEFT", inset, inset); left:SetWidth(1)
    local right = line()
    right:SetPoint("TOPRIGHT", -inset, -inset); right:SetPoint("BOTTOMRIGHT", -inset, inset); right:SetWidth(1)
    lines.top, lines.bottom, lines.left, lines.right = top, bottom, left, right
    return lines
end

function S.SetLinesColor(lines, c)
    for _, t in ipairs(lines or {}) do t:SetColorTexture(c[1], c[2], c[3], c[4] or 1) end
end

function S.HideArt(f)
    for _, r in ipairs({ f:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "Texture" then r:SetAlpha(0) end
    end
end

function S.Gradient(t, bottom, top)
    if t.SetGradient and CreateColor then
        pcall(t.SetGradient, t, "VERTICAL", CreateColor(unpack(bottom)), CreateColor(unpack(top)))
    end
end

-- A window: dark fill, black + soft border, title bar with a faint gradient.
-- titleH is the title bar's height.
function S.Window(f, titleH)
    titleH = titleH or 24
    S.HideArt(f)
    for _, key in ipairs({ "NineSlice", "Inset", "Bg", "TitleBg", "TopTileStreaks" }) do
        if type(f[key]) == "table" and f[key].SetAlpha then f[key]:SetAlpha(0) end
    end
    if f.SetBackdrop and f.GetBackdrop and f:GetBackdrop() then f:SetBackdrop(nil) end
    local bg = S.Solid(f, "BACKGROUND", C.bg, -8)
    bg:SetAllPoints()
    S.Outline(f, { 0, 0, 0, 1 }, 0)
    S.Outline(f, C.edge, 1)
    local band = S.Solid(f, "BACKGROUND", C.title, -7)
    band:SetPoint("TOPLEFT", 2, -2); band:SetPoint("TOPRIGHT", -2, -2); band:SetHeight(titleH)
    S.Gradient(band, C.title, { 0.16, 0.15, 0.17, 1 })
    local under = S.Solid(f, "BORDER", C.line)
    under:SetPoint("TOPLEFT", 2, -2 - titleH); under:SetPoint("TOPRIGHT", -2, -2 - titleH); under:SetHeight(1)
    -- a thin gold line along the very top
    local glint = S.Solid(f, "BORDER", { C.accent[1], C.accent[2], C.accent[3], 0.55 })
    glint:SetPoint("TOPLEFT", 2, -2); glint:SetPoint("TOPRIGHT", -2, -2); glint:SetHeight(1)
    f.styleBg, f.styleTitle = bg, band
    return f
end

-- A box inside a window (replaces the tooltip-style backdrop)
function S.Panel(f, c)
    if f.SetBackdrop and f.GetBackdrop and f:GetBackdrop() then f:SetBackdrop(nil) end
    f.styleBg = S.Solid(f, "BACKGROUND", c or C.panel, -8)
    f.styleBg:SetAllPoints()
    f.styleEdge = S.Outline(f, C.line, 0, "BACKGROUND")
    return f
end

local TEMPLATE_PARTS = { "Left", "Middle", "Right", "LeftDisabled", "MiddleDisabled", "RightDisabled",
    "LeftActive", "MiddleActive", "RightActive", "LeftHighlight", "MiddleHighlight", "RightHighlight" }

local function stripButton(b)
    for _, key in ipairs(TEMPLATE_PARTS) do
        if type(b[key]) == "table" and b[key].SetAlpha then b[key]:SetAlpha(0) end
    end
    for _, get in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture", "GetHighlightTexture" }) do
        local t = b[get] and b[get](b)
        if t and t.SetAlpha then t:SetAlpha(0) end
    end
    S.HideArt(b)
end

local function textColor(b, c)
    local fs = b.GetFontString and b:GetFontString()
    if fs and fs.SetTextColor then fs:SetTextColor(c[1], c[2], c[3]) end
    if type(b.styleLabel) == "table" then b.styleLabel:SetTextColor(c[1], c[2], c[3]) end
end

-- Flat button. opts.menu adds a small arrow (it opens a menu);
-- opts.primary makes it the gold call-to-action.
function S.Button(b, opts)
    if not b or b.styled == true then return b end
    opts = opts or {}
    stripButton(b)
    b.styled = true
    local fill = opts.primary and { 0.26, 0.2, 0.08, 1 } or (opts.color or C.button)
    b.styleBg = S.Solid(b, "BACKGROUND", fill, -8)
    b.styleBg:SetAllPoints()
    S.Gradient(b.styleBg, fill, { math.min(1, fill[1] + 0.04), math.min(1, fill[2] + 0.04), math.min(1, fill[3] + 0.04), 1 })
    b.styleEdge = S.Outline(b, opts.primary and { 0.6, 0.47, 0.18, 1 } or C.buttonEdge, 0, "BACKGROUND")
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetColorTexture(1, 1, 1, 0.06)
    hl:SetAllPoints()
    if b.SetNormalFontObject then
        pcall(b.SetNormalFontObject, b, "GameFontHighlightSmall")
        pcall(b.SetHighlightFontObject, b, "GameFontHighlightSmall")
        pcall(b.SetDisabledFontObject, b, "GameFontDisableSmall")
    end
    local base = opts.primary and C.accent or C.text
    textColor(b, base)
    if opts.menu then
        local arrow = b:CreateTexture(nil, "OVERLAY")
        arrow:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
        arrow:SetTexCoord(0.25, 0.75, 0.3, 0.7)
        arrow:SetSize(10, 8)
        arrow:SetPoint("RIGHT", -6, 0)
        arrow:SetVertexColor(C.muted[1], C.muted[2], C.muted[3])
        b.styleArrow = arrow
        local fs = b.GetFontString and b:GetFontString()
        if fs and fs.ClearAllPoints then fs:ClearAllPoints(); fs:SetPoint("CENTER", -5, 0) end
    end
    -- hover: a gold edge (the HIGHLIGHT layer shows by itself on mouse-over,
    -- so the button's own OnEnter scripts stay free)
    S.Outline(b, C.accent, 0, "HIGHLIGHT")
    return b
end

-- Tab hanging under a window. Selected tabs take the window's colour, lose
-- their top edge (so they join the window) and get a gold bar and text.
function S.Tab(t)
    if not t or t.styled == true then return t end
    stripButton(t)
    if t.SetBackdrop and t.GetBackdrop and t:GetBackdrop() then t:SetBackdrop(nil) end
    t.styled = true
    t.styleBg = S.Solid(t, "BACKGROUND", C.tab, -8)
    t.styleBg:SetAllPoints()
    t.styleEdge = S.Outline(t, C.edge, 0, "BORDER")
    t.styleBar = S.Solid(t, "ARTWORK", C.accent)
    t.styleBar:SetPoint("BOTTOMLEFT", 1, 1); t.styleBar:SetPoint("BOTTOMRIGHT", -1, 1); t.styleBar:SetHeight(2)
    t.styleBar:Hide()
    t.styleCover = S.Solid(t, "ARTWORK", C.bg)   -- hides the window's bottom border above a selected tab
    t.styleCover:SetPoint("TOPLEFT", 1, 1); t.styleCover:SetPoint("TOPRIGHT", -1, 1); t.styleCover:SetHeight(2)
    t.styleCover:Hide()
    local hl = t:CreateTexture(nil, "HIGHLIGHT")
    hl:SetColorTexture(1, 1, 1, 0.05)
    hl:SetAllPoints()
    if t.SetNormalFontObject then
        pcall(t.SetNormalFontObject, t, "GameFontHighlightSmall")
        pcall(t.SetHighlightFontObject, t, "GameFontHighlightSmall")
        pcall(t.SetDisabledFontObject, t, "GameFontDisableSmall")
    end
    S.SetTab(t, false, true)
    return t
end

-- Give a tab an icon left of its text (the text moves right to make room)
function S.TabIcon(t, icon)
    if not icon then return end
    local tex = (type(t.styleIcon) == "table" and t.styleIcon) or t:CreateTexture(nil, "OVERLAY")
    tex:SetTexture(icon)
    tex:SetSize(14, 14)
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    t.styleIcon = tex
    local fs = (t.GetFontString and t:GetFontString()) or (type(t.text) == "table" and t.text) or nil
    if fs and fs.ClearAllPoints then
        fs:ClearAllPoints(); fs:SetPoint("CENTER", 9, 0)
        tex:ClearAllPoints(); tex:SetPoint("RIGHT", fs, "LEFT", -5, 0)
    end
end

-- selected: joined to the window, gold. enabled false: greyed out.
function S.SetTab(t, selected, enabled)
    if not (t and t.styled == true) then return end
    t.styleSelected = selected
    t.styleEnabled = enabled ~= false
    local c = selected and C.bg or C.tab
    t.styleBg:SetColorTexture(c[1], c[2], c[3], c[4])
    t.styleBar:SetShown(selected)
    t.styleCover:SetShown(selected)
    if type(t.styleEdge) == "table" and t.styleEdge.top then t.styleEdge.top:SetShown(not selected) end
    local tc = selected and C.accent or (enabled == false and { 0.4, 0.4, 0.43 } or { 0.72, 0.72, 0.76 })
    textColor(t, tc)
    if type(t.text) == "table" and t.text.SetTextColor then t.text:SetTextColor(tc[1], tc[2], tc[3]) end
    if type(t.styleIcon) == "table" then
        t.styleIcon:SetDesaturated(enabled == false)
        t.styleIcon:SetAlpha((selected and 1) or (enabled == false and 0.4) or 0.8)
    end
    if t.Enable then if enabled == false then t:Disable() else t:Enable() end end
end

-- Square checkbox: a dark box with a border, the game's gold tick when checked
function S.Check(cb)
    if not cb or cb.styled == true then return cb end
    cb.styled = true
    for _, get in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture", "GetDisabledTexture" }) do
        local t = cb[get] and cb[get](cb)
        if t and t.SetAlpha then t:SetAlpha(0) end
    end
    local box = CreateFrame("Frame", nil, cb)
    box:SetSize(14, 14)
    box:SetPoint("CENTER")
    box:SetFrameLevel(math.max(0, cb:GetFrameLevel() - 1))
    local bg = S.Solid(box, "BACKGROUND", { 0.03, 0.03, 0.04, 1 })
    bg:SetAllPoints()
    cb.styleEdge = S.Outline(box, C.buttonEdge, 0, "BORDER")
    cb.styleBox = box
    local ck = cb.GetCheckedTexture and cb:GetCheckedTexture()
    if ck and ck.ClearAllPoints then ck:ClearAllPoints(); ck:SetPoint("CENTER", 1, 1); ck:SetSize(20, 20) end
    -- hover: gold edge round the box
    local hl = cb:CreateTexture(nil, "HIGHLIGHT")
    hl:SetColorTexture(1, 0.82, 0.25, 0.12)
    hl:SetPoint("TOPLEFT", box, "TOPLEFT", 1, -1); hl:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -1, 1)
    return cb
end

-- Flat close button: an "x" that turns gold on hover
function S.Close(b)
    if not b or b.styled == true then return b end
    stripButton(b)
    b.styled = true
    b:SetSize(20, 20)
    local x = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    x:SetPoint("CENTER", 0, 1)
    x:SetText("×")
    if x:GetText() ~= "×" or (x.GetStringWidth and x:GetStringWidth() == 0) then x:SetText("x") end
    x:SetTextColor(C.muted[1], C.muted[2], C.muted[3])
    b.styleLabel = x
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetColorTexture(1, 1, 1, 0.08)
    hl:SetAllPoints()
    local xh = b:CreateFontString(nil, "HIGHLIGHT", "GameFontHighlightLarge")
    xh:SetPoint("CENTER", 0, 1)
    xh:SetText(x:GetText())
    xh:SetTextColor(C.accent[1], C.accent[2], C.accent[3])
    return b
end

-- Slimmer scroll bar: hide the stone track, keep the thumb and arrows
function S.ScrollBar(scroll)
    local bar = scroll and (scroll.ScrollBar or (scroll.GetName and scroll:GetName() and _G[scroll:GetName() .. "ScrollBar"]))
    if not bar or bar.styled == true then return end
    bar.styled = true
    for _, r in ipairs({ bar:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "Texture" and r ~= (bar.GetThumbTexture and bar:GetThumbTexture()) then r:SetAlpha(0) end
    end
    for _, key in ipairs({ "Background", "Track", "Top", "Bottom", "Middle" }) do
        if type(bar[key]) == "table" and bar[key].SetAlpha then bar[key]:SetAlpha(0) end
    end
    local track = S.Solid(bar, "BACKGROUND", { 0, 0, 0, 0.35 })
    track:SetPoint("TOPLEFT", 4, -16); track:SetPoint("BOTTOMRIGHT", -4, 16)
end
