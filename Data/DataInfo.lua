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
        { what = "Phase 1 2nd / 3rd place",      source = "Icy Veins raid lists",          date = "Dec 22, 2026",
          note = "Icy Veins' raid pick where it differs, then its other options; Protection Warrior has none yet" },
        { what = "Pre-raid lists (1st place)",   source = "wowtbc.gg",                     date = "Dec 29, 2026" },
        { what = "Pre-raid 2nd / 3rd and Realistic", source = "Icy Veins gear guides",     date = "Dec 3, 2026",
          note = "guides last updated Nov 24, 2026" },
        { what = "Tier list",                     source = "Icy Veins PvE tier lists",     date = "Nov 15, 2026" },
        { what = "Hunter pets",                   source = "warcrafttavern.com, exitlag.com", date = "Nov 25, 2026" },
        { what = "Raid consumables",              source = "rankedboost.com, Wowhead",     date = "Dec 11, 2026",
          note = "adds the Natural flasks; where their recipes drop isn't confirmed yet" },
        { what = "Raid bosses",                   source = "Method, Warcraft Tavern, Icy Veins", date = "Dec 11, 2026",
          note = "after the Dec 10 raid tuning; 9 bosses (Umbrinoth included) still waiting on a guide" },
    },
    -- the short line under the Gear list
    stamp = "Updated Dec 29, 2026 · Pre-raid and Phase 1 lists",
}

-- PvE tier lists by role (Icy Veins, "Pre-Raid Update", last updated Nov 15, 2026).
-- Specs are "CLASS:Spec" keys as in the gear lists.
ns.TierList = {
    source  = "Icy Veins PvE tier lists",
    url     = "https://www.icy-veins.com/wow-forever/tier-list-hub",
    updated = "Nov 15, 2026",
    note    = "Made before the Dec 4 and Dec 7 class tuning, and before any raid has been cleared. "
           .. "Icy Veins hasn't updated it since the raids opened on Dec 9.",
    roles = {
        { role = "DPS", tiers = {
            { "S", { "WARRIOR:Fury", "PALADIN:Retribution", "WARLOCK:Demonology", "HUNTER:Survival",
                     "HUNTER:Marksmanship", "HUNTER:Beast Mastery" } },
            { "A", { "DRUID:Feral", "WARLOCK:Affliction", "MAGE:Arcane", "SHAMAN:Enhancement",
                     "WARLOCK:Destruction", "MAGE:Fire" } },
            { "B", { "ROGUE:Combat", "ROGUE:Assassination", "ROGUE:Subtlety", "PRIEST:Shadow" } },
            { "C", { "SHAMAN:Elemental", "MAGE:Frost", "DRUID:Balance" } },
            { "D", { "WARRIOR:Arms" } },
        } },
        { role = "Tank", tiers = {
            { "S", { "WARRIOR:Protection" } },
            { "A", { "DRUID:Feral Tank" } },
            { "B", { "PALADIN:Protection" } },
        } },
        { role = "Healer", tiers = {
            { "S", { "PRIEST:Holy", "SHAMAN:Restoration" } },
            { "A", { "DRUID:Restoration" } },
            { "B", { "PRIEST:Discipline" } },
            { "C", { "PALADIN:Holy" } },
        } },
    },
}
