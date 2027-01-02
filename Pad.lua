local _, ns = ...

----------------------------------------------------------------------
-- The addon's windows on a controller.
-- The game's gamepad interface moves a cursor over a window's buttons with
-- the D-pad (A: click, B: close, right stick: scroll, LT / RT: the window
-- beside it), but only in windows its manager knows about. Those the game
-- opens itself are on that list; an addon's have to be announced with
-- FrameShown and FrameHidden. Those two, and the SmartNavigation calls used
-- here, are wrapped by the game for addons: safe out of combat, "action
-- blocked" in combat. Most others (SuspendFrame, the binding groups, the
-- button footer) aren't wrapped and must not be called: they leave the
-- controller blocked until a reload.
--
-- In a fight the controller belongs to the character. A listed window keeps
-- the D-pad and face buttons, and can't be taken off the list any more once
-- the fight has started, so every window is taken off just as it starts.
--
--   ns.PadFollow(frame, opts)  keep the game informed about a window. opts:
--       first()   the button the cursor starts on
--       tabs()    the tabs LB / RB step through, and the open one's number
--       popup     it returns to the window it came from when it closes
--       beside    it opens on its own next to one of the game's windows, so
--                 it doesn't take the cursor from that one (LT / RT reach it)
--   ns.CloseWindow(frame)      hide a followed window (the game has to hear of
--                              it first)
--   ns.PadChanged()            a window's page changed
--   ns.PadRegrab(frame)        true if an open window got the controller back
--   ns.PadStop(frame)          the cursor stops here though it's no button
--                              (something with only a tooltip)
--   ns.PadSkip(frame, off)     the cursor never stops here
--   ns.NewFrame                CreateFrame for anything inside a window
----------------------------------------------------------------------

local windows = {}    -- [frame] = opts
local listed = {}     -- frames the game's manager knows are open
local marks = {}      -- [frame] = "stop" / "skip" / "clear": not passed on to the game yet
local scrolls = {}    -- every scroll frame inside our windows
local focused         -- the window the cursor is in
local dirty = false   -- frames were made since the game last looked for buttons

local function combat()
    if InCombatLockdown() then return true end
    local R, T = C_RestrictedActions, Enum and Enum.AddOnRestrictionType
    return (R and R.IsAddOnRestrictionActive and T and R.IsAddOnRestrictionActive(T.Combat)) == true
end

-- the game's window manager and cursor, while an addon may use them
local function game()
    if not ns.GamepadUI() or combat() then return nil end
    local m = GamepadMode and GamepadMode.FrameControlsManager
    if not (m and SmartNavigation) then return nil end
    return m, SmartNavigation
end

-- The game looks through the whole window again each time a frame is made in
-- it, and a page can need hundreds. So a frame gets its parent afterwards,
-- and the game is asked to look once, when the page is ready.
function ns.NewFrame(kind, name, parent, ...)
    local f
    if parent and parent ~= UIParent and ns.GamepadUI() then
        f = CreateFrame(kind, name, nil, ...)
        f:SetParent(parent)
    else
        f = CreateFrame(kind, name, parent, ...)
    end
    dirty = true
    if kind == "ScrollFrame" then
        table.insert(scrolls, f)
        if type(f.ScrollBar) == "table" then ns.PadSkip(f.ScrollBar) end   -- (its arrows)
    end
    return f
end

function ns.PadStop(f) marks[f] = "stop"; dirty = true end
function ns.PadSkip(f, off) marks[f] = off and "clear" or "skip"; dirty = true end

local MARK = { stop = "SmartNavigation_MarkFrameFocusable", skip = "SmartNavigation_MarkFrameIgnored",
    clear = "SmartNavigation_ClearIgnoreStatus" }
local function passMarks()
    for f, what in pairs(marks) do
        local fn = _G[MARK[what]]
        if fn then fn(f) end
    end
    wipe(marks)
end

----------------------------------------------------------------------
-- LB / RB: the window's tabs
----------------------------------------------------------------------
local keys      -- owns our two key bindings
local glyphs    -- LB and RB at the ends of the tab row

local function stepTab(dir)
    local opts = focused and windows[focused]
    if not (opts and opts.tabs) then return end
    local list, at = opts.tabs()
    local n = #list
    if n == 0 then return end
    at = at or (dir > 0 and 0 or 1)
    for _ = 1, n do
        at = (at - 1 + dir) % n + 1
        local tab = list[at]
        if tab:IsShown() and tab:IsEnabled() then
            tab:GetScript("OnClick")(tab, "LeftButton")
            return
        end
    end
end

local function padKey(global, fallback)
    local k = _G[global]
    return type(k) == "string" and k or fallback
end
local LB = function() return padKey("GAMEPAD_SHOULDER_LEFT", "PADLSHOULDER") end
local RB = function() return padKey("GAMEPAD_SHOULDER_RIGHT", "PADRSHOULDER") end

local function setGlyph(tex, key)
    -- the picture that fits this controller
    local U = InputIconTextureSetUtility
    local ok, atlas = pcall(function() return U.GetNormalActiveInputIconButtonTexture(key) end)
    tex:SetShown(ok and type(atlas) == "string")
    if ok and type(atlas) == "string" then tex:SetAtlas(atlas) end
end

local function showGlyphs()
    local opts = focused and windows[focused]
    if not (opts and opts.tabs) then
        if glyphs then glyphs:Hide() end
        return
    end
    local first, last
    for _, tab in ipairs((opts.tabs())) do
        if tab:IsShown() then first = first or tab; last = tab end
    end
    if not first then return end
    if not glyphs then
        glyphs = CreateFrame("Frame", nil, UIParent)
        glyphs.left = glyphs:CreateTexture(nil, "OVERLAY")
        glyphs.right = glyphs:CreateTexture(nil, "OVERLAY")
        glyphs.left:SetSize(26, 26)
        glyphs.right:SetSize(26, 26)
    end
    glyphs:SetFrameStrata(focused:GetFrameStrata() or "MEDIUM")
    glyphs:SetScale((focused:GetEffectiveScale() or 1) / math.max(0.01, UIParent:GetEffectiveScale() or 1))
    glyphs.left:ClearAllPoints()
    glyphs.left:SetPoint("RIGHT", first, "LEFT", 0, 0)
    glyphs.right:ClearAllPoints()
    glyphs.right:SetPoint("LEFT", last, "RIGHT", 2, 0)
    setGlyph(glyphs.left, LB())
    setGlyph(glyphs.right, RB())
    glyphs:Show()
end

local function unbind()
    if keys and not InCombatLockdown() then ClearOverrideBindings(keys) end
end

local function bind()
    if combat() then return end
    if not keys then
        keys = CreateFrame("Frame")
        for name, dir in pairs({ ForeverBiSPadPrev = -1, ForeverBiSPadNext = 1 }) do
            local b = CreateFrame("Button", name, UIParent)
            b:RegisterForClicks("AnyDown")
            b:SetScript("OnClick", function() stepTab(dir) end)
        end
    end
    SetOverrideBindingClick(keys, true, LB(), "ForeverBiSPadPrev")
    SetOverrideBindingClick(keys, true, RB(), "ForeverBiSPadNext")
end

local function gotFocus(frame)
    focused = frame
    unbind()
    if windows[frame].tabs then bind() end
    showGlyphs()
end
local function lostFocus(frame)
    if focused ~= frame then return end
    focused = nil
    unbind()
    showGlyphs()
end

----------------------------------------------------------------------
-- The right stick: scrolls the list the cursor is in, else the largest one
----------------------------------------------------------------------
local function inside(f, top)
    while f do
        if f == top then return true end
        f = f:GetParent()
    end
    return false
end

local function aimScroll(frame, button)
    local _, nav = game()
    if not nav then return end
    local best, size
    for _, s in ipairs(scrolls) do
        if s:IsVisible() and (s:GetVerticalScrollRange() or 0) > 0.5 and inside(s, frame) then
            local area = (s:GetWidth() or 0) * (s:GetHeight() or 0)
            if button and inside(button, s) then area = math.huge end
            if not size or area > size then best, size = s, area end
        end
    end
    nav:SetScrollFrameForFrame(frame, best)
end

----------------------------------------------------------------------
-- Telling the game
----------------------------------------------------------------------
local function firstButton(frame)
    local first = windows[frame].first
    local b = first and first()
    return b and b:IsVisible() and b or nil
end

-- look for the window's buttons again, and never leave the cursor on one
-- that's gone (A would still press it)
local function rescan(frame)
    local _, nav = game()
    if not nav then return end
    passMarks()
    if dirty then
        dirty = false
        for f in pairs(listed) do nav:RefreshButtonGroups(f) end
    end
    if nav:GetActiveFrame() == frame then
        local cur = nav:GetCurrentButton()
        if not (cur and cur:IsVisible()) then nav:SetTargetButtonForFrame(frame, firstButton(frame)) end
        aimScroll(frame, nav:GetCurrentButton())
    end
end

local function tell(frame)
    local m, nav = game()
    if not m or listed[frame] or not frame:IsVisible() then return end
    local opts = windows[frame]
    if opts.beside and not m.isUIFocused then return end
    passMarks()
    listed[frame] = true
    if opts.popup then m:HandlePopupShown(frame)
    elseif opts.beside then m:FrameShown(frame, false, false)
    else m:FrameShown(frame) end
    if nav:GetActiveFrame() == frame then
        local b = firstButton(frame)
        if b then nav:SetTargetButtonForFrame(frame, b) end
        aimScroll(frame, nav:GetCurrentButton())
    end
end

local function untell(frame)
    if not listed[frame] then return end
    local m, nav = game()
    if not m then return end
    listed[frame] = nil
    if windows[frame].popup then m:HandlePopupHide(frame) else m:FrameHidden(frame) end
    nav:RemovePanelInfo(frame)
    lostFocus(frame)
end

-- (on the next frame: by then the window is filled and in place)
local function tellSoon(frame)
    if ns.GamepadUI() then C_Timer.After(0, function() tell(frame) end) end
end

function ns.PadFollow(frame, opts)
    windows[frame] = opts or {}
    frame.FocusGamepad = gotFocus
    frame.UnfocusGamepad = lostFocus
    frame.SmartNavigationOnSelect = aimScroll
    frame.SmartNavigationCloseHandler = function(self) ns.CloseWindow(self); return true end
    frame:HookScript("OnShow", tellSoon)
    frame:HookScript("OnHide", untell)   -- hidden some other way than CloseWindow
    if frame:IsShown() then tellSoon(frame) end
end

function ns.CloseWindow(frame)
    untell(frame)
    local close = windows[frame] and windows[frame].close
    if close then close() else frame:Hide() end
end

local waiting = false
function ns.PadChanged()
    if waiting or not next(listed) then return end
    waiting = true
    C_Timer.After(0, function()
        waiting = false
        local frame = focused
        if frame then rescan(frame); showGlyphs() end
    end)
end

-- After a fight an open window leaves the controller with the character until
-- the player asks for the window again.
function ns.PadRegrab(frame)
    if not game() or listed[frame] or not windows[frame] or not frame:IsVisible() then return false end
    tell(frame)
    return listed[frame] == true
end

local told = false
local function handBack()
    if not next(listed) then return end
    ns.CloseMenu()
    local open = {}
    for frame in pairs(listed) do table.insert(open, frame) end
    for _, frame in ipairs(open) do untell(frame) end
    if not told and not next(listed) then
        told = true
        ns.Print("In a fight the controller goes back to your character. To use the window again afterwards, open it again (/bis or its key).")
    end
end

ns.On("PLAYER_REGEN_DISABLED", handBack)
ns.On("ADDON_RESTRICTION_STATE_CHANGED", function(_, kind, state)
    local T, S = Enum.AddOnRestrictionType, Enum.AddOnRestrictionState
    if T and S and kind == T.Combat and state == S.Activating then handBack() end
end)
ns.On("PLAYER_REGEN_ENABLED", function()
    if not focused then unbind() end
    -- windows closed in the fight that the game couldn't be told about then
    C_Timer.After(0, function()
        local gone = {}
        for frame in pairs(listed) do if not frame:IsShown() then table.insert(gone, frame) end end
        for _, frame in ipairs(gone) do untell(frame) end
    end)
end)

-- the gamepad interface was turned on or off: the game's list starts empty
ns.On("INPUT_DEVICE_INTERFACE_TRANSITION", function()
    ns.CloseMenu()
    wipe(listed)
    focused = nil
    unbind()
    showGlyphs()
    for frame in pairs(windows) do
        if frame:IsShown() then tellSoon(frame) end
    end
end)
