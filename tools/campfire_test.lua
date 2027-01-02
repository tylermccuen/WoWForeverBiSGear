-- Offline test: stub the WoW API, load the addon in TOC order, run scenarios.
-- Run: texlua tools/test.lua ForeverCampfire
local dir = arg[1] or "ForeverCampfire"
local fails = 0
local function check(cond, msg) if cond then print("ok   " .. msg) else fails = fails + 1; print("FAIL " .. msg) end end

-- ---------- mock widgets ----------
local mock
-- Methods are made once per name and shared, so the mock itself doesn't make
-- garbage (keeps the memory numbers in tools/mem.lua honest).
local methods = {}
local function method(k)
  if methods[k] then return methods[k] end
  local fn
  if k == "Show" then fn = function(s) s.shown = true; if s.scripts.OnShow then s.scripts.OnShow(s) end end
  elseif k == "Hide" then fn = function(s) s.shown = false end
  elseif k == "SetShown" then fn = function(s, v) if v then s:Show() else s:Hide() end end
  elseif k == "IsShown" then fn = function(s) return s.shown end
  elseif k == "SetScript" then fn = function(s, n, f) s.scripts[n] = f end
  elseif k == "HookScript" then fn = function() end
  elseif k == "SetText" then fn = function(s, v) s.text = v end
  elseif k == "GetText" then fn = function(s) return s.text end
  elseif k == "GetChecked" then fn = function() return true end
  elseif k == "GetPoint" then fn = function() return "CENTER", nil, "CENTER", 0, 0 end
  elseif k:match("^Create") or k == "GetFontString" then fn = function() return mock() end
  elseif k:match("Width$") or k:match("Height$") then fn = function() return 200 end
  elseif k == "GetFrameLevel" then fn = function() return 1 end
  elseif k == "GetCenter" then fn = function() return 100, 100 end
  else fn = function() end end
  methods[k] = fn
  return fn
end
local mockMeta = { __index = function(t, k) return method(k) end }
function mock()
  return setmetatable({ shown = false, scripts = {} }, mockMeta)
end
CreateFrame = function() return mock() end
UIParent, Minimap, GameTooltip, ItemRefTooltip = mock(), mock(), mock(), mock()
UISpecialFrames = {}; tinsert = table.insert
GameTooltip_Hide = function() end
SlashCmdList = {}
local printed = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) table.insert(printed, m); print("     chat: " .. m) end }
C_Timer = nil
GetTime = function() return 1000 end

-- ---------- game state ----------
local S = { faction = os.getenv("FAC") or "Horde", level = 30, profs = {}, bags = {}, quests = {}, hour = 9, pole = true, lure = false }
UnitFactionGroup = function() return S.faction end
UnitLevel = function() return S.level end
local LINES = { cooking = { "Cooking", 185 }, fishing = { "Fishing", 356 }, mining = { "Mining", 186 }, herbalism = { "Herbalism", 182 },
  skinning = { "Skinning", 393 }, firstaid = { "First Aid", 129 }, alchemy = { "Alchemy", 171 }, blacksmithing = { "Blacksmithing", 164 },
  enchanting = { "Enchanting", 333 }, engineering = { "Engineering", 202 }, leatherworking = { "Leatherworking", 165 }, tailoring = { "Tailoring", 197 } }
local profList = {}
GetProfessions = function()
  profList = {}
  for k in pairs(S.profs) do table.insert(profList, k) end
  table.sort(profList)
  return 1, 2, 3, 4, 5, 6   -- the real API returns at most 5; extra indices are fine for the test
end
GetProfessionInfo = function(i)
  local k = profList[i]
  if not k then return nil end
  local p = S.profs[k]
  return LINES[k][1], 0, p[1], p[2], 0, 0, LINES[k][2]
end
C_Container = {
  GetContainerNumSlots = function(bag) return bag == 0 and 30 or 0 end,
  GetContainerItemInfo = function(bag, slot)
    local i = 0
    for id, n in pairs(S.bags) do
      i = i + 1
      if i == slot then
        if type(id) == "string" then return { itemID = 900000 + i, stackCount = n, hyperlink = "|Hitem:9|h[" .. id .. "]|h" } end
        return { itemID = id, stackCount = n, hyperlink = "|Hitem:" .. id .. "|h[x]|h" }
      end
    end
  end,
}
C_QuestLog = { IsQuestFlaggedCompleted = function(id) return S.quests[id] end }
GetGameTime = function() return S.hour, 30 end
GetInventoryItemID = function() return S.pole and 6256 or nil end
C_Item = { GetItemInfoInstant = function() return 6256, "", "", "", 0, 2, 20 end, GetItemCount = function() return 0 end }
GetWeaponEnchantInfo = function() return S.lure end
GetMerchantNumItems = function() return #S.merchant end
GetMerchantItemInfo = function(i) return S.merchant[i].name end
GetMerchantItemID = function(i) return S.merchant[i].id end

-- ---------- load addon ----------
-- Campfire lives in Best In Slot's Campfire folder, in root.Campfire
local root = {}
for line in io.lines(dir .. "/ForeverBestInSlot.toc") do
  if not line:match("^#") and (line:match("^Campfire\\.*%.lua$") or line == "Style.lua") then
    local path = dir .. "/" .. line:gsub("\\", "/")
    local chunk = assert(loadfile(path))
    chunk("ForeverBestInSlot", root)
  end
end
local ns = root.Campfire
check(#ns.guideOrder == 13, "13 guides registered")
ns.eventFrame.scripts.OnEvent(ns.eventFrame, "ADDON_LOADED", "ForeverBestInSlot")
check(ns.db and ns.char, "saved variables initialised")
do
  local built = 0
  for _, k in ipairs(ns.guideOrder) do if ns.IsGuideBuilt(k) then built = built + 1 end end
  check(built == 0, "no guide data built at login (" .. built .. ")")
  check(rawget(ns, "Camp") == nil and rawget(ns, "Pins") == nil, "camp and map pin data wait until used")
  ns.Refresh()
  built = 0
  for _, k in ipairs(ns.guideOrder) do if ns.IsGuideBuilt(k) then built = built + 1 end end
  check(built == 0, "a refresh with no professions builds nothing")
  ns.ShowMain(); ns.UpdateTracker()
  built = 0
  for _, k in ipairs(ns.guideOrder) do if ns.IsGuideBuilt(k) then built = built + 1 end end
  check(built == 0, "welcome screen and tracker build no guides (" .. built .. ")")
  local g = ns.guides.alchemy
  check(g.name == "Alchemy" and not ns.IsGuideBuilt("alchemy"), "a guide's name and icon don't build it")
  check(#g.steps > 5 and ns.IsGuideBuilt("alchemy") and g.steps[1].guide == g, "reading steps builds the guide")
  local other = (ns.Faction() == "Horde") and "Alliance" or "Horde"
  local leak = false
  for _, st in ipairs(g.steps) do for _, o in ipairs(st.options or {}) do if o.f == other then leak = true end end end
  check(not leak, "a guide built after login is filtered for your faction")
end

local function refresh() ns.Refresh() end
local function cur(k) local s = ns.CurrentStep(ns.guides[k]); return s and s.id end

-- Scenario 1: nothing learned
refresh()
check(cur("cooking") == "learn" and cur("fishing") == "learn", "fresh char: learn steps first")
check(#ns.VisibleGuides() == 0, "fresh char: no tabs")
check(ns.TrackedGuideKey() == nil, "fresh char: tracker has nothing to follow")
ns.ShowMain(); ns.UpdateTracker()
check(true, "fresh char: welcome screen and tracker build without errors")
S.profs.fishing = { 1, 75 }; refresh()
local v = table.concat(ns.VisibleGuides(), ",")
check(v == "fishing", "only Fishing learned: just the Fishing tab (" .. v .. ")")
S.profs.cooking = { 1, 75 }; S.profs.mining = { 1, 75 }; refresh()
v = table.concat(ns.VisibleGuides(), ",")
check(v == "both,mining", "Fishing + Cooking learned: Fish + Cook replaces both tabs (" .. v .. ")")
ns.char.lastActive = "cooking"
check(ns.TrackedGuideKey() == "both", "tracker follows Fish + Cook when both are known")
ns.char.lastActive = nil
S.profs.fishing = nil; S.profs.cooking = nil; S.profs.mining = nil; refresh()

-- Scenario 2: cooking 30/75, with smallfish
S.profs.cooking = { 30, 75 }; S.bags = { [6291] = 20 }
refresh()
check(cur("cooking") == "c1", "cooking 30 -> step c1")
local step = ns.CurrentStep(ns.guides.cooking)
local opt = ns.ChosenOption(step)
check(opt.recipe == "Brilliant Smallfish", "auto-picks option with mats in bags")
check(ns.CraftsLeft(step, opt) == math.ceil(55 * 20 / 49), "crafts left scales with skill")
print("     now: " .. ns.NowText(ns.guides.cooking))

-- Scenario 3: capped at 75 -> train step + cap alert
S.profs.cooking = { 75, 75 }
refresh()
check(cur("cooking") == "jm", "capped at 75 -> train Journeyman")
local hasCap = false
for _, a in ipairs(ns.Alerts(ns.guides.cooking)) do if a.text:match("capped") then hasCap = true end end
check(hasCap, "cap alert shown")

-- Scenario 4: step completion announcement
S.profs.cooking = { 99, 150 }; ns.char.trackerGuide = "cooking"
refresh()
printed = {}
S.profs.cooking = { 100, 150 }
refresh()
check(cur("cooking") == "c3", "cooking 100 -> c3")
check(#printed == 1 and printed[1]:match("Done"), "announced step completion")

-- Scenario 5: expert book in bags at 130/150
S.profs.cooking = { 130, 150 }; S.bags = { [16072] = 1 }
refresh()
local bookAlert = false
for _, a in ipairs(ns.Alerts(ns.guides.cooking)) do if a.text:match("Expert Cookbook") then bookAlert = true end end
check(bookAlert, "reminds to read Expert Cookbook")

-- Scenario 6: artisan quest blocked by level
S.profs.cooking = { 225, 225 }; S.level = 30; S.bags = { [12207] = 12 }
refresh()
check(cur("cooking") == "artisan", "225/225 -> artisan quest step")
check(#ns.StepBlockers(ns.CurrentStep(ns.guides.cooking)) == 1, "level 30 blocks artisan quest")
S.quests[6610] = true; S.level = 40
refresh()
check(cur("cooking") == "c6", "quest done -> c6")

-- Scenario 7: fishing lure + nightfin warnings
S.profs.fishing = { 260, 300 }; S.hour = 14; S.lure = false
refresh()
local lure, night = false, false
for _, a in ipairs(ns.Alerts(ns.guides.fishing)) do if a.text:match("lure") then lure = true end end
check(lure, "no-lure warning while fishing")
S.profs.cooking = { 290, 300 }; refresh()
for _, a in ipairs(ns.Alerts(ns.guides.cooking)) do if a.text:match("Nightfin") then night = true end end
check(night, "Nightfin bite-time warning at 14:00")

-- Scenario 8: combined guide soft step + secondary
S.profs.fishing = { 140, 150 }; S.profs.cooking = { 60, 150 }; S.bags = {}
refresh()
check(cur("both") == "fexp", "combined: no Longjaw left -> soft step done, next is Booty Bay")

-- Scenario 9: shopping list from 1
S.profs.cooking = { 1, 75 }; S.bags = { [2692] = 10 }
refresh()
local list = ns.ShoppingList(ns.guides.cooking)
local spices
for _, it in ipairs(list) do if it.id == 2692 then spices = it end end
check(spices and spices.need == 28 + 55 and spices.have == 10, "shopping list: Hot Spices 83 needed, 10 had")

-- Scenario 10: vendor alert
S.merchant = { { name = "Recipe: Roast Raptor", id = 12232 }, { name = "Hot Spices", id = 2692 } }
S.profs.cooking = { 140, 150 }; S.bags = {}; refresh()
printed = {}
ns.OnMerchant()
check(#printed == 2, "vendor alert for recipe and Hot Spices")

-- Scenario 12: mining
S.profs.mining = { 30, 75 }; S.bags = {}; refresh()
check(cur("mining") == "m1", "mining 30 -> Mine Copper")
local ms = ns.CurrentStep(ns.guides.mining)
check(ns.ChosenOption(ms).name == "Mine it yourself", "no ore in bags -> mining route option")
local toolAlert = false
for _, a in ipairs(ns.Alerts(ns.guides.mining)) do if a.text:match("Mining Pick") then toolAlert = true end end
check(toolAlert, "warns when Mining Pick is missing")
S.bags = { [2770] = 120, [2901] = 1 }; refresh()
check(ns.ChosenOption(ns.CurrentStep(ns.guides.mining)).verb == "Smelt", "lots of Copper Ore -> smelting option")
print("     now: " .. ns.NowText(ns.guides.mining))
-- train step waits until you have the skill for it
S.profs.mining = { 118, 150 }; S.bags = { [2901] = 1 }; refresh()
check(cur("mining") == "m2", "mining 118/150: keep mining, Expert training not yet")
S.profs.mining = { 126, 150 }; refresh()
check(cur("mining") == "exp", "mining 126/150 -> train Expert")
S.profs.mining = nil

-- Scenario 13: skinning numbers + herbalism
check(ns.SkinningNeeded(16) == 60 and ns.SkinningNeeded(30) == 150 and ns.SkinningNeeded(5) == 1, "skinning formula")
S.profs.herbalism = { 205, 225 }; refresh()
check(cur("herbalism") == "art", "herbalism 205/225 -> train Artisan")
S.profs.herbalism = nil; refresh()

-- Scenario 14: crafting guides
S.profs = { firstaid = { 30, 75 } }; S.bags = { ["Linen Cloth"] = 20 }; refresh()
check(cur("firstaid") == "a1", "first aid 30 -> Linen Bandages")
check(ns.Count("Linen Cloth") == 20, "counts items listed by name")
check(ns.ChosenOption(ns.CurrentStep(ns.guides.firstaid)).recipe == "Linen Bandage", "first aid picks bandages when you have cloth")
S.bags = { ["Spider Ichor"] = 54, ["Mild Spices"] = 54, ["Bottle of Dalaran Noir"] = 54 }
S.profs.firstaid = { 95, 150 }; refresh()
check(ns.ChosenOption(ns.CurrentStep(ns.guides.firstaid)).recipe == "Simple Poultice", "first aid switches to Simple Poultice when you have its materials")
S.profs.firstaid = { 225, 225 }; S.level = 40; refresh()
check(cur("firstaid") == "triage", "first aid 225/225 -> Triage quest")
S.quests[FAC_Q or 6622] = true; S.quests[6624] = true; refresh()
check(cur("firstaid") == "a9", "Triage done (faction quest ID) -> next step")
S.profs = { tailoring = { 145, 150 }, enchanting = { 1, 75 } }; S.bags = {}; refresh()
v = table.concat(ns.VisibleGuides(), ",")
check(v == "enchanting,tailoring", "crafting tabs follow learned professions (" .. v .. ")")
check(cur("tailoring") == "exp", "tailoring 145/150 -> train Expert")
print("     now: " .. ns.NowText(ns.guides.tailoring))
S.profs.tailoring = { 152, 225 }; refresh()
print("     now: " .. ns.NowText(ns.guides.tailoring))
for _, k in ipairs({ "alchemy", "blacksmithing", "enchanting", "engineering", "leatherworking", "tailoring", "firstaid" }) do
  local okAll = true
  for _, st in ipairs(ns.guides[k].steps) do
    local ok, err = pcall(ns.StepBody, st)
    if not ok then okAll = false; print("     " .. k .. "/" .. st.id .. ": " .. tostring(err)) end
  end
  check(okAll, k .. ": every step renders")
end
-- Auction house plan: tailoring at 87, nothing in the bags
S.profs = { tailoring = { 87, 150 } }; S.bags = {}; refresh()
do
  local plan = ns.SessionPlan(ns.guides.tailoring, {})
  local names = {}
  for _, c in ipairs(plan.crafts) do names[#names + 1] = c.recipe .. "x" .. c.count end
  print("     plan crafts: " .. table.concat(names, ", "))
  check(plan.crafts[1].recipe == "Woolen Cape" and plan.crafts[1].from == 87, "plan starts at your skill with the current craft")
  check(plan.endTrain and plan.endTrain.id == "exp" and plan.untilSkill == 140, "plan stops at the next rank-up (Expert), crafting to 140")
  local ah, vendor = {}, {}
  for _, e in ipairs(plan.ah) do ah[e.name] = e.buy end
  for _, e in ipairs(plan.vendor) do vendor[e.name] = e.buy end
  check((ah["Silk Cloth"] or 0) >= 216, "silk cloth for the bolts is on the AH list (" .. tostring(ah["Silk Cloth"]) .. ")")
  check(vendor["Fine Thread"] and vendor["Fine Thread"] > 0 and not ah["Fine Thread"], "thread goes on the vendor list")
  check(ah["Bolt of Silk Cloth"] == nil, "bolts are made, not bought, by default")
  local learn = {}
  for _, v in ipairs(plan.visits) do for _, r in ipairs(v.recipes) do learn[#learn + 1] = v.at .. ":" .. r end end
  print("     plan training: " .. table.concat(learn, ", "))
  check(#plan.visits > 0, "plan lists what to learn and when")
  -- ready-made parts: bolts go on the AH list instead of their cloth
  local bp = ns.SessionPlan(ns.guides.tailoring, { buyParts = true })
  local ah2 = {}
  for _, e in ipairs(bp.ah) do ah2[e.name] = e.buy end
  check((ah2["Bolt of Silk Cloth"] or 0) == 0 or #bp.parts == 0, "buying parts: no 'make more' lines")
  -- all the way: goes past the rank-up
  local all = ns.SessionPlan(ns.guides.tailoring, { toEnd = true })
  check(all.endTrain == nil and all.untilSkill == 300 and #all.crafts > #plan.crafts, "all the way plans to 300")
  -- at the auction house: the shopping list beside it, click to search
  ns.char.activeGuide = "tailoring"
  local searched
  AuctionHouseFrame = { SearchBar = { SetSearchText = function(_, t) searched = t end, StartSearch = function() end } }
  ns.ahListEvents.scripts.OnEvent(ns.ahListEvents, "AUCTION_HOUSE_SHOW")
  local p = ns.ahPanel
  check(p and p.shown, "AH list opens with the auction house")
  local first = p and p.rows[1]
  check(first and first.shown and first.name and tostring(first.text.text):find("x%d+"), "AH list rows show what to buy (" .. tostring(first and first.text.text) .. ")")
  first.scripts.OnClick(first)
  check(searched == first.name, "clicking a row searches the auction house for it")
  ns.ahListEvents.scripts.OnEvent(ns.ahListEvents, "AUCTION_HOUSE_CLOSED")
  check(not p.shown, "AH list closes with the auction house")
  ns.db.ahList = false
  ns.ahListEvents.scripts.OnEvent(ns.ahListEvents, "AUCTION_HOUSE_SHOW")
  check(not p.shown, "AH list stays off when turned off")
  ns.db.ahList = true
  AuctionHouseFrame = nil
  local lines = table.concat(ns.PlanLines(ns.guides.tailoring), "\n")
  check(lines:find("TRAIN", 1, true) and lines:find("BUY", 1, true) and lines:find("CRAFT", 1, true), "plan panel text has train, buy and craft")
end
ns.db.showAll = true; ns.ShowMain("tailoring"); ns.db.showAll = false
check(true, "13 tabs in two rows build without errors")
S.profs = { cooking = { 290, 300 }, fishing = { 260, 300 } }; S.level = 60; S.quests = {}; refresh()

-- Scenario 15: map pins
local stepIds = {}
for gk, g in pairs(ns.guides) do for _, st in ipairs(g.steps) do stepIds[gk .. "/" .. st.id] = true end end
local badKeys = {}
for gk, list in pairs(ns.Pins) do for sid, pins in pairs(list) do
  if not stepIds[gk .. "/" .. sid] then table.insert(badKeys, gk .. "/" .. sid) end
  for _, p in ipairs(pins) do
    if not (p.zone and p.x and p.y and p.label and p.x > 0 and p.x < 100 and p.y > 0 and p.y < 100) then table.insert(badKeys, gk .. "/" .. sid .. " bad pin") end
  end
end end
check(#badKeys == 0, "every pin belongs to a real step and has valid coordinates " .. table.concat(badKeys, " "))
-- fake map API
local ZONES = { "Elwynn Forest", "Stormwind City", "Mulgore", "Thunder Bluff", "Dustwallow Marsh", "Feralas", "Desolace", "Swamp of Sorrows", "Stranglethorn Vale" }
C_Map = {
  GetBestMapForUnit = function() return 1001 end,
  GetMapInfo = function(id) if id == 1 then return { parentMapID = 0 } end return { parentMapID = 1 } end,
  GetMapChildrenInfo = function() local t = {} for i, z in ipairs(ZONES) do t[i] = { name = z, mapID = 1000 + i } end return t end,
}
local shownMap
WorldMapFrame = mock()
WorldMapFrame.ScrollContainer = mock(); WorldMapFrame.ScrollContainer.Child = mock()
WorldMapFrame.GetMapID = function() return shownMap end
WorldMapFrame.SetMapID = function(_, id) shownMap = id end
OpenWorldMap = function(id) WorldMapFrame.shown = true; shownMap = id end
hooksecurefunc = function() end
ns.InitMapPins()
S.profs = { fishing = { 260, 300 } }; S.level = 60; refresh()
local fart
for _, st in ipairs(ns.guides.fishing.steps) do if st.id == "artisan" then fart = st end end
check(#ns.StepPins(fart) == 5, "Artisan fishing step has Nat Pagle + 4 fish spots")
ns.ShowStepOnMap(fart)
check(shownMap == 1005, "Show on map opens Dustwallow Marsh (Nat Pagle) first")
WorldMapFrame.shown, shownMap = false, nil
local wasGamepad = root.GamepadUI
root.GamepadUI = function() return true end
ns.ShowStepOnMap(fart)
check(shownMap == nil and ns.mapStep == fart, "gamepad interface: the map is left for the player to open, pins ready")
root.GamepadUI = wasGamepad
local f4
for _, st in ipairs(ns.guides.fishing.steps) do if st.id == "f4" then f4 = st end end
local fac = S.faction
check(#ns.StepPins(f4) == 2, "faction-only pins are filtered (" .. fac .. ")")
ns.SetWaypoint(ns.StepPins(f4)[1])
check(true, "waypoint without TomTom or Blizzard waypoints just prints coordinates")
WorldMapFrame = nil

-- Scenario 16: skill tree bands and layout for every guide
local b = ns.Bands(ns.guides.cooking)
local ranks = {}
for _, band in ipairs(b) do table.insert(ranks, band.rank) end
check(table.concat(ranks, ",") == "1,2,3,4", "cooking splits into Apprentice/Journeyman/Expert/Artisan (" .. table.concat(ranks, ",") .. ")")
check(b[2].steps[1].id == "jm", "Journeyman band opens with the Train Journeyman gate")
local mono = true
for _, k in ipairs(ns.guideOrder) do
  local last = 0
  for _, band in ipairs(ns.Bands(ns.guides[k])) do if band.rank < last then mono = false end; last = band.rank end
end
check(mono, "bands never go backwards in any guide (combined guide included)")
local layoutOK = true
for _, skill in ipairs({ {1,75}, {120,150}, {300,300} }) do
  S.profs = {}; for k in pairs(LINES) do S.profs[k] = skill end
  S.level = 60; refresh()
  for _, k in ipairs(ns.guideOrder) do
    ns.treeOpen = {}
    local ok, h = pcall(ns.LayoutTree, ns.guides[k], 560)
    if not ok or type(h) ~= "number" or h < 40 then layoutOK = false; print("     tree " .. k .. ": " .. tostring(h)) end
  end
end
check(layoutOK, "tree lays out for all 13 guides at skill 1, 120 and 300")
S.profs = { cooking = { 60, 150 } }; S.bags = { [6289] = 30 }; refresh()
ns.treeOpen = {}
local cur = ns.CurrentStep(ns.guides.cooking)
check(cur.id == "c2" and #ns.Options(cur) == 2, "current cooking step is a fork with 2 recipes")

-- Scenario 17: Catch Log
ns.char.catch = nil
S.profs = { fishing = { 50, 75 } }; refresh()
GetNumLootItems = function() return 1 end
GetLootSlotInfo = function() return 0, "Raw Brilliant Smallfish", 1, nil, 1 end
for i = 1, 10 do ns.OnFishingLoot() end
ns.OnSkillUp("fishing", 50, 51)
for i = 1, 3 do ns.OnFishingLoot() end
ns.OnFishEscaped()
local c = ns.CatchData()
check(c.total == 13 and c.items == 13, "Catch Log counts catches and items")
check(ns.CatchPerPoint() == 10, "Catch Log: fish per skill point")
check(c.streak == 0 and c.bestStreak == 13, "escaped fish resets the streak, best streak kept")
check(c.got.first and c.byRank.Apprentice == 13, "first-fish milestone and per-rank count")
GetLootSlotInfo = function() return 0, "Feralas Ahi", 1, nil, 1 end
ns.OnFishingLoot()
check(c.nat["Feralas Ahi"], "Catch Log remembers Nat Pagle's quest fish")
check(#ns.CatchLines() >= 3, "Catch Log card has lines")

-- Scenario 18: recipe collection, camp view, tooltips
check(#ns.Collections.cooking.recipes >= 120, "cooking collection has " .. #ns.Collections.cooking.recipes .. " recipes")
local names, dup = {}, nil
for _, r in ipairs(ns.Collections.cooking.recipes) do if names[r.name] then dup = r.name end; names[r.name] = true end
check(dup == nil, "no duplicate recipe names " .. tostring(dup))
S.profs = { cooking = { 230, 300 }, fishing = { 150, 225 }, tailoring = { 145, 225 } }; refresh()
ns.char.known = nil
check(ns.KnowsRecipe("cooking", "Roasted Boar Meat") == nil, "unknown until the Cooking window is opened")
C_TradeSkillUI = {
  GetBaseProfessionInfo = function() return { professionID = 185, professionName = "Cooking" } end,
  GetAllRecipeIDs = function() return { 1, 2, 3 } end,
  GetRecipeInfo = function(id) return ({ { name = "Roasted Boar Meat", learned = true }, { name = "Spotted Yellowtail", learned = false }, { name = "Basic Campfire Kit", learned = true } })[id] end,
}
ns.ScanKnownRecipes()
check(ns.KnowsRecipe("cooking", "Roasted Boar Meat") == true and ns.KnowsRecipe("cooking", "Spotted Yellowtail") == false, "scan reads known and missing recipes")
local have, total = ns.CollectionCounts(ns.Collections.cooking)
check(have == 2, "collection count after scan (" .. have .. "/" .. total .. ")")
local tl = ns.CollectionTooltipLine("Recipe: Spotted Yellowtail")
check(tl and tl:find("Not in your collection"), "recipe tooltip says it's missing")
local bl = ns.CollectionTooltipLine("Blueprint: Spinning Wheel")
check(bl and bl:find("Camp tier 2"), "blueprint tooltip names the camp tier")
check(ns.CampItemForBlueprint("Blueprint: Journeyman Campfire").item.tier == 2, "campfire blueprint maps to the Journeyman Campfire Kit")
local okR = true
for _, flt in ipairs({ "all", "missing", "now" }) do
  ns.recipeFilter = flt
  local ok, h = pcall(ns.LayoutRecipes, mock(), 560, ns.Collections.cooking)
  if not ok or h < 100 then okR = false; print("     recipes " .. flt .. ": " .. tostring(h)) end
end
ns.recipeFilter = "all"
check(okR, "Recipes view lays out with every filter")
local okC, hC = pcall(ns.LayoutCamp, mock(), 560)
check(okC and hC > 200, "Camp view lays out (" .. tostring(hC) .. ")")
local campProfs = 0
for k in pairs(ns.Camp.items) do campProfs = campProfs + 1 end
check(campProfs == 12, "camp items for all 12 professions")
ns.ShowMain("camp"); ns.ShowMain("both"); ns.views.both = "recipes"; ns.UpdateMain(); ns.views.both = "route"
check(true, "Camp tab and Recipes view open without errors")
do
  -- controller / key binding actions
  ns.ShowMain("alchemy")
  ns.selectedStep = nil
  local g = ns.guides.alchemy
  local start = ns.CurrentStep(g)
  ForeverCampfire_Binding("nextstep")
  local moved = ns.selectedStep
  check(moved and moved ~= start, "Next step binding selects another step")
  ForeverCampfire_Binding("prevstep")
  check(ns.selectedStep == start, "Previous step binding goes back")
  ForeverCampfire_Binding("now")
  check(ns.selectedStep == nil, "Back to now binding clears the selection")
  -- find a step with two options and switch between them
  local fork
  for _, st in ipairs(g.steps) do if #ns.Options(st) > 1 then fork = st break end end
  ns.selectedStep = fork
  local _, before = ns.ChosenOption(fork)
  ForeverCampfire_Binding("option")
  local _, after = ns.ChosenOption(fork)
  check(fork and before ~= after, "Switch option binding changes the recipe choice")
  ns.ClearChoice(fork)
  local ok = pcall(function()
    for _, a in ipairs({ "nexttab", "prevtab", "view", "shop", "shop", "tracker", "tracker", "trackernext", "toggle", "toggle", "nope" }) do
      ForeverCampfire_Binding(a)
    end
  end)
  check(ok, "every key binding runs without errors")
  check(BINDING_HEADER_FORECAMP == "Forever Best In Slot: Professions" and BINDING_NAME_FORECAMP_NEXTSTEP, "key bindings have names in the Keybindings menu")
end
do
  local missing = {}
  for _, key in ipairs({ "firstaid", "alchemy", "blacksmithing", "enchanting", "engineering", "leatherworking", "tailoring", "cooking" }) do
    for _, step in ipairs(ns.guides[key].steps) do
      for _, opt in ipairs(step.options or {}) do
        if opt.product and not opt.recipeFrom and not ns.LearnLine(step.skill, opt.recipe) then
          table.insert(missing, key .. ": " .. opt.recipe)
        end
      end
    end
  end
  check(#missing == 0, "every route recipe says where it's learned" .. (#missing > 0 and (" (missing: " .. table.concat(missing, "; ") .. ")") or ""))
  local line = ns.LearnLine("alchemy", "Elixir of Greater Intellect")
  check(line and line:find("Alchemy trainer.- at 235"), "trainer recipes name the trainer and skill")
  line = ns.LearnLine("enchanting", "Enchant Cloak - Minor Protection")
  check(line and line:find("Formula: Imbue Cloak %- Protection") and line:find("Trainers don't teach it"), "recipe items say trainers don't teach them")
end
do
  local bw, bh = ns.MainSizeLimits(5000, 5000)
  local sw, sh = ns.MainSizeLimits(10, 10)
  check(bw <= 1500 and bh <= 1200 and sw == 820 and sh == 520, "window size is kept between 820x520 and the screen size")
end
do
  local area = mock()
  ns.LayoutCamp(area, 560); ns.LayoutRecipes(area, 560, ns.Collections.cooking)
  local up = 0
  for _, cv in ipairs(ns.listCanvases) do if cv.root:IsShown() then up = up + 1 end end
  check(up == 1, "Recipes after Camp hides the Camp tiles (" .. up .. " views shown)")
  ns.LayoutCamp(area, 560); up = 0
  for _, cv in ipairs(ns.listCanvases) do if cv.root:IsShown() then up = up + 1 end end
  check(up == 1, "Camp after Recipes hides the recipe rows")
  ns.recipeFilter = "all"
  local h = ns.LayoutRecipes(area, 560, ns.Collections.cooking, 0, 400)
  local rowsUp = 0
  for _, cv in ipairs(ns.listCanvases) do if cv.root:IsShown() then for _, r in ipairs(cv.rows) do if r:IsShown() then rowsUp = rowsUp + 1 end end end end
  check(h > 100 * 44 and rowsUp > 0 and rowsUp <= 25, "recipe list only draws rows near the screen (" .. rowsUp .. " of 130)")
  ns.LayoutRecipes(area, 560, ns.Collections.cooking, 3000, 400)
  local far = 0
  for _, cv in ipairs(ns.listCanvases) do if cv.root:IsShown() then for _, r in ipairs(cv.rows) do if r:IsShown() then far = far + 1; end end end end
  check(far > 0 and far <= 25, "scrolling down draws the rows there instead")
  -- the filter buttons work after visiting Camp
  ns.LayoutCamp(area, 560); ns.LayoutRecipes(area, 560, ns.Collections.cooking, 0, 400)
  local function shownButtons()
    for _, cv in ipairs(ns.listCanvases) do if cv.root:IsShown() then return cv.buttons, cv end end
  end
  local btns = shownButtons()
  local old = ns.UpdateMain
  ns.UpdateMain = function() ns.LayoutRecipes(area, 560, ns.Collections.cooking, 0, 400) end
  btns[2].scripts.OnClick(btns[2])
  local f1 = ns.recipeFilter
  local _, cvNow = shownButtons()
  btns[3].scripts.OnClick(btns[3])
  local f2 = ns.recipeFilter
  btns[1].scripts.OnClick(btns[1])
  ns.UpdateMain = old
  check(f1 == "missing" and f2 == "now" and ns.recipeFilter == "all", "All / Missing / Can learn now buttons switch the filter")
end
C_TradeSkillUI = nil

do -- profession mini guide beside the profession window
  local savedProfs = S.profs
  S.profs = { cooking = { 120, 150 }, enchanting = { 40, 75 } }
  ns.Refresh()
  local ev = ns.professionPanelEvents
  local fire = ev.scripts.OnEvent
  ns.db.professionPanel = true
  TradeSkillFrame = mock(); TradeSkillFrame:Show()
  GetTradeSkillLine = function() return "Cooking" end
  fire(ev, "TRADE_SKILL_SHOW")
  local p = ns.ProfessionPanelFrame()
  check(ns.ProfessionPanelShown() and p.guideKey == "cooking", "opening Cooking shows the mini guide for Cooking")
  check(p.step.text and p.step.text:find(ns.CurrentStep(ns.guides.cooking).title, 1, true), "mini guide shows the current step")
  check(p.now.text and p.now.text ~= "", "mini guide says what to craft now")
  check(p.mats.text and p.mats.text:find("/"), "mini guide lists materials as have/need")
  fire(ev, "TRADE_SKILL_CLOSE"); TradeSkillFrame:Hide()
  check(not ns.ProfessionPanelShown(), "closing the profession window hides the mini guide")
  -- inspecting another player's Cooking: no mini guide, and their recipes aren't saved as yours
  local before = ns.char.known and ns.char.known.cooking
  C_TradeSkillUI = { IsTradeSkillLinked = function() return true, "Someone" end,
    GetAllRecipeIDs = function() return { 1, 2, 3 } end,
    GetRecipeInfo = function(id) return { learned = true, name = "Their Recipe " .. id } end }
  TradeSkillFrame:Show(); fire(ev, "TRADE_SKILL_SHOW")
  check(not ns.ProfessionPanelShown(), "no mini guide when inspecting another player's profession")
  ns.ScanKnownRecipes()
  local after = ns.char.known and ns.char.known.cooking
  check(after == before, "another player's recipes aren't saved as yours")
  -- switching from their window to yours shows it again
  C_TradeSkillUI = { IsTradeSkillLinked = function() return false end }
  fire(ev, "TRADE_SKILL_DATA_SOURCE_CHANGED")
  check(ns.ProfessionPanelShown(), "back to your own profession shows the mini guide again")
  C_TradeSkillUI = { IsTradeSkillGuild = function() return true end }
  fire(ev, "TRADE_SKILL_DATA_SOURCE_CHANGED")
  check(not ns.ProfessionPanelShown(), "no mini guide for a guild member's profession list")
  C_TradeSkillUI = nil
  fire(ev, "TRADE_SKILL_CLOSE"); TradeSkillFrame:Hide()
  GetTradeSkillLine = nil
  CraftFrame = mock(); CraftFrame:Show()
  GetCraftDisplaySkillLine = function() return "Enchanting" end
  fire(ev, "CRAFT_SHOW")
  check(ns.ProfessionPanelShown() and p.guideKey == "enchanting", "Enchanting's craft window shows the Enchanting guide")
  -- capped at 150: the trainer gets its own box, the cap warning isn't repeated
  local oldEnch = S.profs.enchanting
  S.profs.enchanting = { 150, 150 }; refresh()
  ns.UpdateProfessionPanel()
  check(p.where.active == true and (p.where.text.text or ""):find("Hgarth", 1, true) or (p.where.text.text or ""):find("Kitta", 1, true),
    "Train Expert Enchanting: the trainer is in the Where to train box")
  check(not ((p.alert.text or ""):find("is capped at", 1, true)), "the cap warning isn't repeated under the trainer box")
  check((p.path.text or ""):find("formulas", 1, true), "the other trainer notes are listed as While you're there")
  S.profs.enchanting = { 151, 225 }; refresh()
  ns.UpdateProfessionPanel()
  check(p.where.active ~= true, "no trainer box on a crafting step")
  S.profs.enchanting = oldEnch; refresh()
  fire(ev, "CRAFT_CLOSE")
  SlashCmdList.FOREVERCAMPFIRE("panel")
  check(ns.db.professionPanel == false, "/fc panel turns the mini guide off")
  fire(ev, "CRAFT_SHOW")
  check(not ns.ProfessionPanelShown(), "mini guide stays hidden when turned off")
  SlashCmdList.FOREVERCAMPFIRE("panel")
  check(ns.db.professionPanel == true and ns.ProfessionPanelShown(), "/fc panel turns it back on beside the open window")
  fire(ev, "CRAFT_CLOSE"); CraftFrame:Hide()
  GetCraftDisplaySkillLine = function() return "Beast Training" end
  CraftFrame:Show(); fire(ev, "CRAFT_SHOW")
  check(not ns.ProfessionPanelShown(), "no mini guide for windows without a guide (Beast Training)")
  CraftFrame:Hide(); fire(ev, "CRAFT_CLOSE")
  GetCraftDisplaySkillLine = nil; TradeSkillFrame = nil; CraftFrame = nil
  S.profs = savedProfs
  ns.Refresh()
end

do -- a recipe from a vendor: one warning pointing at the step's note, the recipe named once in it
  local savedProfs, savedKnown, savedFac = S.profs, ns.char.known, ns.faction
  S.profs = { alchemy = { 195, 225 } }
  ns.faction = "Horde"
  ns.char.known = { alchemy = {} }
  ns.Refresh()
  local g = ns.guides.alchemy
  local step = ns.CurrentStep(g)
  check(step and step.id == "b10", "Alchemy at 195: the Nature Protection Potion step")
  local alerts = ns.Alerts(g)
  local warns = 0
  for _, al in ipairs(alerts) do if al.text:find("haven't learned", 1, true) then warns = warns + 1 end end
  check(warns == 1 and alerts[1].text:find("Where to get it is below", 1, true), "one unlearned warning, pointing at the note")
  local body = ns.StepBody(step)
  local _, n = body:gsub("Nature Protection Potion", "")
  check(n == 0 and body:find("Camp Mojache", 1, true), "step text: vendors with their towns, recipe name not repeated (" .. n .. ")")
  S.profs, ns.char.known, ns.faction = savedProfs, savedKnown, savedFac
  ns.Refresh()
end

do -- a step's recipe you haven't learned: the guide says where to learn it
  local savedProfs, savedKnown, savedFac = S.profs, ns.char.known, ns.faction
  S.profs = { firstaid = { 245, 300 } }
  ns.faction = "Horde"
  ns.char.known = { firstaid = { ["Mageweave Bandage"] = true } }
  ns.Refresh()
  local g = ns.guides.firstaid
  local step = ns.CurrentStep(g)
  check(step and ns.ChosenOption(step).recipe == "Heavy Mageweave Bandage", "First Aid at 245: the Heavy Mageweave step")
  local a = ns.Alerts(g)[1]
  check(a and a.text:find("haven't learned this recipe", 1, true) and a.text:find("Hammerfall", 1, true),
    "unlearned recipe: first alert names the Horde doctor in Hammerfall")
  local body = ns.StepBody(step)
  check(not body:find("haven't learned", 1, true) and not body:find("Learn:", 1, true), "the step text doesn't repeat the alert")
  check(not body:find("crafts left", 1, true) and not body:find("crafts in all", 1, true), "the step text doesn't repeat the craft count")
  ns.faction = "Alliance"
  check(ns.Alerts(g)[1].text:find("Theramore", 1, true), "Alliance players are sent to Theramore")
  ns.MarkRecipeLearned("Heavy Mageweave Bandage")
  local a2 = ns.Alerts(g)[1]
  check(not (a2 and a2.text:find("haven't learned", 1, true)), "learning it clears the message")
  ns.char.known = { firstaid = {} }
  local s2
  for _, st in ipairs(g.steps) do local o = ns.ChosenOption(st); if o and o.recipe == "Silk Bandage" then s2 = st end end
  check((ns.UnlearnedText(s2) or ""):find("Shaina Fuller in Stormwind", 1, true), "trainer recipes name a First Aid trainer")
  ns.char.known = nil
  check(ns.UnlearnedText(step) == nil, "no message before the profession window has been opened")
  S.profs, ns.char.known, ns.faction = savedProfs, savedKnown, savedFac
  ns.Refresh()
end
do -- a step with a path ("A to 85, then B to 100, then C"): shown as a checklist
  local savedProfs = S.profs
  S.profs = { enchanting = { 90, 150 } }
  ns.Refresh()
  local g = ns.guides.enchanting
  local step = ns.CurrentStep(g)
  local idx
  for i, o in ipairs(step.options) do if o.path then idx = i end end
  check(idx ~= nil, "Enchanting 70-109 has a Strange Dust path option")
  ns.SetChoice(step, idx)
  local opt = ns.ChosenOption(step)
  local i, leg, left = ns.PathLeg(step, opt)
  check(i == 2 and leg.recipe == "Enchant Bracer - Minor Stamina" and left >= 1, "at 90 you're on part 2: Bracer - Minor Stamina")
  check(ns.NowText(g):find("Step 2 of 3", 1, true) and ns.NowText(g):find("until 100", 1, true), "Now says which part and until when")
  local lines = ns.PathLines(step, opt)
  check(#lines == 3 and lines[1]:find("(done)", 1, true) and lines[2]:find(">", 1, true), "path checklist: part 1 done, part 2 marked")
  ns.db.professionPanel = true
  TradeSkillFrame = mock(); TradeSkillFrame:Show()
  GetTradeSkillLine = function() return "Enchanting" end
  ns.professionPanelEvents.scripts.OnEvent(ns.professionPanelEvents, "TRADE_SKILL_SHOW")
  local pp = ns.ProfessionPanelFrame()
  check(pp.path.text and pp.path.text:find("Minor Protection", 1, true), "the mini guide lists the path")
  check(pp.step.text and pp.step.text:find("Strange Dust path", 1, true) and pp.option.text:find("Option", 1, true),
    "the mini guide names the chosen option, not 'A, or B'")
  check(pp.matsHead.text and pp.matsHead.text:find("this part", 1, true), "materials are for the part you're on")
  ns.professionPanelEvents.scripts.OnEvent(ns.professionPanelEvents, "TRADE_SKILL_CLOSE")
  TradeSkillFrame = nil; GetTradeSkillLine = nil
  ns.SetChoice(step, 1)
  S.profs = savedProfs
  ns.Refresh()
end
do -- craft times: per craft, this step, and the rest of the guide
  check(ns.FormatDuration(4.5) == "4.5s" and ns.FormatDuration(4) == "4s" and ns.FormatDuration(75) == "1m 15s"
    and ns.FormatDuration(3720) == "1h 2m", "durations read naturally")
  local per, how = ns.CraftSeconds("Linen Bandage")
  check(per == 3 and how == "guess", "no cast time known: a 3 second guess")
  local savedCS = C_Spell
  C_Spell = { GetSpellInfo = function(n) if n == "Linen Bandage" then return { castTime = 3000 } end end,
              GetSpellName = function(id) return id == 3275 and "Linen Bandage" or nil end }
  per, how = ns.CraftSeconds("Linen Bandage")
  check(how == "game" and per == 3.5, "the game's cast time plus a short pause")
  -- measure two real crafts
  local t, savedGT = 100, GetTime
  GetTime = function() return t end
  local fev = ns.craftTimeEvents.scripts.OnEvent
  fev(nil, "UNIT_SPELLCAST_START", "player", "x", 3275); t = 103
  fev(nil, "UNIT_SPELLCAST_SUCCEEDED", "player", "x", 3275); t = 103.4
  fev(nil, "UNIT_SPELLCAST_START", "player", "x", 3275); t = 106.4
  fev(nil, "UNIT_SPELLCAST_SUCCEEDED", "player", "x", 3275)
  per, how = ns.CraftSeconds("Linen Bandage")
  check(how == "measured" and per > 3.3 and per < 3.6, "your own crafting speed is measured and used")
  -- a cancelled cast, then a much later success: not counted
  fev(nil, "UNIT_SPELLCAST_START", "player", "x", 3275); t = 108
  fev(nil, "UNIT_SPELLCAST_INTERRUPTED", "player", "x", 3275); t = 140
  fev(nil, "UNIT_SPELLCAST_SUCCEEDED", "player", "x", 3275)
  per = ns.CraftSeconds("Linen Bandage")
  check(per > 3.3 and per < 3.6, "a cancelled craft isn't counted in your speed")
  -- an old bad average (from before this fix) falls back to the game's time
  ns.db.craftTimes["Linen Bandage"] = { avg = 25, n = 5 }
  per, how = ns.CraftSeconds("Linen Bandage")
  check(how == "game" and per == 3.5, "a measured time far above the cast time is ignored")
  ns.db.craftTimes = nil
  C_Spell, GetTime = savedCS, savedGT
  -- a whole step and the rest of the guide
  local savedProfs = S.profs
  S.profs = { firstaid = { 1, 75 } }
  ns.Refresh()
  local g = ns.guides.firstaid
  local st = ns.StepTime(ns.CurrentStep(g))
  check(st and st.crafts > 0 and st.seconds == st.crafts * st.perCraft, "step time = crafts x time per craft")
  local total = ns.GuideTime(g)
  check(total > st.seconds, "the rest of the guide adds up the later steps too")
  local txt = ns.TimeText(g, ns.CurrentStep(g))
  check(txt and txt:find("each", 1, true) and txt:find("Rest of the guide", 1, true), "time line for the panel")
  S.profs = savedProfs
  ns.Refresh()
end
do -- the craft dial: shows time left, counts down while you craft, stops when you stop
  local savedProfs, savedGT, savedCS = S.profs, GetTime, C_Spell
  local t = 1000
  GetTime = function() return t end
  C_Spell = { GetSpellName = function(id) return id == 7623 and "Linen Belt" or nil end,
              GetSpellInfo = function(n) if n == "Linen Belt" then return { castTime = 3000 } end end }
  S.profs = { tailoring = { 35, 75 } }
  ns.Refresh()
  ns.db.professionPanel = true
  TradeSkillFrame = mock(); TradeSkillFrame:Show()
  GetTradeSkillLine = function() return "Tailoring" end
  local ev = ns.professionPanelEvents
  ev.scripts.OnEvent(ev, "TRADE_SKILL_SHOW")
  local pp = ns.ProfessionPanelFrame()
  local d = pp.dial
  check(d.active == true and d.recipe == "Linen Belt", "crafting step: the dial shows instead of the time sentence")
  check(pp.time.text == "" and pp.now.text:find("Linen Belt until 55", 1, true), "under the dial: just what to make")
  check((d.big.text or ""):find("crafts left", 1, true) and (d.left.text or "") ~= "", "dial: crafts left and time to go")
  local before = d.remaining
  ev.scripts.OnEvent(ev, "UNIT_SPELLCAST_START", "player", "x", 7623)
  check(d.running == true, "starting a Linen Belt starts the countdown")
  t = t + 6; ns.TickCraftDial(d)
  check(math.abs(d.remaining - (before - 6)) < 0.01 and d.unit.text == "crafting", "it counts down while you craft")
  t = t + 30; ns.TickCraftDial(d)
  check(d.running == false, "it stops when you stop crafting")
  -- time left follows crafts left, not the clock: a new craft resets it
  ev.scripts.OnEvent(ev, "UNIT_SPELLCAST_START", "player", "x", 7623)
  check(d.running == true and math.abs(d.remaining - d.crafts * d.per) < 0.01, "a new craft counts down from the crafts left")
  -- making this step's material (Bolt of Linen Cloth): not stopped, preparing
  C_Spell.GetSpellName = function(id) return (id == 7623 and "Linen Belt") or (id == 2963 and "Bolt of Linen Cloth") or (id == 3275 and "Linen Bandage") or nil end
  ev.scripts.OnEvent(ev, "UNIT_SPELLCAST_START", "player", "x", 2963)
  check(d.running == false and d.prep == "Bolt of Linen Cloth" and d.unit.text == "materials", "crafting a material for the step shows 'materials'")
  ns.UpdateProfessionPanel()
  check((pp.now.text or ""):find("Making Bolt of Linen Cloth for this step", 1, true), "the line under the dial says what you're making it for")
  check(d.remaining > 0, "the dial keeps the time to go while you make materials")
  -- something unrelated: just stopped
  ev.scripts.OnEvent(ev, "UNIT_SPELLCAST_START", "player", "x", 3275)
  check(d.running == false and d.prep == false and d.unit.text == "to go", "another craft stops the dial")
  -- a cancelled craft stops it too
  ev.scripts.OnEvent(ev, "UNIT_SPELLCAST_START", "player", "x", 7623)
  ev.scripts.OnEvent(ev, "UNIT_SPELLCAST_INTERRUPTED", "player", "x", 7623)
  check(d.running == false, "a cancelled craft stops the countdown")
  ev.scripts.OnEvent(ev, "TRADE_SKILL_CLOSE")
  TradeSkillFrame = nil; GetTradeSkillLine = nil
  S.profs, GetTime, C_Spell = savedProfs, savedGT, savedCS
  ns.Refresh()
end
-- Scenario 11: UI builds and updates without errors
for _, k in ipairs(ns.guideOrder) do ns.ShowMain(k) end; ns.ToggleShop(true); ns.UpdateTracker()
check(true, "UI builds for all tabs, shop, tracker")
do -- mouse wheel scrolls a short, even step and stops at the ends
  local sc = mock(); local y = 0
  sc.GetVerticalScrollRange = function() return 500 end
  sc.GetVerticalScroll = function() return y end
  sc.SetVerticalScroll = function(_, v) y = v end
  local wheel = ns.SmoothWheel(sc, mock())
  wheel(nil, -1); check(y == 60, "one wheel notch down scrolls about two rows")
  for _ = 1, 20 do wheel(nil, -1) end; check(y == 500, "scrolling stops at the bottom")
  for _ = 1, 20 do wheel(nil, 1) end; check(y == 0, "scrolling stops at the top")
end
SlashCmdList.FOREVERCAMPFIRE("help")

do
  -- inside the gear window the page only gets its size a frame later: the
  -- guides lay themselves out again then, instead of staying blank
  local queued = {}
  C_Timer = { After = function(_, fn) table.insert(queued, fn) end }
  ns.ShowDocked(mock())
  local again = 0
  local saveUpdate = ns.UpdateMain
  ns.UpdateMain = function() again = again + 1; return saveUpdate() end
  for _, fn in ipairs(queued) do fn() end
  ns.UpdateMain = saveUpdate
  C_Timer = nil
  check(#queued >= 1 and again >= 1, "docked guides lay out again on the next frame (" .. again .. ")")
  local okF = pcall(ns.FitFooter)
  check(okF, "footer date steps aside instead of overlapping the tick boxes")
  ns.HideDocked()
end
print(fails == 0 and "ALL PASSED" or (fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
