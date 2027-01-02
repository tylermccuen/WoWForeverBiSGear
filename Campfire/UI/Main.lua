-- Main guide window: skill bars on top, the skill tree on the left, the step
-- detail panel ("NOW") on the right, profession tabs along the bottom.
local ADDON, root = ...
local ns = root.Campfire or {}
root.Campfire = ns
if root.CampfireOff then return end
local CreateFrame = root.NewFrame or CreateFrame   -- (Pad.lua)
local C = ns.C

local BACKDROP = {
  bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
  edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  tile = true, tileSize = 16, edgeSize = 14,
  insets = { left = 3, right = 3, top = 3, bottom = 3 },
}
ns.BACKDROP = BACKDROP

local clampSize, setBounds, startSizing, stopSizing
ns.MainSizeLimits = function(w, h) return clampSize(w, h) end   -- for the offline test
local f, tabs, bars, treePanel, treeScroll, treeContent, listContent, viewBar, detail, shop, welcome
local selected
local lastGuideShown
ns.selectedStep = nil
ns.detailInfo = nil
ns.views = {}   -- [guideKey] = "route" / "recipes"

local CAMP_ICON = "Interface\\Icons\\Spell_Fire_Fire"

-- The collection (if any) for a guide: Cooking and Fish + Cook have the Cooking recipes.
local function collectionFor(key)
  local g = ns.guides[key]
  if not g or not ns.Collections then return nil end
  for _, s in ipairs(g.skills) do if ns.Collections[s] then return ns.Collections[s] end end
  return nil
end

local function currentView()
  if selected == "camp" then return "camp" end
  local v = ns.views[selected] or "route"
  if v == "recipes" and not collectionFor(selected) then v = "route" end
  return v
end

-- Tabs: the guides you can see, plus Camp once you know any profession.
local function tabKeys()
  local keys = ns.VisibleGuides()
  if #keys > 0 then table.insert(keys, "camp") end
  return keys
end

function ns.ShowInfo(info)
  ns.detailInfo = info
  ns.smallPane = "now"
  ns.UpdateMain()
end

local function savePos(frame, key)
  local p, _, rp, x, y = frame:GetPoint()
  ns.db[key] = { p, rp, x, y }
end

-- Window size limits: never bigger than the screen, never too small for the layout.
local MIN_W, MIN_H, MAX_W, MAX_H = 820, 520, 1500, 1200
local function maxSize()
  local sw = (UIParent.GetWidth and UIParent:GetWidth()) or MAX_W
  local sh = (UIParent.GetHeight and UIParent:GetHeight()) or MAX_H
  return math.max(MIN_W, math.min(MAX_W, sw - 40)), math.max(MIN_H, math.min(MAX_H, sh - 110))
end
clampSize = function(w, h)
  local mw, mh = maxSize()
  return math.floor(math.max(MIN_W, math.min(mw, w or 1000))), math.floor(math.max(MIN_H, math.min(mh, h or 680)))
end
setBounds = function(frame)
  local mw, mh = maxSize()
  if frame.SetResizeBounds then frame:SetResizeBounds(MIN_W, MIN_H, mw, mh)
  else
    if frame.SetMinResize then frame:SetMinResize(MIN_W, MIN_H) end
    if frame.SetMaxResize then frame:SetMaxResize(mw, mh) end
  end
end

-- Resizing from the corner. The window is pinned by its top-left corner first:
-- sizing a window that's anchored by its center makes it grow on both sides at
-- once, which is what made it jump to a huge size.
startSizing = function()
  if f.sizing then return end
  local left, top = f:GetLeft(), f:GetTop()
  if left and top then
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
  end
  setBounds(f)
  f.sizing, f.sizeDirty, f.sizeClock = true, false, 0
  f:StartSizing("BOTTOMRIGHT")
  -- if the mouse-up is missed (released off the window), stop anyway
  f:SetScript("OnUpdate", function(self, elapsed)
    if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then stopSizing(); return end
    self.sizeClock = self.sizeClock + (elapsed or 0)
    if self.sizeDirty and self.sizeClock > 0.1 then
      self.sizeDirty, self.sizeClock = false, 0
      ns.UpdateMain()
    end
  end)
end

stopSizing = function()
  if not f.sizing then return end
  f.sizing = false
  f:SetScript("OnUpdate", nil)
  f:StopMovingOrSizing()
  local w, h = clampSize(f:GetWidth(), f:GetHeight())
  if math.abs(w - f:GetWidth()) > 1 or math.abs(h - f:GetHeight()) > 1 then f:SetSize(w, h) end
  ns.db.mainSize2 = { w, h }
  savePos(f, "mainPos")
  ns.UpdateMain()
end

local function makeBar(parent)
  local b = CreateFrame("StatusBar", nil, parent)
  b:SetHeight(18)
  b:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
  b:SetStatusBarColor(0.23, 0.48, 0.84)
  local bg = b:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints(); bg:SetColorTexture(0, 0, 0, 0.5)
  b.icon = b:CreateTexture(nil, "OVERLAY")
  b.icon:SetSize(18, 18); b.icon:SetPoint("RIGHT", b, "LEFT", -4, 0)
  b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  b.text:SetPoint("CENTER")
  return b
end

local function checkbox(parent, label, key, onChange)
  local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  cb:SetSize(22, 22)
  local t = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  t:SetPoint("LEFT", cb, "RIGHT", 0, 1); t:SetText(label)
  cb.label = t
  cb:SetScript("OnShow", function(self) self:SetChecked(ns.db[key]) end)
  cb:SetScript("OnClick", function(self)
    ns.db[key] = self:GetChecked() and true or false
    if onChange then onChange() end
    ns.RequestRefresh()
  end)
  return cb
end

local function tip(frame, title, text)
  frame:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(title)
    GameTooltip:AddLine(text, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  frame:SetScript("OnLeave", GameTooltip_Hide)
end

function ns.SelectStep(step)
  ns.selectedStep = step
  ns.smallPane = "now"
  ns.UpdateMain()
end

---------------------------------------------------------------------------
-- Header (skill bars)
---------------------------------------------------------------------------
local lastLayout

-- Small window: too low to stack the steps and the details, so one shows at a
-- time, with buttons to switch: Now, Route, Recipes. Returns which one shows.
local function layoutOnePanel(lastBar, col)
  local camp = selected == "camp"
  local info = ns.detailInfo
  local pane = ns.smallPane or "now"
  if camp and not info then pane = "tree" end          -- the camp list has no "now" step
  if shop:IsShown() == true then pane = "now" end      -- the plan lies over the details
  viewBar:SetParent(f)
  viewBar:SetFrameLevel(treePanel:GetFrameLevel() + 2)
  viewBar:ClearAllPoints()
  viewBar:SetPoint("TOPLEFT", lastBar, "BOTTOMLEFT", -26, -8)
  viewBar:SetPoint("RIGHT", f, "RIGHT", -16, 0)
  local bar = not camp or info ~= nil      -- the camp list alone needs no buttons
  viewBar:SetHeight(bar and 26 or 1)
  viewBar.route:SetShown(bar)
  viewBar.now:SetShown(not camp)
  viewBar.recipes:SetShown(col ~= nil)
  local n = camp and 1 or (col and 3 or 2)
  local w = math.floor(((f:GetWidth() or 350) - 32 - 6 * (n - 1)) / n)
  for _, b in ipairs({ viewBar.now, viewBar.route, viewBar.recipes }) do b:SetWidth(w) end
  viewBar.route:ClearAllPoints()
  if camp then viewBar.route:SetPoint("LEFT", 0, 0) else viewBar.route:SetPoint("LEFT", viewBar.now, "RIGHT", 6, 0) end
  for _, p in ipairs({ treePanel, detail }) do
    p:ClearAllPoints()
    p:SetPoint("TOPLEFT", viewBar, "BOTTOMLEFT", 0, -6)
    p:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -16, 14)
  end
  treePanel:SetShown(pane == "tree")
  detail:SetShown(pane == "now")
  return pane
end

local function updateBars()
  local g = ns.guides[selected] or { skills = { "cooking" }, icon = CAMP_ICON }
  for i = 1, 2 do
    local key = g.skills[i]
    local b = bars[i]
    if key then
      local sk = ns.Skill(key)
      b:Show()
      local info = ns.guides[key]
      b.icon:SetTexture(info and info.icon or g.icon)
      if sk.known then
        b:SetMinMaxValues(0, math.max(sk.max, 1)); b:SetValue(sk.rank)
        b.text:SetText(ns.SkillDisplayName(key) .. "  " .. sk.rank .. " / " .. sk.max .. "  (" .. ns.RankName(sk.max) .. ")")
      else
        b:SetMinMaxValues(0, 1); b:SetValue(0)
        b.text:SetText(ns.SkillDisplayName(key) .. ": not learned")
      end
    else
      b:Hide()
    end
  end
  local lastBar = g.skills[2] and bars[2] or bars[1]
  local narrow = ns.MainNarrow()
  local col = (selected ~= "camp") and collectionFor(selected) or nil
  local top = (f:GetHeight() or 500) - 44 - (g.skills[2] and 52 or 26) - 18
  local one = narrow and top < 420
  -- The buttons hang off the steps panel in one layout and the panels hang off
  -- the buttons in the other. Let go of all three before switching, or the game
  -- refuses the first new anchor as a loop.
  viewBar:ClearAllPoints(); treePanel:ClearAllPoints(); detail:ClearAllPoints()
  local pane = one and layoutOnePanel(lastBar, col) or nil
  if lastLayout ~= (one and "one" or narrow and "narrow" or "wide") then
    lastLayout = one and "one" or narrow and "narrow" or "wide"
    lastGuideShown = nil   -- the steps moved: scroll back to the current one
  end
  if not one then
    treePanel:Show(); detail:Show()
    viewBar:SetParent(treePanel)
    viewBar:SetFrameLevel(treePanel:GetFrameLevel() + 2)
    viewBar:ClearAllPoints()
    viewBar:SetPoint("TOPLEFT", treePanel, "TOPLEFT", 8, -6); viewBar:SetPoint("TOPRIGHT", treePanel, "TOPRIGHT", -8, -6)
    viewBar:SetHeight(26)
    viewBar.now:Hide(); viewBar.route:Show(); viewBar.recipes:Show()
    viewBar.route:ClearAllPoints(); viewBar.route:SetPoint("LEFT", 0, 0)
    viewBar.route:SetWidth(120); viewBar.recipes:SetWidth(150)
    treePanel:ClearAllPoints()
    treePanel:SetPoint("TOPLEFT", lastBar, "BOTTOMLEFT", -26, -10)
    detail:ClearAllPoints()
  end
  if one then
    -- (laid out above)
  elseif narrow then
    -- small window: the steps above, the step's details below
    treePanel:SetPoint("RIGHT", f, "RIGHT", -16, 0)
    treePanel:SetHeight(math.max(120, math.floor(top * 0.45)))
    detail:SetPoint("TOPLEFT", treePanel, "BOTTOMLEFT", 0, -8)
    detail:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -16, 14)
  else
    treePanel:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 16, 44)
    treePanel:SetWidth(math.floor((f:GetWidth() - 42) * 0.58))
    detail:SetPoint("TOPLEFT", treePanel, "TOPRIGHT", 10, 0)
    detail:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -16, 44)
  end
  for _, cb in ipairs(f.checks or {}) do cb:SetShown(not narrow); if cb.label then cb.label:SetShown(not narrow) end end
  if f.source then f.source:SetShown(not narrow) end

  -- Route / Recipes switch for guides with a collection
  viewBar:SetShown(one or col ~= nil)
  treeScroll:ClearAllPoints()
  treeScroll:SetPoint("TOPLEFT", treePanel, "TOPLEFT", 6, (col and not one) and -36 or -6)
  treeScroll:SetPoint("BOTTOMRIGHT", treePanel, "BOTTOMRIGHT", -28, 6)
  if one then
    -- which button is lit: Now only for the current step, not another one you picked
    local lit = pane == "tree" and (currentView() == "recipes" and "recipes" or "route")
      or (currentView() == "route" and not ns.selectedStep) and "now" or nil
    for _, k in ipairs({ "now", "route", "recipes" }) do
      if k == lit then viewBar[k]:LockHighlight() else viewBar[k]:UnlockHighlight() end
    end
  end
  if one then
    viewBar.now:SetText("Now")
    viewBar.route:SetText(selected == "camp" and "Camping list" or "Route")
    viewBar.recipes:SetText("Recipes")
  elseif col then
    local v = currentView()
    local have, total = ns.CollectionCounts(col)
    local scanned = ns.char.known and ns.char.known[col.skill]
    viewBar.route:SetText(v == "route" and (C.gold .. "Route" .. C.r) or "Route")
    local rl = "Recipes " .. (scanned and (have .. "/" .. total) or ("(" .. total .. ")"))
    viewBar.recipes:SetText(v == "recipes" and (C.gold .. rl .. C.r) or rl)
    if v == "route" then viewBar.route:LockHighlight(); viewBar.recipes:UnlockHighlight() else viewBar.recipes:LockHighlight(); viewBar.route:UnlockHighlight() end
  end
end

---------------------------------------------------------------------------
-- Tree
---------------------------------------------------------------------------
local function updateTree()
  local v = currentView()
  local W = treeScroll:GetWidth()
  f.laidW = tonumber(W) or 0
  local key = selected .. "/" .. v
  if v == "route" then
    listContent:Hide(); treeContent:Show()
    if treeScroll:GetScrollChild() ~= treeContent then treeScroll:SetScrollChild(treeContent) end
    treeContent:SetWidth(W)
    treeContent:SetHeight(ns.LayoutTree(ns.guides[selected], W))
  else
    treeContent:Hide(); listContent:Show()
    if treeScroll:GetScrollChild() ~= listContent then treeScroll:SetScrollChild(listContent) end
    listContent:SetWidth(W)
    local h
    if v == "camp" then
      h = ns.LayoutCamp(listContent, W)
    else
      local top = (lastGuideShown == key and treeScroll.GetVerticalScroll) and treeScroll:GetVerticalScroll() or 0
      h = ns.LayoutRecipes(listContent, W, collectionFor(selected), top, treeScroll:GetHeight())
    end
    listContent:SetHeight(h)
  end
  if lastGuideShown ~= key and f.laidW > 50 then   -- (no size yet on the very first draw)
    lastGuideShown = key
    local target = (v == "route") and math.max(0, (ns.treeCurrentY or 0) - 80) or 0
    if treeScroll.SetVerticalScroll then
      pcall(treeScroll.SetVerticalScroll, treeScroll, target)
      -- the scroll range only follows the new layout on the next frame, so the
      -- first try can stop short (or leave an old position past the end)
      if C_Timer and C_Timer.After then
        C_Timer.After(0, function()
          if lastGuideShown ~= key or not treeScroll.GetVerticalScrollRange then return end
          local range = tonumber((treeScroll:GetVerticalScrollRange())) or 0
          pcall(treeScroll.SetVerticalScroll, treeScroll, math.max(0, math.min(range, target)))
        end)
      end
    end
  end
end

---------------------------------------------------------------------------
-- Detail panel
---------------------------------------------------------------------------
local function updateDetail()
  local d = detail
  local v = currentView()
  if v ~= "route" then
    local info = ns.detailInfo
    if not info then
      if v == "camp" then info = ns.CampRulesInfo()
      else
        local col = collectionFor(selected)
        info = { label = "RECIPES", title = col.title, now = C.grey .. "Pick a recipe on the left to see where it comes from." .. C.r,
                 body = C.green .. "Green" .. C.r .. ": you know it.\n" .. C.gold .. "Gold" .. C.r .. ": your skill is high enough, go get it.\n" .. C.grey .. "Grey" .. C.r .. ": needs more skill.\n \nThe guide reads your known recipes whenever you open your profession window." }
      end
    end
    d.label:SetText(C.gold .. info.label .. C.r)
    d.title:SetText(info.title)
    d.now:SetText(info.now or "")
    d.alerts:SetText("")
    d.body:SetText(info.body or "")
    local w = d.scroll:GetWidth() - 8
    for _, fs in ipairs({ d.label, d.title, d.now, d.alerts, d.body, d.catchTitle, d.catch }) do fs:SetWidth(w) end
    d.catchTitle:Hide(); d.catch:Hide(); d.catchBg:Hide()
    d.inner:SetWidth(w)
    d.inner:SetHeight(d.label:GetStringHeight() + d.title:GetStringHeight() + d.now:GetStringHeight() + d.body:GetStringHeight() + 60)
    d.mapBtn:Hide(); d.backBtn:Hide(); d.autoBtn:Hide()
    d.shopBtn:SetShown(v ~= "camp")
    if d.shopBtn:IsShown() then d.shopBtn:ClearAllPoints(); d.shopBtn:SetPoint("BOTTOMLEFT", d, "BOTTOMLEFT", 10, 10) end
    return
  end
  d.shopBtn:Show()
  local g = ns.guides[selected]
  local current = ns.CurrentStep(g)
  local step = ns.selectedStep
  if not step or step.guide ~= g then step = current; ns.selectedStep = nil end
  local isCurrent = (step == current)

  if not step then
    d.label:SetText(C.green .. "ROUTE COMPLETE" .. C.r)
    d.title:SetText(g.name .. " is maxed!")
    d.now:SetText(""); d.alerts:SetText(""); d.body:SetText("")
  else
    local state = ns.StepState(step)
    d.label:SetText(isCurrent and (C.gold .. "NOW" .. C.r) or (C.grey .. (state == "done" and "DONE" or "LATER") .. C.r))
    local prefix = (#g.skills > 1) and (ns.SkillDisplayName(step.skill) .. ": ") or ""
    d.title:SetText(prefix .. step.title)
    d.now:SetText(isCurrent and ns.NowText(g) or (C.grey .. ns.RangeText(step) .. C.r))
    local al = {}
    if isCurrent then
      for _, a in ipairs(ns.Alerts(g)) do
        table.insert(al, (a.kind == "warn" and (C.orange .. "! ") or (C.blue .. "i ")) .. C.r .. a.text)
      end
    end
    d.alerts:SetText(table.concat(al, "\n"))
    d.body:SetText(ns.StepBody(step))
  end

  local w = d.scroll:GetWidth() - 8
  for _, fs in ipairs({ d.label, d.title, d.now, d.alerts, d.body, d.catchTitle, d.catch }) do fs:SetWidth(w) end

  -- Catch Log card for fishing guides
  local fishing = false
  for _, k in ipairs(g.skills) do if k == "fishing" then fishing = true end end
  if fishing and ns.CatchLines then
    d.catchTitle:SetText("|TInterface\\Icons\\INV_Misc_Fish_02:14|t Catch Log")
    d.catch:SetText(table.concat(ns.CatchLines(), "\n"))
    d.catchTitle:Show(); d.catch:Show(); d.catchBg:Show()
  else
    d.catchTitle:Hide(); d.catch:Hide(); d.catchBg:Hide()
  end

  local h = d.label:GetStringHeight() + 6 + d.title:GetStringHeight() + 6 + d.now:GetStringHeight() + 10
  if d.alerts:GetText() ~= "" then h = h + d.alerts:GetStringHeight() + 10 end
  h = h + d.body:GetStringHeight() + 16
  if d.catch:IsShown() then h = h + d.catchTitle:GetStringHeight() + d.catch:GetStringHeight() + 34 end
  d.inner:SetWidth(w); d.inner:SetHeight(h)

  -- buttons
  d.mapBtn.step = step
  d.mapBtn:SetShown(step ~= nil and ns.StepPins ~= nil and ns.StepPins(step) ~= nil)
  d.backBtn:SetShown(step ~= nil and not isCurrent and current ~= nil)
  d.autoBtn.step = step
  d.autoBtn:SetShown(step ~= nil and ns.IsPinned(step) and #(step.options or {}) > 1)
  local x = 0
  for _, b in ipairs({ d.mapBtn, d.shopBtn, d.backBtn, d.autoBtn }) do
    if b:IsShown() then b:ClearAllPoints(); b:SetPoint("BOTTOMLEFT", d, "BOTTOMLEFT", 10 + x, 10); x = x + b:GetWidth() + 6 end
  end
end

---------------------------------------------------------------------------
-- Shopping list
---------------------------------------------------------------------------
local function planLines(g)
  local plan = ns.SessionPlan(g, { toEnd = ns.db.planToEnd == true, buyParts = ns.db.planBuyParts == true })
  local L = {}
  local function add(t) table.insert(L, t) end
  local function item(name, need, have)
    local col = (have >= need) and C.green or C.white
    return ns.IconText(name) .. " " .. ns.ItemName(name) .. "  " .. col .. "x" .. need .. C.r
      .. (have > 0 and (C.grey .. "  (have " .. have .. ")" .. C.r) or "")
  end
  if #plan.crafts == 0 and #plan.trainNow == 0 then
    add(C.grey .. "Nothing left to craft on this stretch." .. C.r)
    return L
  end
  local endName = plan.endTrain and plan.endTrain.title:gsub("^Train ", "") or nil
  add(C.white .. "Skill " .. plan.rank .. "  >  " .. plan.untilSkill .. C.r
    .. (endName and (C.grey .. "   (then " .. endName .. ")" .. C.r) or ""))
  add(" ")

  -- 1. trainer
  add(C.gold .. "1.  TRAIN" .. C.r)
  for _, st in ipairs(plan.trainNow) do
    add("  " .. C.yellow .. st.title .. C.r .. (st.requires and st.requires.skill and (C.grey .. "  (at " .. st.requires.skill .. ")" .. C.r) or ""))
  end
  local any = #plan.trainNow > 0
  for _, v in ipairs(plan.visits) do
    local names = {}
    for _, r in ipairs(v.recipes) do
      if r:find("^|rank|") then names[#names + 1] = C.yellow .. r:gsub("^|rank|", "") .. C.r else names[#names + 1] = r end
    end
    add("  " .. (v.at == 0 and (C.green .. "Now: " .. C.r) or (C.orange .. "At " .. v.at .. ": " .. C.r)) .. table.concat(names, ", "))
    any = true
  end
  for _, p in ipairs(plan.patterns) do
    add("  " .. (p.have and C.green or C.orange) .. p.item .. C.r .. (p.at and (C.grey .. "  (usable at " .. p.at .. ")" .. C.r) or "")
      .. (p.have and (C.grey .. "  in your bags" .. C.r) or (C.grey .. "  not from a trainer" .. C.r)))
    any = true
  end
  if not any then add("  " .. C.grey .. "Nothing to learn: you know every recipe here." .. C.r) end
  add(" ")

  -- 2. shopping
  add(C.gold .. "2.  BUY" .. C.r .. C.grey .. "  (what you have is taken off)" .. C.r)
  local buyAny = false
  if #plan.ah > 0 then
    add("  " .. C.white .. "Auction House" .. C.r)
    for _, e in ipairs(plan.ah) do if e.buy > 0 then add("    " .. item(e.name, e.buy, e.have)); buyAny = true end end
  end
  if #plan.vendor > 0 then
    add("  " .. C.white .. "Trade supplies vendor" .. C.r)
    for _, e in ipairs(plan.vendor) do if e.buy > 0 then add("    " .. item(e.name, e.buy, e.have)); buyAny = true end end
  end
  if not buyAny then add("  " .. C.green .. "You have everything for this stretch." .. C.r) end
  for _, p in ipairs(plan.parts) do
    local from = {}
    for _, m in ipairs(p.from) do from[#from + 1] = m.n .. " " .. ns.ItemName(m.name) end
    add("  " .. C.grey .. "Make " .. p.make .. " more " .. ns.ItemName(p.name) .. " (from " .. table.concat(from, ", ") .. ", counted above)." .. C.r)
  end
  add(" ")

  -- 3. crafting order
  add(C.gold .. "3.  CRAFT" .. C.r .. C.grey .. "  in this order" .. C.r)
  for _, c in ipairs(plan.crafts) do
    add("  " .. C.grey .. c.from .. "-" .. c.to .. C.r .. "  " .. ns.IconText(c.recipe) .. " " .. c.recipe .. "  " .. C.white .. "x" .. c.count .. C.r)
  end
  add(" ")
  add(C.grey .. "Uses the recipe picked in each step. Crafts can go grey early, so a few extra materials help." .. C.r)
  return L
end

local function updateShop()
  if not (shop and shop:IsShown()) then return end
  local g = ns.guides[selected]
  if not g or selected == "camp" then shop:Hide(); return end
  shop.head:SetText("AUCTION HOUSE PLAN  " .. C.grey .. g.name .. C.r)
  -- the range you're on is the greyed-out (pressed) button
  shop.rangeNext:SetEnabled(ns.db.planToEnd == true)
  shop.rangeEnd:SetEnabled(ns.db.planToEnd ~= true)
  shop.parts:SetChecked(ns.db.planBuyParts == true)
  local w = math.max(200, (shop:GetWidth() or 340) - 46)
  shop.child:SetWidth(w)
  shop.text:SetWidth(w)
  shop.text:SetText(table.concat(planLines(g), "\n"))
  shop.child:SetHeight((shop.text:GetStringHeight() or 400) + 20)
end
ns.UpdatePlan = updateShop
ns.PlanLines = planLines

function ns.LayoutTabs()
  if not tabs then return end
  local visible = tabKeys()
  local shown = {}
  for _, key in ipairs(visible) do shown[key] = true end
  for key, t in pairs(tabs) do if not shown[key] then t:Hide() end end
  local perRow = (#visible > 7) and math.ceil(#visible / 2) or math.max(#visible, 1)
  local gap = 3
  if f.docked == true and bars then
    -- a second row of sub-tabs pushes the skill bars down
    local rows = math.ceil(math.max(#visible, 1) / perRow)
    bars[1]:ClearAllPoints()
    bars[1]:SetPoint("TOPLEFT", 42, -44 - (rows - 1) * 28); bars[1]:SetPoint("TOPRIGHT", -18, -44 - (rows - 1) * 28)
  end
  local left = (f.docked == true and f.styled == true) and 46 or 12   -- docked: past the window's portrait
  local w = math.min(150, math.floor((f:GetWidth() - 12 - left - gap * (perRow - 1)) / perRow))
  for i, key in ipairs(visible) do
    local t = tabs[key]
    t:Show()
    t:ClearAllPoints()
    t:SetWidth(w)
    local col, row = (i - 1) % perRow, math.floor((i - 1) / perRow)
    local gg = ns.guides[key]
    if f.docked == true then
      -- inside the gear window: a row of sub-tabs along the top of the page
      t:SetPoint("TOPLEFT", f, "TOPLEFT", left + col * (w + 2), -6 - row * 28)
      t:SetHeight(26)
      -- the name shows only when the icon and the whole name fit in the tab
      local tw = (t.text.GetStringWidth and tonumber(t.text:GetStringWidth())) or 0
      local small = w < math.max(90, tw + 16 + 4 + 16)
      t.text:SetShown(not small)
      t.text:ClearAllPoints()
      t.icon:ClearAllPoints()
      if small then
        t.icon:SetPoint("CENTER", 0, 0)
      else
        t.text:SetPoint("CENTER", 10, -1)
        t.icon:SetPoint("RIGHT", t.text, "LEFT", -4, 0)
      end
    elseif t.styled == true then
      t:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 12 + col * (w + 2), 1 - row * 29)
      t:SetHeight(28)
      local sk = gg and ns.Skill(gg.skills[1]) or { known = true }
      root.Style.SetTab(t, key == selected, key == selected or sk.known or (gg and #gg.skills > 1) or false, true)
      -- (true: unlearned guides stay clickable, to plan ahead, just dimmer)
    else
    t:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 12 + col * (w + gap), 6 - row * 32)
    end
    if f.docked == true and t.styled == true then
      root.Style.SetTab(t, key == selected, key == selected or (function()
        local sk = gg and ns.Skill(gg.skills[1]) or { known = true }
        return sk.known or (gg and #gg.skills > 1) or false
      end)(), true)
    elseif t.styled == true then
      -- (styled above)
    elseif key == selected then
      t:SetBackdropColor(0.25, 0.18, 0.02, 1); t:SetBackdropBorderColor(1, 0.82, 0, 1)
      t.text:SetTextColor(1, 0.82, 0)
      t:SetHeight(34)
    else
      t:SetBackdropColor(0.06, 0.06, 0.08, 0.95); t:SetBackdropBorderColor(0.45, 0.45, 0.45, 0.9)
      local sk = gg and ns.Skill(gg.skills[1]) or { known = true }
      if sk.known or (gg and #gg.skills > 1) then t.text:SetTextColor(0.9, 0.9, 0.9) else t.text:SetTextColor(0.55, 0.55, 0.55) end
      t:SetHeight(30)
    end
  end
end

function ns.ToggleShop(force)
  if force ~= nil then shop:SetShown(force) else shop:SetShown(not shop:IsShown()) end
  updateShop()
  if root.PadChanged then root.PadChanged() end
end

---------------------------------------------------------------------------
-- Welcome (no professions learned)
---------------------------------------------------------------------------
local function updateWelcome()
  local lines = {
    C.gold .. "Welcome!" .. C.r,
    "",
    "You haven't learned any of the professions this guide covers yet.",
    "Visit a trainer and the guide picks up from there. A tab appears for each profession you learn.",
    "",
    C.gold .. "Where to train:" .. C.r,
  }
  for _, key in ipairs(ns.guideOrder) do
    local g = ns.guides[key]
    if g.capitalTrainer then
      table.insert(lines, "   |T" .. g.icon .. ":16|t  " .. C.white .. g.name .. C.r .. ":  " .. ns.FText(g.capitalTrainer))
    end
  end
  table.insert(lines, "")
  table.insert(lines, "• Starting-zone towns have trainers too. A city guard can mark any trainer on your map.")
  table.insert(lines, "• Starting on Zephras Isle? The quest Harvesting Windstones in Thendal Village can teach Mining, Herbalism or Skinning.")
  table.insert(lines, "• Cooking, Fishing and First Aid don't use your two profession slots, so any character can learn them.")
  table.insert(lines, "• Not sure where to start? Fishing and Cooking together is an easy first pick.")
  welcome.text:SetWidth(welcome:GetWidth() - 30)
  welcome.text:SetText(table.concat(lines, "\n"))
end

---------------------------------------------------------------------------
-- Update
---------------------------------------------------------------------------
-- inside the gear window's mini layout (dragged narrow)
function ns.MainNarrow()
  return f ~= nil and f.docked == true and (f:GetWidth() or 1000) < 560
end

-- shown, and (when it lives inside the gear window) that window is open too
function ns.MainVisible()
  if not (f and f:IsShown()) then return false end
  if f.docked == true then
    local p = f:GetParent()
    return p ~= nil and p:IsShown() == true
  end
  return true
end

local function updateMain()
  if not ns.MainVisible() then return end
  local visible = tabKeys()
  local empty = (#visible == 0)
  if not empty then
    local ok = false
    for _, k in ipairs(visible) do if k == selected then ok = true end end
    if not ok then selected = visible[1]; ns.char.activeGuide = selected end
  end
  welcome:SetShown(empty)
  for _, w in ipairs({ bars[1], bars[2], treePanel, detail, f.source }) do w:SetShown(not empty) end
  if empty then shop:Hide() end
  ns.LayoutTabs()
  if empty then updateWelcome(); return end
  local checked = ns.guides[selected] and ns.guides[selected].checked or ns.Camp.checked
  f.source:SetText("Updated " .. (checked or "?") .. ((f.docked == true) and "" or "  •  /fc for commands"))
  ns.FitFooter()
  updateBars()
  updateTree()
  updateDetail()
  updateShop()
end

function ns.UpdateMain()
  updateMain()
  if root.PadChanged then root.PadChanged() end   -- controller: its buttons changed too (Pad.lua)
end

-- The "Updated" line sits at the right of the footer; when the window is too
-- narrow for it next to the tick boxes it steps aside instead of overlapping.
function ns.FitFooter()
  if not (f and f.source and f.checks) then return end
  local last = f.checks[#f.checks]
  local lbl = last and last.label
  if not (lbl and lbl:IsShown()) then return end
  local right = lbl.GetRight and tonumber((lbl:GetRight()))
  local fr = f.GetRight and tonumber((f:GetRight()))
  local sw = f.source.GetStringWidth and tonumber((f.source:GetStringWidth()))
  if not (right and fr and sw) then return end
  f.source:SetShown(fr - 30 - sw > right + 12)
end

---------------------------------------------------------------------------
-- Build
---------------------------------------------------------------------------
local function button(parent, text, w)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w, 24); b:SetText(text)
  return b
end

-- Mouse wheel: a short, even step (about two rows) instead of the template's
-- half-a-page jump, and it works anywhere over the panel, not just over rows.
local WHEEL_STEP = 60
function ns.SmoothWheel(scroll, area)
  local function wheel(_, delta)
    local range = (scroll.GetVerticalScrollRange and scroll:GetVerticalScrollRange()) or 0
    local cur = (scroll.GetVerticalScroll and scroll:GetVerticalScroll()) or 0
    local y = math.max(0, math.min(range, cur - delta * WHEEL_STEP))
    if y ~= cur then scroll:SetVerticalScroll(y) end
  end
  for _, fr in ipairs({ scroll, area }) do
    if fr then fr:EnableMouseWheel(true); fr:SetScript("OnMouseWheel", wheel) end
  end
  return wheel
end

local function build()
  f = CreateFrame("Frame", "ForeverCampfireFrame", UIParent, "BackdropTemplate")
  ns.RegisterControllerFrame(f)
  f:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
                  tile = true, tileSize = 32, edgeSize = 24, insets = { left = 6, right = 6, top = 6, bottom = 6 } })
  local sz = ns.db.mainSize2
  f:SetSize(clampSize(sz and sz[1] or 1000, sz and sz[2] or 680))
  f:SetFrameStrata("HIGH")
  local pos = ns.db.mainPos
  if pos then f:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4]) else f:SetPoint("CENTER") end
  f:SetMovable(true); f:SetResizable(true); f:EnableMouse(true); f:SetClampedToScreen(true)
  if f.SetClampRectInsets then f:SetClampRectInsets(0, 0, 0, -70) end
  setBounds(f)
  -- Move the window by its title bar only, so a click in the lists can't
  -- start dragging the whole window.
  local drag = CreateFrame("Frame", nil, f)
  drag:SetPoint("TOPLEFT", 8, -6); drag:SetPoint("TOPRIGHT", -8, -6); drag:SetHeight(32)
  drag:EnableMouse(true)
  drag:RegisterForDrag("LeftButton")
  drag:SetScript("OnDragStart", function() f:StartMoving() end)
  drag:SetScript("OnDragStop", function() f:StopMovingOrSizing(); savePos(f, "mainPos") end)
  f.dragBar = drag
  f:SetScript("OnShow", function() ns.RequestRefresh() end)
  -- While you drag the corner the layout is redone at most 10 times a second,
  -- and once more when you let go.
  f:SetScript("OnSizeChanged", function()
    if not f:IsShown() then return end
    if f.sizing then f.sizeDirty = true else ns.UpdateMain() end
  end)
  f:Hide()
  tinsert(UISpecialFrames, "ForeverCampfireFrame")

  local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOP", 0, -14)
  f.titleText = title

  -- back to the gear guide (Best In Slot), in the same spot
  local gear = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
  gear:SetSize(110, 22)
  gear:SetPoint("TOPLEFT", 14, -12)
  gear:SetText("< Gear (BiS)")
  -- above the title-bar drag strip, which would otherwise take the click
  gear:SetFrameLevel((f.dragBar and f.dragBar:GetFrameLevel() or f:GetFrameLevel()) + 5)
  gear:SetScript("OnClick", function()
    local left, top = f:GetLeft(), f:GetTop()
    f:Hide()
    if root.ToggleBrowser then
      local b = _G.ForeverBiSFrame
      if not (b and b:IsShown()) then root.ToggleBrowser() end
      b = _G.ForeverBiSFrame
      if b and left and top then b:ClearAllPoints(); b:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top) end
    end
  end)
  gear:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:AddLine("Back to the gear guide")
    GameTooltip:AddLine("Best-in-slot gear, enchants, consumables and the raid check.", 1, 1, 1, true)
    GameTooltip:Show()
  end)
  gear:SetScript("OnLeave", function() GameTooltip:Hide() end)
  f.gearButton = gear
  title:SetText("|TInterface\\Icons\\Spell_Fire_Fire:18|t Profession Guides")

  local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -4, -4)
  -- The template's own click goes through Blizzard's panel manager, which is
  -- locked in combat. This window isn't protected, so just hide it.
  close:SetScript("OnClick", function() f:Hide() end)
  f.closeButton = close

  local grip = CreateFrame("Button", nil, f)
  grip:SetSize(16, 16); grip:SetPoint("BOTTOMRIGHT", -6, 6)
  grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
  grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
  grip:SetScript("OnMouseDown", function(_, button) if button == "LeftButton" then startSizing() end end)
  grip:SetScript("OnMouseUp", function() stopSizing() end)
  f:HookScript("OnHide", function() if f.sizing then stopSizing() end end)
  f.grip = grip

  -- Tabs hang off the bottom edge, one per guide.
  tabs = {}
  local tabList = {}
  for _, key in ipairs(ns.guideOrder) do table.insert(tabList, { key = key, icon = ns.guides[key].icon, name = ns.guides[key].name }) end
  table.insert(tabList, { key = "camp", icon = CAMP_ICON, name = "Camp" })
  for _, entry in ipairs(tabList) do
    local key = entry.key
    local g = entry
    local t = CreateFrame("Button", nil, f, "BackdropTemplate")
    t:SetBackdrop(BACKDROP)
    t:SetHeight(30)
    t:SetFrameLevel(f:GetFrameLevel() + 3)
    t.icon = t:CreateTexture(nil, "ARTWORK")
    t.icon:SetSize(16, 16); t.icon:SetTexture(g.icon)
    t.text = t:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    t.text:SetText(g.name)
    t.text:SetPoint("CENTER", 9, -1)
    t.icon:SetPoint("RIGHT", t.text, "LEFT", -4, 0)
    t:SetScript("OnClick", function() ns.selectedStep = nil; ns.detailInfo = nil; ns.smallPane = "now"; ns.ShowMain(key) end)
    t:SetScript("OnEnter", function(self) if key ~= selected then self:SetBackdropBorderColor(1, 0.82, 0, 0.9) end end)
    -- (puts the old frames' hover border back; the styled tabs light up by themselves)
    t:SetScript("OnLeave", function(self) if self.styled ~= true then ns.LayoutTabs() end end)
    -- icon-only in the small window: the name on hover
    t:HookScript("OnEnter", function(self)
      if self.text:IsShown() then return end
      GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(g.name); GameTooltip:Show()
    end)
    t:HookScript("OnLeave", function() GameTooltip:Hide() end)
    tabs[key] = t
  end

  bars = { makeBar(f), makeBar(f) }
  bars[1]:SetPoint("TOPLEFT", 42, -44); bars[1]:SetPoint("TOPRIGHT", -18, -44)
  bars[2]:SetPoint("TOPLEFT", bars[1], "BOTTOMLEFT", 0, -6); bars[2]:SetPoint("TOPRIGHT", bars[1], "BOTTOMRIGHT", 0, -6)

  -- Left: the tree
  treePanel = CreateFrame("Frame", nil, f, "BackdropTemplate")
  treePanel:SetBackdrop(BACKDROP)
  treePanel:SetBackdropColor(0.06, 0.06, 0.08, 0.9); treePanel:SetBackdropBorderColor(0.3, 0.3, 0.34, 1)
  treeScroll = CreateFrame("ScrollFrame", nil, treePanel, "UIPanelScrollFrameTemplate")
  treeScroll:SetScript("OnSizeChanged", function(_, w)
    -- a panel that was laid out at zero width (not sized yet) gets redone
    if f.docked == true and f:IsShown() and not f.sizing and (tonumber(w) or 0) > 10 and (f.laidW or 0) <= 10 then ns.UpdateMain() end
  end)
  treeScroll:SetPoint("TOPLEFT", 6, -6)
  treeScroll:SetPoint("BOTTOMRIGHT", -28, 6)
  -- long lists only draw the rows in view, so draw more as you scroll
  treeScroll:HookScript("OnVerticalScroll", function(self, offset)
    if listContent:IsShown() and currentView() == "recipes" then
      ns.LayoutRecipes(listContent, self:GetWidth(), collectionFor(selected), offset, self:GetHeight())
    end
  end)
  ns.SmoothWheel(treeScroll, treePanel)
  treeContent = CreateFrame("Frame", nil, treeScroll)
  treeContent:SetSize(10, 10)
  treeScroll:SetScrollChild(treeContent)
  ns.InitTree(treeContent)
  listContent = CreateFrame("Frame", nil, treeScroll)
  listContent:SetSize(10, 10)
  listContent:Hide()

  viewBar = CreateFrame("Frame", nil, treePanel)
  viewBar:SetPoint("TOPLEFT", 8, -6); viewBar:SetPoint("TOPRIGHT", -8, -6); viewBar:SetHeight(26)
  viewBar.now = button(viewBar, "Now", 100)   -- only in the small window
  viewBar.now:SetPoint("LEFT", 0, 0); viewBar.now:Hide()
  viewBar.now:SetScript("OnClick", function() ns.views[selected] = "route"; ns.detailInfo = nil; ns.SelectStep(nil) end)
  local function toList(view)
    if selected ~= "camp" then ns.views[selected] = view end
    ns.detailInfo = nil
    ns.smallPane = "tree"
    if ns.MainNarrow() then shop:Hide(); lastGuideShown = nil end
    ns.UpdateMain()
  end
  viewBar.route = button(viewBar, "Route", 120)
  viewBar.route:SetPoint("LEFT", 0, 0)
  viewBar.route:SetScript("OnClick", function() toList("route") end)
  viewBar.recipes = button(viewBar, "Recipes", 150)
  viewBar.recipes:SetPoint("LEFT", viewBar.route, "RIGHT", 6, 0)
  viewBar.recipes:SetScript("OnClick", function() toList("recipes") end)
  tip(viewBar.recipes, "Recipe collection", "Every learnable recipe, which ones you know, and where to get the rest.")

  -- Right: the detail panel
  detail = CreateFrame("Frame", nil, f, "BackdropTemplate")
  detail:SetBackdrop(BACKDROP)
  detail:SetBackdropColor(0.07, 0.07, 0.09, 0.95); detail:SetBackdropBorderColor(0.55, 0.46, 0.2, 1)
  detail:SetPoint("TOPLEFT", treePanel, "TOPRIGHT", 10, 0)
  detail:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -16, 44)
  local d = detail
  d.scroll = CreateFrame("ScrollFrame", nil, d, "UIPanelScrollFrameTemplate")
  d.scroll:SetPoint("TOPLEFT", 12, -12)
  d.scroll:SetPoint("BOTTOMRIGHT", -30, 44)
  d.inner = CreateFrame("Frame", nil, d.scroll)
  d.inner:SetSize(10, 10)
  d.scroll:SetScrollChild(d.inner)
  ns.SmoothWheel(d.scroll, d)
  local function fs(font, anchor, gap)
    local t = d.inner:CreateFontString(nil, "OVERLAY", font)
    if anchor then t:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -gap) else t:SetPoint("TOPLEFT", 0, 0) end
    t:SetJustifyH("LEFT")
    return t
  end
  d.label = fs("GameFontNormalSmall")
  d.title = fs("GameFontNormalHuge", d.label, 6)
  d.now = fs("GameFontHighlight", d.title, 6)
  d.alerts = fs("GameFontHighlight", d.now, 10); d.alerts:SetSpacing(6)
  d.body = fs("GameFontHighlight", d.alerts, 10); d.body:SetSpacing(6)
  d.catchTitle = fs("GameFontNormal", d.body, 20)
  d.catch = fs("GameFontHighlight", d.catchTitle, 6); d.catch:SetSpacing(6)
  d.catchBg = d.inner:CreateTexture(nil, "BACKGROUND")
  d.catchBg:SetColorTexture(0.06, 0.13, 0.17, 0.9)
  d.catchBg:SetPoint("TOPLEFT", d.catchTitle, "TOPLEFT", -6, 6)
  d.catchBg:SetPoint("BOTTOMRIGHT", d.catch, "BOTTOMRIGHT", 6, -8)

  d.mapBtn = button(d, "Show on map", 110)
  d.mapBtn:SetScript("OnClick", function(self) if self.step then ns.ShowStepOnMap(self.step) end end)
  tip(d.mapBtn, "Show on map", "Opens the world map with this step's spots, trainers and vendors. Click a pin to set a waypoint.")
  d.shopBtn = button(d, "AH plan", 90)
  d.shopBtn:SetScript("OnClick", function() ns.ToggleShop() end)
  d.backBtn = button(d, "Back to now", 100)
  d.backBtn:SetScript("OnClick", function() ns.SelectStep(nil) end)
  d.autoBtn = button(d, "Let guide pick", 110)
  d.autoBtn:SetScript("OnClick", function(self) if self.step then ns.ClearChoice(self.step) end end)
  tip(d.autoBtn, "Let the guide pick", "Unlock your choice. The guide uses whichever option you have materials for.")

  -- Footer
  local cbT = checkbox(f, "Tracker", "tracker")
  cbT:SetPoint("BOTTOMLEFT", 14, 12)
  local cbB = checkbox(f, "Count bank", "includeBank")
  cbB:SetPoint("LEFT", cbT.label, "RIGHT", 10, -1)
  local cbP = checkbox(f, "Map pins", "mapPins", function() if ns.RefreshMapPins then ns.RefreshMapPins() end end)
  cbP:SetPoint("LEFT", cbB.label, "RIGHT", 10, -1)
  tip(cbP, "Map pins", "Show your current step's spots, trainers and vendors whenever you open the world map.")
  local cbW = checkbox(f, "Craft panel", "professionPanel", function()
    if not ns.db.professionPanel and ns.HideProfessionPanel then ns.HideProfessionPanel() end
  end)
  cbW:SetPoint("LEFT", cbP.label, "RIGHT", 10, -1)
  tip(cbW, "Craft panel", "A mini guide beside the profession window: your current step, what to craft and the materials you have.")
  local cbA = checkbox(f, "All tabs", "showAll")
  cbA:SetPoint("LEFT", cbW.label, "RIGHT", 10, -1)
  tip(cbA, "Show all tabs", "Also show guides for professions you haven't learned, to plan ahead.")
  local cbH = checkbox(f, "AH list", "ahList", function() if not ns.db.ahList and ForeverCampfireAHList then ForeverCampfireAHList:Hide() end end)
  cbH:SetPoint("LEFT", cbA.label, "RIGHT", 10, -1)
  tip(cbH, "Shopping list at the auction house", "When you open the auction house, show what to buy for your profession's next stretch beside it. Click an item to search for it.")
  f.checks = { cbT, cbB, cbP, cbW, cbA, cbH }

  local src = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  src:SetPoint("BOTTOMRIGHT", -30, 18)
  f.source = src

  -- the auction house plan: train, buy, craft for a stretch of the route
  shop = CreateFrame("Frame", nil, f, "BackdropTemplate")
  shop:SetBackdrop(BACKDROP)
  shop:SetBackdropColor(0.05, 0.05, 0.08, 0.97)
  shop:SetPoint("TOPLEFT", f, "TOPRIGHT", -4, -40)
  shop:SetSize(340, 480)
  shop.head = shop:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  shop.head:SetPoint("TOPLEFT", 12, -10)
  shop.head:SetText("AUCTION HOUSE PLAN")
  shop.closeBtn = CreateFrame("Button", nil, shop, "UIPanelCloseButton")
  shop.closeBtn:SetPoint("TOPRIGHT", -2, -2)
  shop.closeBtn:SetScript("OnClick", function() shop:Hide() end)
  shop.rangeNext = button(shop, "Until next rank", 120)
  shop.rangeNext:SetPoint("TOPLEFT", 10, -32)
  shop.rangeNext:SetScript("OnClick", function() ns.db.planToEnd = false; updateShop() end)
  shop.rangeEnd = button(shop, "All the way", 100)
  shop.rangeEnd:SetPoint("LEFT", shop.rangeNext, "RIGHT", 6, 0)
  shop.rangeEnd:SetScript("OnClick", function() ns.db.planToEnd = true; updateShop() end)
  shop.parts = CreateFrame("CheckButton", nil, shop, "UICheckButtonTemplate")
  shop.parts:SetSize(22, 22)
  shop.parts:SetPoint("TOPLEFT", shop.rangeNext, "BOTTOMLEFT", -2, -4)
  shop.parts:SetScript("OnClick", function(self) ns.db.planBuyParts = self:GetChecked() and true or false; updateShop() end)
  shop.partsLabel = shop:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  shop.partsLabel:SetPoint("LEFT", shop.parts, "RIGHT", 2, 1)
  shop.partsLabel:SetText("Buy bolts, bars and other parts ready-made")
  shop.scroll = CreateFrame("ScrollFrame", nil, shop, "UIPanelScrollFrameTemplate")
  shop.scroll:SetPoint("TOPLEFT", 10, -86)
  shop.scroll:SetPoint("BOTTOMRIGHT", -28, 10)
  shop.child = CreateFrame("Frame", nil, shop.scroll)
  shop.child:SetSize(300, 400)
  shop.scroll:SetScrollChild(shop.child)
  shop.text = shop.child:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  shop.text:SetPoint("TOPLEFT", 2, -2); shop.text:SetJustifyH("LEFT"); shop.text:SetSpacing(4)
  shop:SetScript("OnShow", updateShop)
  shop:Hide()

  welcome = CreateFrame("Frame", nil, f, "BackdropTemplate")
  welcome:SetBackdrop(BACKDROP)
  welcome:SetBackdropColor(0.06, 0.05, 0.04, 0.95); welcome:SetBackdropBorderColor(0.48, 0.38, 0.21, 1)
  welcome:SetPoint("TOPLEFT", 16, -44); welcome:SetPoint("BOTTOMRIGHT", -16, 44)
  welcome.text = welcome:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  welcome.text:SetPoint("TOPLEFT", 15, -15); welcome.text:SetJustifyH("LEFT"); welcome.text:SetSpacing(5)
  welcome:Hide()

  -- the same stone and gold look as the gear window (shared with Browser.lua)
  local St = root.Style
  if St and St.Enabled() then
    f.styled = true
    St.Window(f)
    St.Button(gear)
    for _, b in ipairs({ viewBar.now, viewBar.route, viewBar.recipes, d.mapBtn, d.shopBtn, d.backBtn, d.autoBtn, shop.rangeNext, shop.rangeEnd }) do St.Button(b) end
    St.Panel(treePanel)
    St.Panel(detail, St.C.panelHi)
    local accent = St.Solid(detail, "BORDER", St.C.accent)
    accent:SetPoint("TOPLEFT", 1, -1); accent:SetPoint("TOPRIGHT", -1, -1); accent:SetHeight(2)
    St.Panel(shop, { St.C.bg[1], St.C.bg[2], St.C.bg[3], 1 })   -- solid: it lies over the step details
    for _, t in pairs(tabs) do
      t:SetScript("OnEnter", nil)
      St.Tab(t, { box = true })
      t.icon:SetAlpha(1)
      t.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
      t.styleIcon = t.icon
    end
  end
end

function ns.ShowMain(key)
  if not f then build() end
  -- the guides live inside the gear window: open that on its Professions tab
  if root.OpenProfessions and not ns.showingDocked then
    if key then selected = key; ns.char.activeGuide = key end
    if key and key ~= "camp" and ns.guides[key] and not ns.GuideKnown(ns.guides[key]) and not ns.db.showAll then ns.db.showAll = true end
    root.OpenProfessions()
    return
  end
  selected = key or selected or ns.char.activeGuide or ns.TrackedGuideKey()
  if selected ~= "camp" and not ns.guides[selected] then selected = ns.guideOrder[1] end
  -- asking for an untrained guide (e.g. /fc mining) shows it, so turn on all tabs
  if key and key ~= "camp" and not ns.GuideKnown(ns.guides[key]) and not ns.db.showAll then ns.db.showAll = true end
  ns.char.activeGuide = selected
  f:Show()
  ns.UpdateMain()
end

function ns.ToggleMain()
  if ns.MainVisible() then
    if f.docked == true then root.CloseWindow(f:GetParent()) else f:Hide() end
  else
    ns.ShowMain()
  end
end

-- Put the guides inside the gear window: below its title bar, above its
-- footer and tab row, with none of their own window chrome
function ns.ShowDocked(parent)
  if not f then build() end
  if f.docked ~= true then
    f.docked = true
    f:SetParent(parent)
    f:SetFrameStrata(parent:GetFrameStrata())
    f:SetFrameLevel(parent:GetFrameLevel() + 30)
    f:ClearAllPoints()
    -- inside the window's metal frame
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", 5, -26)
    f:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -5, 5)
    f:SetMovable(false)
    for _, w in ipairs({ f.titleText, f.gearButton, f.closeButton, f.dragBar, f.grip }) do
      if w then w:Hide() end
    end
    for _, line in ipairs(f.styleEdge or {}) do line:Hide() end   -- the window has its own frame
    if f.SetBackdrop and f.GetBackdrop and f:GetBackdrop() then
      f:SetBackdrop(nil)
      local bg = f:CreateTexture(nil, "BACKGROUND", nil, -8)
      bg:SetColorTexture(0.075, 0.075, 0.085, 1)
      bg:SetAllPoints()
    end
    -- Esc closes the gear window, which takes the guides with it
    for i = #UISpecialFrames, 1, -1 do
      if UISpecialFrames[i] == "ForeverCampfireFrame" then table.remove(UISpecialFrames, i) end
    end
    bars[1]:ClearAllPoints()
    bars[1]:SetPoint("TOPLEFT", 42, -44); bars[1]:SetPoint("TOPRIGHT", -18, -44)
    shop:ClearAllPoints()
    shop:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, 0)
    shop:SetPoint("BOTTOMRIGHT", detail, "BOTTOMRIGHT", 0, 0)
    shop:SetFrameLevel(detail:GetFrameLevel() + 10)
    welcome:ClearAllPoints()
    welcome:SetPoint("TOPLEFT", 16, -40); welcome:SetPoint("BOTTOMRIGHT", -16, 44)
  end
  ns.showingDocked = true
  selected = selected or ns.char.activeGuide or ns.TrackedGuideKey()
  if selected ~= "camp" and not ns.guides[selected] then selected = ns.guideOrder[1] end
  ns.char.activeGuide = selected
  f:Show()
  ns.showingDocked = false
  ns.UpdateMain()
  -- the page's panels only get their size on the next frame, so the first
  -- layout can come out empty: do it once more then
  if C_Timer and C_Timer.After then
    C_Timer.After(0, function() if ns.MainVisible() then ns.UpdateMain() end end)
  end
end

function ns.HideDocked()
  if f and f.docked == true then f:Hide(); if shop then shop:Hide() end end
end

---------------------------------------------------------------------------
-- Controller and keyboard navigation (used by the key bindings in
-- Bindings.xml, which players can put on gamepad buttons).
---------------------------------------------------------------------------
local function isOpen() return ns.MainVisible() end

-- Next or previous tab (delta = 1 or -1). Opens the window if it's closed.
function ns.NavTab(delta)
  if not isOpen() then ns.ShowMain(); return end
  local keys = tabKeys()
  if #keys == 0 then return end
  local idx = 1
  for i, k in ipairs(keys) do if k == selected then idx = i end end
  idx = (idx - 1 + delta) % #keys + 1
  ns.selectedStep = nil; ns.detailInfo = nil
  ns.smallPane = "now"
  ns.ShowMain(keys[idx])
end

local function scrollTo(y)
  if not treeScroll or not treeScroll.SetVerticalScroll then return end
  local range = (treeScroll.GetVerticalScrollRange and treeScroll:GetVerticalScrollRange()) or 0
  pcall(treeScroll.SetVerticalScroll, treeScroll, math.max(0, math.min(range, y)))
end

-- Next or previous step on the route. In the Recipes and Camp views it scrolls
-- the list by most of a page instead.
function ns.NavStep(delta)
  if not isOpen() then ns.ShowMain(); return end
  local v = currentView()
  if v ~= "route" then
    local cur = (treeScroll.GetVerticalScroll and treeScroll:GetVerticalScroll()) or 0
    scrollTo(cur + delta * math.floor(treeScroll:GetHeight() * 0.8))
    return
  end
  local g = ns.guides[selected]
  local order, bandOf = {}, {}
  for _, band in ipairs(ns.Bands(g)) do
    for _, st in ipairs(band.steps) do table.insert(order, st); bandOf[st] = g.key .. band.rank end
  end
  if #order == 0 then return end
  local from = ns.selectedStep
  if not from or from.guide ~= g then from = ns.CurrentStep(g) end
  local idx = 1
  for i, st in ipairs(order) do if st == from then idx = i end end
  idx = math.max(1, math.min(#order, idx + delta))
  local step = order[idx]
  ns.treeOpen[bandOf[step]] = true        -- unfold its rank so you can see it
  ns.detailInfo = nil
  ns.SelectStep(step)
  if ns.treeStepY and ns.treeStepY[step] then scrollTo(ns.treeStepY[step] - 80) end
end

-- Back to the step you're on.
function ns.NavNow()
  if not isOpen() then ns.ShowMain(); return end
  ns.selectedStep = nil; ns.detailInfo = nil
  ns.smallPane = "now"
  ns.UpdateMain()
  if currentView() == "route" then scrollTo((ns.treeCurrentY or 0) - 80) end
end

-- Switch between the recipe options of the selected step (A, B, ...).
function ns.NavOption()
  if not isOpen() or currentView() ~= "route" then return end
  local g = ns.guides[selected]
  local step = ns.selectedStep
  if not step or step.guide ~= g then step = ns.CurrentStep(g) end
  if not step then return end
  local opts = ns.Options(step)
  if #opts < 2 then return end
  local _, idx = ns.ChosenOption(step)
  ns.selectedStep = step
  ns.SetChoice(step, (idx or 1) % #opts + 1)
end

-- Route, Recipes (where there is a recipe list).
function ns.NavView()
  if not isOpen() or selected == "camp" then return end
  if not collectionFor(selected) then return end
  ns.views[selected] = (currentView() == "route") and "recipes" or "route"
  ns.detailInfo = nil
  ns.smallPane = "tree"
  ns.UpdateMain()
end

-- Background refreshes (bags, skill-ups, the clock) wait while you're holding
-- a mouse button over the window, so the rows don't move under a click.
local refreshWaiting = false
local function busy()
  return f and f:IsShown() and IsMouseButtonDown and IsMouseButtonDown()
    and f.IsMouseOver and f:IsMouseOver()
end
local function backgroundUpdate()
  if busy() and C_Timer and C_Timer.After then
    if not refreshWaiting then
      refreshWaiting = true
      C_Timer.After(0.3, function() refreshWaiting = false; backgroundUpdate() end)
    end
    return
  end
  ns.UpdateMain()
end
ns.OnRefresh(backgroundUpdate)
