local _, ns = ...

----------------------------------------------------------------------
-- Menus, and staying clear of the game's controller mode.
-- With the game's gamepad interface on, an addon that opens one of the
-- game's own menus or windows leaves its controller code in a state where
-- the next protected call fails: "action blocked" and dead buttons until a
-- reload (SetPreferredGamepadInteractTarget). So in that mode the addon
-- shows a menu made of its own plain frames, and never opens the game's
-- settings, quest log or map itself. With mouse and keyboard everything
-- uses the game's menus and windows as usual.
----------------------------------------------------------------------
function ns.GamepadUI()
    if not (InputUtil and InputUtil.IsGamepadUIEnabled) then return false end
    local ok, on = pcall(InputUtil.IsGamepadUIEnabled)
    return ok and on == true
end

local ROW_H, PAD, MIN_MENU_W = 24, 8, 140
local menu

local function closeMenu()
    if menu and menu:IsShown() then ns.CloseWindow(menu) end
end
ns.CloseMenu = closeMenu

-- collects what a menu builder asks for; the same calls the game's menus take
local function collect(build, owner)
    local entries, root = {}, {}
    local function add(e) table.insert(entries, e); return e end
    function root:CreateTitle(text) return add({ kind = "title", text = text }) end
    function root:CreateDivider() return add({ kind = "divider" }) end
    function root:CreateButton(text, click) return add({ kind = "button", text = text, click = click }) end
    function root:CreateRadio(text, checked, click) return add({ kind = "radio", text = text, checked = checked, click = click }) end
    function root:CreateCheckbox(text, checked, click) return add({ kind = "checkbox", text = text, checked = checked, click = click }) end
    build(owner, root)
    return entries
end

local function createMenu()
    -- a click anywhere else closes the menu
    local catcher = CreateFrame("Button", nil, UIParent)
    catcher:SetAllPoints(UIParent)
    catcher:SetFrameStrata("FULLSCREEN_DIALOG")
    catcher:SetFrameLevel(1)
    catcher:RegisterForClicks("AnyUp")
    catcher:SetScript("OnClick", closeMenu)
    catcher:Hide()

    menu = CreateFrame("Frame", "ForeverBiSMenu", UIParent)
    menu.catcher, menu.rows = catcher, {}
    menu:SetFrameStrata("FULLSCREEN_DIALOG")
    menu:SetFrameLevel(10)
    menu:SetClampedToScreen(true)
    menu:EnableMouse(true)
    menu:Hide()
    ns.Style.Panel(menu, { 0.06, 0.05, 0.035, 0.98 })
    ns.RegisterGamepadFrame(menu)
    -- controller: B closes it, and the cursor starts on the current choice
    ns.PadFollow(menu, { popup = true,
        close = function() menu:Hide(); catcher:Hide(); menu.owner = nil end,
        first = function()
            local first
            for _, r in ipairs(menu.rows) do
                local e = r:IsShown() and r.entry
                if e and e.click then
                    if e.kind == "radio" and e.checked() then return r end
                    first = first or r
                end
            end
            return first
        end })
    -- goes away with the window it belongs to
    menu:SetScript("OnUpdate", function(self)
        if self.owner and not self.owner:IsVisible() then closeMenu() end
    end)
end

local function updateChecks()
    for _, r in ipairs(menu.rows) do
        local e = r.entry
        if e and e.checked then r.dot:SetShown(e.checked() and true or false) end
    end
end

local function menuRow(i)
    local r = menu.rows[i]
    if r then return r end
    r = ns.NewFrame("Button", nil, menu)
    r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.text:SetPoint("LEFT", 24, 0)
    r.text:SetJustifyH("LEFT")
    r.box = CreateFrame("Frame", nil, r)
    ns.Style.Outline(r.box, ns.Style.C.edge)
    r.box:SetSize(12, 12)
    r.box:SetPoint("LEFT", 6, 0)
    r.dot = r.box:CreateTexture(nil, "OVERLAY")
    r.dot:SetColorTexture(1, 0.82, 0, 1)
    r.dot:SetPoint("TOPLEFT", 3, -3)
    r.dot:SetPoint("BOTTOMRIGHT", -3, 3)
    r.line = ns.Style.Solid(r, "ARTWORK", ns.Style.C.line)
    r.line:SetHeight(1)
    r.line:SetPoint("LEFT", 4, 0)
    r.line:SetPoint("RIGHT", -4, 0)
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 0.82, 0, 0.18)
    r:SetScript("OnClick", function(self)
        local e = self.entry
        if not (e and e.click) then return end
        -- tick boxes stay open, so several can be changed in one go
        if e.kind ~= "checkbox" then closeMenu() end
        e.click()
        if e.kind == "checkbox" then updateChecks() end
    end)
    menu.rows[i] = r
    return r
end

local function showOwnMenu(owner, build)
    local entries = collect(build, owner)
    if #entries == 0 then return end
    if not menu then createMenu() end
    closeMenu()   -- (one that's still open from another button)
    local width, y = MIN_MENU_W, PAD
    for i, e in ipairs(entries) do
        local r = menuRow(i)
        local h = e.kind == "divider" and 9 or ROW_H
        r.entry = e
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", PAD, -y)
        r:SetPoint("TOPRIGHT", -PAD, -y)
        r:SetHeight(h)
        y = y + h
        r:EnableMouse(e.click ~= nil)
        ns.PadSkip(r, e.click ~= nil)   -- titles and lines aren't stops
        r.line:SetShown(e.kind == "divider")
        r.box:SetShown(e.checked ~= nil)
        r.text:ClearAllPoints()
        r.text:SetPoint("LEFT", e.checked and 24 or 6, 0)
        r.text:SetFontObject(e.kind == "title" and "GameFontNormal" or "GameFontHighlight")
        r.text:SetText(e.text or "")
        width = math.max(width, (r.text:GetStringWidth() or 0) + 34 + 2 * PAD)
        r:Show()
    end
    for i = #entries + 1, #menu.rows do menu.rows[i].entry = nil; menu.rows[i]:Hide() end
    local height = y + PAD
    menu:SetSize(width, height)
    -- as large as the window it opens from, but never taller than the screen
    local scale = (owner:GetEffectiveScale() or 1) / math.max(0.01, UIParent:GetEffectiveScale() or 1)
    local screen = UIParent:GetHeight() or 0
    if screen > 0 then scale = math.min(scale, (screen - 20) / height) end
    menu:SetScale(scale)
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", owner, "BOTTOMLEFT", 0, -2)
    menu.owner = owner
    updateChecks()
    menu.catcher:Show()
    menu:Show()
end

-- Every menu in the addon opens through here. build(owner, root) is the same
-- as for MenuUtil.CreateContextMenu.
function ns.OpenMenu(owner, build)
    if ns.GamepadUI() then
        showOwnMenu(owner, build)
    elseif MenuUtil and MenuUtil.CreateContextMenu then
        MenuUtil.CreateContextMenu(owner, build)
    end
end
