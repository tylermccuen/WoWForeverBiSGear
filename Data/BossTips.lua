local _, ns = ...

--[[
    Raid boss fights, TL;DR: a few short lines per boss to jog your memory
    before the pull. Shown on the Bosses tab.
    Checked Dec 11, 2026 (after the Dec 10 raid tuning) against Method's WoW
    Forever boss guides, Warcraft Tavern's Forever raid guides, Icy Veins'
    Onyxia guide and Blizzard's Dec 10 hotfix notes. Bosses that no trusted
    guide covers yet say so instead of guessing.
    [raid] = { { boss, "tip", "tip", ... }, ... } in the order you meet them
]]

ns.DungeonOrder = { "Onyxia's Lair", "Barrow Deeps", "Hyjal Summit" }

ns.BossTipsChecked = "Dec 11, 2026"

ns.RaidInfo = {
    ["Onyxia's Lair"] = "40 players, 1 boss, weekly lockout. Needs the Drakefire Amulet. Tuned up for Forever: tougher than Classic, "
        .. "Deep Breath reworked, elite dragonkin adds in phase 2, and she's no longer immune to Fire. World buffs drop when you zone in.",
    ["Barrow Deeps"] = "10 players, 9 bosses, weekly lockout. The first five are open in any order; the next three are behind "
        .. "a door that needs the Brooch of the Wardens (The Watchers reputation), and Umbrinoth was added later. Nerfed Dec 10: 25% less melee damage, several bosses weaker.",
    ["Hyjal Summit"] = "20 players, 13 bosses, weekly lockout. Bandalar first, then three wings in any order (Verdant Labyrinth, "
        .. "Undergrove, Southern Peaks), then the Rootspire finale. Nerfed Dec 10: 25% less melee damage, several bosses weaker.",
}

ns.BossTips = {
    ["Onyxia's Lair"] = {
        { "Onyxia, phase 1 (100% to 65%)",
          "Tank drags her to the back wall, back to the wall. Everyone else at her sides: Flame Breath in front, Tail Sweep behind.",
          "She can't be taunted and Knock Away cuts the tank's threat by 25%: DPS wait, keep another tank 2nd on threat." },
        { "Onyxia, phase 2 (65% to 40%)",
          "She flies. Elite dragonkin adds come in from the entrance and whelps from the sides: melee and off-tanks on adds, ranged burn her.",
          "Spread out for Fireballs (they wipe threat). Watch where she hovers and get out of her Breath's path across the room." },
        { "Onyxia, phase 3 (40% to 0%)",
          "Treat it like a new pull: tank takes her back to the wall, DPS wait for threat.",
          "Bellowing Roar fears the raid, then the floor cracks erupt: Fear Ward and Tremor Totem rotations, stand between the cracks." },
    },
    ["Barrow Deeps"] = {
        { "Chillhowl",
          "Two tanks: swap on Rime Slam as Bitter Cold stacks up; tank him near the edge.",
          "Spread 5 yards (Stalagmite Upheaval, Snowlder Toss). On Frigid Squall + Blizzard, run: be 20+ yards away when Furious Smash lands, then move him off the ice." },
        { "Elder Tangleclaw",
          "Kill the totems as they drop. Priority: Crushing Waters on a melee/healer, Fire, Wind, Water, then Earth (tank its Raging Rumblers).",
          "Spread 5 yards for Chain Lightning. Save cooldowns for Totemic Resurgence at 30%." },
        { "Khalith the Dreadspinner",
          "Two bosses: the main tank holds Broodweaver Arrax; kill both at the same time.",
          "Khalith fixates a player: keep her slowed and kite her around Arrax. Break webbed players out of Coiled Gallows. Dispel Ruinous Blight (poison)." },
        { "Well of Sorrow",
          "DPS race with a short enrage. Stay in melee range of the boss (Violent Swell). Frost resistance helps the tank with Hydraulic Press.",
          "Power Overwhelming boosts your damage but pulses: spread 8 yards, and step into a green puddle from a dead Corrupted Tear when stacks get high." },
        { "Amethrax",
          "Tank at the wall. Crystal Breaker knocks back and wipes threat: tanks swap after every cast and use defensives.",
          "Everyone behind him. Move as a group away from each Unstable Amethyst. Keep the raid topped up for Geode Pulse." },
        { "Del'lynar Songwood",
          "Behind the Brooch door. No trusted guide covers this fight yet; tips will be added once one does." },
        { "Ravus and Darlissa",
          "Behind the Brooch door. No trusted guide covers this fight yet; tips will be added once one does." },
        { "Sonya Darkhallow",
          "Behind the Brooch door; the last boss. No trusted guide covers this fight yet; tips will be added once one does." },
        { "Umbrinoth",
          "A ninth boss, added after the raid opened. No trusted guide covers this fight yet; tips will be added once one does." },
    },
    ["Hyjal Summit"] = {
        { "Bandalar, Summit Guardian",
          "Face Wild Slash (frontal tank buster) away from the raid. Off-tanks bring the Force of Nature treants to the boss for cleave; kill treants first.",
          "Spread 10 yards for Heaven's Wrath and dispel Entangling Roots fast. Watch your health on Thorns Aura." },
        { "Ancient of Decay",
          "Tanks swap every 1-2 stacks of Rotting Breath (less healing taken).",
          "Two players get Mycosis: dispel them away from the raid (it leaves mushrooms that re-apply it). On Putrefaction, move as a group off the mushrooms." },
        { "Time-Lost Battalion",
          "Three bosses take turns (Vaelorian, Basaltus, Astraea), then repeat from 40%. The free tank gathers the adds and picks up the next boss.",
          "Vaelorian: spread 10 yards, dispel Fel Kindling, kite away from Chaos Brand. Basaltus: dodge Boulder Toss, decurse. Astraea: take Arcane Bloom out before the dispel, burst the Prismatic Aegis shield." },
        { "Sylvestris Dusksong",
          "Sylvestris and her hippogryph Stormwraith share one health pool; at about 60% she mounts up and you face both. Two tanks: pick her up after Charged Shot's knockback.",
          "Spread out (Ricochet, Storm Leap, Lightning Aura) and leave Rain of Arrows. Decurse Ruination." },
        { "Old Gloomlurker",
          "Tank him in the middle and away from the Mist-Forgotten Horror so it doesn't heal him. Off-tank taunts after every Mournful Blow.",
          "On Beseech the Mists, ranged and two healers find the Horror and kill it. Heal through Gruesome Wail." },
        { "Gharalis the Abyssal",
          "Collect the Pearls of Elune from the water and place them on the pedestals to bring him up (Druids in Aquatic Form help). Two tanks for Vicious Bite.",
          "Jump in the water to wash off Reeking Miasma. At 0% Kathris comes out: get her to about 60%, then Gharalis returns with a buff: save cooldowns for round two." },
        { "Kathris the Haunted",
          "DPS check. Slows, stuns and AoE wanted; Tremor Totem and Fear Ward for fears; shadow resistance helps.",
          "At 30%, 20% and 10% she teleports and tethers players (5, then 8, then 10): they spread out of the puddles and the raid kills the souls before they reach her. Tank her at the edge so the raid starts far away." },
        { "Anara Chillwind",
          "Lunar (Arcane) and Umbral (Shadow) phases. Tank with Lunar or Umbral Fire hands her over and runs out to drop it away from the raid.",
          "Dispel Lunar and Umbral Marks at the edge of the room. Top up before Starfall; don't hit her Bulwark shield; survive Lunar Cascade's knockbacks and stay out of Singularity." },
        { "Elder Minderel",
          "Fights with Ala'ro and casts Moonfire (from Blizzard's Dec 10 notes). No trusted guide covers this fight yet." },
        { "Tracker Stillwind",
          "No trusted guide covers this fight yet; tips will be added once one does." },
        { "Council of Thorns",
          "No trusted guide covers this fight yet; tips will be added once one does." },
        { "Nythus the Dreambound",
          "No trusted guide covers this fight yet; tips will be added once one does." },
        { "The Wild King",
          "The last boss. Casts Dreamfall and Convoke the Spirits (from Blizzard's Dec 10 notes). No trusted guide covers this fight yet." },
    },
}

-- NPC IDs for the boss's 3D model on the Bosses tab (wowhead.com/forever NPC
-- database, Dec 11, 2026). Bosses made of several NPCs show the main one;
-- ones with no single NPC show the raid's icon instead.
ns.BossNPC = {
    ["Onyxia, phase 1 (100% to 65%)"] = 10184,
    ["Onyxia, phase 2 (65% to 40%)"]  = 10184,
    ["Onyxia, phase 3 (40% to 0%)"]   = 10184,
    ["Chillhowl"]                = 259867,
    ["Elder Tangleclaw"]         = 259904,
    ["Khalith the Dreadspinner"] = 259902,
    ["Well of Sorrow"]           = 259866,
    ["Amethrax"]                 = 259907,
    ["Del'lynar Songwood"]       = 259911,
    ["Ravus and Darlissa"]       = 259905,
    ["Sonya Darkhallow"]         = 259912,
    ["Bandalar, Summit Guardian"] = 249790,
    ["Ancient of Decay"]         = 250076,
    ["Sylvestris Dusksong"]      = 257638,
    ["Old Gloomlurker"]          = 250070,
    ["Gharalis the Abyssal"]     = 250075,
    ["Kathris the Haunted"]      = 250077,
    ["Anara Chillwind"]          = 249787,
    ["Elder Minderel"]           = 253861,
    ["Tracker Stillwind"]        = 250074,
    ["Nythus the Dreambound"]    = 250078,
    ["The Wild King"]            = 256466,
}

-- raid icons (the list headers, and bosses without a model)
ns.RaidIcon = {
    ["Onyxia's Lair"] = "Interface\\Icons\\INV_Misc_Head_Dragon_01",
    ["Barrow Deeps"]  = "Interface\\Icons\\Spell_Frost_ChillingBlast",
    ["Hyjal Summit"]  = "Interface\\Icons\\INV_Misc_Herb_14",
}

-- Raid bosses as item sources ("Hyjal Summit: Bandalar"), so the gear list can
-- show the boss's model and the Bosses tab can mark bosses that drop your gear.
-- name in sources = { NPC ID, model ID, raid }
local RAID_BOSSES = {
    ["Onyxia"]                   = { 10184, nil, "Onyxia's Lair" },
    ["Bandalar"]                 = { 249790, nil, "Hyjal Summit" },
    ["Umbrinoth"]                = { nil, nil, "Barrow Deeps" },
}
for tipName, npc in pairs(ns.BossNPC) do
    if not tipName:find("^Onyxia") and not tipName:find("^Bandalar") then
        RAID_BOSSES[tipName] = { npc, nil, nil }
    end
end
for _, raid in ipairs(ns.DungeonOrder) do
    for _, b in ipairs(ns.BossTips[raid] or {}) do
        local key = b[1]:find("^Onyxia") and "Onyxia" or (b[1]:find("^Bandalar") and "Bandalar") or b[1]
        RAID_BOSSES[key] = RAID_BOSSES[key] or { nil, nil, raid }
        RAID_BOSSES[key][3] = raid
    end
end
ns.Bosses = ns.Bosses or {}
for name, b in pairs(RAID_BOSSES) do
    if not ns.Bosses[name] then ns.Bosses[name] = b end
end

-- the name a Bosses tab row goes by in item sources
function ns.BossSourceName(tipName)
    if tipName:find("^Onyxia") then return "Onyxia" end
    if tipName:find("^Bandalar") then return "Bandalar" end
    return tipName
end
