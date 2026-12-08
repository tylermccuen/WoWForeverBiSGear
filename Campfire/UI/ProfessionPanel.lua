-- Mini guide beside the profession window: opens with the game's profession
-- window (like the raid check beside the character window) and shows that
-- profession's current step, what to craft, the materials you have and need,
-- and what comes next.
local ADDON, root = ...
local ns = root.Campfire or {}
root.Campfire = ns
if root.CampfireOff then return end
local C = ns.C

local WIDTH = 270
local p, ev
local openKey        -- skill key of the open profession window

local function shown(f) return f and f.IsShown and f:IsShown() end

-- The game's profession window that is open right now (several clients, several names)
local function tradeFrame()
  for _, name in ipairs({ "ProfessionsFrame", "TradeSkillFrame", "CraftFrame" }) do
    local f = rawget(_G, name)
    if shown(f) then return f end
  end
end

-- The guide to show for a profession window. Cooking has its own guide even
-- if you also follow Fish + Cook, since you're at the stove now.
local function guideFor(skillKey)
  if skillKey and ns.guides[skillKey] then return skillKey end
end

local function place()
  local tf = tradeFrame()
  p:ClearAllPoints()
  if tf then
    local over = root.RightOverhang and root.RightOverhang(tf) or 0
    p:SetPoint("TOPLEFT", tf, "TOPRIGHT", 4 + over, 0)
  else
    p:SetPoint("LEFT", UIParent, "CENTER", 200, 0)
  end
end

local function line(parent, font, anchor, gap)
  local fs = parent:CreateFontString(nil, "OVERLAY", font)
  fs:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -(gap or 4))
  fs:SetWidth(WIDTH - 20); fs:SetJustifyH("LEFT")
  return fs
end

local function smallButton(text, width)
  local b = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  b:SetSize(width, 20); b:SetText(text)
  return b
end

local function build()
  p = CreateFrame("Frame", "ForeverCampfireProfessionPanel", UIParent, "BackdropTemplate")
  p:SetBackdrop(ns.BACKDROP)
  p:SetBackdropColor(0.05, 0.05, 0.08, 0.92); p:SetBackdropBorderColor(1, 0.82, 0, 0.8)
  p:SetWidth(WIDTH); p:SetHeight(200)
  p:SetFrameStrata("MEDIUM")
  p:SetClampedToScreen(true)
  p:EnableMouse(true)
  p:Hide()
  ns.RegisterControllerFrame(p)

  local close = CreateFrame("Button", nil, p, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", 2, 2)
  close:SetScript("OnClick", function()
    ns.db.professionPanel = false
    p:Hide()
    ns.Print("Profession mini guide hidden. Type /fc panel to bring it back.")
  end)

  p.icon = p:CreateTexture(nil, "ARTWORK")
  p.icon:SetSize(20, 20); p.icon:SetPoint("TOPLEFT", 10, -10)
  p.head = p:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  p.head:SetPoint("LEFT", p.icon, "RIGHT", 6, 0); p.head:SetPoint("RIGHT", p, "RIGHT", -28, 0)
  p.head:SetJustifyH("LEFT")

  p.bar = CreateFrame("StatusBar", nil, p)
  p.bar:SetHeight(6)
  p.bar:SetPoint("TOPLEFT", 10, -36); p.bar:SetPoint("TOPRIGHT", -10, -36)
  p.bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
  p.bar:SetStatusBarColor(0.25, 0.6, 1)
  local bg = p.bar:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0, 0, 0, 0.6)

  local top = p:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  top:SetPoint("TOPLEFT", 10, -48); top:SetWidth(WIDTH - 20); top:SetJustifyH("LEFT")
  top:SetText(C.grey .. "Now" .. C.r)
  p.label = top
  p.step = line(p, "GameFontNormal", top, 2)
  p.option = line(p, "GameFontDisableSmall", p.step, 2)
  p.now = line(p, "GameFontHighlightSmall", p.option, 6); p.now:SetSpacing(3)
  p.time = line(p, "GameFontDisableSmall", p.now, 4); p.time:SetSpacing(2)
  p.pathHead = line(p, "GameFontNormalSmall", p.time, 10)
  p.path = line(p, "GameFontHighlightSmall", p.pathHead, 4); p.path:SetSpacing(5)
  p.matsHead = line(p, "GameFontNormalSmall", p.path, 10)
  p.mats = line(p, "GameFontHighlightSmall", p.matsHead, 4); p.mats:SetSpacing(4)
  p.alert = line(p, "GameFontHighlightSmall", p.mats, 10); p.alert:SetSpacing(3)
  p.next = line(p, "GameFontHighlightSmall", p.alert, 10); p.next:SetSpacing(3)
  -- top to bottom; empty lines are skipped when laying out
  p.order = { { p.step, 2 }, { p.option, 2 }, { p.now, 6 }, { p.time, 4 }, { p.pathHead, 10 }, { p.path, 4 },
              { p.matsHead, 10 }, { p.mats, 4 }, { p.alert, 10 }, { p.next, 10 } }

  p.swap = smallButton("Other recipe", 110)
  p.swap:SetPoint("BOTTOMLEFT", 10, 10)
  p.swap:SetScript("OnClick", function(self)
    local step = self.step
    if not (step and step.options) then return end
    local _, idx = ns.ChosenOption(step)
    ns.SetChoice(step, (idx or 0) % #step.options + 1)
  end)
  p.swap:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("Other recipe")
    GameTooltip:AddLine("This step has more than one recipe that works. Click to switch.", 1, 1, 1, true)
    GameTooltip:Show()
  end)
  p.swap:SetScript("OnLeave", GameTooltip_Hide)

  p.full = smallButton("Full guide", 100)
  p.full:SetPoint("BOTTOMRIGHT", -10, 10)
  p.full:SetScript("OnClick", function() ns.ShowMain(p.guideKey) end)
end

-- Materials for the chosen recipe: "icon  Name  have/need" (green when you have enough)
local function matsText(step, opt)
  if opt and opt.path then
    -- the leg you're on: what it needs for the crafts left
    local _, leg, left = ns.PathLeg(step, opt)
    if not leg or not leg.mats then return nil end
    local out = {}
    for _, m in ipairs(leg.mats) do
      local need, have = m[2] * left, ns.Count(m[1])
      local col = have >= need and C.green or C.red
      table.insert(out, ns.IconText(m[1]) .. " " .. ns.ItemName(m[1]) .. "  " .. col .. have .. "/" .. need .. C.r)
    end
    return table.concat(out, "\n")
  end
  if not (opt and opt.mats and #opt.mats > 0) then return nil end
  local out = {}
  local needs = ns.OptionNeeds(step, opt)
  for i, m in ipairs(opt.mats) do
    local need = needs[i] and needs[i].need or m[2]
    if need < m[2] then need = m[2] end
    local have = ns.Count(m[1])
    local col = have >= need and C.green or C.red
    table.insert(out, ns.IconText(m[1]) .. " " .. ns.ItemName(m[1]) .. "  " .. col .. have .. "/" .. need .. C.r)
  end
  for _, b in ipairs(opt.buy or {}) do
    local have = ns.Count(b.id)
    local col = have >= b.count and C.green or C.red
    table.insert(out, ns.IconText(b.id) .. " " .. ns.ItemName(b.id) .. "  " .. col .. have .. "/" .. b.count .. C.r
      .. C.grey .. " (vendor)" .. C.r)
  end
  return table.concat(out, "\n")
end

local function nextStep(g, cur)
  local seen = false
  for _, s in ipairs(g.steps) do
    if seen and not ns.IsStepDone(s) then return s end
    if s == cur then seen = true end
  end
end

function ns.UpdateProfessionPanel()
  if not (ns.db and p and p:IsShown()) then return end
  local key = p.guideKey
  local g = key and ns.guides[key]
  if not g then p:Hide() return end
  local step = ns.CurrentStep(g)
  local skillKey = openKey or g.skills[1]
  local sk = ns.Skill(skillKey)

  p.icon:SetTexture(g.icon)
  if sk.known then
    p.head:SetText(ns.SkillDisplayName(skillKey) .. "  " .. C.white .. sk.rank .. "/" .. sk.max .. C.r)
    p.bar:SetMinMaxValues(0, math.max(sk.max, 1)); p.bar:SetValue(sk.rank); p.bar:Show()
  else
    p.head:SetText(ns.SkillDisplayName(skillKey)); p.bar:Hide()
  end

  if not step then
    p.step:SetText(C.green .. "Maxed!" .. C.r)
    p.now:SetText(ns.NowText(g))
    p.matsHead:SetText(""); p.mats:SetText(""); p.alert:SetText(""); p.next:SetText("")
    p.option:SetText(""); p.pathHead:SetText(""); p.path:SetText(""); p.time:SetText("")
    p.swap:Hide()
  else
    local range = (step.kind == "level" and step.from and step.to) and (C.grey .. "  (" .. step.from .. "-" .. step.to .. ")" .. C.r) or ""
    local opt, idx = ns.ChosenOption(step)
    local nOpts = step.options and #step.options or 0
    -- with a choice of recipes, name the one you're on rather than "A, or B"
    if nOpts > 1 and opt then
      p.step:SetText(C.gold .. (opt.path and opt.recipe or opt.recipe or step.title) .. C.r .. range)
      p.option:SetText("Option " .. (idx or 1) .. " of " .. nOpts .. ". \"Other recipe\" shows the other one.")
    else
      p.step:SetText(C.gold .. step.title .. C.r .. range)
      p.option:SetText("")
    end
    p.now:SetText(ns.NowText(g))
    local tt = ns.TimeText and ns.TimeText(g, step)
    p.time:SetText(tt and (C.grey .. "Time: " .. C.r .. tt) or "")
    local lines = ns.PathLines(step, opt)
    if lines then
      p.pathHead:SetText(C.gold .. "The path" .. C.r .. C.grey .. "  (in this order)" .. C.r)
      p.path:SetText(table.concat(lines, "\n"))
    else
      p.pathHead:SetText(""); p.path:SetText("")
    end
    local mats = matsText(step, opt)
    if mats then
      p.matsHead:SetText(C.gold .. (lines and "Materials for this part" or "Materials") .. C.r .. C.grey .. "  (have/need)" .. C.r)
      p.mats:SetText(mats)
    else
      p.matsHead:SetText(""); p.mats:SetText("")
    end
    local blockers = ns.StepBlockers(step)
    local alerts = ns.Alerts(g)
    local a = alerts[1]
    if blockers[1] then p.alert:SetText(C.red .. blockers[1] .. C.r)
    elseif a then p.alert:SetText((a.kind == "warn" and C.orange or C.blue) .. a.text .. C.r)
    else p.alert:SetText("") end
    local nx = nextStep(g, step)
    p.next:SetText(nx and (C.grey .. "Next: " .. C.r .. nx.title) or "")
    p.swap.step = step
    p.swap:SetShown(step.options ~= nil and #step.options > 1)
  end

  ns.LayoutProfessionPanel()
  -- wrapped lines only know their height once drawn: measure again next frame
  if C_Timer and C_Timer.After then C_Timer.After(0, ns.LayoutProfessionPanel) end
end

-- Stack the non-empty lines under each other and fit the panel around them,
-- leaving room for the buttons at the bottom.
function ns.LayoutProfessionPanel()
  if not p then return end
  local prev, height = p.label, 52
  for _, e in ipairs(p.order) do
    local fs, gap = e[1], e[2]
    local t = fs:GetText()
    if t and t ~= "" then
      fs:ClearAllPoints()
      fs:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -gap)
      fs:Show()
      height = height + gap + (fs:GetStringHeight() or 12)
      prev = fs
    else
      fs:Hide()
    end
  end
  p:SetHeight(height + 44)
end

-- Show beside the open profession window, for a profession that has a guide.
function ns.ShowProfessionPanel(skillKey)
  if not ns.db then return end
  -- inspecting another player's (or a guild member's) profession: not your guide
  if ns.ViewingOthersProfession and ns.ViewingOthersProfession() then ns.HideProfessionPanel() return end
  openKey = skillKey or (ns.OpenProfessionKey and ns.OpenProfessionKey())
  local key = guideFor(openKey)
  if not key then if p then p:Hide() end return end
  if not p then build() end
  p.guideKey = key
  place()
  p:Show()
  ns.UpdateProfessionPanel()
end

function ns.HideProfessionPanel()
  openKey = nil
  if p then p:Hide() end
end

-- for the offline test
function ns.ProfessionPanelShown() return p ~= nil and p:IsShown() end
function ns.ProfessionPanelFrame() return p end

local function onOpen()
  if not ns.db.professionPanel then return end
  -- the window fills in a moment after it opens
  if C_Timer and C_Timer.After then
    C_Timer.After(0.1, function() ns.ShowProfessionPanel() end)
  else
    ns.ShowProfessionPanel()
  end
end

function ns.InitProfessionPanel()
  ev = CreateFrame("Frame")
  ns.professionPanelEvents = ev   -- for the offline test
  for _, e in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_CLOSE", "CRAFT_SHOW", "CRAFT_CLOSE",
                       "TRADE_SKILL_DATA_SOURCE_CHANGED" }) do
    pcall(ev.RegisterEvent, ev, e)
  end
  ev:SetScript("OnEvent", function(_, event)
    if event == "TRADE_SKILL_CLOSE" or event == "CRAFT_CLOSE" then ns.HideProfessionPanel() return end
    onOpen()
  end)
end

-- /fc panel
function ns.ToggleProfessionPanel()
  ns.db.professionPanel = not ns.db.professionPanel
  ns.Print("Profession mini guide: " .. (ns.db.professionPanel and "on (shows when you open a profession)" or "off"))
  if ns.db.professionPanel then
    if tradeFrame() then ns.ShowProfessionPanel() end
  else
    ns.HideProfessionPanel()
  end
end

ns.OnRefresh(function() ns.UpdateProfessionPanel() end)
