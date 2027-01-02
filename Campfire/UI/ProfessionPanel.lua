-- Mini guide beside the profession window: opens with the game's profession
-- window (like the raid check beside the character window) and shows that
-- profession's current step, what to craft, the materials you have and need,
-- and what comes next.
local ADDON, root = ...
local ns = root.Campfire or {}
root.Campfire = ns
if root.CampfireOff then return end
local CreateFrame = root.NewFrame or CreateFrame   -- (Pad.lua)
local function closePanel(p) if root.CloseWindow then root.CloseWindow(p) else p:Hide() end end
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
  if root.Style and root.Style.Enabled() then root.Style.Button(b) end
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
    closePanel(p)
    ns.Print("Profession mini guide hidden. Type /fc panel to bring it back.")
  end)
  local St = root.Style
  if St and St.Enabled() then
    St.Window(p)
  end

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
  p.dial = ns.CreateCraftDial(p)
  -- "Where to train": its own highlighted box, so a trainer step can't be missed
  local w = CreateFrame("Frame", nil, p)
  w:SetSize(WIDTH - 20, 40)
  w.isCard = true
  local wbg = w:CreateTexture(nil, "BACKGROUND"); wbg:SetAllPoints(); wbg:SetColorTexture(1, 0.78, 0.25, 0.1)
  local wbar = w:CreateTexture(nil, "BORDER"); wbar:SetColorTexture(1, 0.78, 0.25, 1)
  wbar:SetPoint("TOPLEFT"); wbar:SetPoint("BOTTOMLEFT"); wbar:SetWidth(3)
  w.icon = w:CreateTexture(nil, "ARTWORK")
  w.icon:SetSize(16, 16); w.icon:SetPoint("TOPLEFT", 10, -8)
  w.icon:SetTexture("Interface\\Minimap\\Tracking\\Profession")
  w.head = w:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  w.head:SetPoint("LEFT", w.icon, "RIGHT", 6, 0); w.head:SetJustifyH("LEFT")
  w.head:SetText("Where to train")
  w.text = w:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  w.text:SetPoint("TOPLEFT", 10, -30); w.text:SetWidth(WIDTH - 40)
  w.text:SetJustifyH("LEFT"); w.text:SetSpacing(3)
  w.sub = w:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  w.sub:SetPoint("TOPLEFT", w.text, "BOTTOMLEFT", 0, -6); w.sub:SetWidth(WIDTH - 40)
  w.sub:SetJustifyH("LEFT"); w.sub:SetSpacing(2)
  function w:Measure()
    local h = 30 + (self.text:GetStringHeight() or 12) + 10
    local sub = self.sub:GetText()
    if sub and sub ~= "" then h = h + 6 + (self.sub:GetStringHeight() or 12) end
    self:SetHeight(h)
    return h
  end
  p.where = w
  p.pathHead = line(p, "GameFontNormalSmall", p.time, 10)
  p.path = line(p, "GameFontHighlightSmall", p.pathHead, 4); p.path:SetSpacing(5)
  p.matsHead = line(p, "GameFontNormalSmall", p.path, 10)
  p.mats = line(p, "GameFontHighlightSmall", p.matsHead, 4); p.mats:SetSpacing(4)
  p.alert = line(p, "GameFontHighlightSmall", p.mats, 10); p.alert:SetSpacing(3)
  p.next = line(p, "GameFontHighlightSmall", p.alert, 10); p.next:SetSpacing(3)
  -- top to bottom; empty lines are skipped when laying out
  p.order = { { p.step, 2 }, { p.option, 2 }, { p.dial, 8 }, { p.where, 8 }, { p.now, 6 }, { p.time, 4 }, { p.pathHead, 10 }, { p.path, 4 },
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
  if root.PadFollow then root.PadFollow(p, { beside = true }) end
end

-- The craft dial: a ring showing how much of the step's crafting is left. While
-- you craft its recipe it counts down live, second by second.
local RING = "Interface\\CHARACTERFRAME\\TempPortraitAlphaMask"
function ns.CreateCraftDial(parent)
  local d = CreateFrame("Frame", nil, parent)
  d.isDial = true
  d.active, d.running, d.remaining, d.endAt, d.lastCast, d.per, d.full, d.recipe, d.tick = false, false, 0, 0, 0, 3, 0, false, 0
  d.prep, d.prepUntil, d.crafts, d.mats = false, 0, 0, {}
  d:SetSize(WIDTH - 20, 72)
  d.disc = d:CreateTexture(nil, "BACKGROUND")
  d.disc:SetSize(68, 68); d.disc:SetPoint("LEFT", 2, 0)
  d.disc:SetTexture(RING); d.disc:SetVertexColor(0.12, 0.12, 0.16, 1)
  -- the ring: a cooldown swipe over the disc
  d.cd = CreateFrame("Cooldown", nil, d, "CooldownFrameTemplate")
  d.cd:SetAllPoints(d.disc)
  if d.cd.SetSwipeTexture then d.cd:SetSwipeTexture(RING) end
  if d.cd.SetSwipeColor then d.cd:SetSwipeColor(0.25, 0.6, 1, 0.9) end
  if d.cd.SetDrawEdge then d.cd:SetDrawEdge(false) end
  if d.cd.SetHideCountdownNumbers then d.cd:SetHideCountdownNumbers(true) end
  if d.cd.SetReverse then d.cd:SetReverse(true) end
  -- above the swipe: the hole in the middle (so it reads as a ring) and the numbers
  local top = CreateFrame("Frame", nil, d)
  top:SetAllPoints(d.disc); top:SetFrameLevel(d.cd:GetFrameLevel() + 2)
  d.hole = top:CreateTexture(nil, "BACKGROUND")
  d.hole:SetSize(52, 52); d.hole:SetPoint("CENTER")
  d.hole:SetTexture(RING); d.hole:SetVertexColor(0.05, 0.05, 0.08, 1)
  d.left = top:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  d.left:SetPoint("CENTER", 0, 5)
  d.unit = top:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  d.unit:SetPoint("TOP", d.left, "BOTTOM", 0, -1)
  -- the numbers beside it
  d.big = d:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  d.big:SetPoint("TOPLEFT", d.disc, "TOPRIGHT", 10, -6)
  d.each = d:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  d.each:SetPoint("TOPLEFT", d.big, "BOTTOMLEFT", 0, -3)
  d.rest = d:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  d.rest:SetPoint("TOPLEFT", d.each, "BOTTOMLEFT", 0, -3)
  d.rest:SetWidth(WIDTH - 110); d.rest:SetJustifyH("LEFT")
  d:SetScript("OnUpdate", function(self, elapsed)
    self.tick = self.tick + elapsed
    if self.tick < 0.2 then return end
    self.tick = 0
    ns.TickCraftDial(self)
  end)
  return d
end

local function setRing(d, remaining, full)
  full = math.max(full, remaining, 0.001)
  local now = GetTime and GetTime() or 0
  -- reverse swipe: the coloured part is what's left
  d.cd:SetCooldown(now - (full - remaining), full)
  if d.running then if d.cd.Resume then d.cd:Resume() end elseif d.cd.Pause then d.cd:Pause() end
end

-- fill the dial from the step's numbers (called on every panel refresh)
function ns.UpdateCraftDial(d, guide, step, st)
  d.active = true
  d.recipe, d.per, d.full = st.recipe, st.perCraft, st.perCraft * (st.fullCrafts or st.crafts)
  d.crafts = st.crafts
  -- this step's materials you can craft yourself (Bolt of Silk Cloth for Small Silk Packs)
  d.mats = {}
  local opt = ns.ChosenOption(step)
  local mats = opt and opt.mats
  if opt and opt.path then
    local _, leg = ns.PathLeg(step, opt)
    mats = leg and leg.mats
  end
  for _, m in ipairs(mats or {}) do
    local name = type(m[1]) == "number" and ns.ItemName(m[1]) or m[1]
    if type(name) == "string" then d.mats[name] = m[1] end
  end
  if d.running then
    -- time left follows the crafts left: they're counted from the start of the craft in progress
    d.endAt = d.lastCast + st.seconds
    d.remaining = math.max(0, d.endAt - (GetTime and GetTime() or 0))
  else
    d.remaining = st.seconds
  end
  local G = ns.C
  d.big:SetText(st.crafts .. " craft" .. (st.crafts == 1 and "" or "s") .. " left")
  local each = ns.FormatDuration(st.perCraft) .. " each"
  if st.how == "measured" then each = each .. G.grey .. " (your speed)" .. G.r elseif st.guess then each = "about " .. each end
  d.each:SetText(each)
  local total, guess = ns.GuideTime(guide)
  d.rest:SetText(total > 0 and ("Rest of the guide: " .. (guess and "about " or "") .. ns.FormatDuration(total) .. " of crafting") or "")
  setRing(d, d.remaining, math.max(d.full, st.seconds))
  ns.TickCraftDial(d)
end

local function stopDial(d)
  if not d.running then return end
  d.running = false
  if d.cd.Pause then d.cd:Pause() end
  if ns.RequestRefresh then ns.RequestRefresh() end
end

-- the centre numbers; while crafting, counts down and stops when you stop
function ns.TickCraftDial(d)
  if not d.active then return end
  local now = GetTime and GetTime() or 0
  if d.running then
    -- the next craft should have started by now: you've stopped, so freeze the dial
    if d.lastCast > 0 and now - d.lastCast > d.per + 3 then
      stopDial(d)
      d.remaining = (d.crafts or 0) * (d.per or 0)
    else
      d.remaining = math.max(0, (d.endAt or now) - now)
    end
  end
  -- making this step's materials: the dial waits, and says so
  if d.prep and now > d.prepUntil then d.prep = false; if ns.RequestRefresh then ns.RequestRefresh() end end
  d.left:SetText(ns.FormatDuration(d.remaining or 0))
  if d.prep then
    d.unit:SetText("materials")
    d.unit:SetTextColor(1, 0.82, 0.2)
  else
    d.unit:SetText(d.running and "crafting" or "to go")
    d.unit:SetTextColor(d.running and 0.4 or 0.6, d.running and 1 or 0.6, d.running and 0.4 or 0.6)
  end
end

-- a craft started. The dial's recipe: (re)start the countdown from the crafts
-- left. Anything else (a reagent, another recipe): you're not on this step's
-- craft any more, so the dial stops.
function ns.CraftDialCast(d, recipe)
  if not (d and d.active) then return end
  local now = GetTime and GetTime() or 0
  if recipe ~= d.recipe then
    stopDial(d)
    -- one of this step's materials: show that you're preparing, not stopped
    if recipe and d.mats and d.mats[recipe] then
      d.prep = recipe
      d.prepUntil = now + 8
      if ns.RequestRefresh then ns.RequestRefresh() end
    else
      d.prep = false
    end
    ns.TickCraftDial(d)
    return
  end
  d.prep = false
  d.running = true
  d.lastCast = now
  d.endAt = now + math.max(1, d.crafts or 1) * (d.per or 0)
  d.remaining = d.endAt - now
  setRing(d, d.remaining, math.max(d.full or 0, d.remaining))
  ns.TickCraftDial(d)
end

-- the craft was cancelled (moved, pressed Escape): stop counting
function ns.CraftDialStop(d)
  if d and d.active then stopDial(d) ns.TickCraftDial(d) end
end

-- Short "what to make" line under the dial (the numbers are in the dial)
function ns.ShortNowText(step, opt, st)
  local C = ns.C
  local verb = (opt and opt.verb) or step.guide.verb or "Make"
  local txt
  if opt and opt.path then
    local i = ns.PathLeg(step, opt)
    local leg = opt.path[i]
    txt = "Part " .. i .. " of " .. #opt.path .. ": " .. verb .. " " .. st.recipe .. (leg and leg.to and (" until " .. leg.to) or "") .. "."
  else
    txt = verb .. " " .. st.recipe .. " until " .. step.to .. "."
  end
  local short
  for _, n in ipairs(opt and not opt.path and ns.OptionNeeds(step, opt) or {}) do
    local have = ns.Count(n.id)
    if have < n.need then short = (short and short .. ", " or "") .. (n.need - have) .. " " .. ns.ItemName(n.id) end
  end
  if short then txt = txt .. " " .. C.red .. "Missing: " .. short .. C.r end
  return txt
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
  if not g then closePanel(p) return end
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
    p.dial.active = false
    p.where.active = false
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
    -- crafting steps get the dial; the sentence under it only says what to make
    local st = ns.StepTime and ns.StepTime(step)
    if st then
      ns.UpdateCraftDial(p.dial, g, step, st)
      p.now:SetText(ns.ShortNowText(step, opt, st))
      local prep = p.dial.prep
      if prep then
        local id = p.dial.mats[prep]
        local have = id and ns.Count(id) or nil
        p.now:SetText(C.yellow .. "Making " .. prep .. " for this step" .. (have and (" (" .. have .. " in bags)") or "") .. "." .. C.r
          .. " The countdown starts again when you make " .. st.recipe .. ".")
      end
      p.time:SetText("")
    else
      p.dial.active = false
      local tt = ns.TimeText and ns.TimeText(g, step)
      p.time:SetText(tt and (C.grey .. "Time: " .. C.r .. tt) or "")
    end
    -- trainer steps: the trainer in its own box, the other notes as "While you're there"
    p.where.active = false
    local trainNotes
    if step.kind == "train" or step.kind == "learn" then
      local texts = {}
      for _, n in ipairs(step.notes or {}) do
        local t = ns.FText(n)
        if t and t ~= "" then table.insert(texts, t) end
      end
      if texts[1] then
        p.where.head:SetText(step.kind == "learn" and "Where to learn" or "Where to train")
        p.where.text:SetText((texts[1]:gsub("^Trainers: ", "")))
        local req = step.requires
        local lvl = UnitLevel and UnitLevel("player") or 60
        p.where.sub:SetText((req and req.level and lvl < req.level) and (C.red .. "You need level " .. req.level .. " first." .. C.r) or "")
        p.where.active = true
        p.now:SetText("")
        trainNotes = {}
        for k = 2, #texts do table.insert(trainNotes, "• " .. texts[k]) end
      end
    end
    local lines = ns.PathLines(step, opt)
    if lines then
      p.pathHead:SetText(C.gold .. "The path" .. C.r .. C.grey .. "  (in this order)" .. C.r)
      p.path:SetText(table.concat(lines, "\n"))
    elseif trainNotes and trainNotes[1] then
      p.pathHead:SetText(C.gold .. "While you're there" .. C.r)
      p.path:SetText(table.concat(trainNotes, "\n"))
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
    if a and p.where.active and a.text:find(" is capped at ", 1, true) then a = alerts[2] end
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
    local used
    if fs.isDial == true or fs.isCard == true then used = fs.active == true else local t = fs:GetText(); used = t and t ~= "" end
    if used then
      fs:ClearAllPoints()
      fs:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -gap)
      fs:Show()
      local h
      if fs.isCard == true then h = fs:Measure()
      elseif fs.isDial == true then h = fs:GetHeight()
      else h = fs:GetStringHeight() or 12 end
      height = height + gap + h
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
  if not key then if p then closePanel(p) end return end
  if not p then build() end
  p.guideKey = key
  place()
  p:Show()
  ns.UpdateProfessionPanel()
end

function ns.HideProfessionPanel()
  openKey = nil
  if p then closePanel(p) end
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
  pcall(ev.RegisterUnitEvent, ev, "UNIT_SPELLCAST_START", "player")
  pcall(ev.RegisterUnitEvent, ev, "UNIT_SPELLCAST_INTERRUPTED", "player")
  ev:SetScript("OnEvent", function(_, event, _, _, spellID)
    if spellID ~= nil and issecretvalue and issecretvalue(spellID) then return end   -- hidden in dungeons
    if event == "UNIT_SPELLCAST_START" then
      if p and p:IsShown() and spellID then
        local name = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellID)) or (GetSpellInfo and GetSpellInfo(spellID))
        ns.CraftDialCast(p.dial, name)
      end
      return
    end
    if event == "UNIT_SPELLCAST_INTERRUPTED" then
      if p then ns.CraftDialStop(p.dial) end
      return
    end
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
