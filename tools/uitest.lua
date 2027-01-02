-- End-to-end test of the addon UI against mocked WoW frames. Run from the addon folder: lua tools/uitest.lua
-- Generic mock of WoW frames: every method exists; Get* return numbers, scripts are stored and can be fired.

-- Anchors are tracked, and one that would make a loop is an error, as in the
-- game ("Cannot anchor to a region dependent on it").
local function dependsOn(region, target, seen)
  if region == target then return true end
  if type(region) ~= "table" or seen[region] then return false end
  seen[region] = true
  for _, rel in pairs(rawget(region, "__pts") or {}) do
    if dependsOn(rel, target, seen) then return true end
  end
  return false
end
local function setAnchor(self, point, rel)
  if type(rel) ~= "table" then rel = nil end   -- (its parent: can't loop)
  if rel and dependsOn(rel, self, {}) then
    error("SetPoint(" .. tostring(point) .. "): cannot anchor to a region dependent on it", 3)
  end
  local pts = rawget(self, "__pts")
  if not pts then pts = {}; rawset(self, "__pts", pts) end
  pts[point] = rel
end

local function mock(name)
  local o = {__scripts={}, __shown=false, __name=name, __w=720, __h=540}
  return setmetatable(o, {__index=function(t,k)
    if not k:match("^%u") then return nil end
    if k=="SetScript" then return function(self,ev,fn) self.__scripts[ev]=fn end end
    if k=="GetScript" then return function(self,ev) return self.__scripts[ev] end end
    if k=="Show" then return function(self) self.__shown=true; if self.__scripts.OnShow then self.__scripts.OnShow(self) end end end
    if k=="Hide" then return function(self)
      local was = self.__shown; self.__shown=false
      if was and RUN_ONHIDE and self.__scripts.OnHide then self.__scripts.OnHide(self) end
    end end
    if k=="IsVisible" then return function(self) return self.__shown end end
    if k=="SetShown" then return function(self, v) if v then self:Show() else self:Hide() end end end
    if k=="IsShown" then return function(self) return self.__shown end end
    if k=="GetWidth" then return function(self) return self.__w end end
    if k=="GetHeight" then return function(self) return self.__h end end
    if k=="SetWidth" then return function(self,w) self.__w=w end end
    if k=="SetSize" then return function(self,w,h) self.__w=w; self.__h=h; if self.__scripts.OnSizeChanged then self.__scripts.OnSizeChanged(self,w,h) end end end
    if k=="GetChecked" then return function() return true end end
    if k=="GetText" then return function(self) return self.__text or "" end end
    if k=="SetText" then return function(self,t) self.__text=t end end
    if k=="GetFrameLevel" then return function() return 1 end end
    if k=="GetStringHeight" then return function() return 12 end end
    if k=="GetStringWidth" then return function(self) return 6 * #(self.__text or "") end end
    if k=="SetParent" then return function(self, p) self.__parent = p end end
    if k=="GetParent" then return function(self) return self.__parent end end
    -- As in the game: turning off the button under the mouse runs its OnLeave, and
    -- turning it back on runs its OnEnter. HOVERED is the button under the mouse.
    if k=="HookScript" then return function(self, ev, fn)
      local old = self.__scripts[ev]
      self.__scripts[ev] = old and function(...) old(...); fn(...) end or fn
    end end
    if k=="IsEnabled" then return function(self) return not self.__off end end
    if k=="Disable" then return function(self)
      if HOVERED == self and self.__scripts.OnLeave then self.__scripts.OnLeave(self) end
      self.__off = true
    end end
    if k=="Enable" then return function(self)
      local was = self.__off; self.__off = false
      if was and HOVERED == self and self.__scripts.OnEnter then self.__scripts.OnEnter(self) end
    end end
    if k=="SetEnabled" then return function(self, on) if on then self:Enable() else self:Disable() end end end
    if k=="ClearAllPoints" then return function(self) self.__pts = nil end end
    if k=="SetPoint" then return function(self, point, rel) setAnchor(self, point, rel) end end
    if k=="SetAllPoints" then return function(self, rel) self.__pts = nil; setAnchor(self, "TOPLEFT", rel); setAnchor(self, "BOTTOMRIGHT", rel) end end
    if k:match("^Create") then return function(self) return mock(k) end end
    if k:match("^Get") or k:match("^Is") then return function() return nil end end
    return function(self) return self end
  end})
end
ALLFRAMES = {}
CreateFrame = function(_, name) local f=mock(name); if name then _G[name]=f end; table.insert(ALLFRAMES,f); return f end
UIParent, Minimap, GameTooltip = mock(), mock(), mock()
UISpecialFrames = {}; SlashCmdList = {}
wipe = function(t) for k in pairs(t) do t[k]=nil end end
tinsert = table.insert
UnitFactionGroup = function() return "Alliance" end
UnitClass = function() return "Hunter","HUNTER" end
date = date or os.date; time = time or os.time   -- WoW has these as globals
InCombatLockdown = function() return false end
GetSpecialization = function() return 1 end
GetSpecializationInfo = function() return 253, "Beast Mastery" end
GetInventoryItemID = function() return nil end
GetCursorPosition = function() return 0,0 end
C_Container = { GetContainerNumSlots=function() return 0 end, GetContainerItemID=function() end }
-- timers fire at once; a timer that keeps re-arming itself (Santa) stops after a few rounds
local timerDepth = 0
C_Timer = { After=function(_,f)
  if timerDepth >= 4 then return end
  timerDepth = timerDepth + 1; f(); timerDepth = timerDepth - 1
end }
C_ClassColor = { GetClassColor=function() return {r=1,g=1,b=1, GenerateHexColor=function() return "ffffffff" end} end }
C_Item = { GetItemIconByID=function() return 134400 end, GetItemInfoInstant=function() end, GetItemQualityByID=function() return 3 end }
Item = { CreateFromItemID=function(_,id) return { IsItemEmpty=function() return false end,
  ContinueOnItemLoad=function(self,cb) cb() end, GetItemLink=function() return "|cff0070dd[Item "..id.."]|r" end,
  GetItemName=function() return "Item "..id end, GetItemIcon=function() return 1 end } end }
MenuUtil = { CreateContextMenu=function() end }
Settings = { RegisterCanvasLayoutCategory=function() return {GetID=function() return 1 end} end, RegisterAddOnCategory=function() end, OpenToCategory=function() end }
TooltipDataProcessor = { AddTooltipPostCall=function() end }
Enum = { TooltipDataType={Item=0}, BagIndex={} }
LOCALIZED_CLASS_NAMES_MALE = setmetatable({}, {__index=function(_,k) return k end})
CreateAtlasMarkup = function() return "" end

local ns = {}
local events = {}
local files = {"Core.lua","Style.lua","Menu.lua","Pad.lua","Data/Phases.lua","Data/DataInfo.lua","Data/Phase1Options.lua","Data/Phase1.lua","Data/Phase2.lua","Data/Crafting.lua","Data/DropRates.lua","Data/Bosses.lua","Data/Pets.lua","Data/BossTips.lua","Data/PlayerNotes.lua","Data/PatchNotes.lua","Data/Quests.lua","Items.lua","Leveling.lua","LevelTracker.lua","LinkPopup.lua","Tooltip.lua","Browser.lua","Raid.lua","Boss.lua","Quests.lua","About.lua","Minimap.lua","Options.lua"}
for _,f in ipairs(files) do assert(loadfile(f))("ForeverBestInSlot", ns) end
local function fire(ev, ...)
  for _, f in ipairs(ALLFRAMES) do
    if f.__scripts.OnEvent then f.__scripts.OnEvent(f, ev, ...) end
  end
end
fire("ADDON_LOADED", "ForeverBestInSlot")
fire("PLAYER_LOGIN")
local function check(label, fn)
  local ok, err = pcall(fn)
  print((ok and "OK   " or "FAIL ") .. label .. (ok and "" or ("  -> " .. tostring(err))))
end
ns.char.gearView = "list"   -- (the Top 3 cards have their own check at the end)
check("open browser", function() ns.ToggleBrowser() end)
local win = _G.ForeverBiSFrame
local function visibleRows()
  local n, sample = 0, nil
  for _, f in ipairs(ALLFRAMES) do
    if f.__shown and f.name and f.name.__text and f.name.__text:find("Item") then
      n = n + 1; sample = sample or (f.name.__text .. " / " .. (f.slot.__text or "") .. " / " .. (f.source.__text or ""))
    end
  end
  return n, sample
end
local n, sample = visibleRows()
print("   rows with item names:", n, sample)
check("toggle alternatives off+refresh", function() ns.char.showAlts=false; ns.RefreshBrowser() end)
print("   rows:", (visibleRows()))
check("alternatives on", function() ns.char.showAlts=true; ns.RefreshBrowser() end)
print("   rows:", (visibleRows()))
check("resize to 1100x700", function() win:SetSize(1100,700) end)
check("missing only + slot filter", function() ns.char.missingOnly=true; ns.char.selectedSlot="Finger"; ns.RefreshBrowser() end)
print("   rows:", (visibleRows()))
check("switch to every class/spec", function()
  ns.char.missingOnly=false; ns.char.selectedSlot="All"
  for _, cls in ipairs(ns.ClassOrder) do for _, sp in ipairs(ns.GetSpecsForClass(cls)) do
    ns.char.selectedClass, ns.char.selectedSpec = cls, sp; ns.RefreshBrowser()
  end end
end)
check("realistic list for every class/spec", function()
  ns.char.listMode="realistic"
  for _, cls in ipairs(ns.ClassOrder) do for _, sp in ipairs(ns.GetSpecsForClass(cls)) do
    ns.char.selectedClass, ns.char.selectedSpec = cls, sp; ns.RefreshBrowser()
    local n = visibleRows()
    if n == 0 then error("no realistic rows for " .. cls .. " " .. sp) end
  end end
  ns.char.selectedClass, ns.char.selectedSpec = "HUNTER", "Marksmanship"; ns.RefreshBrowser()
end)
print("   MM hunter realistic rows:", (visibleRows()))
check("back to BiS list", function() ns.char.listMode="bis"; ns.RefreshBrowser() end)
print("   rows:", (visibleRows()))
check("enchants list for every class/spec", function()
  ns.char.listMode="enchants"
  for _, cls in ipairs(ns.ClassOrder) do for _, sp in ipairs(ns.GetSpecsForClass(cls)) do
    ns.char.selectedClass, ns.char.selectedSpec = cls, sp; ns.RefreshBrowser()
    if visibleRows() == 0 then error("no enchant rows for " .. cls .. " " .. sp) end
  end end
  ns.char.selectedClass, ns.char.selectedSpec = "HUNTER", "Marksmanship"; ns.RefreshBrowser()
end)
print("   MM hunter enchant rows:", (visibleRows()))
check("realistic with Tier 0 quest rows", function()
  ns.char.listMode="realistic"; ns.RefreshBrowser()
  -- the Arcane mage Realistic set has Tier 0.5 (Dungeon Set 2) pieces
  local g = ns.GetGuide("MAGE","Arcane",1)
  local pre = 0
  for _, r in ipairs(ns.GetGuideRows(g, false, "realistic")) do if r.isPre then pre = pre + 1 end end
  if pre == 0 then error("no Tier 0 rows in the Arcane realistic set") end
  print("   Tier 0 rows:", pre, " total rows:", (visibleRows()))
end)
check("hide finished slots", function()
  local before = visibleRows()
  local g = ns.GetGuide("HUNTER","Marksmanship",1)
  ns.Owned[g.items[1][2]] = "bag"     -- own the BiS head: realistic head row should hide
  ns.char.hideDone = true; ns.RefreshBrowser()
  local after = visibleRows()
  if after >= before then error("nothing hidden: " .. before .. " -> " .. after) end
  print("   rows:", before, "->", after)
  ns.char.hideDone = false; ns.Owned[g.items[1][2]] = nil
end)
check("tick a slot done in BiS, hidden in Realistic too", function()
  ns.char.selectedClass, ns.char.selectedSpec = "HUNTER", "Marksmanship"
  ns.char.listMode = "realistic"; ns.char.hideDone = true; ns.RefreshBrowser()
  local before = visibleRows()
  ns.SetDoneMark("HUNTER:Marksmanship", "Head#1", true)   -- as if ticked on the BiS head row
  ns.char.listMode = "bis"; ns.RefreshBrowser()
  local bisRows = visibleRows()
  ns.char.listMode = "realistic"; ns.RefreshBrowser()
  local after = visibleRows()
  print("   realistic rows:", before, "->", after, " bis rows with head done:", bisRows)
  if after >= before then error("ticked slot not hidden in Realistic") end
  ns.SetDoneMark("HUNTER:Marksmanship", "Head#1", nil)
  ns.char.hideDone = false; ns.char.listMode = "bis"; ns.RefreshBrowser()
end)
check("untick a slot you own", function()
  ns.char.selectedClass, ns.char.selectedSpec = "HUNTER", "Marksmanship"
  local g = ns.GetGuide("HUNTER","Marksmanship",1)
  ns.Owned[g.items[1][2]] = "bag"
  ns.char.listMode = "bis"; ns.char.hideDone = true; ns.RefreshBrowser()
  local hidden = visibleRows()
  ns.SetDoneMark("HUNTER:Marksmanship", "Head#1", false)   -- unticked although owned
  ns.RefreshBrowser()
  local shown = visibleRows()
  print("   owned head: hidden rows", hidden, "-> after untick", shown)
  if shown <= hidden then error("untick didn't bring the slot back") end
  ns.SetDoneMark("HUNTER:Marksmanship", "Head#1", nil); ns.Owned[g.items[1][2]] = nil
  ns.char.hideDone = false; ns.RefreshBrowser()
end)
check("consumables list for every class/spec", function()
  ns.char.listMode="consumables"
  for _, cls in ipairs(ns.ClassOrder) do for _, sp in ipairs(ns.GetSpecsForClass(cls)) do
    ns.char.selectedClass, ns.char.selectedSpec = cls, sp; ns.RefreshBrowser()
    if visibleRows() == 0 then error("no consumables for " .. cls .. " " .. sp) end
  end end
  ns.char.selectedClass, ns.char.selectedSpec = "MAGE", "Fire"; ns.RefreshBrowser()
  print("   Fire mage consumable rows:", (visibleRows()))
  ns.char.listMode="bis"; ns.RefreshBrowser()
end)
check("raid check draws even if item data never loads", function()
  local saveWith = ns.WithItem
  ns.WithItem = function() end          -- simulate items that never finish loading
  local calls = 0
  ns.char.selectedClass, ns.char.selectedSpec = "HUNTER", "Marksmanship"
  ns.RunRaidCheck(function(r) calls = calls + 1 end)
  ns.WithItem = saveWith
  if calls == 0 then error("nothing drawn while items load") end
end)
check("raid check tab", function()
  ns.char.listMode = "raid"; ns.RefreshBrowser()
  if not _G.ForeverBiSFrame.raidPane:IsShown() then error("raid pane not shown") end
  local v = _G.ForeverBiSFrame.raidPane.view
  for _, cls in ipairs(ns.ClassOrder) do for _, sp in ipairs(ns.GetSpecsForClass(cls)) do
    ns.char.selectedClass, ns.char.selectedSpec = cls, sp
    UnitClass = function() return cls, cls end
    v.refresh()
    if v.lastError then error(cls .. " " .. sp .. ": " .. v.lastError) end
    v.setWidth(300)   -- narrow layout too
    if v.lastError then error(cls .. " " .. sp .. " narrow: " .. v.lastError) end
    v.setWidth(700)
    if v.lastError then error(cls .. " " .. sp .. " wide: " .. v.lastError) end
  end end
  ns.char.selectedClass, ns.char.selectedSpec = "HUNTER", "Marksmanship"
  UnitClass = function() return "Hunter", "HUNTER" end
  print("   dashboard rendered for every spec, wide and narrow")
  ns.char.listMode = "bis"; ns.RefreshBrowser()
end)
check("raid panel with the character window", function()
  local shown = true
  CharacterFrame = { IsShown = function() return shown end, HookScript = function() end,
                     GetHeight = function() return 500 end, GetEffectiveScale = function() return 1 end,
                     GetRight = function() return 400 end }
  ns.db.raidWithCharacter = true
  local b = _G.ForeverBiSFrame
  local wasOpen = b and b:IsShown()
  if wasOpen then b:Hide() end   -- the panel shows when the browser is closed
  ns.UpdateRaidCompanion()
  if not ns.RaidPanelShown() then error("panel not shown with the character window") end
  if wasOpen then b:Show() end
  shown = false
  ns.UpdateRaidCompanion()
  if ns.RaidPanelShown() then error("panel still shown after closing the character window") end
end)
check("raid check (every spec)", function()
  local _GetLink = GetInventoryItemLink
  GetInventoryItemLink = function(_, inv) if inv == 1 then return "|cff0070dd|Hitem:226887:0:0|h[Cap]|h|r" end end
  GetHitModifier = function() return 2 end
  CR_HIT_MELEE, CR_HIT_RANGED, CR_HIT_SPELL = 6, 7, 8
  GetCombatRatingBonus = function(cr) return 1.7 end
  GetCritChance = function() return 12.5 end
  UnitDefense = function() return 300, 120 end
  C_Item.GetItemStats = function(link) return { ITEM_MOD_AGILITY_SHORT = 10, ITEM_MOD_STAMINA_SHORT = 8 } end
  GetInventoryItemLink = function(_, inv)
    if inv == 1 then return "|cff0070dd|Hitem:226887:0:0|h[Cap]|h|r" end
    if inv == 2 then return "|cff0070dd|Hitem:18404:0:0|h[Neck]|h|r" end
  end
  C_TooltipInfo = { GetInventoryItem = function(_, inv)
    if inv == 1 then return { lines = { { leftText = "Beastmaster's Cap" }, { leftText = "Enchanted: +8 Agility" } } } end
    if inv == 6 then return { lines = { { leftText = "Sash of the Grand Hunt" }, { leftText = "Equip: Improves your chance to hit with ranged weapons by 1%." } } } end
    return { lines = { { leftText = "Some Neck" } } }
  end }
  C_Item.GetItemNameByID = function(id) return "Item " .. id end
  for _, cls in ipairs(ns.ClassOrder) do for _, sp in ipairs(ns.GetSpecsForClass(cls)) do
    ns.char.selectedClass, ns.char.selectedSpec = cls, sp
    UnitClass = function() return cls, cls end
    local got
    ns.RunRaidCheck(function(r) got = r end)
    if not got then error("no report for " .. cls .. " " .. sp) end
    if got.placeTotal and (got.placeTotal < 10 or #got.places ~= 3) then
      error("gear by place looks wrong for " .. cls .. " " .. sp .. ": " .. tostring(got.placeTotal))
    end
    for _, b in ipairs(got.bars) do
      if b.label:find("BiS items") or b.label:find("Realistic") then error("old BiS / Realistic bar is back") end
    end
    if cls == "HUNTER" and sp == "Marksmanship" then
      for _, l in ipairs(got.lines) do print("   [" .. l.status .. "] " .. l.text) end
    end
  end end
  ns.char.selectedClass, ns.char.selectedSpec = "HUNTER", "Marksmanship"
  ns.ToggleRaidCheck()
end)
check("enchant column", function()
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.listMode = "HUNTER", "Marksmanship", "bis"
  ns.RefreshBrowser()
  local g = ns.GetGuide("HUNTER","Marksmanship",1)
  local shown = 0
  for _, e in ipairs(ns.ItemIndex[g.items[7][2]] or {}) do shown = shown + 1 end
  print("   specs indexed for MM hands item:", shown)
end)
check("compact beside the character window and back", function()
  local shown = true
  CharacterFrame = { IsShown = function() return shown end, HookScript = function() end, GetRight = function() return 400 end }
  ns.db.compactWithCharacter = true
  ns.UpdateCompact()
  local f = _G.ForeverBiSFrame
  print("   compact:", f.compact, " width:", f:GetWidth())
  if not f.compact then error("didn't go compact") end
  ns.RefreshBrowser()
  shown = false
  ns.UpdateCompact()
  print("   after close:", f.compact, " width:", f:GetWidth())
  if f.compact then error("stayed compact") end
end)
check("quest highlight", function()
  C_QuestLog = { GetNumQuestLogEntries = function() return 2 end,
                 GetInfo = function(i) return ({ { title = "Libram of Voracity" }, { title = "General Drakkisath's Demise" } })[i] end }
  ns.ScanQuestLog()
  local tests = {
    ["Quest: Libram of Voracity (Burning Steppes)"] = true,
    ["Quest: For The Horde! / General Drakkisath's Demise"] = true,
    ["Dungeon Set 2 quest: Saving the Best for Last"] = false,
    ["Scholomance: Darkmaster Gandling"] = false,
  }
  for src, want in pairs(tests) do
    if ns.OnSourceQuest(src) ~= want then error("wrong for " .. src) end
  end
  ns.RefreshBrowser()
end)
check("recipe + materials on Consumables and Enchants", function()
  ns.char.selectedClass, ns.char.selectedSpec = "HUNTER", "Marksmanship"
  for _, m in ipairs({ "consumables", "enchants" }) do
    ns.char.listMode = m; ns.RefreshBrowser()
    local g = ns.GetGuide("HUNTER","Marksmanship",1)
    local set = m == "consumables" and g.consumables or g.enchants
    local crafted = 0
    for _, r in ipairs(set) do if ns.Crafting[r[2]] then crafted = crafted + 1 end end
    print("   " .. m .. ": crafting data for " .. crafted .. " / " .. #set)
  end
  ns.char.listMode = "bis"; ns.RefreshBrowser()
end)
check("materials and a clean source at every window width", function()
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.selectedPhase = "HUNTER", "Marksmanship", 1
  ns.char.selectedSlot, ns.char.missingOnly, ns.char.hideDone = "All", false, false
  local function rowsNow()
    local t = {}
    for _, r in ipairs(ALLFRAMES) do
      if r.__shown and type(r.enchHit) == "table" and type(r.craft) == "table" and r.craft.mats then table.insert(t, r) end
    end
    return t
  end
  for _, m in ipairs({ "enchants", "consumables" }) do
    for _, w in ipairs({ 1040, 939, 880, 700, 620 }) do
      f:SetSize(w, 540)
      ns.char.listMode = m; ns.RefreshBrowser()
      local list, where = rowsNow(), m .. " at " .. w .. ": "
      if #list == 0 then error(where .. "no rows") end
      for _, r in ipairs(list) do
        if not (r.avoid.__shown and r.enchHit.__shown) then error(where .. "materials hidden") end
        local mats, src = r.avoid:GetText(), r.source:GetText()
        for _, x in ipairs(r.craft.mats) do
          if not mats:find(x[2] .. " " .. x[3], 1, true) then error(where .. "missing " .. x[3]) end
        end
        if r.craft.recipe and src:find(r.craft.recipe, 1, true) then error(where .. "recipe name repeated: " .. src) end
        if w < 940 and r.craft.prof and not src:find(r.craft.prof, 1, true) then error(where .. "no skill: " .. src) end
      end
    end
    -- the mini window has no room for the columns: the item's tooltip has them
    f:SetSize(400, 520); ns.RefreshBrowser()
    local r, lines = rowsNow()[1], {}
    local saveDbl = GameTooltip.AddDoubleLine
    GameTooltip.AddDoubleLine = function(_, a) table.insert(lines, tostring(a)) end
    r.icon.__scripts.OnEnter(r.icon)
    GameTooltip.AddDoubleLine = saveDbl
    if not table.concat(lines, "\n"):find(r.craft.mats[1][3], 1, true) then error(m .. ": no materials in the mini window's tooltip") end
  end
  f:SetSize(1040, 540)
  ns.char.listMode = "bis"; ns.RefreshBrowser()
end)
check("boss lookup + window", function()
  local tests = {
    ["Stratholme: Baron Rivendare"] = true,
    ["Drop: Gyth (Upper Blackrock Spire)"] = true,
    ["Upper Blackrock Spire: General Drakkisath / Madam Swyndle (vendor)"] = true,
    ["Quest: Baron Rivendare"] = false,
    ["Random trash drop (Stratholme, Scholomance, Blackrock Spire)"] = false,
    ["Crafted: Leatherworking"] = false,
  }
  for src, want in pairs(tests) do
    if (ns.FindBoss(src) ~= nil) ~= want then error("wrong for " .. src) end
  end
  local b = ns.FindBoss("Stratholme: Baron Rivendare")
  print("   Baron Rivendare: npc", b.npc, "model", b.display, b.instance)
  ns.ShowBoss(b)
  ns.ShowBoss(ns.FindBoss("Lower Blackrock Spire: Shadow Hunter Vosh'gajin"))   -- NPC ID only
  ns.RefreshBrowser()
end)
check("dungeon / boss split and sorting", function()
  local cases = {
    { "Stratholme: Baron Rivendare", "Stratholme", "Baron Rivendare" },
    { "Quest: The Princess Saved? (Blackrock Depths)", "Blackrock Depths", "Quest: The Princess Saved?" },
    { "Dungeon Set 2 quest: Saving the Best for Last", "Tier 0.5 set", "Quest: Saving the Best for Last" },
    { "Crafted: Leatherworking", "Crafted", "Leatherworking" },
    { "Random trash drop (Stratholme, Scholomance, Blackrock Spire)", "Stratholme, Scholomance, Blackrock Spire", "Trash Drop" },
    { "Stormpike Guard / Frostwolf Clan (Exalted)", "Alterac Valley", "Stormpike Guard / Frostwolf Clan (Exalted)" },
    { "Darkspear Raiders (Exalted)", "Reputation", "Darkspear Raiders (Exalted)" },
    { "Barkskin Burrow reputation (Revered)", "Reputation", "Barkskin Burrow (Revered)" },
    { "World drop (BoE)", "World Drop", "Any Mob (BoE)" },
  }
  for _, c in ipairs(cases) do
    local d, b = ns.SplitSource(c[1])
    if d ~= c[2] or b ~= c[3] then error(c[1] .. " -> [" .. d .. "] [" .. b .. "]") end
  end
  ns.DropRates = { [101] = { { "Baron Rivendare", 11.1 } }, [102] = { { "Gyth", 19.7 } } }
  local list = {
    { id = 100, slot = "Head", source = "Quest: X (Zone)" },
    { id = 101, slot = "Legs", source = "Stratholme: Baron Rivendare" },
    { id = 999, slot = "Legs", source = "T0", isAlt = true },
    { id = 102, slot = "Shoulder", source = "Upper Blackrock Spire: Gyth" },
  }
  ns.char.sortBy, ns.char.sortDesc = "drop", true
  local out = ns.SortRows(list)
  local ids = {}; for _, r in ipairs(out) do ids[#ids+1] = r.id end
  print("   by drop:", table.concat(ids, ","))
  if table.concat(ids, ",") ~= "102,101,999,100" then error("drop sort wrong") end
  ns.char.sortBy, ns.char.sortDesc = "dungeon", false
  ids = {}; for _, r in ipairs(ns.SortRows(list)) do ids[#ids+1] = r.id end
  print("   by dungeon:", table.concat(ids, ","))
  ns.char.sortBy, ns.char.sortDesc = "slot", false
  ns.char.listMode = "bis"; ns.RefreshBrowser()
end)
check("quest hover tooltip", function()
  local lines = {}
  local tt = { AddLine = function(_, t) lines[#lines+1] = t end,
               AddDoubleLine = function(_, a, b) lines[#lines+1] = a .. "  |  " .. b end }
  UnitFactionGroup = function() return "Horde" end
  local q = ns.QuestsInSource("Dungeon Set 2 quest: Saving the Best for Last")
  if not q then error("quest not found") end
  ns.AddQuestTooltip(tt, q)
  for _, l in ipairs(lines) do print("   " .. l) end
  if not ns.QuestsInSource("Quest: For The Horde! / General Drakkisath's Demise") then error("multi quest") end
  UnitFactionGroup = function() return "Alliance" end
end)
check("saved specs: your spec first, up to 5 saved", function()
  UnitClass = function() return "Hunter", "HUNTER" end
  GetSpecialization = function() return 2 end
  GetSpecializationInfo = function() return 0, "Marksmanship" end
  ns.char.savedSpecs = {}
  if ns.SaveSpec("HUNTER", "Marksmanship") then error("saved your own spec") end
  assert(ns.SaveSpec("PRIEST", "Holy"))
  assert(ns.SaveSpec("WARRIOR", "Protection"))
  assert(ns.SaveSpec("MAGE", "Fire"))
  assert(ns.SaveSpec("DRUID", "Balance"))
  assert(ns.SaveSpec("ROGUE", "Combat"))
  if ns.SaveSpec("WARLOCK", "Affliction") then error("saved a 6th") end
  if ns.SaveSpec("PRIEST", "Holy") then error("saved a duplicate") end
  local list = ns.GetMySpecList()
  local names = {}
  for _, f in ipairs(list) do names[#names+1] = f.spec .. (f.mine and "*" or "") end
  print("   your specs:", table.concat(names, ", "))
  if not list[1].mine or #list ~= 6 then error("wrong list") end
  ns.char.selectedClass, ns.char.selectedSpec = "MAGE", "Fire"; ns.RefreshBrowser()
  ns.RemoveSavedSpec("WARRIOR", "Protection")
  if #ns.GetMySpecList() ~= 5 then error("remove failed") end
  ns.char.selectedClass, ns.char.selectedSpec = "HUNTER", "Marksmanship"; ns.RefreshBrowser()
end)
check("raid panel sits past the character window's side buttons", function()
  local saved = CharacterFrame
  local side = { IsShown = function() return true end, GetLeft = function() return 402 end, GetRight = function() return 446 end }
  CharacterFrame = { GetRight = function() return 400 end, GetChildren = function() return side end }
  local gap = ns.CharacterOverhang()
  CharacterFrame = saved
  if math.abs(gap - 46) > 0.01 then error("gap " .. tostring(gap)) end
end)
check("your spec comes from talent points", function()
  UnitClass = function() return "Hunter", "HUNTER" end
  GetSpecialization = function() return 1 end
  GetSpecializationInfo = function() return 0, "Beast Mastery" end
  GetNumTalentTabs = function() return 3 end
  local pts = { 5, 31, 15 }
  local names = { "Beast Mastery", "Marksmanship", "Survival" }
  GetTalentTabInfo = function(i) return 360 + i, names[i], "", 132160 + i, pts[i] end
  local _, sp = ns.GetActiveSpec()
  if sp ~= "Marksmanship" then error("got " .. tostring(sp)) end
  GetTalentTabInfo = function(i) return names[i], "Interface\\Icons\\Tab" .. i, pts[i] end   -- older return order
  _, sp = ns.GetActiveSpec()
  if sp ~= "Marksmanship" then error("old order got " .. tostring(sp)) end
  GetNumTalentTabs, GetTalentTabInfo = nil, nil
  ns.char.mySpec = "Survival"
  _, sp = ns.GetActiveSpec()
  if sp ~= "Survival" then error("manual pick ignored: " .. tostring(sp)) end
  ns.char.mySpec = nil
  GetSpecialization = function() return 2 end
  GetSpecializationInfo = function() return 0, "Marksmanship" end
end)
check("ticks clear when the lists change a slot", function()
  ns.char.selectedPhase = 1
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.listMode = "HUNTER", "Marksmanship", "bis"
  ns.char.done = {}
  ns.RefreshBrowser()
  local g = ns.GetGuide("HUNTER", "Marksmanship", 1)
  local sig = g.items[1][2] .. "|"   -- rough: the real signature is built by the browser
  -- tick Head through the browser's own signature
  local key = "Head#1"
  ns.char.done["HUNTER:Marksmanship"] = { [key] = true }   -- an old-style tick
  ns.RefreshBrowser()
  local m = ns.char.done["HUNTER:Marksmanship"][key]
  if type(m) ~= "table" or not m.sig then error("old tick not migrated") end
  -- simulate a guide update: new head item
  local old = g.items[1][2]
  g.items[1][2] = 999999
  ns.ClearRowCache()   -- a real list update arrives with a reload
  local printed
  local savePrint = ns.Print; ns.Print = function(msg) printed = msg end
  ns.RefreshBrowser()
  ns.Print = savePrint
  g.items[1][2] = old
  ns.ClearRowCache()
  if ns.char.done["HUNTER:Marksmanship"][key] ~= nil then error("tick not cleared") end
  print("   " .. tostring(printed))
  ns.char.selectedPhase = nil
  ns.RefreshBrowser()
end)
check("ticks carry to another spec with the same items", function()
  ns.char.done = {}
  ns.SetDoneMark("HUNTER:Marksmanship", "Head#1", true, "1|2")
  if ns.ResolveDoneMark("HUNTER:Survival", "Head#1", "1|2") ~= true then error("not shared") end
  if ns.ResolveDoneMark("HUNTER:Survival", "Head#1", "9|2") ~= nil then error("shared across different items") end
  if ns.ResolveDoneMark("MAGE:Fire", "Head#1", "1|2") ~= nil then error("shared across classes") end
  ns.SetDoneMark("HUNTER:Survival", "Head#1", false, "1|2")   -- untick on the other spec sticks
  if ns.ResolveDoneMark("HUNTER:Survival", "Head#1", "1|2") ~= false then error("untick lost") end
  ns.char.done = {}
end)
check("enchants tab: skill / where / materials columns sort", function()
  local list = {
    { id = 1, slot = "Head", source = "Quest: Libram (Burning Steppes)", craftTab = true },
    { id = 2, slot = "Neck", craftTab = true, craft = { prof = "Enchanting", skill = 210, from = "Vendor: B" } },
    { id = 3, slot = "Back", craftTab = true, craft = { prof = "Enchanting", skill = 300, from = "Drop: A" } },
  }
  ns.char.sortBy, ns.char.sortDesc = "dungeon", true
  local out = ns.SortRows(list)
  if out[1].id ~= 3 or out[3].id ~= 1 then error("skill sort wrong") end
  ns.char.sortBy, ns.char.sortDesc = "boss", false
  out = ns.SortRows(list)
  if out[1].id ~= 3 or out[2].id ~= 1 or out[3].id ~= 2 then error("source sort wrong") end
  ns.char.sortBy, ns.char.sortDesc = "slot", false
  ns.char.listMode = "enchants"; ns.RefreshBrowser()
  ns.char.listMode = "consumables"; ns.RefreshBrowser()
  ns.char.listMode = "bis"; ns.RefreshBrowser()
end)
check("pin a quest giver on the map", function()
  local set
  C_Map = C_Map or {}
  C_Map.GetMapChildrenInfo = function(root) if root == 947 then return { { mapID = 1454, name = "Orgrimmar", mapType = 3 } } end return {} end
  C_Map.CanSetUserWaypointOnMap = function() return true end
  C_Map.SetUserWaypoint = function(p) set = p end
  UiMapPoint = { CreateFromCoordinates = function(m, x, y) return { m = m, x = x, y = y } end }
  UnitFactionGroup = function() return "Horde" end
  local pins = ns.QuestPins({ "For The Horde!" })
  if #pins ~= 1 then error("pins " .. #pins) end
  assert(ns.PinOnMap(pins[1].zone, pins[1].coords, pins[1].giver))
  if not set or set.m ~= 1454 or math.abs(set.x - 0.317) > 0.001 then error("wrong pin") end
  UnitFactionGroup = function() return "Alliance" end
end)
check("consumables: have / keep counts and targets", function()
  C_Item = C_Item or {}
  local saveCount = C_Item.GetItemCount
  C_Item.GetItemCount = function(id, bank) if id == 13510 then return bank and 3 or 1 end return 0 end
  local b, t = ns.ConsumeCount(13510)
  if b ~= 1 or t ~= 3 then error("count " .. b .. "/" .. t) end
  if ns.ConsumeTarget(13510, "Flask") ~= 2 then error("flask recommendation") end
  ns.SetConsumeTarget(13510, 10)
  local n, custom = ns.ConsumeTarget(13510, "Flask")
  if n ~= 10 or not custom then error("custom target") end
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.listMode = "WARRIOR", "Fury", "consumables"
  ns.RefreshBrowser()
  ns.char.missingOnly = true; ns.RefreshBrowser(); ns.char.missingOnly = false
  ns.SetConsumeTarget(13510, nil)
  C_Item.GetItemCount = saveCount
  ns.char.listMode = "bis"; ns.RefreshBrowser()
end)
check("realistic tab says when the BiS item is what you have", function()
  ns.char.selectedPhase = 1
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.listMode = "HUNTER", "Marksmanship", "realistic"
  ns.char.done = {}
  local g = ns.GetGuide("HUNTER", "Marksmanship", 1)
  local bisHead
  for _, r in ipairs(ns.GetGuideRows(g, false, "bis")) do if r.slot == "Head" then bisHead = r.id break end end
  local realHead
  for _, r in ipairs(ns.GetGuideRows(g, false, "realistic")) do if r.slot == "Head" and not r.isAlt then realHead = r break end end
  if not (bisHead and realHead) or realHead.id == bisHead then print("   (same head on both lists, skipped)") ns.char.selectedPhase = nil ns.char.listMode = "bis" return end
  local saveRO = ns.RefreshOwned; ns.RefreshOwned = function() end   -- keep the fake ownership
  ns.Owned[bisHead] = "equipped"; ns.OwnedVersion = ns.OwnedVersion + 1
  ns.RefreshBrowser()
  ns.RefreshOwned = saveRO
  for _, r in ipairs(ns.GetGuideRows(g, false, "realistic")) do
    if r.slot == "Head" and not r.isAlt then
      if not (r.doneBy and r.doneBy.id == bisHead and r.doneBy.list == "bis") then error("doneBy not set: mode=" .. tostring(_G.ForeverBiSFrame.layoutMode) .. " sel=" .. tostring(ns.char.selectedSpec) .. " lm=" .. tostring(ns.char.listMode) .. " shown=" .. tostring(_G.ForeverBiSFrame and _G.ForeverBiSFrame:IsShown()) .. " key=" .. tostring(r.doneKey) .. " auto=" .. tostring(r.autoDone)) end
    end
  end
  ns.Owned[bisHead] = nil; ns.OwnedVersion = ns.OwnedVersion + 1
  ns.char.selectedPhase = nil
  ns.char.listMode = "bis"; ns.RefreshBrowser()
end)
check("click a quest you have: opens the quest log", function()
  local saveN, saveI = C_QuestLog.GetNumQuestLogEntries, C_QuestLog.GetInfo
  C_QuestLog.GetNumQuestLogEntries = function() return 1 end
  C_QuestLog.GetInfo = function() return { title = "In Dreams", questID = 5944 } end
  ns.ScanQuestLog()
  local q = ns.QuestInLog("Quest: In Dreams (Western Plaguelands)")
  if not q or q.id ~= 5944 then error("not found") end
  local opened
  QuestMapFrame_OpenToQuestDetails = function(id) opened = id end
  ns.OpenQuestLog(q)
  if opened ~= 5944 then error("not opened") end
  QuestMapFrame_OpenToQuestDetails = nil
  C_QuestLog.GetNumQuestLogEntries, C_QuestLog.GetInfo = saveN, saveI
  ns.ScanQuestLog()
end)
check("character window: shrunk browser, raid panel only when the browser is closed", function()
  local b = _G.ForeverBiSFrame
  if not b:IsShown() then ns.ToggleBrowser() end
  local saved, hooks, shown = CharacterFrame, {}, false
  CharacterFrame = { IsShown = function() return shown end, GetRight = function() return 400 end,
    HookScript = function(_, ev, f) hooks[ev] = f end, GetHeight = function() return 420 end,
    GetEffectiveScale = function() return 1 end }
  ns.FireEvent("PLAYER_LOGIN")
  shown = true; hooks.OnShow()
  if not b:IsShown() or not b.compact then error("browser should stay, shrunk") end
  if ns.RaidPanelShown() then error("raid panel shown next to the shrunk browser") end
  ns.ToggleBrowser()   -- close the browser: the raid panel takes its place
  ns.UpdateRaidCompanion()   -- (the mock frames don't run OnHide hooks)
  if not ns.RaidPanelShown() then error("raid panel missing once the browser closed") end
  shown = false; hooks.OnHide()
  if ns.RaidPanelShown() then error("raid panel left open") end
  CharacterFrame = saved
end)
check("Phase 1 raid lists: the default, every spec, planning page retired", function()
  if ns.LatestPhase() ~= 2 then error("Phase 1 isn't the current phase") end
  if ns.Previews and ns.Previews[2] then error("planning page still offered next to the lists") end
  local n = 0
  for _, g in ipairs(ns.Phases[2].guides) do
    n = n + 1
    local seen = {}
    for _, it in ipairs(g.items) do
      if type(it[2]) ~= "number" or it[2] <= 0 then error(g.class .. " " .. g.spec .. ": bad id") end
      if it[1] ~= "Finger" and it[1] ~= "Trinket" then
        if seen[it[1]] then error(g.class .. " " .. g.spec .. ": two " .. it[1]) end
        seen[it[1]] = true
      end
    end
    if seen["Two Hand"] and (seen["Main Hand"] or seen["Off Hand"]) then error(g.class .. " " .. g.spec .. ": two-hander plus one-handers") end
  end
  if n ~= 28 then error("specs: " .. n) end
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.listMode = "HUNTER", "Marksmanship", "ranked"
  ns.char.previewPhase, ns.char.selectedPhase = nil, nil
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  ns.RefreshBrowser()
  if f.previewPane:IsShown() then error("planning page shown instead of the list") end
  local g = ns.GetGuide("HUNTER", "Marksmanship", ns.LatestPhase())
  local raidRows = 0
  for _, it in ipairs(g.items) do if it[3]:find("Hyjal Summit", 1, true) or it[3]:find("Barrow Deeps", 1, true) then raidRows = raidRows + 1 end end
  if raidRows < 8 then error("Marksmanship Phase 1 list has only " .. raidRows .. " raid items") end
  -- raid bosses are known boss sources (model button, Bosses tab marks)
  local b = ns.FindBoss("Hyjal Summit: Kathris the Haunted (tier token)")
  if not (b and b.npc == 250077) then error("Kathris not found as a boss source") end
end)
check("hunter Pet tab and raid check pet tile", function()
  UnitCreatureFamily = function() return "Boar" end
  UnitName = function(u) return u == "pet" and "Grunt" or "Me" end
  local rec, fam, status = ns.PetVerdict("Survival")
  if status ~= "other" or rec.picks[1] ~= "Wolf" then error("verdict " .. tostring(status)) end
  UnitCreatureFamily = function() return "Cat" end
  local _, _, st2 = ns.PetVerdict("Beast Mastery")
  if st2 ~= "best" then error("cat for BM should be best") end
  -- the page follows your own spec, even while the browser shows another class
  local saveActive = ns.GetActiveSpec
  ns.GetActiveSpec = function() return "HUNTER", "Beast Mastery" end
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.listMode = "MAGE", "Fire", "pet"
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  ns.RefreshBrowser()
  local text = f.previewPane.text:GetText() or ""
  ns.GetActiveSpec = saveActive
  if not (f.previewPane:IsShown() and text:find("Cat or Raptor", 1, true) and text:find("the top pick", 1, true)) then error("pet page wrong") end
  local saveUC = UnitClass
  UnitClass = function() return "Mage", "MAGE" end   -- playing a mage
  ns.char.listMode = "pet"
  ns.RefreshBrowser()
  if ns.char.listMode ~= "ranked" then error("pet tab stayed for a mage player") end
  UnitClass = saveUC
  UnitCreatureFamily = nil
end)
check("why-place tooltip talks about the item, not websites", function()
  local lines = {}
  local saveAdd = GameTooltip.AddLine
  GameTooltip.AddLine = function(_, t) table.insert(lines, tostring(t)) end
  local first = { id = 252605, slot = "Head", source = "Crafted: Leatherworking", place = 1 }
  local second = { id = 226887, slot = "Head", source = "Dungeon Set 2 quest: Saving the Best for Last", place = 2, isExtra = true,
                   why = "1% hit. In the Realistic set, the easier-to-get gear." }
  local fake = { card = { entry = { places = { first, second } } }, place = 2 }
  if not ns.PodiumWhyEnter then error("no hook (podium not built)") end
  ns.PodiumWhyEnter(fake)
  GameTooltip.AddLine = saveAdd
  local all = table.concat(lines, "\n")
  for _, bad in ipairs({ "conquestcapped", "wowtbc", "guide", "Realistic set", "Ranked" }) do
    if all:find(bad, 1, true) then error("mentions " .. bad .. ":\n" .. all) end
  end
  if not all:find("quest reward", 1, true) then error("no reason given:\n" .. all) end
end)
check("no item shows twice in a slot, for any spec or faction", function()
  local saved = UnitFactionGroup
  for _, fac in ipairs({ "Alliance", "Horde" }) do
    UnitFactionGroup = function() return fac end
    for _, cls in ipairs(ns.ClassOrder) do for _, sp in ipairs(ns.GetSpecsForClass(cls)) do
      local seen = {}
      for _, r in ipairs(ns.GetRankedRows(ns.GetGuide(cls, sp, 1))) do
        local k = r.slot .. ":" .. r.id
        if seen[k] then UnitFactionGroup = saved; error(fac .. " " .. cls .. " " .. sp .. ": " .. k .. " twice") end
        seen[k] = true
      end
    end end
  end
  UnitFactionGroup = saved
end)
check("every quest has a start, every recipe a source", function()
  for name, givers in pairs(ns.Quests) do
    if #givers == 0 then error("no start for " .. name) end
    for _, g in ipairs(givers) do if g[2] == "TBD" then error("TBD start for " .. name) end end
  end
  for id, c in pairs(ns.Crafting) do
    if c.recipe and not c.from and not c.recipe:find("trainer") then error("no source for " .. id .. " " .. c.recipe) end
  end
  for _, id in ipairs({ 274273, 273602 }) do
    if not ns.QuestsInSource(ns.Crafting[id].from) then error("recipe quest not linked for " .. id) end
  end
end)
check("no gold-selling or boosting sites in shipped files", function()
  local banned = { "conquestcapped", "lfcarry", "overgear", "skycoach", "boostroom", "leprestore", "expcarry", "frostyboost", "playhub", "timesaver", "gamingcy", "boostingmarket", "metaroad", "mmonster", "virtgold" }
  local files = { "ForeverBestInSlot.toc", "CHANGELOG.md", "README.md" }
  for line in io.lines("ForeverBestInSlot.toc") do
    line = line:gsub("\r", "")
    if not line:match("^#") and line:match("%.lua$") then table.insert(files, (line:gsub("\\", "/"))) end
  end
  for _, f in ipairs(files) do
    local fh = io.open(f); local text = fh and fh:read("a"):lower() or ""; if fh then fh:close() end
    for _, b in ipairs(banned) do
      if text:find(b, 1, true) then error(f .. " mentions " .. b) end
    end
  end
end)
check("Tier List tab: every spec once per role, with its date", function()
  local seen = {}
  for _, role in ipairs(ns.TierList.roles) do
    local inRole = {}
    for _, tier in ipairs(role.tiers) do
      if not tier[1]:match("^[SABCDF]$") then error("bad tier " .. tostring(tier[1])) end
      for _, key in ipairs(tier[2]) do
        local cls, spec = key:match("^([A-Z]+):(.+)$")
        if not (cls and ns.GetGuide(cls, spec, 1)) then error("unknown spec " .. key) end
        if inRole[key] then error(key .. " twice in " .. role.role) end
        inRole[key] = true; seen[key] = true
      end
    end
  end
  local n = 0; for _ in pairs(seen) do n = n + 1 end
  if n ~= 28 then error("tier list covers " .. n .. " of 28 specs") end
  ns.char.listMode = "tiers"
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  ns.RefreshBrowser()
  local tp = f.tierPane
  if not (tp and tp:IsShown() and not f.previewPane:IsShown()) then error("tier pane not shown") end
  if not (tp.head:GetText() or ""):find("Last updated: " .. ns.TierList.updated, 1, true) then error("no date on the tier list") end
  local cards, tiles = 0, 0
  for _, c in ipairs(tp.cards or {}) do if c:IsShown() then cards = cards + 1
    for _, t in ipairs(c.tiles) do if t:IsShown() then tiles = tiles + 1 end end end end
  if cards ~= 11 or tiles ~= 28 then error("tier cards " .. cards .. ", specs " .. tiles) end
  if not (tp.dates:GetText() or ""):find("How current the lists are", 1, true) then error("no dates under the tiers") end
  -- the specs keep the list's order
  local first = ns.TierList.roles[1].tiers[1][2][1]
  if (tp.cards[1].tiles[1].class .. ":" .. tp.cards[1].tiles[1].spec) ~= first then error("1st tile isn't the list's first spec") end
  -- clicking a spec opens its gear
  local tile = tp.cards[1].tiles[1]
  tile.__scripts.OnClick(tile)
  if not (ns.char.listMode == "ranked" and ns.char.selectedClass == tile.class and ns.char.selectedSpec == tile.spec) then error("click doesn't open gear") end
  if tp:IsShown() then error("tier pane still showing over the gear") end
  ns.char.listMode = "tiers"; ns.RefreshBrowser()
  ns.char.listMode = "about"; ns.RefreshBrowser()
  local about = f.previewPane.about
  for i, l in ipairs(ns.DataInfo.lists) do
    if not (about.what[i]:GetText() == l.what and about.when[i]:GetText() == l.date) then error("About has no date for " .. l.what) end
  end
  if not (f.dataStamp and (f.dataStamp:GetText() or ""):find("Updated", 1, true)) then error("no date stamp under the list") end
  ns.char.listMode = "ranked"; ns.RefreshBrowser()
end)
check("Tier List fills the window even before the game has sized its page", function()
  local f = _G.ForeverBiSFrame
  local tp = f.tierPane
  local ow, oh = f:GetWidth(), f:GetHeight()
  local real = tp.scroll.GetWidth
  tp.scroll.GetWidth = function() return 0 end   -- what the game says on the first draw
  ns.char.listMode = "tiers"
  local bad
  for _, w in ipairs({ 1114, 800 }) do
    f:SetSize(w, 600); ns.RefreshBrowser()
    local want = w - 50
    for what, got in pairs({ page = tp.child:GetWidth(), tiers = tp.cards[1]:GetWidth() }) do
      if got ~= want then bad = what .. " is " .. tostring(got) .. " wide in a " .. w .. " window, expected " .. want end
    end
  end
  tp.scroll.GetWidth = real
  f:SetSize(ow, oh); ns.char.listMode = "ranked"; ns.RefreshBrowser()
  if bad then error(bad) end
end)
check("About tab with patch notes (and they match CHANGELOG.md)", function()
  local first = io.open("CHANGELOG.md"):read("a"):match("\n## ([^\n]+)")
  if not (ns.PatchNotes and ns.PatchNotes[1] and ns.PatchNotes[1].version == first) then
    error("Data/PatchNotes.lua is out of date: run python3 tools/gen_patchnotes.py")
  end
  ns.char.listMode = "about"
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  ns.RefreshBrowser()
  local v = f.previewPane.about
  if not (f.previewPane:IsShown() and v:IsShown() and v.rows[1].name:GetText() == first) then error("about page wrong") end
  -- the newest version is open; a click closes it, and opens an older one
  local function notes() local n = 0; for _, fs in ipairs(v.notes) do if fs:IsShown() then n = n + 1 end end return n end
  if notes() ~= #ns.PatchNotes[1].notes then error(notes() .. " notes shown") end
  v.rows[1].__scripts.OnClick(v.rows[1])
  if notes() ~= 0 then error("the newest version didn't close") end
  v.rows[3].__scripts.OnClick(v.rows[3])
  if notes() ~= #ns.PatchNotes[3].notes then error("the older version didn't open") end
  v.rows[3].__scripts.OnClick(v.rows[3]); v.rows[1].__scripts.OnClick(v.rows[1])
  v.more.__scripts.OnClick(v.more)
  if #v.rows ~= #ns.PatchNotes then error("not every version is listed") end
  v.more.__scripts.OnClick(v.more)
  for i, r in ipairs(v.rows) do if r:IsShown() ~= (i <= 7) then error("row " .. i .. " wrong after Show fewer") end end
  -- its own page only: gone on the others
  ns.char.listMode = "ranked"; ns.RefreshBrowser()
  if v:IsShown() then error("about page left over on the Gear tab") end
end)
check("hunters: a Two Hand group next to one-handers (and the reverse)", function()
  UnitFactionGroup = function() return "Alliance" end
  local g = ns.GetGuide("HUNTER", "Marksmanship", 1)
  local rows = ns.GetRankedRows(g)
  local th, mh
  for _, r in ipairs(rows) do
    if r.slot == "Two Hand" and not r.isAlt and not th then th = r end
    if r.slot == "Main Hand" and r.place == 1 then mh = r end
  end
  if not th or th.id ~= 279910 or th.weaponChoice then error("Marksmanship two-hander is not the main pick") end
  if not mh or mh.id ~= 280021 or not mh.weaponChoice or mh.isAlt then error("no one-hand group for Marksmanship") end
  -- the groups sit with the other weapons, before Ranged
  local posTH, posR
  for i, r in ipairs(rows) do if r == th then posTH = i end if r.slot == "Ranged" and not posR then posR = i end end
  if not (posR and posTH < posR) then error("Two Hand group not before Ranged") end
  local posMH; for i, r in ipairs(rows) do if r == mh then posMH = i end end
  if not (posMH < posR) then error("one-hand group not before Ranged") end
  local mage = ns.GetRankedRows(ns.GetGuide("MAGE", "Fire", 1))
  for _, r in ipairs(mage) do if r.weaponChoice then error("non-hunters get weapon groups") end end
end)
check("pet training check", function()
  UnitExists = function(u) return u == "pet" end
  local saveLevel = UnitLevel
  UnitLevel = function(u) return u == "pet" and 58 or 60 end
  GetPetLoyalty = function() return "Loyalty Level 5 (Faithful)" end
  GetPetHappiness = function() return 3 end
  GetPetTrainingPoints = function() return 250, 230 end
  local spells = { { "Bite", "Rank 7" }, { "Claw", "Rank 6" }, { "Furious Howl", "Rank 4" }, { "Growl", "Rank 7" },
                   { "Natural Armor", "Rank 10" }, { "Great Stamina", "Rank 4" } }
  UnitCreatureFamily = function() return "Cat" end
  HasPetSpells = function() return #spells end
  BOOKTYPE_PET = "pet"
  GetSpellBookItemName = function(i) return spells[i][1], spells[i][2] end
  local c = ns.PetTrainingCheck()
  local all = table.concat(c.lines, "\n")
  for _, want in ipairs({ "level it to 60", "Faithful", "20 training points unspent", "Claw rank 6: rank 7 from Mongress",
                          "Bite rank 7: the best rank", "unlearn some armor", "Great Stamina rank 4: buy rank 10 from a Pet Trainer" }) do
    if not all:find(want, 1, true) then error("missing: " .. want .. "\n" .. all) end
  end
  if c.issues ~= 6 then error("issues " .. c.issues .. "\n" .. all) end
  UnitCreatureFamily = nil
  UnitExists, GetPetLoyalty, GetPetHappiness, GetPetTrainingPoints, HasPetSpells, GetSpellBookItemName = nil, nil, nil, nil, nil, nil
  UnitLevel = saveLevel
end)
check("sources show how much currency you have", function()
  C_CurrencyInfo = { GetCurrencyListSize = function() return 1 end,
    GetCurrencyListInfo = function() return { name = "Merchant's Favor", quantity = 130 } end }
  local saveCount = C_Item.GetItemCount
  C_Item.GetItemCount = function(what) if what == "Tarnished Undermine Real" then return 40 end return 0 end
  local a = ns.AnnotateCost("Pix Xizzix (Booty Bay): 75 Tarnished Undermine Real")
  local b = ns.AnnotateCost("Vendor: Beneris / Alynsia (120 Merchant's Favor)")
  C_Item.GetItemCount = saveCount; C_CurrencyInfo = nil
  if not a:find("have 40", 1, true) or not a:find("ffd100", 1, true) then error("reals: " .. a) end
  if not b:find("have 130", 1, true) or not b:find("33ff33", 1, true) then error("favor: " .. b) end
end)
check("gear notes drop stats the tooltip already shows", function()
  local cases = {
    { "1% hit", nil }, { "Agility +8", nil }, { "1.5% hit", nil }, { "7 defense", nil },
    { "Spell power +6, armor +40", nil }, { "+6 Intellect, +5 Spirit", nil },
    { "Best quiver (bows, crossbows), 15% ranged attack speed", "Best quiver (bows, crossbows)" },
    { "tank version", "tank version" }, { "Lasts through death", "Lasts through death" },
    { "dual-wield option", "dual-wield option" }, { "Crusader proc: heal and +100 Strength", "Crusader proc: heal and +100 Strength" },
  }
  for _, c in ipairs(cases) do
    local got = ns.NoteWithoutStats(c[1])
    if got ~= c[2] then error(c[1] .. " -> " .. tostring(got)) end
  end
end)
check("celebration when a slot becomes done; holiday button", function()
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  local burst = 0
  local save = ns.Celebrate
  ns.Celebrate = function() burst = burst + 1 end
  ns._celebrateIfNewlyDone("k1", false, f)
  ns._celebrateIfNewlyDone("k1", true, f)    -- newly done: celebrate
  ns._celebrateIfNewlyDone("k1", true, f)    -- still done: no repeat
  ns._celebrateIfNewlyDone("k2", true, f)    -- first sight already done: no burst
  ns.Celebrate = save
  if burst ~= 1 then error("bursts " .. burst) end
  if not f.holidayButton then error("no holiday button") end
  local before = ns.db.holidayTheme
  f.holidayButton:GetScript("OnClick")(f.holidayButton, "LeftButton")
  if ns.db.holidayTheme == before then error("holiday button did nothing") end
  f.holidayButton:GetScript("OnClick")(f.holidayButton, "RightButton")
  if ns.db.holidayTheme ~= "auto" then error("right-click not auto") end
  pcall(ns.Celebrate, f)   -- runs without errors in the mock
end)
check("patch notes say what changed, not just \"Fixed\"", function()
  local function is(note, want)
    local got = ns.PatchNoteText(note):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    if got ~= want then error(got) end
  end
  is("**Fixed:** the list was from wowtbc.gg v1. It's gone.", "Fixed: The list was from wowtbc.gg v1.")
  is("**Fixed (controller):** type `/reload`.", "Fixed (controller): Type /reload.")
  is("**Off by default.** Turn it on in Settings. More.", "Off by default. Turn it on in Settings.")
  is("**Icons have a border**, and a bar. More.", "Icons have a border, and a bar.")
  is("**LB and RB switch tabs,** with buttons. More.", "LB and RB switch tabs, with buttons.")
  is("Tooltips now show the drop chance. More text here.", "Tooltips now show the drop chance.")
  for _, v in ipairs(ns.PatchNotes) do
    for _, n in ipairs(v.notes) do
      local title, text = ns.PatchNoteParts(n)
      if not text or #text < 15 then error(v.version .. ": \"" .. (title or "?") .. "\" doesn't say what changed") end
      if (text .. (title or "")):find("[*`]") then error(v.version .. ": markup left in: " .. text) end
    end
  end
  if ns.PatchSummary({ notes = { "**Fixed:** a b.", "**Tab, redone:** c d.", "**Fixed (x):** e f." } }) ~= "2 fixes, Tab" then error("summary") end
end)
check("where to get it: one fact per line on Enchants / Consumables", function()
  local a = ns.SourceLines("Vendor: Beneris / Alynsia (120 Merchant's Favor)")
  if not a:find("Alynsia\n", 1, true) or not a:find("120 Merchant's Favor", 1, true) then error(a) end
  local b = ns.SourceLines("Quest: Libram of Voracity (Burning Steppes)")
  if not b:find("Voracity\n", 1, true) then error(b) end
  if ns.SourceLines("Leatherworking") ~= "Leatherworking" then error("plain changed") end
  ns.char.listMode = "enchants"; ns.RefreshBrowser(); ns.char.listMode = "ranked"; ns.RefreshBrowser()
end)
check("holiday season starts the day before Thanksgiving", function()
  if ns.HolidayStartDay(2026) ~= 25 then error("2026: " .. ns.HolidayStartDay(2026)) end   -- Thanksgiving Nov 26
  if ns.HolidayStartDay(2027) ~= 24 then error("2027: " .. ns.HolidayStartDay(2027)) end   -- Thanksgiving Nov 25
  if ns.HolidayStartDay(2028) ~= 22 then error("2028: " .. ns.HolidayStartDay(2028)) end   -- Thanksgiving Nov 23
end)
check("resize corner: follows the mouse, stays on screen; /bis reset", function()
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  local grip = f.resizeGrip
  if not grip then error("no resize grip") end
  local sw, sh, sr = UIParent.GetWidth, UIParent.GetHeight, UIParent.GetRight
  UIParent.GetWidth = function() return 1920 end
  UIParent.GetHeight = function() return 1080 end
  UIParent.GetRight = function() return 1920 end
  local cx, cy, down = 1000, 300, true
  GetCursorPosition = function() return cx, cy end
  IsMouseButtonDown = function() return down end
  grip:GetScript("OnMouseDown")(grip, "LeftButton")
  cx, cy = 50000, -50000                       -- yank the mouse far off screen
  grip:GetScript("OnUpdate")(grip, 0.02)
  local w, h = f:GetWidth(), f:GetHeight()
  down = false
  grip:GetScript("OnUpdate")(grip, 0.02)        -- button released anywhere: sizing stops
  if grip:GetScript("OnUpdate") then error("still sizing after release") end
  local maxW = UIParent:GetWidth() - 20
  if w > 1500 or w > maxW then error("grew past the screen: " .. w) end
  ns.ResetWindow()
  UIParent.GetWidth, UIParent.GetHeight, UIParent.GetRight = sw, sh, sr
  if ns.db.windowWidth then error("reset kept the saved size") end
end)
check("controller: key bindings and ConsolePort cursor", function()
  if not (BINDING_NAME_FOREVERBIS_TOGGLE and ForeverBiS_Toggle and ForeverBiS_Raid and ForeverBiS_Reset) then error("bindings missing") end
  local xml = io.open("Bindings.xml"):read("a")
  for _, n in ipairs({ "FOREVERBIS_TOGGLE", "FOREVERBIS_RAID", "FOREVERBIS_RESET" }) do
    if not xml:find('name="' .. n .. '"', 1, true) then error("Bindings.xml lacks " .. n) end
  end
  local got = {}
  _G.ConsolePort = { AddInterfaceCursorFrame = function(_, f) table.insert(got, f) end }
  ns.RegisterGamepadFrame(_G.ForeverBiSFrame)
  _G.ConsolePort = nil
  if got[1] ~= _G.ForeverBiSFrame then error("not registered with ConsolePort") end
  ns.RegisterGamepadFrame(_G.ForeverBiSFrame)   -- no ConsolePort: does nothing
end)
check("shift-click puts a fresh link in chat", function()
  local sentLink
  local saveInfo = C_Item.GetItemInfo
  C_Item.GetItemInfo = function(id) return "Thing", "|cff0070dd|Hitem:" .. id .. "::::::::60:::::|h[Thing]|h|r" end
  IsModifiedClick = function(what) return what == "CHATLINK" end
  ChatEdit_InsertLink = function(l) sentLink = l; return true end
  ns.ItemClick(18680, "|cff0070dd|Hitem:18680|h[Old]|h|r")
  C_Item.GetItemInfo = saveInfo; IsModifiedClick = nil; ChatEdit_InsertLink = nil
  if not sentLink or not sentLink:find("[Thing]", 1, true) then error("used the old link: " .. tostring(sentLink)) end
  -- an item this client hasn't loaded yet (new raid loot): linked once it loads
  sentLink = nil
  local loaded = false
  C_Item.GetItemInfo = function(id) if loaded then return "Raid Thing", "|cffa335ee|Hitem:" .. id .. "::::::::60:::::|h[Raid Thing]|h|r" end end
  local waiting
  local savedItem = _G.Item
  _G.Item = { CreateFromItemID = function(_, id) return { ContinueOnItemLoad = function(_, cb) waiting = cb end } end }
  IsModifiedClick = function(what) return what == "CHATLINK" end
  ChatEdit_InsertLink = function(l) sentLink = l; return true end
  ns.ItemClick(278489, nil)
  IsModifiedClick = function() return false end   -- shift already let go when the item arrives
  loaded = true
  if waiting then waiting() end
  C_Item.GetItemInfo = saveInfo; IsModifiedClick = nil; ChatEdit_InsertLink = nil; _G.Item = savedItem
  if not sentLink or not sentLink:find("[Raid Thing]", 1, true) then error("uncached item not linked: " .. tostring(sentLink)) end
end)
check("boss tips: every raid boss listed, tips kept short", function()
  local want = { ["Onyxia's Lair"] = 3, ["Barrow Deeps"] = 9, ["Hyjal Summit"] = 13 }
  for raid, n in pairs(want) do
    local list = ns.BossTips[raid]
    if not list or #list ~= n then error(raid .. ": " .. (list and #list or 0) .. " entries, want " .. n) end
    for _, b in ipairs(list) do
      if #b < 2 then error(b[1] .. " has no tip") end
      for k = 2, #b do if #b[k] > 240 then error(b[1] .. ": tip too long to scan") end end
    end
  end
end)
check("tab bar: Professions and About stay clickable (not greyed out)", function()
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.listMode = "HUNTER", "Marksmanship", "ranked"
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  ns.RefreshBrowser()
  for _, name in ipairs({ "Professions", "About", "Bosses", "Tier List", "Enchants", "Consumables" }) do
    local found
    for i = 1, 12 do
      local t = _G["ForeverBiSFrameTab" .. i]
      if t and t:GetText() == name then found = t end
    end
    if not found then error("no tab " .. name) end
    if found.styled == true and found.styleEnabled ~= true then error(name .. " tab greyed out") end
  end
end)
check("under 60: Leveling tab first, time to 60, Raid Check and Bosses wait", function()
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  local function tab(name)
    for i = 1, 12 do local t = _G["ForeverBiSFrameTab" .. i]; if t and t:GetText() == name then return t end end
    error("no tab " .. name)
  end
  -- level 60: no Leveling tab
  ns.char.listMode = "ranked"; ns.RefreshBrowser()
  if tab("Leveling"):IsShown() then error("Leveling tab shown at 60") end
  local sL, sX, sM, sA, sR = UnitLevel, UnitXP, UnitXPMax, UnitIsAFK, GetXPExhaustion
  local lvl, xp = 34, 30000
  local ok, err = pcall(function()
  UnitLevel = function() return lvl end
  UnitXP = function() return xp end
  UnitXPMax = function() return ns.XP_TO_LEVEL[lvl] end
  UnitIsAFK = function() return false end
  GetXPExhaustion = function() return 5000 end
  ns.char.leveling, ns.char.levelingSeen = nil, nil
  ns.RefreshBrowser()
  if ns.char.listMode ~= "leveling" then error("first open under 60 not on Leveling: " .. tostring(ns.char.listMode)) end
  if not tab("Leveling"):IsShown() then error("Leveling tab hidden") end
  if tab("Raid Check").styleEnabled ~= false then error("Raid Check not greyed") end
  if tab("Bosses").styleEnabled ~= false then error("Bosses not greyed") end
  if tab("Gear").styleEnabled ~= true then error("Gear greyed") end
  local v = f.previewPane.lvl
  if not (v and v:IsShown()) then error("no leveling dashboard") end
  local titles = {}
  for _, c in ipairs(v.cards) do if c:IsShown() then table.insert(titles, c.title:GetText()) end end
  if table.concat(titles, ",") ~= "Level 35,Riding at 40,Level 50,Level 60" then error("cards " .. table.concat(titles, ",")) end
  if not v.levelBar.label:GetText():find("rested 5,000", 1, true) then error("rested not on the bar: " .. v.levelBar.label:GetText()) end
  if v.pace.value:GetText() ~= "a typical pace" then error("pace before data: " .. v.pace.value:GetText()) end
  -- kill XP from the combat XP line; exploration XP isn't a kill
  ns.FireEvent("CHAT_MSG_COMBAT_XP_GAIN", "Highland Strider dies, you gain 1,167 experience. (+83 exp Rested bonus)")
  ns.FireEvent("CHAT_MSG_COMBAT_XP_GAIN", "Discovered Hammerfall: 450 experience gained")
  if ns.lastKillXP ~= 1167 then error("kill XP " .. tostring(ns.lastKillXP)) end
  -- typical pace from 34: the curve's 1-60 total is about 150 hours
  local typ = ns.LevelingTimeTo(60, 1)
  if typ < 60 * 3600 or typ > 95 * 3600 then error("typical 34-60 " .. typ / 3600) end
  -- before live data: the pace comes from finished levels (the first timed one is skipped)
  ns.char.leveling.levelSec = { [31] = 600, [32] = ns.XP_TO_LEVEL[32] / (ns.TypicalXPRate(32) * 1.5) * 3600, [33] = ns.XP_TO_LEVEL[33] / (ns.TypicalXPRate(33) * 1.5) * 3600 }
  local hp, hm = ns.LevelingPace()
  if hm ~= "levels" or math.abs(hp - 1.5) > 0.05 then error("pace from levels " .. tostring(hp) .. " " .. tostring(hm)) end
  ns.RefreshBrowser()
  if not v.days:GetText():find("recent levels", 1, true) then error("days line: " .. v.days:GetText()) end
  ns.char.leveling.levelSec = {}
  -- 40 minutes at twice the typical rate, with a level-up in the middle
  xp = 50000
  for i = 1, 240 do
    xp = xp + ns.TypicalXPRate(lvl) * 2 * 10 / 3600
    if xp >= ns.XP_TO_LEVEL[lvl] then xp = xp - ns.XP_TO_LEVEL[lvl]; lvl = lvl + 1 end
    ns.LevelingTick(10)
  end
  if lvl ~= 35 then error("test should level up once: " .. lvl) end
  local pace, measured = ns.LevelingPace()
  if not measured or pace < 1.8 or pace > 2.2 then error("pace " .. tostring(pace)) end
  -- half an hour in town (resting, no XP) doesn't drag the pace down
  local sRest = IsResting
  IsResting = function() return true end
  for i = 1, 180 do ns.LevelingTick(10) end
  IsResting = sRest
  local pace2 = ns.LevelingPace()
  if math.abs(pace2 - pace) > 0.05 then error("town time lowered pace " .. pace .. " -> " .. pace2) end
  -- half an hour questing out in the world with no XP, then a bulk turn-in
  -- worth an hour at twice the typical rate: the pace holds near 2, it doesn't spike
  for i = 1, 180 do ns.LevelingTick(10) end
  xp = xp + ns.TypicalXPRate(lvl) * 2 * 0.5
  for i = 1, 30 do ns.LevelingTick(10) end
  local pace3 = ns.LevelingPace()
  if pace3 < 1.6 or pace3 > 2.4 then error("bulk turn-in pace " .. pace3) end
  -- in a dungeon the game hands back "secret" values that can't be compared: the tick copes
  local SECRET = setmetatable({}, { __eq = function() error("attempt to compare a secret boolean value") end,
    __lt = function() error("attempt to compare a secret value") end, __le = function() error("attempt to compare a secret value") end })
  local sIs, sRest = issecretvalue, IsResting
  issecretvalue = function(v) return v == nil and false or rawequal(v, SECRET) end
  UnitIsAFK = function() return SECRET end
  IsResting = function() return SECRET end
  local okTick, errTick = pcall(ns.LevelingTick, 10)
  local guarded = ns.PlainValue(SECRET) == nil and ns.PlainValue(5) == 5
  issecretvalue, IsResting = sIs, sRest
  if not guarded then error("secret values aren't treated as unknown") end
  UnitIsAFK = function() return false end
  if not okTick then error("tick failed on secret values: " .. tostring(errTick)) end
  -- time spent AFK doesn't count
  UnitIsAFK = function() return true end
  local before = ns.char.leveling.levelSec[35] or 0
  ns.LevelingTick(10)
  if (ns.char.leveling.levelSec[35] or 0) ~= before then error("AFK time counted") end
  UnitIsAFK = function() return false end
  ns.RefreshBrowser()
  if not v.pace.vs:GetText():find("of typical", 1, true) then error("pace not shown: " .. tostring(v.pace.vs:GetText())) end
  local kills = v.pace.rows[4].value:GetText()
  local want = math.ceil((ns.XP_TO_LEVEL[lvl] - xp) / 1167)
  if not kills:find(tostring(want), 1, true) then error("kills to level " .. kills .. " want " .. want) end
  -- the next level shows the clock time you'd ding at
  if not v.cards[1].sub:GetText():find("by %d+:%d%d") then error("no clock time: " .. v.cards[1].sub:GetText()) end
  if not ns.ClockIn(3600):match("^%d+:%d%d") then error("clock " .. tostring(ns.ClockIn(3600))) end
  -- /played's level time feeds "This level"
  ns.FireEvent("TIME_PLAYED_MSG", 172827, 3600)
  local t, fromPlayed = ns.TimeThisLevel()
  if not fromPlayed or t < 3600 then error("time this level " .. tostring(t)) end
  if not v.side:GetText():find("Level 35", 1, true) then error("level not shown") end
  local shownRows = 0
  for _, r in ipairs(v.recent.rows) do if r.name:IsShown() then shownRows = shownRows + 1 end end
  if shownRows ~= 1 then error("recent levels rows " .. shownRows) end
  -- your other characters: the fastest one to this level, and how you compare
  local sN, sR, sC = UnitName, GetRealmName, UnitClass
  UnitName = function() return "Spunky" end
  GetRealmName = function() return "Forever" end
  UnitClass = function() return "Hunter", "HUNTER" end
  ns.db.levelHistory = { ["Grumble-Forever"] = { name = "Grumble", class = "WARRIOR", level = 60, reached = { [35] = 160000, [60] = 600000 } },
    ["Tiny-Forever"] = { name = "Tiny", class = "MAGE", level = 22, played = 90000, reached = {} } }
  ns.FireEvent("PLAYER_LEVEL_UP", 35)
  ns.FireEvent("TIME_PLAYED_MSG", 172800, 60)   -- 2 days played, 1 minute into 35
  local me = ns.LevelingEntry()
  if not (me and me.reached[35] == 172740) then error("ding /played not noted: " .. tostring(me and me.reached[35])) end
  ns.RefreshBrowser()
  local cmp = v.alts.compare:GetText()
  if not (cmp:find("Grumble", 1, true) and cmp:find("slower", 1, true)) then error("compare line: " .. cmp) end
  if not (v.alts.rows[1]:GetText():find("Grumble", 1, true) and v.alts.rows[2]:GetText():find("Tiny", 1, true)) then error("alt rows") end
  if v.alts.rows[3]:IsShown() then error("extra alt row") end
  UnitName, GetRealmName, UnitClass = sN, sR, sC
  ns.db.levelHistory = nil
  -- another tab hides the dashboard
  ns.char.listMode = "about"; ns.RefreshBrowser()
  if v:IsShown() then error("dashboard left on the About page") end
  -- the level tracker at the side of the screen
  ns.SetLevelTracker(true)
  local tr = _G.ForeverBiSLevelTracker
  if not (tr and tr:IsShown()) then error("level tracker didn't show") end
  if not tr.title:GetText():find("Level 35", 1, true) then error("tracker title " .. tostring(tr.title:GetText())) end
  local full = tr.lines:GetText()
  if not (full:find("Next level", 1, true) and full:find("Level 60", 1, true) and full:find("Kills to level", 1, true)) then error("tracker lines: " .. full) end
  tr.head.__scripts.OnClick(tr.head, "LeftButton")   -- fold
  local folded = tr.lines:GetText()
  if folded:find("Level 60", 1, true) or not folded:find("Next level", 1, true) then error("folded tracker: " .. folded) end
  tr.head.__scripts.OnClick(tr.head, "LeftButton")   -- unfold
  if not ns.db.levelTracker.shown then error("tracker setting not saved") end
  ns.char.listMode = "leveling"; ns.RefreshBrowser()
  if v.trackBtn:GetText() ~= "Hide tracker" then error("leveling tab button: " .. tostring(v.trackBtn:GetText())) end
  v.trackBtn.__scripts.OnClick(v.trackBtn)
  if tr:IsShown() or ns.db.levelTracker.shown then error("button didn't hide the tracker") end
  ns.SetLevelTracker(true)
  -- Raid Check sends you to Leveling under 60
  ns.ToggleRaidCheck()
  if ns.char.listMode ~= "leveling" then error("raid check opened under 60") end
  -- at 60 the Leveling tab goes and the page moves on
  UnitLevel = function() return 60 end
  ns.RefreshBrowser()
  if ns.char.listMode ~= "ranked" or tab("Leveling"):IsShown() then error("still leveling at 60") end
  if tab("Raid Check").styleEnabled ~= true then error("Raid Check greyed at 60") end
  ns.UpdateLevelTracker()
  if _G.ForeverBiSLevelTracker:IsShown() then error("tracker still up at 60") end
  ns.db.levelTracker = nil
  end)
  UnitLevel, UnitXP, UnitXPMax, UnitIsAFK, GetXPExhaustion = sL, sX, sM, sA, sR
  if not ok then error(err, 0) end
end)
check("mini window: drag it narrow, everything condenses, fades while moving; drag back", function()
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  local function tab(name)
    for i = 1, 12 do local t = _G["ForeverBiSFrameTab" .. i]; if t and t.__label == name then return t end end
  end
  -- remember each tab's name (the mini window blanks the labels)
  for i = 1, 12 do local t = _G["ForeverBiSFrameTab" .. i]; if t then t.__label = t:GetText() end end
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.listMode = "HUNTER", "Marksmanship", "tiers"
  f:SetSize(400, 520)
  if not ns.IsMiniWindow() then error("400 wide is not the mini window") end
  if ns.char.listMode ~= "ranked" then error("Tier List stayed open in the mini window: " .. tostring(ns.char.listMode)) end
  if tab("Tier List"):IsShown() then error("Tier List tab shown in the mini window") end
  if tab("Gear"):GetText() ~= "" then error("tab labels not icon-only: " .. tostring(tab("Gear"):GetText())) end
  if f.titleText:GetText() ~= "Forever BiS" then error("title " .. tostring(f.titleText:GetText())) end
  for _, b in ipairs(f.footerBits) do if b:IsShown() then error("footer button shown in the mini window") end end
  -- gear rows: name and buttons, no source column
  ns.RefreshBrowser()
  local shown = 0
  for _, r in ipairs(ALLFRAMES) do
    if r.__shown and type(r.source) == "table" and type(r.done) == "table" and r.source.__shown ~= nil then
      shown = shown + 1
      if r.source.__shown then error("source column in the mini window") end
    end
  end
  if shown == 0 then error("no gear rows found") end
  -- fades while moving, back when you stop
  local alpha = 1
  rawset(f, "SetAlpha", function(self, a) alpha = a end)
  rawset(f, "GetAlpha", function() return alpha end)
  ns.FireEvent("PLAYER_STARTED_MOVING")
  if alpha > 0.5 then error("didn't fade while moving: " .. alpha) end
  ns.FireEvent("PLAYER_STOPPED_MOVING")
  if alpha ~= 1 then error("didn't come back: " .. alpha) end
  -- the leveling page stacks its cards
  local sL = UnitLevel
  UnitLevel = function() return 34 end
  local ok, err = pcall(function()
    ns.char.listMode = "leveling"; ns.RefreshBrowser()
    local v = f.previewPane.lvl
    if not (v and v:IsShown()) then error("no leveling page in the mini window") end
    if v.side:IsShown() then error("level / % text sits on the headline in the mini window") end
    local sub = v.cards[1].sub:GetText() or ""
    if sub:find("XP to go", 1, true) and sub:find("by ", 1, true) then error("next level card text too long for the mini window: " .. sub) end
  end)
  UnitLevel = sL
  if not ok then error(err, 0) end
  -- bosses: no model in the mini window
  ns.char.listMode = "bosses"; ns.RefreshBrowser()
  if f.previewPane.bossView.stage:IsShown() then error("boss model shown in the mini window") end
  -- drag it wide again: the full window is back
  f:SetSize(1040, 540)
  if ns.IsMiniWindow() then error("still mini at 1040") end
  if tab("Gear"):GetText() ~= "Gear" then error("labels not back") end
  if f.titleText:GetText():find("Forever BiS", 1, true) then error("short title stayed") end
  for _, b in ipairs(f.footerBits) do if not b:IsShown() then error("footer button still hidden") end end
  ns.RefreshBrowser()
  if not f.previewPane.bossView.stage:IsShown() then error("boss model not back") end
  rawset(f, "SetAlpha", nil); rawset(f, "GetAlpha", nil)
  ns.char.listMode = "ranked"; ns.RefreshBrowser()
end)
check("Bosses tab: raid list, boss card with model, back to text pages", function()
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.listMode = "HUNTER", "Marksmanship", "bosses"
  ns.char.bossSel = nil
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  ns.RefreshBrowser()
  local v = f.previewPane.bossView
  if not v then error("no boss view") end
  local names = {}
  for _, r in ipairs(v.rows) do if r:IsShown() then table.insert(names, r.text:GetText() or "") end end
  local all = table.concat(names, "\n")
  for _, want in ipairs({ "Onyxia's Lair", "Barrow Deeps", "Hyjal Summit", "Chillhowl", "The Wild King" }) do
    if not all:find(want, 1, true) then error("list missing: " .. want) end
  end
  if all:find("Baron Rivendare", 1, true) then error("dungeon bosses still listed") end
  if #names ~= 3 + 3 + 9 + 13 then error("rows " .. #names) end
  -- default: Onyxia's Lair raid page; click its first phase
  if not (v.name:GetText() or ""):find("Onyxia", 1, true) then error("default card " .. tostring(v.name:GetText())) end
  local onyRow
  for _, r in ipairs(v.rows) do if r.raid == "Onyxia's Lair" and r.index == 2 then onyRow = r end end
  onyRow.__scripts.OnClick(onyRow)
  if not (v.tips:GetText() or ""):find("Fireballs", 1, true) then error("phase 2 tips missing") end
  if v.npcShown ~= 10184 then error("Onyxia model not set") end
  -- Umbrinoth has tips and a model
  local function click(raid, index) for _, r in ipairs(v.rows) do if r.raid == raid and r.index == index then r.__scripts.OnClick(r) return end end end
  click("Barrow Deeps", 9)
  if v.npcShown ~= 259913 or (v.tipsHead:GetText() or "") ~= "How to beat it" then error("Umbrinoth card") end
  -- a boss with no guide yet (made up here: every raid boss has tips now) says tips are coming
  local hyjal = ns.BossTips["Hyjal Summit"]
  local saved = hyjal[12]
  hyjal[12] = { saved[1], "No trusted guide covers this fight yet; tips will be added once one does." }
  click("Hyjal Summit", 12)
  local pending = v.tipsHead:GetText() or ""
  hyjal[12] = saved
  if pending ~= "Tips coming" then error("pending boss head " .. pending) end
  -- another text page on the same pane hides the boss view again
  ns.char.listMode = "about"; ns.RefreshBrowser()
  if v:IsShown() then error("boss view still shown on About") end
  ns.char.bossSel = nil
  ns.char.listMode = "ranked"; ns.RefreshBrowser()
end)
check("owned: equipped ammo pouch (newer bag slots) and bank bags", function()
  local saveInv, saveNum, saveID = GetInventoryItemID, C_Container.GetContainerNumSlots, C_Container.GetContainerItemID
  GetInventoryItemID = function(_, slot) if slot == 33 then return 2663 end end   -- Ribbly's Bandolier in a newer bag slot
  C_Container.GetContainerNumSlots = function(bag) return bag == 7 and 1 or 0 end
  C_Container.GetContainerItemID = function(bag) if bag == 7 then return 2662 end end -- Ribbly's Quiver in a bank bag
  ns.char.bankItems = {}
  ns.FireEvent("BANKFRAME_OPENED")
  ns.RefreshOwned()
  local pouch, quiver = ns.Owned[2663], ns.Owned[2662]
  ns.FireEvent("BANKFRAME_CLOSED")
  GetInventoryItemID, C_Container.GetContainerNumSlots, C_Container.GetContainerItemID = saveInv, saveNum, saveID
  ns.char.bankItems = {}
  ns.RefreshOwned()
  if pouch ~= "equipped" then error("equipped pouch: " .. tostring(pouch)) end
  if quiver ~= "bank" then error("bank quiver: " .. tostring(quiver)) end
end)
check("raid check: enchant hover shows materials and source", function()
  local id
  for k, c in pairs(ns.Crafting) do if c.mats and #c.mats > 0 and c.from then id = k break end end
  local lines = {}
  local saveAdd, saveDbl = GameTooltip.AddLine, GameTooltip.AddDoubleLine
  GameTooltip.AddLine = function(_, t) table.insert(lines, tostring(t)) end
  GameTooltip.AddDoubleLine = function(_, a, b) table.insert(lines, tostring(a) .. " | " .. tostring(b)) end
  ns.EnchantTooltip(UIParent, { slot = "Neck", enchantID = id, note = "Agility +5" })
  GameTooltip.AddLine, GameTooltip.AddDoubleLine = saveAdd, saveDbl
  local all = table.concat(lines, "\n")
  if not (all:find("Materials", 1, true) and all:find("have ", 1, true) and all:find("Gives: Agility +5", 1, true)) then error(all) end
end)
check("Profession guides load inside Best In Slot without touching its names", function()
  local before = {}
  for k, v in pairs(ns) do before[k] = v end
  for line in io.lines("ForeverBestInSlot.toc") do
    if line:match("^Campfire\\.*%.lua$") then
      local path = line:gsub("\\", "/")
      local chunk = assert(load(io.open(path):read("a"), "@" .. path, "t"))
      chunk("ForeverBestInSlot", ns)
    end
  end
  local cf = ns.Campfire
  if not (cf and cf.guideOrder and #cf.guideOrder == 13) then error("Campfire guides missing") end
  for k, v in pairs(before) do
    if ns[k] ~= v then error("Campfire changed Best In Slot's ns." .. k) end
  end
  if not ns.OpenProfessions then error("no Professions switch") end
end)
check("Professions tab: the guides open inside this window, not as a second one", function()
  local cf = ns.Campfire
  if cf.eventFrame and cf.eventFrame.__scripts and cf.eventFrame.__scripts.OnEvent and not (type(cf.db) == "table") then
    cf.eventFrame.__scripts.OnEvent(cf.eventFrame, "ADDON_LOADED", "ForeverBestInSlot")
  end
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  ns.char.listMode = "ranked"; ns.RefreshBrowser()
  local tab
  for i = 1, 12 do local t = _G["ForeverBiSFrameTab" .. i]; if t and (t.__label or t:GetText()) == "Professions" then tab = t end end
  if not tab then error("no Professions tab") end
  tab.__scripts.OnClick(tab)
  local pf = _G.ForeverCampfireFrame
  if ns.char.listMode ~= "professions" then error("tab didn't switch: " .. tostring(ns.char.listMode)) end
  if not f:IsShown() then error("the gear window closed") end
  if not (pf and pf:GetParent() == f and pf:IsShown()) then error("guides not inside the window") end
  if pf.gearButton:IsShown() or pf.closeButton:IsShown() or pf.titleText:IsShown() then error("second window's chrome still showing") end
  -- another tab hides the guides again
  ns.char.listMode = "ranked"; ns.RefreshBrowser()
  if pf:IsShown() then error("guides left over on the Gear tab") end
  -- /fc cooking opens this window on Professions
  f:Hide()
  cf.ShowMain("cooking")
  if not (f:IsShown() and ns.char.listMode == "professions" and pf:IsShown()) then error("/fc didn't open the window on Professions") end
  ns.char.listMode = "ranked"; ns.RefreshBrowser()
end)
check("consumables: hovering on-hand lists the materials too", function()
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.listMode, ns.char.selectedPhase = "HUNTER", "Beast Mastery", "consumables", 2
  ns.RefreshBrowser()
  local lines = {}
  local saveAdd, saveDbl = GameTooltip.AddLine, GameTooltip.AddDoubleLine
  GameTooltip.AddLine = function(_, t) table.insert(lines, tostring(t)) end
  GameTooltip.AddDoubleLine = function(_, a, b) table.insert(lines, tostring(a) .. " | " .. tostring(b)) end
  local found
  for _, r in ipairs(ALLFRAMES) do
    if type(r.stock) == "table" and type(r.craft) == "table" and r.craft.mats and #r.craft.mats > 0 and r.haveHit then
      r.haveHit.__scripts.OnEnter(r.haveHit); found = true; break
    end
  end
  GameTooltip.AddLine, GameTooltip.AddDoubleLine = saveAdd, saveDbl
  if not found then error("no consumable row with materials") end
  local all = table.concat(lines, "\n")
  if not (all:find("On hand", 1, true) and all:find("Materials", 1, true) and all:find("have ", 1, true)) then error(all) end
  ns.char.listMode = "ranked"; ns.RefreshBrowser()
end)
check("open settings + link popup", function() ns.OpenOptions(); ns.ShowLinkPopupForItem(15411) end)
check("gear tab: 1st / 2nd / 3rd place", function()
  if not _G.ForeverBiSFrame:IsShown() then ns.ToggleBrowser() end
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.listMode = "WARRIOR", "Fury", "ranked"
  ns.char.selectedSlot, ns.char.missingOnly, ns.char.hideDone = "All", false, false
  ns.char.selectedPhase = 1   -- the Pre-raid lists have 2nd / 3rd places (Icy Veins)
  local g = ns.GetGuide("WARRIOR", "Fury", 1)
  local rows = ns.GetRankedRows(g)
  local places, seen = {}, {}
  for _, r in ipairs(rows) do
    if r.place then
      places[r.slot] = math.max(places[r.slot] or 0, r.place)
      local k = r.slot .. ":" .. r.id
      if seen[k] then error("duplicate item in a slot: " .. k) end
      seen[k] = true
      if r.place > ns.MAX_PLACES then error("too many places for " .. r.slot) end
    end
  end
  if places.Shoulder ~= 3 then error("Fury shoulder should have 3 places, got " .. tostring(places.Shoulder)) end
  if places.Finger ~= 3 then error("Fury rings should have 3 places, got " .. tostring(places.Finger)) end
  -- you wear two rings: both best rings are 1st place, the extras 2nd and 3rd
  local ringMains = {}
  for _, r in ipairs(rows) do
    if r.slot == "Finger" and not r.isExtra then table.insert(ringMains, r.place) end
  end
  if #ringMains ~= 2 or ringMains[1] ~= 1 or ringMains[2] ~= 1 then
    error("both best rings should be 1st place: " .. table.concat(ringMains, ","))
  end
  -- closed slots: only the main rows; open one: its extras appear
  ns.char.showAlts = false; ns.char.expandedSlots = {}
  ns.RefreshBrowser()
  local closed = visibleRows()
  ns.char.expandedSlots.Shoulder = true
  ns.RefreshBrowser()
  local opened = visibleRows()
  if opened ~= closed + 2 then error("opening Shoulder should add 2 rows: " .. closed .. " -> " .. opened) end
  ns.char.showAlts = true
  ns.RefreshBrowser()
  local all = visibleRows()
  if all <= opened then error("2nd & 3rd ticked should show every slot's places") end
  print("   gear rows closed / one open / all:", closed, opened, all)
  ns.char.selectedPhase = nil
end)
check("seasonal themes: dates, art files, and the decorations follow the season", function()
  local function on(m, d) return ns.SeasonFor({ year = 2027, month = m, day = d }) end
  local want = { { 1, 2, "christmas" }, { 1, 3, "winter" }, { 3, 19, "winter" }, { 3, 20, "spring" }, { 6, 20, "spring" },
    { 6, 21, "summer" }, { 9, 21, "summer" }, { 9, 22, "fall" }, { 11, 23, "fall" }, { 11, 24, "christmas" }, { 12, 31, "christmas" } }
  for _, w in ipairs(want) do
    if on(w[1], w[2]) ~= w[3] then error(w[1] .. "/" .. w[2] .. " is " .. tostring(on(w[1], w[2])) .. ", want " .. w[3]) end
  end
  -- every theme's art is in Textures
  for key, th in pairs(ns.THEMES) do
    local files = { th.icon, th.wire, th.a, th.b, th.scene, th.flyer, th.places .. "1", th.places .. "2", th.places .. "3" }
    for _, f in ipairs(th.sceneLights or {}) do files[#files + 1] = f end
    for _, f in ipairs(files) do
      local h = io.open("Textures/" .. f .. ".tga", "rb")
      if not h then error(key .. ": missing Textures/" .. f .. ".tga") end
      h:close()
    end
  end
  -- picking a season: its places and decorations
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  ns.db.holidayTheme = "summer"
  if ns.ThemeKey() ~= "summer" or not ns.PlaceIcon(1):find("summer1") then error("summer places") end
  ns.RefreshBrowser()
  if not (f.holiday and f.holiday.key == "summer") then error("decorations not summer: " .. tostring(f.holiday and f.holiday.key)) end
  for _, t in ipairs(f.holiday.sceneLights) do if not t.unused then error("summer has no blinking scene lights") end end
  ns.db.holidayTheme = "fall"; ns.RefreshBrowser()
  if f.holiday.key ~= "fall" then error("decorations didn't change to fall") end
  ns.db.holidayTheme = "christmas"; ns.RefreshBrowser()
  if f.holiday.key ~= "christmas" or f.holiday.sceneLights[1].unused then error("christmas scene lights") end
  -- the header button: click turns themes off, click again follows the seasons
  f.holidayButton:GetScript("OnClick")(f.holidayButton, "LeftButton")
  if ns.db.holidayTheme ~= "off" or ns.HolidayOn() then error("click didn't turn themes off") end
  f.holidayButton:GetScript("OnClick")(f.holidayButton, "LeftButton")
  if ns.db.holidayTheme ~= "auto" or not ns.HolidayOn() then error("click didn't turn the seasons on") end
  ns.db.holidayTheme = "auto"; ns.RefreshBrowser()
end)
check("holiday theme on / off", function()
  ns.db.holidayTheme = "on"
  if not ns.HolidayOn() then error("holiday should be on") end
  if not ns.PlaceIcon(1):find("holiday1") then error("1st place should be the tree") end
  ns.RefreshBrowser()
  ns.db.holidayTheme = "off"
  if ns.HolidayOn() or not ns.PlaceIcon(2):find("place2") then error("holiday should be off") end
  ns.RefreshBrowser()
  ns.db.holidayTheme = "auto"
end)
check("gear tab: quiver / ammo follow the bow or gun", function()
  local function quiverPlaces(g)
    local out = {}
    for _, r in ipairs(ns.GetRankedRows(g)) do
      if r.slot == "Quiver" or r.slot == "Ammo" then table.insert(out, r.slot .. r.place .. "=" .. r.id) end
    end
    return table.concat(out, " ")
  end
  local found
  for _, ph in ipairs(ns.PhaseList) do
    local g = ns.GetGuide("HUNTER", "Marksmanship", ph.id)
    if g and quiverPlaces(g) ~= "" then found = g break end
  end
  if not found then error("no hunter guide with a quiver") end
  local _GII, _GIL = GetItemInfoInstant, GetInventoryItemLink
  GetItemInfoInstant = function() return 1, "Weapon", "Bows", "INVTYPE_RANGED", 1, 2, 2 end
  local bow = quiverPlaces(found)
  GetItemInfoInstant = function() return 1, "Weapon", "Guns", "INVTYPE_RANGEDRIGHT", 1, 2, 3 end
  GetInventoryItemLink = function(_, inv) if inv == 18 then return "|Hitem:1|h" end end
  local gun = quiverPlaces(found)
  GetItemInfoInstant, GetInventoryItemLink = _GII, _GIL
  print("   bow:", bow) print("   gun:", gun)
  if bow ~= "Quiver1=19319 Quiver2=2662 Ammo1=12654" then error("bow quiver places wrong: " .. bow) end
  if gun ~= "Quiver1=19320 Quiver2=2663 Ammo1=13377" then error("gun quiver places wrong: " .. gun) end
end)

check("gear tab: Top 3 cards", function()
  if not _G.ForeverBiSFrame:IsShown() then ns.ToggleBrowser() end
  ns.char.selectedClass, ns.char.selectedSpec, ns.char.listMode = "WARRIOR", "Fury", "ranked"
  ns.char.gearView = "podium"
  ns.RefreshBrowser()
  if not _G.ForeverBiSFrame.podiumOn then error("podium view not on") end
  if visibleRows() ~= 0 then error("list rows still shown in podium view") end
  -- hovering a step explains the place
  local card = ns.PodiumCards()[1]
  for place = 1, 3 do
    local why = card.steps[place].why
    local f = why:GetScript("OnEnter")
    if not f then error("step " .. place .. " has no why tooltip") end
    f(why)
  end
  -- no icon inside the wrapped source text (it draws over the item's name)
  local skulls = 0
  for _, c in ipairs(ns.PodiumCards()) do for _, st in ipairs(c.steps) do
    if c:IsShown() and st.src:IsShown() and (st.src.__text or ""):find("|T", 1, true) then error("icon inside the source text") end
    if c:IsShown() and st.skull:IsShown() then skulls = skulls + 1 end
  end end
  if skulls == 0 then error("no boss drop shows its skull") end
  -- rings and trinkets: you wear two, so both 1st place picks show
  local pairs2 = 0
  for _, c in ipairs(ns.PodiumCards()) do
    local st = c.steps[1]
    if c:IsShown() and st.pair[2].btn:IsShown() then
      pairs2 = pairs2 + 1
      if st.btn:IsShown() then error("single and paired 1st place both shown") end
      if st.pair[1].btn.data == st.pair[2].btn.data then error("the same item twice") end
    end
  end
  if pairs2 == 0 then error("no slot shows two 1st place picks") end
  ns.db.holidayTheme = "on"; ns.RefreshBrowser(); ns.SantaFlyBy(); ns.db.holidayTheme = "auto"
  ns.char.gearView = "list"
  ns.RefreshBrowser()
  if _G.ForeverBiSFrame.podiumOn or visibleRows() == 0 then error("list view didn't come back") end
end)

check("resizing: pages follow the window, no column headers on them", function()
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  local ow, oh = f:GetWidth(), f:GetHeight()
  local pages = { { "about", f.previewPane }, { "tiers", f.tierPane }, { "bosses" }, { "raid" } }
  for _, p in ipairs(pages) do
    f:SetSize(1000, 540)
    ns.char.listMode = p[1]; ns.RefreshBrowser()
    for _, w in ipairs({ 960, 1300, 700, 1200 }) do
      f:SetSize(w, 540)
      for k, h in pairs(f.headers) do if h:IsShown() then error(p[1] .. ": header '" .. k .. "' shows at " .. w) end end
      local got = p[2] and p[2].child:GetWidth()
      if got and (got < w - 70 or got > w) then error(p[1] .. ": page is " .. got .. " wide in a " .. w .. " window") end
    end
  end
  -- the Tier List comes back after a trip through the mini window
  f:SetSize(1000, 540); ns.char.listMode = "tiers"; ns.RefreshBrowser()
  f:SetSize(400, 400); if ns.char.listMode ~= "ranked" then error("Tier List shown in mini") end
  f:SetSize(1000, 540); if ns.char.listMode ~= "tiers" then error("Tier List didn't come back") end
  ns.char.listMode = "ranked"; f:SetSize(ow, oh); ns.RefreshBrowser()
end)

check("professions: every size, tab and view, in any order", function()
  local f, cf = _G.ForeverBiSFrame, ns.Campfire
  if not f:IsShown() then ns.ToggleBrowser() end
  local ow, oh = f:GetWidth(), f:GetHeight()
  cf.db.showAll = true
  ns.char.listMode = "professions"; ns.RefreshBrowser()
  local pf = _G.ForeverCampfireFrame
  local sizes = { small = { 390, 330 }, tall = { 390, 700 }, wide = { 950, 520 } }
  local seen = 0
  for _, key in ipairs({ "fishcook", "alchemy", "camp" }) do
    for a in pairs(sizes) do for b in pairs(sizes) do
      for _, size in ipairs({ a, b, a }) do
        pf:SetSize(sizes[size][1], sizes[size][2])   -- (the mock's docked frame doesn't follow the window)
        cf.ShowMain(key)
        if not pf:IsShown() then error("guides not shown") end
        cf.NavView(); cf.NavView(); cf.NavNow(); cf.ToggleShop(); cf.UpdateMain(); cf.ToggleShop(); cf.UpdateMain()
        seen = seen + 1
      end
    end end
  end
  if seen ~= 81 then error("only " .. seen .. " layouts checked") end
  cf.db.showAll = false
  ns.char.listMode = "ranked"; f:SetSize(ow, oh); ns.RefreshBrowser()
end)
check("about page: shows the release's version number", function()
  -- The packager swaps its version keyword for the real number in every file, so
  -- code that compares with the keyword itself ends up comparing with the release.
  for line in io.lines("ForeverBestInSlot.toc") do
    local path = line:gsub("\r", ""):gsub("\\", "/")
    if path:match("^[^#].*%.lua$") then
      local file = assert(io.open(path, "rb")); local src = file:read("a"); file:close()
      if src:find("@project%-version@") then error(path .. " holds the packager's version keyword") end
    end
  end
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  local old, oldMode, version = C_AddOns, ns.char.listMode, nil
  C_AddOns = setmetatable({ GetAddOnMetadata = function() return version end }, { __index = old })
  ns.char.listMode = "about"
  for v, want in pairs({ ["1.15.0"] = "version 1.15.0", ["@project" .. "-version@"] = "version development build" }) do
    version = v; ns.RefreshBrowser()
    if not f.previewPane.about.version:GetText():lower():find(want, 1, true) then error("expected: " .. want) end
  end
  C_AddOns = old
  ns.char.listMode = oldMode; ns.RefreshBrowser()
end)

check("the mouse resting on any button while the window refreshes", function()
  local f, cf = _G.ForeverBiSFrame, ns.Campfire
  if not f:IsShown() then ns.ToggleBrowser() end
  cf.db.showAll = true   -- every profession's tab, learned or not
  local oldMode = ns.char.listMode
  local buttons = 0
  for _, mode in ipairs({ "professions", "ranked", "tiers", "about" }) do
    ns.char.listMode = mode; ns.RefreshBrowser()
    for i = 1, #ALLFRAMES do
      local b = ALLFRAMES[i]
      if b.__scripts.OnLeave and b.__scripts.OnClick and b:IsShown() then
        HOVERED = b; buttons = buttons + 1
        local ok, err = pcall(function() ns.RefreshBrowser(); if mode == "professions" then cf.UpdateMain() end end)
        HOVERED = nil
        if not ok then error(mode .. " tab: " .. tostring(err):sub(1, 200)) end
      end
    end
  end
  if buttons < 20 then error("only " .. buttons .. " buttons tried") end
  -- guides for professions you haven't learned stay clickable, to plan ahead
  ns.char.listMode = "professions"; ns.RefreshBrowser()
  for _, b in ipairs(ALLFRAMES) do
    if b.styled == true and b.icon and b.text and b:IsShown() and not b:IsEnabled() then error("a profession tab can't be clicked") end
  end
  cf.db.showAll = false
  ns.char.listMode = oldMode; ns.RefreshBrowser()
end)

-- The game's gamepad interface: an addon that opens one of the game's menus or
-- windows gets its next protected call blocked, until a reload.
check("gamepad interface: no game menu, settings or quest log is opened", function()
  local f = _G.ForeverBiSFrame
  if not f:IsShown() then ns.ToggleBrowser() end
  local game = {}
  local function trap(name) return function() table.insert(game, name) end end
  local sM, sS, sQ, sG = MenuUtil, Settings.OpenToCategory, QuestMapFrame_OpenToQuestDetails, InputUtil
  MenuUtil = { CreateContextMenu = trap("menu") }
  Settings.OpenToCategory = trap("settings")
  QuestMapFrame_OpenToQuestDetails = trap("quest log")
  local gamepad = true
  InputUtil = { IsGamepadUIEnabled = function() return gamepad end }
  local ok, err = pcall(function()
    local c = ns.char
    c.listMode, c.selectedClass, c.selectedSpec, c.selectedSlot = "ranked", "HUNTER", ns.GetSpecsForClass("HUNTER")[1], "All"
    c.selectedPhase, c.previewPhase = nil, nil
    ns.RefreshBrowser()
    local function button(text)
      for _, b in ipairs(ALLFRAMES) do
        if b.__shown ~= nil and b.__scripts.OnClick and b.styleArrow and (b:GetText() or ""):lower():find(text:lower(), 1, true) then return b end
      end
      error("no button " .. text)
    end
    local function pick(b, want)
      b:GetScript("OnClick")(b, "LeftButton")
      local m = _G.ForeverBiSMenu
      if not (m and m:IsShown()) then error("no menu from " .. b:GetText()) end
      for _, r in ipairs(m.rows) do
        if r:IsShown() and r.entry.click and want(r.entry) then
          r:GetScript("OnClick")(r)
          if m:IsShown() or m.catcher:IsShown() then error("menu stayed open") end
          return
        end
      end
      error("choice missing in the menu from " .. b:GetText())
    end
    local spec = ns.GetSpecsForClass("HUNTER")[2]
    pick(button(c.selectedSpec), function(e) return e.text == spec end)
    if c.selectedSpec ~= spec then error("spec not changed") end
    pick(button(ns.PhaseLabel(ns.LatestPhase())), function(e) return not e.checked() end)
    if not (c.selectedPhase or c.previewPhase) then error("phase not changed") end
    c.selectedPhase, c.previewPhase = nil, nil; ns.RefreshBrowser()
    pick(button("Hunter"), function(e) return e.text:lower():find("mage") end)
    if c.selectedClass ~= "MAGE" then error("class not changed") end
    -- a tick box keeps the menu open
    local ticked = false
    ns.OpenMenu(f, function(_, root) root:CreateCheckbox("Tick", function() return ticked end, function() ticked = not ticked end) end)
    local m = _G.ForeverBiSMenu
    m.rows[1]:GetScript("OnClick")(m.rows[1])
    if not ticked or not m:IsShown() or not m.rows[1].dot:IsShown() then error("tick box") end
    if m.rows[2]:IsShown() then error("rows left over from the last menu") end
    m.catcher:GetScript("OnClick")(m.catcher)
    if m:IsShown() then error("a click outside didn't close the menu") end
    ns.OpenOptions()
    if not _G.ForeverBiSOptionsFrame:IsShown() then error("no settings window") end
    ns.OpenOptions()
    if _G.ForeverBiSOptionsFrame:IsShown() then error("settings window didn't close") end
    ns.OpenQuestLog({ id = 1, index = 1, title = "Quest" })
    if #game > 0 then error("opened the game's " .. table.concat(game, ", ")) end
    -- mouse and keyboard: the game's own
    gamepad = false
    button("Mage"):GetScript("OnClick")(button("Mage"), "LeftButton")
    ns.OpenOptions(); ns.OpenQuestLog({ id = 1 })
    if table.concat(game, ",") ~= "menu,settings,quest log" then error("without a controller: " .. table.concat(game, ",")) end
  end)
  MenuUtil, Settings.OpenToCategory, QuestMapFrame_OpenToQuestDetails, InputUtil = sM, sS, sQ, sG
  if not ok then error(err, 0) end
end)

-- Controller (Pad.lua), with a stand-in for the game's window manager and cursor.
-- Every call made in combat is an error there ("action blocked").
check("controller: windows are announced, closed, tabbed, scrolled and handed back in a fight", function()
  local f = _G.ForeverBiSFrame
  local sI, sG, sN, sL, sB, sC = InputUtil, GamepadMode, SmartNavigation, InCombatLockdown, SetOverrideBindingClick, ClearOverrideBindings
  local sP = ns.Print
  local gamepad, fight, calls, shown, back, bound = true, false, 0, {}, {}, {}
  local said = 0
  local function name(x) return x and x.__name or "?" end
  local function used(what) calls = calls + 1; if fight then error(what .. " in combat", 0) end end
  local nav = { }
  local m = { isUIFocused = false }
  local function focus(x)
    if nav.active == x then return end
    local old = nav.active
    nav.active, nav.button = x, nil
    if old and old.UnfocusGamepad then old:UnfocusGamepad() end
    if x and x.FocusGamepad then x:FocusGamepad() end
    m.isUIFocused = x ~= nil
  end
  local function has(x) for i, v in ipairs(shown) do if v == x then return i end end end
  function m:FrameShown(x, _, want)
    used("FrameShown"); if has(x) then error(name(x) .. " listed twice", 0) end
    table.insert(shown, x); if want ~= false then focus(x) end
  end
  function m:HandlePopupShown(x) local b = nav.active; self:FrameShown(x); back[x] = b end
  function m:FrameHidden(x)
    used("FrameHidden"); local i = has(x); if not i then error(name(x) .. " wasn't listed", 0) end
    if not x:IsShown() and not nav.lateOK then error(name(x) .. " was hidden before the game heard of it", 0) end
    table.remove(shown, i)
    if nav.active == x then focus(has(back[x]) and back[x] or shown[1]) end
  end
  m.HandlePopupHide = m.FrameHidden
  function nav:GetActiveFrame() return self.active end
  function nav:GetCurrentButton() return self.button end
  function nav:SetTargetButtonForFrame(_, b) used("SetTargetButton"); self.button = b end
  function nav:SetScrollFrameForFrame(_, s) used("SetScrollFrame"); self.scroll = s end
  function nav:RefreshButtonGroups() used("RefreshButtonGroups") end
  function nav:RemovePanelInfo() used("RemovePanelInfo") end
  if f:IsShown() then ns.ToggleBrowser() end
  RUN_ONHIDE = true
  InputUtil = { IsGamepadUIEnabled = function() return gamepad end }
  GamepadMode, SmartNavigation = { FrameControlsManager = m }, nav
  InCombatLockdown = function() return fight end
  SetOverrideBindingClick = function(_, _, key, b) used("binding"); bound[key] = b end
  ClearOverrideBindings = function() used("bindings"); wipe(bound) end
  ns.Print = function() said = said + 1 end
  local function want(ok, what) if not ok then error(what, 2) end end
  local ok, err = pcall(function()
    ns.char.listMode = "ranked"
    for i, tab in ipairs(f.Tabs) do tab:SetShown(i > 1) end   -- (frames start hidden here; all but Leveling)
    ns.ToggleBrowser()
    want(has(f) and nav.active == f, "window not announced")
    want(nav.button and nav.button:GetText() ~= "", "cursor doesn't start on the phase button")
    want(bound.PADLSHOULDER and bound.PADRSHOULDER, "LB / RB not bound")
    -- RB and LB step through the tabs
    local mode = ns.char.listMode
    local press = function(key) local b = _G[bound[key]]; b:GetScript("OnClick")(b) end
    press("PADRSHOULDER"); local second = ns.char.listMode
    want(second ~= mode, "RB didn't change the tab")
    press("PADLSHOULDER"); want(ns.char.listMode == mode, "LB didn't go back: " .. tostring(ns.char.listMode))
    local seen, n = {}, 0
    for _ = 2, #f.Tabs do press("PADRSHOULDER"); seen[f.openTab] = true end
    for _ in pairs(seen) do n = n + 1 end
    want(n == #f.Tabs - 1 and ns.char.listMode == mode, "RB doesn't go round all tabs (" .. n .. ")")
    -- a menu takes the cursor and gives it back; B closes it
    nav.button:GetScript("OnClick")(nav.button, "LeftButton")
    local menu = _G.ForeverBiSMenu
    want(nav.active == menu and nav.button and nav.button.entry.checked(), "the menu's current choice isn't selected")
    want(not bound.PADRSHOULDER, "LB / RB still switch tabs behind a menu")
    want(menu:SmartNavigationCloseHandler() == true and not menu:IsShown() and not menu.catcher:IsShown(), "B doesn't close the menu")
    want(nav.active == f and bound.PADRSHOULDER, "the window didn't get the cursor back")
    -- settings and the link box are windows on top
    ns.OpenOptions(); want(nav.active == _G.ForeverBiSOptionsFrame, "settings window")
    ns.OpenOptions(); want(nav.active == f, "settings window didn't give the cursor back")
    -- the right stick gets the list the cursor is in
    local list = ns.NewFrame("ScrollFrame", nil, f); list.GetVerticalScrollRange = function() return 100 end
    list:Show()
    local row = ns.NewFrame("Button", nil, list)
    f:SmartNavigationOnSelect(row); want(nav.scroll == list, "right stick")
    list:Hide(); f:SmartNavigationOnSelect(row); want(nav.scroll ~= list, "right stick on a hidden list")
    -- a page change never leaves the cursor on a button that's gone
    nav.button = row; ns.RefreshBrowser(); want(nav.button ~= row, "cursor left on a hidden button")
    -- B closes the window
    f:SmartNavigationCloseHandler(); want(not f:IsShown() and #shown == 0 and not next(bound), "B doesn't close the window")
    -- a fight: everything is handed back before it starts, and nothing is called in it
    ns.ToggleBrowser(); nav.button:GetScript("OnClick")(nav.button, "LeftButton")
    fire("PLAYER_REGEN_DISABLED"); fight = true
    want(#shown == 0 and not next(bound) and f:IsShown() and not menu:IsShown(), "controller not handed back")
    want(said == 1, "no message about it")
    ns.RefreshBrowser(); ns.ToggleBrowser(); want(not f:IsShown(), "window doesn't close in a fight")
    ns.ToggleBrowser(); ns.OpenOptions(); ns.OpenOptions(); ns.RefreshBrowser()
    fight = false; fire("PLAYER_REGEN_ENABLED")
    want(#shown == 0 and f:IsShown(), "took the controller after the fight by itself")
    ns.ToggleBrowser(); want(f:IsShown() and nav.active == f, "asking for the window again didn't bring the controller back")
    ns.ToggleBrowser(); want(not f:IsShown() and #shown == 0, "second press didn't close it")
    -- hidden some other way (Esc)
    ns.ToggleBrowser(); nav.lateOK = true; f:Hide(); want(#shown == 0, "still listed after Esc"); nav.lateOK = nil
    -- mouse and keyboard: the game's controller code isn't touched
    gamepad = false; calls = 0
    ns.ToggleBrowser(); ns.RefreshBrowser(); ns.ToggleBrowser()
    want(calls == 0 and not f:IsShown(), "used without a controller")
  end)
  RUN_ONHIDE = nil
  InputUtil, GamepadMode, SmartNavigation, InCombatLockdown, SetOverrideBindingClick, ClearOverrideBindings = sI, sG, sN, sL, sB, sC
  ns.Print = sP
  if not ok then error(err, 0) end
end)
