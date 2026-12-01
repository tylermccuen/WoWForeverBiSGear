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
  p.now = line(p, "GameFontHighlightSmall", p.step, 4); p.now:SetSpacing(3)
  p.matsHead = line(p, "GameFontNormalSmall", p.now, 8)
  p.mats = line(p, "GameFontHighlightSmall", p.matsHead, 3); p.mats:SetSpacing(4)
  p.alert = line(p, "GameFontHighlightSmall", p.mats, 8); p.alert:SetSpacing(3)
  p.next = line(p, "GameFontHighlightSmall", p.alert, 8); p.next:SetSpacing(3)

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
    p.swap:Hide()
  else
    local range = (step.kind == "level" and step.from and step.to) and (C.grey .. "  (" .. step.from .. "-" .. step.to .. ")" .. C.r) or ""
    p.step:SetText(C.gold .. step.title .. C.r .. range)
    p.now:SetText(ns.NowText(g))
    local opt = ns.ChosenOption(step)
    local mats = matsText(step, opt)
    if mats then
      p.matsHead:SetText(C.gold .. "Materials" .. C.r .. C.grey .. "  (have/need)" .. C.r)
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

  local function h(fs) local t = fs:GetText(); return (t and t ~= "") and (fs:GetStringHeight() + 6) or 0 end
  local height = 52 + h(p.step) + h(p.now) + h(p.matsHead) + h(p.mats) + h(p.alert) + h(p.next) + 40
  p:SetHeight(height)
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
