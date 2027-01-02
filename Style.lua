local _, ns = ...

----------------------------------------------------------------------
-- One look for every window, in the style of the game's own: the game's
-- window frame and red buttons, a stone background, a dark page for the
-- content, gold corners and gold headings. Used by the gear window
-- (Browser.lua) and the Profession Guides (Campfire/UI). The art that isn't
-- the game's is drawn by tools/art/gen_frame.py.
----------------------------------------------------------------------
local S = {}
ns.Style = S

S.C = {
    bg         = { 0.035, 0.03, 0.025, 0.97 },    -- the page inside a window
    panel      = { 0.075, 0.063, 0.045, 0.95 },      -- boxes on the page
    panelHi    = { 0.12, 0.1, 0.07, 0.9 },
    edge       = { 0.42, 0.35, 0.21, 1 },         -- page and box borders (bronze)
    line       = { 0.3, 0.25, 0.16, 1 },          -- separators
    button     = { 0.13, 0.11, 0.08, 1 },
    buttonEdge = { 0.48, 0.4, 0.24, 1 },
    accent     = { 1, 0.82, 0, 1 },               -- the game's gold
    text       = { 1, 1, 1 },
    muted      = { 0.84, 0.8, 0.71 },
    off        = { 0.5, 0.47, 0.42 },             -- greyed out
}
local C = S.C

-- the game's plain window frames instead, if the player picked them in Settings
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

-- Secondary text: the game's grey is too faint on the dark page
if CreateFont then
    local small = CreateFont("ForeverBiSMutedSmall")
    if GameFontHighlightSmall then small:SetFontObject(GameFontHighlightSmall) end
    small:SetTextColor(C.muted[1], C.muted[2], C.muted[3])
end

-- Rare blue, epic purple and shaman blue are dark for small text on a dark
-- page: the same colours, a step brighter. Item links may carry the colour as
-- a hex code or as the quality's number.
local BRIGHT = { ["0070dd"] = "ff4da6ff", ["0070de"] = "ff4da6ff", ["a335ee"] = "ffc77dff", ["8788ee"] = "ffa3a4ff" }
function S.Bright(text)
    text = text:gsub("|c%x%x(%x%x%x%x%x%x)", function(hex)
        local b = BRIGHT[hex:lower()]
        return b and ("|c" .. b) or nil
    end)
    return (text:gsub("|cnIQ3:", "|cff4da6ff"):gsub("|cnIQ4:", "|cffc77dff"))
end

local function art(name) return (ns.TEXTURES or "") .. name end

-- the stone background, repeated instead of stretched
function S.Stone(f, l, t, r, b, sub)
    local tex = f:CreateTexture(nil, "BACKGROUND", nil, sub or -4)
    tex:SetTexture(art("stone"), "REPEAT", "REPEAT")
    tex:SetHorizTile(true); tex:SetVertTile(true)
    tex:SetPoint("TOPLEFT", l or 0, -(t or 0)); tex:SetPoint("BOTTOMRIGHT", -(r or 0), b or 0)
    return tex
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

-- A window. One made from the game's window template keeps its metal frame,
-- title bar and red close button; the inset is replaced by the stone and,
-- with a page rectangle { left, top, right, bottom }, a dark page on it.
-- Any other frame gets the stone with a bronze edge.
function S.Window(f, page)
    if type(f.TitleBg) == "table" or type(f.CloseButton) == "table" then
        for key, r in pairs(f) do
            if type(key) == "string" and (key:find("^Inset") or key == "Bg" or key == "TopTileStreaks")
                and type(r) == "table" and r.SetAlpha then r:SetAlpha(0) end
        end
        -- (high in the layer: the game's own background is drawn over the low ones)
        f.styleBg = S.Stone(f, 3, 22, 3, 4, 5)
    else
        S.HideArt(f)
        if f.SetBackdrop and f.GetBackdrop and f:GetBackdrop() then f:SetBackdrop(nil) end
        f.styleBg = S.Stone(f)
        f.styleEdge = S.Outline(f, { 0, 0, 0, 1 }, 0)
        for _, l in ipairs(S.Outline(f, C.edge, 1)) do table.insert(f.styleEdge, l) end
    end
    if page then
        local p = S.Solid(f, "BACKGROUND", C.bg, 7)
        p:SetPoint("TOPLEFT", page[1], -page[2]); p:SetPoint("BOTTOMRIGHT", -page[3], page[4])
        local lines = {}
        for _, l in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
            local t = S.Solid(f, "BORDER", C.edge)
            t:SetPoint(l[1], p, l[1]); t:SetPoint(l[2], p, l[2])
            if l[1]:sub(1, 3) == l[2]:sub(1, 3) then t:SetHeight(1) else t:SetWidth(1) end
            table.insert(lines, t)
        end
        f.stylePage, f.stylePageEdge = p, lines
    end
    return f
end

-- Gold brackets on the window's corners (the top left has the portrait)
function S.Corners(f, size)
    size = size or 30
    local c = (ns.NewFrame or CreateFrame)("Frame", nil, f)
    c:SetAllPoints()
    c:SetFrameLevel(f:GetFrameLevel() + 2)
    for _, k in ipairs({ { "TOPRIGHT", 4, 4, 1, 0, 0, 1 }, { "BOTTOMLEFT", -4, -4, 0, 1, 1, 0 }, { "BOTTOMRIGHT", 4, -4, 1, 0, 1, 0 } }) do
        local t = c:CreateTexture(nil, "OVERLAY")
        t:SetTexture(art("trim"))
        t:SetTexCoord(k[4], k[5], k[6], k[7])
        t:SetSize(size, size)
        t:SetPoint(k[1], k[2], k[3])
    end
    return c
end

-- A round portrait in a gold ring over the window's top left corner
function S.Portrait(f, size)
    size = size or 58
    local p = (ns.NewFrame or CreateFrame)("Frame", nil, f)
    p:SetSize(size, size)
    p:SetPoint("TOPLEFT", -12, 12)
    p:SetFrameLevel(f:GetFrameLevel() + 45)
    p.back = p:CreateTexture(nil, "BACKGROUND")
    p.back:SetPoint("TOPLEFT", 6, -6); p.back:SetPoint("BOTTOMRIGHT", -6, 6)
    p.back:SetColorTexture(0, 0, 0, 1)
    p.icon = p:CreateTexture(nil, "ARTWORK")
    p.icon:SetPoint("TOPLEFT", 5, -5); p.icon:SetPoint("BOTTOMRIGHT", -5, 5)
    if p.CreateMaskTexture then
        for _, t in ipairs({ p.back, p.icon }) do
            pcall(function()
                local m = p:CreateMaskTexture()
                m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                m:SetAllPoints(t)
                t:AddMaskTexture(m)
            end)
        end
    end
    p.ring = p:CreateTexture(nil, "OVERLAY")
    p.ring:SetTexture(art("ring"))
    p.ring:SetAllPoints()
    return p
end

-- A warm gold glow behind the icon of a 1st place pick or top spec. Drawn on
-- `parent`, under the icon.
function S.Glow(parent, icon, size)
    local glow = {}
    for i, k in ipairs({ 1, 0.8 }) do   -- two layers: one alone is faint on the dark page
        local t = parent:CreateTexture(nil, "BORDER", nil, i)
        t:SetTexture(art("halo"))
        t:SetBlendMode("ADD")
        t:SetPoint("CENTER", icon, "CENTER")
        t:SetSize(size * k, size * k)
        t:Hide()
        glow[i] = t
    end
    function glow:SetShown(on) for _, t in ipairs(self) do t:SetShown(on) end end
    return glow
end

-- A border round an icon, in the item's quality colour
local QUALITY = { [0] = { 0.62, 0.62, 0.62 }, { 0.85, 0.85, 0.85 }, { 0.12, 1, 0 }, { 0, 0.44, 0.87 }, { 0.64, 0.21, 0.93 }, { 1, 0.5, 0 } }
function S.IconBorder(parent, icon, out)
    out = out or 3
    local t = parent:CreateTexture(nil, "OVERLAY", nil, 1)
    t:SetTexture(art("iconborder"))
    t:SetPoint("TOPLEFT", icon, "TOPLEFT", -out, out); t:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", out, -out)
    t:SetVertexColor(C.buttonEdge[1], C.buttonEdge[2], C.buttonEdge[3])
    return t
end
function S.SetIconQuality(border, itemID)
    if not border then return end
    local ok, q = pcall(function() return C_Item.GetItemQualityByID(itemID) end)
    local c = ok and QUALITY[q] or C.buttonEdge
    border:SetVertexColor(c[1], c[2], c[3])
end

-- A box inside a window (replaces the tooltip-style backdrop)
function S.Panel(f, c)
    if f.SetBackdrop and f.GetBackdrop and f:GetBackdrop() then f:SetBackdrop(nil) end
    f.styleBg = S.Solid(f, "BACKGROUND", c or C.panel, -8)
    f.styleBg:SetAllPoints()
    f.styleEdge = S.Outline(f, C.edge, 0, "BORDER")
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

-- A button keeps the game's red look, with small gold text. opts.menu adds
-- an arrow (it opens a menu).
function S.Button(b, opts)
    if not b or b.styled == true then return b end
    opts = opts or {}
    b.styled = true
    if b.SetNormalFontObject then
        pcall(b.SetNormalFontObject, b, "GameFontNormalSmall")
        pcall(b.SetHighlightFontObject, b, "GameFontHighlightSmall")
        pcall(b.SetDisabledFontObject, b, "GameFontDisableSmall")
    end
    if opts.menu then
        local arrow = b:CreateTexture(nil, "OVERLAY")
        arrow:SetTexture(art("arrow"))
        arrow:SetSize(10, 10)
        arrow:SetPoint("RIGHT", -8, -1)
        b.styleArrow = arrow
        local fs = b.GetFontString and b:GetFontString()
        if fs and fs.ClearAllPoints then fs:ClearAllPoints(); fs:SetPoint("CENTER", -6, 0) end
    end
    return b
end

-- Tab hanging under a window: dark with gold text, lighter with white text
-- when selected. opts.box makes it a plain box instead (tabs inside a page).
local TAB_END = 12
function S.Tab(t, opts)
    if not t or t.styled == true then return t end
    stripButton(t)
    if t.SetBackdrop and t.GetBackdrop and t:GetBackdrop() then t:SetBackdrop(nil) end
    t.styled = true
    if opts and opts.box then
        t.styleBox = S.Solid(t, "BACKGROUND", C.button, -8)
        t.styleBox:SetAllPoints()
        t.styleEdge = S.Outline(t, C.edge, 0, "BORDER")
    else
        local function piece(l, r)
            local x = t:CreateTexture(nil, "BACKGROUND", nil, -8)
            x:SetTexCoord(l / 64, r / 64, 0, 1)
            return x
        end
        local a, m, z = piece(0, TAB_END), piece(TAB_END, 64 - TAB_END), piece(64 - TAB_END, 64)
        a:SetPoint("TOPLEFT"); a:SetPoint("BOTTOMLEFT"); a:SetWidth(TAB_END)
        z:SetPoint("TOPRIGHT"); z:SetPoint("BOTTOMRIGHT"); z:SetWidth(TAB_END)
        m:SetPoint("TOPLEFT", a, "TOPRIGHT"); m:SetPoint("BOTTOMRIGHT", z, "BOTTOMLEFT")
        t.styleParts = { a, m, z }
    end
    local hl = t:CreateTexture(nil, "HIGHLIGHT")
    hl:SetColorTexture(1, 0.82, 0, 0.08)
    hl:SetPoint("TOPLEFT", 2, 0); hl:SetPoint("BOTTOMRIGHT", -2, 2)
    if t.SetNormalFontObject then
        pcall(t.SetNormalFontObject, t, "GameFontNormalSmall")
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

-- selected: lighter, white text. enabled false: greyed out, and not clickable
-- unless clickable is true.
function S.SetTab(t, selected, enabled, clickable)
    if not (t and t.styled == true) then return end
    t.styleSelected = selected
    t.styleEnabled = enabled ~= false
    if type(t.styleParts) == "table" then
        for _, x in ipairs(t.styleParts) do x:SetTexture(art(selected and "tab_on" or "tab")) end
    elseif type(t.styleBox) == "table" then
        local c = selected and { 0.33, 0.27, 0.16, 1 } or C.button
        t.styleBox:SetColorTexture(c[1], c[2], c[3], c[4])
        S.SetLinesColor(t.styleEdge, selected and { 0.75, 0.6, 0.25, 1 } or C.edge)
    end
    if type(t.styleParts) == "table" then t:SetHeight(selected and 30 or 27) end   -- the open tab hangs lower
    local tc = selected and C.text or (enabled == false and C.off or C.accent)
    textColor(t, tc)
    if type(t.text) == "table" and t.text.SetTextColor then t.text:SetTextColor(tc[1], tc[2], tc[3]) end
    if type(t.styleIcon) == "table" then
        t.styleIcon:SetDesaturated(enabled == false)
        t.styleIcon:SetAlpha((selected and 1) or (enabled == false and 0.4) or 0.8)
    end
    -- Only when it changes: turning off the button under the mouse runs its OnLeave.
    if t.Enable then
        local on = enabled ~= false or clickable == true
        if t:IsEnabled() ~= on then if on then t:Enable() else t:Disable() end end
    end
end
