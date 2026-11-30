-- "Sizzle!": a tiny timing mini-game that pops up while you craft (any profession
-- window cast, e.g. Cook / Create All). Never while fishing: Fishing is a channeled
-- spell, so it doesn't fire UNIT_SPELLCAST_START. Purely for fun, no effect on crafts.
local ADDON, root = ...
local ns = root.Campfire or {}
root.Campfire = ns
if root.CampfireOff then return end
local C = ns.C

local g, ev
local W = 230           -- bar width
local ZONE = 40         -- gold zone width
local HIDE_AFTER = 5    -- seconds after the last craft
local lastCast, pos, dir, speed, zoneX = 0, 0, 1, 140, 90
local score, combo, cooldown = 0, 0, 0

-- Whether a profession window is open. The open/close events work on every
-- client; the frame names differ between clients, so they're only a fallback.
local tradeOpen = false
local function shown(frame) return frame and frame.IsShown and frame:IsShown() end
local function professionWindowOpen()
  return tradeOpen or shown(ProfessionsFrame) or shown(TradeSkillFrame) or shown(CraftFrame)
end

local function spellName(id)
  if not id then return nil end
  if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
  if GetSpellInfo then return (GetSpellInfo(id)) end
end

local function newZone()
  zoneX = math.random(10, W - ZONE - 10)
  g.zone:ClearAllPoints()
  g.zone:SetPoint("LEFT", g.bar, "LEFT", zoneX, 0)
  g.perfect:ClearAllPoints()
  g.perfect:SetPoint("CENTER", g.zone, "CENTER")
end

local function feedback(text, r, gg, b)
  g.msg:SetText(text); g.msg:SetTextColor(r, gg, b)
  g.msg:SetAlpha(1); g.msgFade = 1.2
end

local function updateScore()
  g.score:SetText("Score " .. C.white .. score .. C.r .. "   Combo " .. C.white .. "x" .. combo .. C.r
    .. "   Best " .. C.gold .. (ns.db.minigameBest or 0) .. C.r)
end

local flips = 0
local function flip()
  if cooldown > 0 then return end
  flips = flips + 1
  cooldown = 0.35
  local center = zoneX + ZONE / 2
  local d = math.abs(pos - center)
  if d <= 5 then
    combo = combo + 1; score = score + 3 * combo
    feedback("PERFECT!", 1, 0.82, 0)
    if PlaySound and SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_COMPLETE then pcall(PlaySound, SOUNDKIT.IG_QUEST_LIST_COMPLETE) end
  elseif d <= ZONE / 2 then
    combo = combo + 1; score = score + combo
    feedback("Nice!", 0.4, 1, 0.4)
  else
    combo = 0
    feedback("Burnt...", 1, 0.3, 0.3)
  end
  speed = math.min(320, 140 + combo * 15)
  if score > (ns.db.minigameBest or 0) then ns.db.minigameBest = score end
  updateScore()
  newZone()
end

-- Is the player using a controller? (the game's gamepad mode, or ConsolePort)
local function usingPad()
  if C_GamePad and C_GamePad.IsEnabled and C_GamePad.IsEnabled() then return true end
  if GetCVarBool and GetCVarBool("GamePadEnable") then return true end
  return rawget(_G, "ConsolePort") ~= nil
end

-- The bottom face button flips: A on Xbox pads, Cross on PlayStation.
local FLIP_BUTTON = "PAD1"

local function build()
  g = CreateFrame("Button", "ForeverCampfireSizzle", UIParent, "BackdropTemplate")
  ns.RegisterControllerFrame(g)
  g:SetBackdrop(ns.BACKDROP)
  g:SetBackdropColor(0.12, 0.05, 0, 0.92); g:SetBackdropBorderColor(1, 0.5, 0.1, 1)
  g:SetSize(W + 30, 96)
  g:SetFrameStrata("DIALOG")
  local p = ns.db.minigamePos
  if p then g:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else g:SetPoint("CENTER", UIParent, "CENTER", 0, -180) end
  g:SetMovable(true); g:EnableMouse(true); g:SetClampedToScreen(true)
  g:RegisterForDrag("RightButton")
  g:RegisterForClicks("LeftButtonDown")
  g:SetScript("OnDragStart", g.StartMoving)
  g:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local a, _, b, x, y = self:GetPoint(); ns.db.minigamePos = { a, b, x, y }
  end)
  g:SetScript("OnClick", flip)

  local title = g:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("TOPLEFT", 10, -8)
  g.title = title

  local close = CreateFrame("Button", nil, g, "UIPanelCloseButton")
  close:SetSize(22, 22); close:SetPoint("TOPRIGHT", -2, -2)
  close:SetScript("OnClick", function() g:Hide(); lastCast = 0 end)

  -- Controller: while Sizzle! is up, A flips. Other buttons go on to the game.
  g:SetScript("OnGamePadButtonDown", function(self, button)
    local mine = (button == FLIP_BUTTON)
    if self.SetPropagateKeyboardInput and not (InCombatLockdown and InCombatLockdown()) then
      self:SetPropagateKeyboardInput(not mine)
    end
    if mine then flip() end
  end)
  g:SetScript("OnHide", function(self)
    if self.EnableGamePadButton then self:EnableGamePadButton(false) end
  end)

  g.bar = CreateFrame("Frame", nil, g)
  g.bar:SetSize(W, 16); g.bar:SetPoint("TOP", 0, -30)
  local bg = g.bar:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.25, 0.1, 0.05, 1)
  g.zone = g.bar:CreateTexture(nil, "BORDER"); g.zone:SetSize(ZONE, 16); g.zone:SetColorTexture(1, 0.7, 0.1, 0.8)
  g.perfect = g.bar:CreateTexture(nil, "ARTWORK"); g.perfect:SetSize(10, 16); g.perfect:SetColorTexture(1, 1, 0.6, 1)
  g.marker = g.bar:CreateTexture(nil, "OVERLAY"); g.marker:SetSize(4, 24); g.marker:SetColorTexture(1, 1, 1, 1)

  g.msg = g:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  g.msg:SetPoint("TOP", g.bar, "BOTTOM", 0, -6)
  g.score = g:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  g.score:SetPoint("BOTTOM", 0, 8)

  g:SetScript("OnUpdate", function(self, elapsed)
    pos = pos + dir * speed * elapsed
    if pos >= W then pos = W; dir = -1 elseif pos <= 0 then pos = 0; dir = 1 end
    g.marker:ClearAllPoints(); g.marker:SetPoint("CENTER", g.bar, "LEFT", pos, 0)
    if cooldown > 0 then cooldown = cooldown - elapsed end
    if self.msgFade then
      self.msgFade = self.msgFade - elapsed
      self.msg:SetAlpha(math.max(0, self.msgFade))
      if self.msgFade <= 0 then self.msgFade = nil end
    end
    if lastCast > 0 and GetTime() - lastCast > HIDE_AFTER then self:Hide() end
  end)
  g:SetScript("OnShow", function(self)
    local pad = usingPad()
    if self.EnableGamePadButton then self:EnableGamePadButton(pad) end
    self.title:SetText("|TInterface\\Icons\\INV_Misc_Food_15:14|t Sizzle!  " .. C.grey
      .. (pad and "press A in the gold" or "click in the gold") .. C.r)
    score, combo, speed = 0, 0, 140
    g.msg:SetText("")
    updateScore(); newZone()
  end)
  g:Hide()
end

local function onCast(unit, spellID)
  if unit ~= "player" or not ns.db.minigame then return end
  local name = spellName(spellID)
  if name and (name == "Fishing" or name:find("Fishing", 1, true)) then return end
  if InCombatLockdown and InCombatLockdown() then return end
  if not professionWindowOpen() then return end
  if not g then build() end
  lastCast = GetTime()
  if not g:IsShown() then g:Show() end
end

function ns.InitMiniGame()
  ev = CreateFrame("Frame")
  ns.miniGameEvents = ev   -- for the offline test
  for _, e in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_SUCCEEDED", "PLAYER_REGEN_DISABLED",
                       "TRADE_SKILL_SHOW", "TRADE_SKILL_CLOSE", "CRAFT_SHOW", "CRAFT_CLOSE" }) do
    pcall(ev.RegisterEvent, ev, e)
  end
  ev:SetScript("OnEvent", function(_, event, unit, a2, a3)
    if event == "PLAYER_REGEN_DISABLED" then if g then g:Hide() end return end
    if event == "TRADE_SKILL_SHOW" or event == "CRAFT_SHOW" then tradeOpen = true; return end
    if event == "TRADE_SKILL_CLOSE" or event == "CRAFT_CLOSE" then tradeOpen = false; return end
    -- cast events: (unit, castGUID, spellID) on newer clients, (unit, spellName, rank, ...) on older ones
    local spellID = (type(a3) == "number") and a3 or nil
    -- instant crafts only fire SUCCEEDED; crafts with a cast bar fire both, which is fine
    onCast(unit, spellID)
  end)
end

-- /fc sizzle lets people try it without crafting
function ns.ShowMiniGame()
  if not g then build() end
  lastCast = GetTime() + 25
  g:Show()
end

-- Key binding: same as clicking the Sizzle! bar. Does nothing when it's hidden.
function ns.SizzleHit()
  if g and g:IsShown() then flip() end
end

-- for the offline test
function ns.MiniGameShown() return g ~= nil and g:IsShown() end
function ns.HideMiniGame() if g then g:Hide() end end
function ns.SizzleFlips() return flips end
function ns.SizzleFrame() return g end
