local _, ns = ...

--[[
    Raid boss fights, TL;DR: a line or two per boss to jog your memory before
    the pull. Shown on the Bosses tab.
    Raids open December 9, 2026. Onyxia's Lair: the Classic fight (Forever's
    version may differ). Barrow Deeps and Hyjal Summit: bosses not revealed
    yet; add them here once the raids are out.
    [raid] = { { boss, "tip", "tip" }, ... } in the order you meet them
]]

ns.DungeonOrder = { "Barrow Deeps", "Hyjal Summit", "Onyxia's Lair" }

ns.RaidInfo = {
    ["Barrow Deeps"]  = "10 players, 8 bosses, under Mount Hyjal (tunnels from eastern Ashenvale). Bosses not revealed yet: tips come after the raid opens on Dec 9.",
    ["Hyjal Summit"]  = "20 players. Tier set pieces and the first legendary. Bosses not revealed yet: tips come after the raid opens on Dec 9.",
    ["Onyxia's Lair"] = "40 players. Needs the Onyxia attunement (Drakefire Amulet).",
}

ns.BossTips = {
    ["Barrow Deeps"] = {},
    ["Hyjal Summit"] = {},
    ["Onyxia's Lair"] = {
        { "Onyxia, phase 1 (100% to 65%)",
          "Tank turns her sideways. Nobody in front (Flame Breath) or behind (Tail Sweep): raid stands at her sides.",
          "Wing Buffet knocks the tank back: keep threat steady, DPS go easy at the start." },
        { "Onyxia, phase 2 (65% to 40%)",
          "She flies. Fireballs splash: spread out. Deep Breath crosses the room: run to the sides when she inhales.",
          "Whelps pour from the side caves: AoE them before they reach the healers." },
        { "Onyxia, phase 3 (40% to 0%)",
          "She lands. Bellowing Roar fears the raid every so often: Fear Ward, Tremor Totem, Berserker Rage.",
          "Lava cracks burst from the floor during the fear. Tank picks her up again; same positions as phase 1." },
    },
}
