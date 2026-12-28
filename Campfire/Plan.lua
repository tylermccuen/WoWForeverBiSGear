--[[
    Auction house plan: everything you need for a stretch of a crafting
    route, worked out up front, so you can train once, buy once and craft
    straight through instead of finding out as you go.

    ns.SessionPlan(guide, { toEnd = bool, buyParts = bool }) returns:
      rank, untilSkill, endTrain (the rank-up that ends the stretch)
      trainNow   rank-ups you need before you start (steps)
      visits     { { at = skill, recipes = { names } } }: trainer recipes by
                 the skill they're taught at (at <= rank means "now")
      patterns   { { item = "Pattern: ...", at = skill } }: recipes not from a trainer
      crafts     { { recipe, count, from, to } } in order
      ah         { { name, need, have } } to buy at the Auction House
      vendor     { { name, need, have } } sold by trade supplies vendors
      parts      { { name, make, have, from = { { name, n } } } } parts you make
                 yourself (bolts, bars) beyond what the route's own steps make
]]
local ADDON, root = ...
local ns = root.Campfire or {}
root.Campfire = ns
if root.CampfireOff then return end

-- the option anywhere in this guide that makes `name` (bolts, bars, ...)
local function maker(guide, name)
  for _, step in ipairs(guide.steps) do
    for _, opt in ipairs(step.options or {}) do
      if (opt.product or opt.recipe) == name and opt.mats then return opt end
    end
  end
  return nil
end

local function learnInfo(skillKey, recipe, stepFrom)
  local list = ns.RecipeSources and ns.RecipeSources[skillKey]
  local src = list and list[recipe]
  if src then
    if src[1] == "start" then return "start" end
    if src[1] == "trainer" then return "trainer", src[2] or stepFrom, src.who end
    return "item", src[2], src[1]
  end
  local col = ns.Collections and ns.Collections[skillKey]
  for _, r in ipairs(col and col.recipes or {}) do
    if r.name == recipe then
      if r.source == "Trainer" then return "trainer", r.skill or stepFrom end
      if r.source:find("^Known with") then return "start" end
      return "item", r.skill, r.source
    end
  end
  return "trainer", stepFrom
end

function ns.SessionPlan(guide, opts)
  opts = opts or {}
  local skillKey = guide.skills[1]
  local rank = ns.Skill(skillKey).rank or 0
  local plan = { rank = rank, trainNow = {}, visits = {}, patterns = {}, crafts = {}, ah = {}, vendor = {}, parts = {} }
  local demand, order, made = {}, {}, {}
  local function want(name, n)
    if n <= 0 then return end
    if not demand[name] then demand[name] = 0; table.insert(order, name) end
    demand[name] = demand[name] + n
  end
  local visitsAt, seenRecipe, seenPattern = {}, {}, {}

  for _, step in ipairs(guide.steps) do
    if not ns.IsStepDone(step) then
      if step.kind == "train" then
        if #plan.crafts > 0 and not opts.toEnd then plan.endTrain = step; break end
        if #plan.crafts == 0 then
          table.insert(plan.trainNow, step)
        else
          -- all the way: a rank-up partway through is a trainer visit of its own
          local at = step.requires and step.requires.skill or rank
          visitsAt[at] = visitsAt[at] or {}
          table.insert(visitsAt[at], "|rank|" .. step.title)
        end
      elseif step.kind == "level" then
        local opt = ns.ChosenOption(step)
        local count = opt and ns.CraftsLeft(step, opt) or 0
        if opt and count > 0 then
          local recipe = opt.recipe
          table.insert(plan.crafts, { recipe = recipe, count = count, from = math.max(step.from, rank), to = step.to })
          for _, m in ipairs(opt.mats or {}) do want(m[1], count * m[2]) end
          for _, b in ipairs(opt.buy or {}) do want(b.id, b.count) end
          local product = opt.product or recipe
          made[product] = (made[product] or 0) + count
          -- where it's learned
          local sk = step.skill or skillKey
          if recipe and not seenRecipe[recipe] and ns.KnowsRecipe(sk, recipe) ~= true then
            seenRecipe[recipe] = true
            local kind, at, extra = learnInfo(sk, recipe, step.from)
            if kind == "trainer" then
              local key = (at and at > rank) and at or 0
              visitsAt[key] = visitsAt[key] or {}
              table.insert(visitsAt[key], recipe)
            elseif kind == "item" and extra and not seenPattern[extra] then
              seenPattern[extra] = true
              table.insert(plan.patterns, { item = extra, at = at, have = ns.Count(extra) > 0 })
            end
          end
        end
      end
    end
  end
  local last = plan.crafts[#plan.crafts]
  plan.untilSkill = (last and last.to) or rank

  local keys = {}
  for at in pairs(visitsAt) do table.insert(keys, at) end
  table.sort(keys)
  for _, at in ipairs(keys) do table.insert(plan.visits, { at = at, recipes = visitsAt[at] }) end

  -- parts you make yourself (bolts, bars): what the route's own steps don't
  -- cover. Either buy them or buy what they're made from.
  local raw, rawOrder = {}, {}
  local function addRaw(name, n)
    if n <= 0 then return end
    if not raw[name] then raw[name] = 0; table.insert(rawOrder, name) end
    raw[name] = raw[name] + n
  end
  for _, name in ipairs(order) do
    local mk = maker(guide, name)
    if mk then
      local have = ns.Count(name)
      local short = demand[name] - (made[name] or 0) - have
      if short > 0 then
        if opts.buyParts then
          addRaw(name, short + have)   -- bought as is
        else
          local from = {}
          for _, m in ipairs(mk.mats) do
            addRaw(m[1], short * m[2])
            table.insert(from, { name = m[1], n = short * m[2] })
          end
          table.insert(plan.parts, { name = name, make = short, have = have, from = from })
        end
      end
    else
      addRaw(name, demand[name])
    end
  end
  for _, name in ipairs(rawOrder) do
    local have = ns.Count(name)
    local need = raw[name]
    local entry = { name = name, need = need, have = have, buy = math.max(0, need - have) }
    if ns.IsVendorItem(name) then table.insert(plan.vendor, entry) else table.insert(plan.ah, entry) end
  end
  return plan
end
