-- How long crafting takes: seconds per craft for a recipe, and totals for a
-- step and for the rest of a guide. Uses, in order:
--   1. what we've measured while you crafted it (average start-to-finish,
--      plus the short pause between crafts),
--   2. the recipe's cast time from the game,
--   3. a 3 second guess, marked as a guess.
local ADDON, root = ...
local ns = root.Campfire or {}
root.Campfire = ns
if root.CampfireOff then return end

local DEFAULT = 3      -- seconds, when nothing better is known
local GAP = 0.5        -- pause between one craft and the next

local function castSeconds(recipe)
  local ms
  if C_Spell and C_Spell.GetSpellInfo then
    local ok, info = pcall(C_Spell.GetSpellInfo, recipe)
    if ok and type(info) == "table" then ms = info.castTime end
  end
  if not ms and GetSpellInfo then
    local ok, _, _, _, castTime = pcall(GetSpellInfo, recipe)
    if ok then ms = castTime end
  end
  if ms and ms > 0 then return ms / 1000 end
  return nil
end

-- seconds per craft, and how we know: "measured", "game" or "guess"
function ns.CraftSeconds(recipe)
  if not recipe then return DEFAULT, "guess" end
  local m = ns.db and ns.db.craftTimes and ns.db.craftTimes[recipe]
  local cast = castSeconds(recipe)
  -- a measured time far above the game's cast time came from a cancelled craft
  -- (older versions counted those): don't trust it
  if m and m.n and m.n > 0 and not (cast and m.avg > (cast + GAP) * 1.5 + 1) then return m.avg, "measured" end
  if cast then return cast + GAP, "game" end
  return DEFAULT, "guess"
end

-- 75 -> "1m 15s", 3700 -> "1h 2m", 4.5 -> "4.5s"
function ns.FormatDuration(sec)
  sec = sec or 0
  if sec < 10 then return (string.format("%.1fs", sec):gsub("%.0s$", "s")) end
  sec = math.floor(sec + 0.5)
  if sec < 60 then return sec .. "s" end
  local h, m, s = math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60
  if h > 0 then return h .. "h " .. m .. "m" end
  if m >= 10 or s == 0 then return m .. "m" end
  return m .. "m " .. s .. "s"
end

-- Crafts still to do on a step, per recipe: list of { recipe, crafts }.
-- `full` counts the whole step (for steps you haven't reached yet).
local function stepCrafts(step, full)
  if step.kind ~= "level" then return {} end
  local opt = ns.ChosenOption(step)
  if not opt then return {} end
  if opt.path then
    local out, cur = {}, full and 1 or (ns.PathLeg(step, opt))
    if not cur then return out end
    for i, leg in ipairs(opt.path) do
      if i == cur and not full then
        local _, _, left = ns.PathLeg(step, opt)
        table.insert(out, { leg.recipe, left })
      elseif i > cur or full then
        table.insert(out, { leg.recipe, leg.count or 0 })
      end
    end
    return out
  end
  if not opt.product or not opt.count then return {} end
  local n = full and opt.count or ns.CraftsLeft(step, opt)
  return { { opt.recipe, n } }
end

-- { perCraft, crafts, seconds, guess } for the step you're on (the current
-- part of a path), or nil when the step has nothing to craft.
function ns.StepTime(step)
  if not step or step.kind ~= "level" then return nil end
  local opt = ns.ChosenOption(step)
  if not opt then return nil end
  local recipe, crafts
  if opt.path then
    local _, leg, left = ns.PathLeg(step, opt)
    if not leg then return nil end
    recipe, crafts = leg.recipe, left
  elseif opt.product and opt.count then
    recipe, crafts = opt.recipe, ns.CraftsLeft(step, opt)
  else
    return nil
  end
  if not crafts or crafts <= 0 then return nil end
  local per, how = ns.CraftSeconds(recipe)
  local total = per * crafts
  -- the rest of a path counts towards this step too
  if opt.path then
    for _, e in ipairs(stepCrafts(step)) do
      if e[1] ~= recipe then total = total + ns.CraftSeconds(e[1]) * e[2] end
    end
  end
  local full = crafts
  if opt.path then
    local _, leg = ns.PathLeg(step, opt)
    full = leg and leg.count or crafts
  elseif opt.count then full = opt.count end
  return { perCraft = per, crafts = crafts, fullCrafts = math.max(full, crafts), seconds = total,
           guess = how == "guess", how = how, recipe = recipe }
end

-- Crafting time from where you are to the end of the guide (crafting only,
-- not gathering, buying or travel). Returns seconds, anyGuess.
function ns.GuideTime(guide)
  local cur = ns.CurrentStep(guide)
  if not cur then return 0, false end
  local total, guess, started = 0, false, false
  for _, step in ipairs(guide.steps) do
    if step == cur then started = true end
    if started and step.kind == "level" and not ns.IsStepDone(step) then
      for _, e in ipairs(stepCrafts(step, step ~= cur)) do
        local per, how = ns.CraftSeconds(e[1])
        total = total + per * (e[2] or 0)
        if how == "guess" then guess = true end
      end
    end
  end
  return total, guess
end

-- One line for the panel: "4.5s each · about 8 crafts = 36s. Rest of the guide: about 1h 5m of crafting."
function ns.TimeText(guide, step)
  local C = ns.C
  local st = ns.StepTime(step)
  local parts = {}
  if st then
    local each = ns.FormatDuration(st.perCraft) .. " each"
    if st.how == "measured" then each = each .. " (your average)" elseif st.guess then each = "about " .. each end
    table.insert(parts, each .. " · " .. st.crafts .. " craft" .. (st.crafts == 1 and "" or "s")
      .. " = " .. C.white .. ns.FormatDuration(st.seconds) .. C.r .. " for this step")
  end
  local total, guess = ns.GuideTime(guide)
  if total > 0 then
    table.insert(parts, "Rest of the guide: " .. (guess and "about " or "") .. C.white .. ns.FormatDuration(total) .. C.r
      .. " of crafting (not counting gathering or travel)")
  end
  if #parts == 0 then return nil end
  return table.concat(parts, ".\n") .. "."
end

-- Measure real craft times: from the start of the cast to when it finishes,
-- plus the pause until the next one (capped, so a break doesn't count).
do
  local f = CreateFrame("Frame")
  local started = {}         -- spellID -> start time
  local lastDone = {}        -- recipe -> time it last finished
  pcall(f.RegisterUnitEvent, f, "UNIT_SPELLCAST_START", "player")
  pcall(f.RegisterUnitEvent, f, "UNIT_SPELLCAST_SUCCEEDED", "player")
  pcall(f.RegisterUnitEvent, f, "UNIT_SPELLCAST_INTERRUPTED", "player")
  pcall(f.RegisterUnitEvent, f, "UNIT_SPELLCAST_FAILED", "player")
  local function nameOf(id)
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
    if GetSpellInfo then return (GetSpellInfo(id)) end
  end
  local function isRecipe(name)
    if not (name and ns.RecipeSources) then return false end
    for _, list in pairs(ns.RecipeSources) do if list[name] then return true end end
    return false
  end
  f:SetScript("OnEvent", function(_, event, _, _, spellID)
    -- in dungeons the game can hide spell IDs from addons; crafting never happens there anyway
    if spellID ~= nil and issecretvalue and issecretvalue(spellID) then return end
    if not (ns.db and spellID and GetTime) then return end
    local now = GetTime()
    if event == "UNIT_SPELLCAST_START" then started[spellID] = now return end
    local t0 = started[spellID]; started[spellID] = nil
    if event ~= "UNIT_SPELLCAST_SUCCEEDED" then return end   -- cancelled: don't count it
    local name = nameOf(spellID)
    if not (t0 and isRecipe(name)) then return end
    local cast = now - t0
    -- longer than the game says the cast takes: something went wrong, skip it
    local game = castSeconds(name)
    if game and cast > game * 1.5 + 1 then return end
    -- the pause since the previous craft of the same recipe, if it was a short one
    local prev = lastDone[name]
    local gap = (prev and t0 - prev < 3) and math.max(0, t0 - prev) or GAP
    lastDone[name] = now
    ns.db.craftTimes = ns.db.craftTimes or {}
    local m = ns.db.craftTimes[name] or { avg = 0, n = 0 }
    local n = math.min(m.n, 19)
    m.avg = (m.avg * n + cast + gap) / (n + 1)
    m.n = n + 1
    ns.db.craftTimes[name] = m
  end)
  ns.craftTimeEvents = f   -- for the offline test
end
