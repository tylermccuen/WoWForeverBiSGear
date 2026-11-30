-- Tailoring 1-300 for WoW Forever.
-- Route checked 2026-11-24.
local ADDON, root = ...
local ns = root.Campfire or {}
root.Campfire = ns
if root.CampfireOff then return end

-- The header is all the addon needs until this guide is opened or its
-- profession is learned; the rest is built on first use.
ns.LazyGuide({
  key = "tailoring",
  capitalTrainer = { H = "Snang in Orgrimmar", A = "Lawrence Schneider in Stormwind" },
  name = "Tailoring",
  skills = { "tailoring" },
  icon = "Interface\\Icons\\Trade_Tailoring",
}, function()
local Craft, Opt, Train = ns.Craft, ns.Opt, ns.Train

ns.RegisterGuide({
  key = "tailoring",
  checked = "2026-11-24",
  verb = "Make",
  buyLabel = "Materials for this step:",
  rankUps = {
    [75]  = { name = "Journeyman Tailoring", skill = 50, level = 10, how = { H = "Magar (Orgrimmar), Rhiannon Davis (Undercity) or Tepa (Thunder Bluff)", A = "Sellandus (Stormwind), Jormund Stonebrow (Ironforge) or Me'lynn (Darnassus)" } },
    [150] = { name = "Expert Tailoring", skill = 125, level = 20, how = { H = "Josef Gregorian in Undercity (50 silver)", A = "Georgio Bolero in Stormwind (50 silver)" } },
    [225] = { name = "Artisan Tailoring", skill = 200, level = 35, how = { H = "Daryl Stack in Tarren Mill (Hillsbrad Foothills)", A = "Timothy Worthington on Theramore Isle (Dustwallow Marsh)" } },
  },
  steps = {
    { id = "learn", kind = "learn", title = "Learn Tailoring",
      notes = {
        "No level requirement. Cloth drops from humanoids, so no gathering profession is needed.",
        { H = "Trainers: Snang (Orgrimmar), Victor Ward (Undercity), Vhan (Thunder Bluff), Bowen Brisboise (Cold Hearth Manor, Tirisfal)",
          A = "Trainers: Lawrence Schneider (Stormwind), Uthrar Threx (Ironforge), Trianna (Darnassus), Eldrin (Eastvale Logging Camp, Elwynn)" },
        "Zephras Isle: Othesia Evengale (Valanaar) or Taleen Shimmerthread (Shen'dar Village).",
        "Enchanting pairs well: disenchant what you sew.",
        "Keep every bolt you make. Later recipes use them.",
        "Buy thread and dye a step at a time: they fill your bags. Shift-click at the vendor to buy up to 20.",
      } },

    Craft("t1", 1, 30, "Make Bolts of Linen Cloth", { Opt("A", "Bolt of Linen Cloth", 30, { { "Linen Cloth", 2 } }) }, { "Keep the bolts for belts." }),
    Craft("t2", 30, 55, "Make Linen Belts", { Opt("A", "Linen Belt", 28, { { "Bolt of Linen Cloth", 1 }, { "Coarse Thread", 1 } }) },
      { { "Tirisfal: buy Coarse Thread from Abigail Shiel in Brill.", f = "Horde" } }),
    Train("jm", 150, "Train Journeyman Tailoring", 50, 10,
      { "Starting-zone trainers only teach up to 55, and you get no points above 75 without Journeyman.",
        { H = "Magar (Orgrimmar), Rhiannon Davis (Undercity) or Tepa (Thunder Bluff).", A = "Sellandus (Stormwind), Jormund Stonebrow (Ironforge) or Me'lynn (Darnassus)." } }),
    Craft("t3", 55, 80, "Make Bolts of Woolen Cloth", { Opt("A", "Bolt of Woolen Cloth", 37, { { "Wool Cloth", 3 } }) }, { "Keep the bolts." }),
    Craft("t4", 80, 95, "Make Woolen Capes", { Opt("A", "Woolen Cape", 22, { { "Bolt of Woolen Cloth", 1 }, { "Fine Thread", 1 } }) }),
    Craft("t5", 95, 100, "Make Double-stitched Woolen Shoulders", { Opt("A", "Double-stitched Woolen Shoulders", 5, { { "Bolt of Woolen Cloth", 3 }, { "Fine Thread", 2 } }) }),
    Craft("t6", 100, 120, "Make Bolts of Silk Cloth", { Opt("A", "Bolt of Silk Cloth", 54, { { "Silk Cloth", 4 } }) },
      { "You'll need 203 bolts (812 Silk Cloth) by 185, so you can make them all now. Keep them." }),
    Craft("t7", 120, 125, "Make Azure Silk Hoods", { Opt("A", "Azure Silk Hood", 5, { { "Bolt of Silk Cloth", 2 }, { "Blue Dye", 2 }, { "Fine Thread", 1 } }) }),
    Craft("t8", 125, 140, "Make Small Silk Packs", { Opt("A", "Small Silk Pack", 15, { { "Bolt of Silk Cloth", 3 }, { "Heavy Leather", 2 }, { "Fine Thread", 3 } }) }),
    Train("exp", 225, "Train Expert Tailoring", 125, 20,
      { { H = "Josef Gregorian in Undercity (50 silver).", A = "Georgio Bolero in Stormwind (50 silver)." }, "Journeyman trainers don't teach the next recipe." }),
    Craft("t9", 140, 150, "Make Bolts of Mageweave", { Opt("A", "Bolt of Mageweave", 23, { { "Mageweave Cloth", 5 } }) },
      { "You'll need 144 bolts (720 Mageweave Cloth) by 225, so you can make them all now. Buying bolts instead is fine if they're cheaper." }),
    Craft("t10", 150, 170, "Make Crimson Silk Vests", { Opt("A", "Crimson Silk Vest", 20, { { "Bolt of Silk Cloth", 4 }, { "Red Dye", 2 }, { "Fine Thread", 2 } }) }),
    Craft("t11", 170, 185, "Make Crimson Silk Pantaloons", { Opt("A", "Crimson Silk Pantaloons", 17, { { "Bolt of Silk Cloth", 4 }, { "Red Dye", 2 }, { "Silken Thread", 2 } }) },
      { "Yellow the whole way. Make a few extra if you fall short." }),
    Craft("t12", 185, 200, "Make Black Mageweave Leggings", { Opt("A", "Black Mageweave Leggings", 22, { { "Bolt of Mageweave", 2 }, { "Silken Thread", 3 } }) },
      { "Always yellow. Make a few extra if you fall short." }),
    Train("art", 300, "Train Artisan Tailoring", 200, 35,
      { { H = "Daryl Stack in Tarren Mill (Hillsbrad Foothills).", A = "Timothy Worthington on Theramore Isle (Dustwallow Marsh)." },
        "Only the Artisan trainers teach the next recipe.",
        { "You can't buy Rune Thread in Theramore. Buy it before you go.", f = "Alliance" } }),
    Craft("t13", 200, 205, "Make Black Mageweave Shoulders", { Opt("A", "Black Mageweave Shoulders", 5, { { "Bolt of Mageweave", 3 }, { "Heavy Silken Thread", 2 } }) }),
    Craft("t14", 205, 215, "Make Bolts of Runecloth", { Opt("A", "Bolt of Runecloth", 23, { { "Runecloth", 5 } }) },
      { "You'll need 311 bolts (1,555 Runecloth) by 280, so you can make them all now." }),
    Craft("t15", 215, 225, "Make Red Mageweave Bags", {
      Opt("A", "Red Mageweave Bag", 17, { { "Bolt of Mageweave", 5 }, { "Red Dye", 2 }, { "Heavy Silken Thread", 2 } }, { notes = { "Always yellow. Short of 225? Start Runecloth Belts." } }),
      Opt("B", "Runecloth Belt", 10, { { "Bolt of Runecloth", 3 }, { "Rune Thread", 1 } }, { notes = { "Use this if you don't want to make bags." } }),
    }),
    Craft("t16", 225, 240, "Make Runecloth Belts", { Opt("A", "Runecloth Belt", 24, { { "Bolt of Runecloth", 3 }, { "Rune Thread", 1 } }) }),
    Craft("t17", 240, 250, "Make Runecloth Gloves", {
      Opt("A", "Runecloth Gloves", 11, { { "Bolt of Runecloth", 4 }, { "Rugged Leather", 4 }, { "Rune Thread", 1 } },
        { notes = { "Pattern from Qia in Everlook (Winterspring), in the left corner of the bank." } }),
      Opt("B", "Brightcloth Cloak", 11, { { "Bolt of Runecloth", 4 }, { "Gold Bar", 2 }, { "Rune Thread", 1 } },
        { notes = { "Needs Pattern: Brightcloth Cloak." } }),
    }, nil, { recipes = { "Pattern: Runecloth Gloves" } }),
    Craft("t18", 250, 280, "Make Runecloth Cuffs", { Opt("A", "Runecloth Cuffs", 39, { { "Bolt of Runecloth", 5 }, { "Ironweb Spider Silk", 1 }, { "Rune Thread", 1 } }) },
      { "Pattern from Pexmit in Mount Hyjal (hard to find). Binds when picked up.",
        { "Or the quest Threading a Solution from Kal'tinzan in Elderwild, Mount Hyjal (level 54, after Blight No More).", f = "Horde" } },
      { recipes = { "Pattern: Runecloth Cuffs" } }),
    Craft("t19", 280, 300, "Make Runecloth Shoulders", { Opt("A", "Runecloth Shoulders", 58, { { "Bolt of Runecloth", 7 }, { "Ironweb Spider Silk", 2 }, { "Rugged Leather", 4 }, { "Rune Thread", 1 } }) },
      { "Pattern: world drop or Auction House.", "Rare Wizardweave Turban pattern? Grab it: it also takes you to 300." }),
  },
})
end)
