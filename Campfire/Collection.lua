-- Learns which recipes this character knows by reading the profession window
-- when it opens (the game only shares recipe lists then). Saved per character.
local ADDON, root = ...
local ns = root.Campfire or {}
root.Campfire = ns
if root.CampfireOff then return end
local C = ns.C

local function skillKeyForOpenWindow()
  if C_TradeSkillUI and C_TradeSkillUI.GetBaseProfessionInfo then
    local ok, info = pcall(C_TradeSkillUI.GetBaseProfessionInfo)
    if ok and type(info) == "table" then
      for key, s in pairs(ns.SKILLS) do
        if info.professionID == s.line or info.professionName == s.name or info.professionName == ns.SkillDisplayName(key) then return key end
      end
    end
  end
  local names = {}
  if GetTradeSkillLine then table.insert(names, (GetTradeSkillLine())) end
  -- Enchanting (and Beast Training) use the older craft window
  if GetCraftDisplaySkillLine then table.insert(names, (GetCraftDisplaySkillLine())) end
  for _, name in ipairs(names) do
    for key, s in pairs(ns.SKILLS) do
      if name == s.name or name == ns.SkillDisplayName(key) then return key end
    end
  end
  return nil
end
-- Which profession's window is open (a key of ns.SKILLS), or nil.
ns.OpenProfessionKey = skillKeyForOpenWindow

-- True when the open profession window shows someone else's recipes: another
-- player's profession (inspect or a chat link), a guild member's, or an NPC
-- crafter's. Then it isn't yours, so the addon leaves it alone.
function ns.ViewingOthersProfession()
  local api = C_TradeSkillUI or {}
  local checks = { api.IsTradeSkillLinked, api.IsTradeSkillGuild, api.IsNPCCrafting,
                  rawget(_G, "IsTradeSkillLinked"), rawget(_G, "IsTradeSkillGuild") }
  for i = 1, 5 do   -- not ipairs: missing functions leave gaps
    local fn = checks[i]
    if fn then
      local ok, yes = pcall(fn)
      if ok and yes then return true end
    end
  end
  return false
end

function ns.ScanKnownRecipes()
  -- someone else's window would list their recipes as yours
  if ns.ViewingOthersProfession() then return end
  local key = skillKeyForOpenWindow()
  if not key then return end
  local known, n = {}, 0
  if C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetRecipeInfo then
    local ok, ids = pcall(C_TradeSkillUI.GetAllRecipeIDs)
    if ok and ids then
      for _, id in ipairs(ids) do
        local ok2, info = pcall(C_TradeSkillUI.GetRecipeInfo, id)
        if ok2 and info and info.learned and info.name then known[info.name] = true; n = n + 1 end
      end
    end
  elseif GetNumTradeSkills and GetTradeSkillInfo then
    for i = 1, GetNumTradeSkills() do
      local name, kind = GetTradeSkillInfo(i)
      if name and kind ~= "header" then known[name] = true; n = n + 1 end
    end
  end
  if n == 0 then return end
  ns.char.known = ns.char.known or {}
  local first = not ns.char.known[key]
  ns.char.known[key] = known
  ns.knownVersion = (ns.knownVersion or 0) + 1   -- views redraw when this changes
  if first then ns.Print("Read your " .. ns.SkillDisplayName(key) .. " recipes (" .. n .. " known). The Recipes and Camp views now show what you have.") end
  ns.RequestRefresh()
end

-- Learning a recipe at a trainer (or from a book) marks it known right away,
-- so the "not learned yet" message goes without reopening the window.
function ns.MarkRecipeLearned(name)
  if not (name and ns.char and ns.char.known) then return end
  local changed = false
  for key, known in pairs(ns.char.known) do
    local list = ns.RecipeSources and ns.RecipeSources[key]
    if list and list[name] and not known[name] then known[name] = true; changed = true end
  end
  if changed then ns.knownVersion = (ns.knownVersion or 0) + 1; ns.RequestRefresh() end
end
do
  local f = CreateFrame("Frame")
  for _, e in ipairs({ "NEW_RECIPE_LEARNED", "LEARNED_SPELL_IN_SKILL_LINE", "LEARNED_SPELL_IN_TAB" }) do pcall(f.RegisterEvent, f, e) end
  f:SetScript("OnEvent", function(_, _, id)
    local name = type(id) == "number" and ((C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id))
      or (GetSpellInfo and GetSpellInfo(id)))
    if name then ns.MarkRecipeLearned(name) end
  end)
  ns.recipeLearnEvents = f   -- for the offline test
end

-- true / false, or nil when this profession's window hasn't been opened yet.
function ns.KnowsRecipe(skillKey, name)
  local k = ns.char and ns.char.known and ns.char.known[skillKey]
  if not k then return nil end
  return k[name] and true or false
end

function ns.CollectionCounts(col)
  local have, total = 0, 0
  for _, r in ipairs(col.recipes) do
    total = total + 1
    if ns.KnowsRecipe(col.skill, r.name) then have = have + 1 end
  end
  return have, total
end

-- A camp item whose Blueprint this is (name "Blueprint: X" or "Blueprint: X Kit"), for a profession you know.
function ns.CampItemForBlueprint(itemName)
  local base = itemName and itemName:match("^Blueprint: (.+)$")
  if not base or not ns.Camp then return nil end
  local function check(key, it)
    if it.name == base or it.name == base .. " Kit" then return { key = key, item = it } end
  end
  for _, f in ipairs(ns.Camp.fires) do local r = check("cooking", f); if r then return r end end
  for key, items in pairs(ns.Camp.items) do
    for _, it in ipairs(items) do local r = check(key, it); if r then return r end end
  end
  return nil
end

-- Tooltip line for recipe and blueprint items: in your collection or not.
function ns.CollectionTooltipLine(itemName)
  if not itemName then return nil end
  local camp = ns.CampItemForBlueprint(itemName)
  if camp then
    local sk = ns.Skill(camp.key)
    local k = ns.KnowsRecipe(camp.key, camp.item.name)
    local who = ns.SkillDisplayName(camp.key)
    if k == true then return C.green .. "Camp: you already have the " .. camp.item.name .. C.r end
    return C.orange .. "Camp tier " .. camp.item.tier .. " for " .. who .. " (skill " .. camp.item.skill .. ")" .. (sk.known and "" or ": you don't have " .. who) .. C.r
  end
  local base = itemName:match("^Recipe: (.+)$")
  if not base then return nil end
  for _, col in pairs(ns.Collections or {}) do
    for _, r in ipairs(col.recipes) do
      if r.name == base then
        local k = ns.KnowsRecipe(col.skill, r.name)
        if k == true then return C.green .. "Already in your " .. ns.SkillDisplayName(col.skill) .. " collection" .. C.r end
        if k == false then return C.orange .. "Not in your collection yet (needs " .. ns.SkillDisplayName(col.skill) .. " " .. r.skill .. ")" .. C.r end
        return C.grey .. "Open your " .. ns.SkillDisplayName(col.skill) .. " window once to check your collection" .. C.r
      end
    end
  end
  return nil
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_DATA_SOURCE_CHANGED", "NEW_RECIPE_LEARNED" }) do
  pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function()
  if not ns.char then return end
  if C_Timer and C_Timer.After then C_Timer.After(0.5, function() pcall(ns.ScanKnownRecipes) end) else pcall(ns.ScanKnownRecipes) end
end)


-- One line saying where a route recipe is learned, or that you know it already.
-- Uses Data/RecipeSources.lua, or the profession's recipe collection (Cooking).
-- "Doctor ... in Hammerfall", or "your First Aid trainer (Arnok in Orgrimmar)"
local function trainerText(skillKey, who)
  local w = who and ns.FText(who)
  if w then return w end
  local prof = ns.SkillDisplayName(skillKey)
  local g = ns.guides and ns.guides[skillKey]
  local cap = g and g.capitalTrainer and ns.FText(g.capitalTrainer)
  return "your " .. prof .. " trainer" .. (cap and (" (" .. cap .. ")") or "")
end

-- When the current step's recipe isn't learned yet: a one-line "go learn it" message
-- with where to learn it, or nil. Only once a profession window has shown what you know.
function ns.UnlearnedText(step)
  local opt = step and ns.ChosenOption(step)
  if not (opt and opt.product and opt.recipe and step.skill) then return nil end
  if ns.KnowsRecipe(step.skill, opt.recipe) ~= false then return nil end
  local list = ns.RecipeSources and ns.RecipeSources[step.skill]
  local src = list and list[opt.recipe]
  -- the step's title already names the recipe, so this doesn't
  local head = "You haven't learned this recipe yet. "
  -- the step lists where its recipe comes from (vendors, drops): point there
  if opt.recipeFrom then return head .. "Where to get it is below." end
  if src and src[1] == "trainer" then
    return head .. "Learn it from " .. trainerText(step.skill, src.who) .. (src[2] and (" (needs " .. src[2] .. ")") or "") .. "."
  elseif src and src[1] ~= "start" then
    local book, at = src[1], src[2]
    if ns.Count(book) > 0 then return head .. "It's in your bags: read " .. book .. (at and (" (needs " .. at .. ")") or "") .. "." end
    -- the step's notes say where to get it: point there instead of saying it twice
    local where
    -- a note that says where: names the recipe item (or the recipe) and a place or way to get it
    local WHERE = { " from ", "Sold by", "sold by", "Auction House", "drop", "quest", "vendor", "sells" }
    local function says(t)
      if not t then return false end
      if t:find("^Sold by ") then return true end
      if not (t:find(book, 1, true) or t:find(opt.recipe, 1, true)) then return false end
      for _, w in ipairs(WHERE) do if t:find(w, 1, true) then return true end end
      return false
    end
    for _, n in ipairs(opt.notes or {}) do if says(ns.FText(n)) then where = true end end
    for _, n in ipairs(step.notes or {}) do if says(ns.FText(n)) then where = true end end
    return head .. "You need " .. book .. (at and (" (usable at " .. at .. ")") or "") .. ", which trainers don't teach"
      .. (where and ". Where to get it is below." or ".")
  end
  return head .. "Learn it from " .. trainerText(step.skill) .. "."
end

function ns.LearnLine(skillKey, recipe)
  local C = ns.C
  if not skillKey or not recipe then return nil end
  if ns.KnowsRecipe(skillKey, recipe) == true then return C.green .. "You know this recipe." .. C.r end
  local prof = ns.SkillDisplayName(skillKey)
  local kind, skill, item, who
  local list = ns.RecipeSources[skillKey]
  local src = list and list[recipe]
  if src then
    if src[1] == "start" then kind = "start"
    elseif src[1] == "trainer" then kind, skill, who = "trainer", src[2], src.who
    else kind, item, skill = "item", src[1], src[2] end
  else
    local col = ns.Collections and ns.Collections[skillKey]
    if not col then return nil end
    for _, r in ipairs(col.recipes) do
      if r.name == recipe then
        if r.source == "Trainer" then kind, skill = "trainer", r.skill
        elseif r.source:find("^Known with") then kind = "start"
        else kind, item, skill = "other", r.source, r.skill end
        break
      end
    end
  end
  local L = C.gold .. "Learn: " .. C.r
  if kind == "start" then return L .. "you know it as soon as you learn " .. prof .. "." end
  if kind == "trainer" then
    return L .. "from " .. trainerText(skillKey, who) .. (skill and (" at " .. skill) or "") .. "."
  end
  if kind == "item" then
    return L .. C.white .. item .. C.r .. (skill and (", usable at " .. skill) or "") .. ". Trainers don't teach it."
  end
  if kind == "other" then return L .. item .. (skill and (C.grey .. " (skill " .. skill .. ")" .. C.r) or "") end
  return nil
end
