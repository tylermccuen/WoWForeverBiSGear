--[[
    At the auction house: the plan's shopping list beside the auction
    window, for the profession guide you're on. Click an item to search the
    auction house for it. Counts update as your bags fill.
]]
local ADDON, root = ...
local ns = root.Campfire or {}
root.Campfire = ns
if root.CampfireOff then return end

local C = ns.C
local MAX_ROWS = 16
local panel

-- the crafting guide to shop for: the one on screen, else the one you're tracking
local function guideToShop()
  local keys = { ns.char and ns.char.activeGuide, ns.TrackedGuideKey and ns.TrackedGuideKey() }
  for _, k in ipairs(keys) do
    local g = k and ns.guides[k]
    if g and k ~= "camp" and g.verb and ns.Skill(g.skills[1]).known then return g end
  end
  for _, k in ipairs(ns.guideOrder or {}) do
    local g = ns.guides[k]
    if g and g.verb and ns.Skill(g.skills[1]).known then return g end
  end
  return nil
end

-- search the auction house for a name (the click is what lets it search)
local function search(name)
  local ah = _G.AuctionHouseFrame
  if ah and ah.SearchBar then
    pcall(function()
      if ah.SetDisplayMode and AuctionHouseFrameDisplayMode then ah:SetDisplayMode(AuctionHouseFrameDisplayMode.Buy) end
      ah.SearchBar:SetSearchText(name)
      ah.SearchBar:StartSearch()
    end)
    return
  end
  if _G.BrowseName and _G.AuctionFrameBrowse_Search then
    pcall(function() BrowseName:SetText(name); AuctionFrameBrowse_Search() end)
  end
end
ns.AHSearch = search

local function build()
  panel = CreateFrame("Frame", "ForeverCampfireAHList", UIParent, "BackdropTemplate")
  ns.ahPanel = panel   -- for the offline test
  panel:SetSize(250, 120)
  panel:SetFrameStrata("HIGH")
  if panel.SetBackdrop then
    panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    panel:SetBackdropColor(0.06, 0.06, 0.08, 0.95)
    panel:SetBackdropBorderColor(0.25, 0.25, 0.3, 1)
  end
  panel.head = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  panel.head:SetPoint("TOPLEFT", 10, -8)
  panel.sub = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  panel.sub:SetPoint("TOPLEFT", panel.head, "BOTTOMLEFT", 0, -2)
  panel.sub:SetText("Click an item to search for it")
  local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", 0, 0)
  close:SetScript("OnClick", function() panel:Hide(); panel.dismissed = true end)
  panel.rows = {}
  for i = 1, MAX_ROWS do
    local r = CreateFrame("Button", nil, panel)
    r:SetSize(230, 18)
    r:SetPoint("TOPLEFT", 10, -36 - (i - 1) * 18)
    r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.text:SetPoint("LEFT")
    r.text:SetPoint("RIGHT")
    r.text:SetJustifyH("LEFT")
    if r.text.SetWordWrap then r.text:SetWordWrap(false) end
    r.hl = r:CreateTexture(nil, "HIGHLIGHT")
    r.hl:SetAllPoints()
    r.hl:SetColorTexture(1, 1, 1, 0.08)
    r:SetScript("OnClick", function(self) if self.name then search(self.name) end end)
    panel.rows[i] = r
  end
  panel.foot = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  panel.foot:SetJustifyH("LEFT")
  panel.foot:SetWidth(230)
  if panel.foot.SetWordWrap then panel.foot:SetWordWrap(true) end
end

function ns.UpdateAHList()
  if not (panel and panel:IsShown()) then return end
  local g = guideToShop()
  if not g then panel:Hide(); return end
  local plan = ns.SessionPlan(g, { toEnd = ns.db.planToEnd == true, buyParts = ns.db.planBuyParts == true })
  panel.head:SetText(g.name .. " " .. C.grey .. "(" .. plan.rank .. " > " .. plan.untilSkill .. ")" .. C.r)
  local shown = 0
  for _, e in ipairs(plan.ah) do
    if e.buy > 0 and shown < MAX_ROWS then
      shown = shown + 1
      local r = panel.rows[shown]
      r.name = ns.ItemName(e.name)
      r.text:SetText(ns.IconText(e.name) .. " " .. r.name .. "  " .. C.white .. "x" .. e.buy .. C.r)
      r:Show()
    end
  end
  if shown == 0 then
    shown = 1
    local r = panel.rows[1]
    r.name = nil
    r.text:SetText(C.green .. "Nothing left to buy here for this stretch." .. C.r)
    r:Show()
  end
  for i = shown + 1, MAX_ROWS do panel.rows[i]:Hide() end
  local vend = {}
  for _, e in ipairs(plan.vendor) do if e.buy > 0 then vend[#vend + 1] = e.buy .. " " .. ns.ItemName(e.name) end end
  panel.foot:ClearAllPoints()
  panel.foot:SetPoint("TOPLEFT", panel.rows[shown], "BOTTOMLEFT", 0, -8)
  panel.foot:SetText(#vend > 0 and ("From a trade supplies vendor: " .. table.concat(vend, ", ") .. ".") or "")
  panel:SetHeight(36 + shown * 18 + 14 + (#vend > 0 and ((panel.foot:GetStringHeight() or 24) + 8) or 0))
end

local function show()
  if ns.db and ns.db.ahList == false then return end
  if not guideToShop() then return end
  if not panel then build() end
  panel.dismissed = false
  local anchor = _G.AuctionHouseFrame or _G.AuctionFrame
  panel:ClearAllPoints()
  if anchor then panel:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 4, 0) else panel:SetPoint("CENTER", UIParent, "CENTER", 300, 0) end
  panel:Show()
  ns.UpdateAHList()
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("AUCTION_HOUSE_SHOW")
ev:RegisterEvent("AUCTION_HOUSE_CLOSED")
ev:SetScript("OnEvent", function(_, event)
  if event == "AUCTION_HOUSE_SHOW" then show()
  elseif panel then panel:Hide() end
end)
ns.ahListEvents = ev   -- for the offline test

if ns.OnRefresh then ns.OnRefresh(function() ns.UpdateAHList() end) end
