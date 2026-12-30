local _, ns = ...

--[[
    When each list was last checked, and against which point in the game, so
    players can tell how fresh a pick is. Update the dates whenever a list is
    re-collected (see MAINTENANCE.md). Shown in the Gear footer, the Tier List
    tab and the About tab.
]]

ns.DataInfo = {
    -- the game state the lists describe
    gameState = "Phase 1: Onyxia's Lair, Barrow Deeps and Hyjal Summit (open since Dec 9, 2026). The Pre-raid lists are still in the Phase menu",
    -- what the latest re-check covered (the hotfixes it includes)
    covers    = "Pre-raid and Phase 1 lists re-checked Dec 29, 2026 against wowtbc.gg's current lists, after the Dec 14 raid gear buffs and the full Barrow Deeps loot.",
    lists = {
        { what = "Phase 1 lists (1st place)",    source = "wowtbc.gg T1 lists",            date = "Dec 29, 2026",
          note = "1st place per slot" },
        { what = "Phase 1 2nd / 3rd place",      source = "Icy Veins raid lists",          date = "Dec 30, 2026",
          note = "Icy Veins' raid pick where it differs, then its other options" },
        { what = "Pre-raid lists (1st place)",   source = "wowtbc.gg",                     date = "Dec 29, 2026" },
        { what = "Pre-raid 2nd / 3rd and Realistic", source = "Icy Veins gear guides",     date = "Dec 3, 2026",
          note = "guides last updated Nov 24, 2026" },
        { what = "Enchants",                      source = "wowtbc.gg",                     date = "Dec 30, 2026",
          note = "pre-raid and raid lists for every spec" },
        { what = "Hit and defense targets",       source = "Method, Destructoid, Warcraft Tavern", date = "Dec 30, 2026",
          note = "8% melee and ranged, 17% spells, 440 defense" },
        { what = "Tier list",                     source = "Icy Veins PvE tier lists",     date = "Dec 16, 2026" },
        { what = "Hunter pets",                   source = "warcrafttavern.com, exitlag.com", date = "Nov 25, 2026" },
        { what = "Raid consumables",              source = "rankedboost.com, Wowhead",     date = "Dec 11, 2026",
          note = "adds the Natural flasks; their recipes come from a Mount Hyjal quest" },
        { what = "Raid bosses",                   source = "Method, Warcraft Tavern, Icy Veins", date = "Dec 30, 2026",
          note = "every boss covered, Umbrinoth included" },
    },
    -- the short line under the Gear list
    stamp = "Updated Dec 29, 2026 · Pre-raid and Phase 1 lists",
}

-- PvE tier lists by role (Icy Veins; DPS and healers updated Dec 16, tanks Dec 10, 2026).
-- Specs are "CLASS:Spec" keys as in the gear lists.
ns.TierList = {
    source  = "Icy Veins PvE tier lists",
    url     = "https://www.icy-veins.com/wow-forever/tier-list-hub",
    updated = "Dec 16, 2026",
    note    = "Based on the first week of raids. The tank list is from Dec 10. "
           .. "Icy Veins calls the lists not final, so expect changes as more raids are logged.",
    roles = {
        { role = "DPS", tiers = {
            { "S", { "ROGUE:Subtlety", "ROGUE:Assassination", "WARLOCK:Affliction", "ROGUE:Combat",
                     "SHAMAN:Enhancement" } },
            { "A", { "PALADIN:Retribution", "WARRIOR:Fury", "DRUID:Balance", "PRIEST:Shadow",
                     "DRUID:Feral", "HUNTER:Survival" } },
            { "B", { "MAGE:Arcane", "MAGE:Fire", "SHAMAN:Elemental", "WARLOCK:Demonology",
                     "HUNTER:Marksmanship", "HUNTER:Beast Mastery", "WARRIOR:Arms" } },
            { "C", { "WARLOCK:Destruction" } },
            { "D", { "MAGE:Frost" } },
        } },
        { role = "Tank", tiers = {
            { "S", { "DRUID:Feral Tank" } },
            { "A", { "WARRIOR:Protection", "PALADIN:Protection" } },
        } },
        { role = "Healer", tiers = {
            { "S", { "DRUID:Restoration", "PRIEST:Holy" } },
            { "B", { "PRIEST:Discipline" } },
            { "C", { "SHAMAN:Restoration" } },
            { "F", { "PALADIN:Holy" } },
        } },
    },
}
