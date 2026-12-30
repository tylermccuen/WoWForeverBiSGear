local _, ns = ...

--[[
    PHASE 1 - Pre-raid (level 60) Best-in-Slot lists for World of Warcraft: Forever.

    Lists:    wowtbc.gg WoW Forever BiS lists ("Realistic" view, hand-picked,
              one item per slot), collected 23 November 2026,
              re-checked 29 December 2026.
    Item IDs: verified one by one against Forever item databases (kovarel.com,
              Wowhead Forever item pages, and Icy Veins' Forever
              item database) - not taken from Classic.

    Row format:  { slot, itemID, source [, hordeItemID, hordeSource] }
    When a Horde ID is given, the first item is the Alliance pick.
    See UPDATING.md for how to add a new phase.
]]

local SRC = "https://wowtbc.gg/warcraftforever/bis-list/"

-- Dungeon Set 2 (Tier 0.5) questline stages, both factions
local D2_WRIST = "Dungeon Set 2 quest: An Earnest Proposition"
local D2_HANDS = "Dungeon Set 2 quest: Just Compensation"
local D2_LEGS  = "Dungeon Set 2 quest: Anthion's Parting Words"
local D2_HEAD  = "Dungeon Set 2 quest: Saving the Best for Last"

local PIX50  = "Pix Xizzix (Booty Bay): 50 Tarnished Undermine Real"
local PIX75  = "Pix Xizzix (Booty Bay): 75 Tarnished Undermine Real"
local PIX100 = "Pix Xizzix (Booty Bay): 100 Tarnished Undermine Real"
local PIX125 = "Pix Xizzix (Booty Bay): 125 Tarnished Undermine Real"
local AV_EX  = "Stormpike Guard / Frostwolf Clan (Exalted)"
local LW, BS, TAILOR = "Crafted: Leatherworking", "Crafted: Blacksmithing", "Crafted: Tailoring"

-- Shared rows
local MARK        = { "Neck",    15411,  "Quest: In Dreams (Western Plaguelands)" }
local NACREOUS    = { "Neck",    22403,  "Stratholme: Cannon Master Willey" }
local TOOTH_GNARR = { "Neck",    13141,  "Upper Blackrock Spire: General Drakkisath" }
local HORN_VEHAN  = { "Neck",    275736, "Quest: Work Well Done (Mount Hyjal)" }
local BLACK_BARON = { "Back",    13340,  "Stratholme: Baron Rivendare" }
local ARCANOWEAVE = { "Back",    272411, PIX75 }
local HIDE_WILD   = { "Back",    18510,  LW }
local STALWART_CL = { "Back",    272415, PIX75 }
local DONJULIO    = { "Finger",  19325,  AV_EX }
local CUTTHROAT   = { "Finger",  272408, PIX75 }
local CHANNELER   = { "Finger",  272406, PIX75 }
local RUNEBAND    = { "Finger",  22339,  "Upper Blackrock Spire: Lord Valthalak" }
local MENDING     = { "Finger",  22334,  "Stratholme: Grand Crusader Dathrohan" }
local FORDRING    = { "Finger",  16058,  "Quest: In Dreams (Western Plaguelands)" }
local BREADTH     = { "Trinket", 13965,  "Quest: For The Horde! / General Drakkisath's Demise (Blackrock Spire)" }
local WYRMTHALAK  = { "Trinket", 22321,  "Lower Blackrock Spire: Overlord Wyrmthalak" }
local EYE_BEAST   = { "Trinket", 13968,  "Quest: For The Horde! / General Drakkisath's Demise (Blackrock Spire)" }
local WEAKNESS    = { "Trinket", 272438, PIX125 }
local SERENITY    = { "Trinket", 272439, PIX125 }
local ADAPTIVE    = { "Trinket", 272437, PIX125 }
local SMOLDERWEB  = { "Trinket", 13213,  "Lower Blackrock Spire: Mother Smolderweb" }
local SAGEBLADE   = { "Main Hand", 22383, BS }
local GIFT_MAGI   = { "Main Hand", 13360, "Stratholme: Balnazzar" }
local WITCHBLADE  = { "Main Hand", 13964, "Scholomance: Darkmaster Gandling" }
local THERAZANE   = { "Off Hand", 19315, AV_EX }
local LEI         = { "Off Hand", 19312, AV_EX }
local IMMOVABLE   = { "Off Hand", 19321, AV_EX }
local PENELOPE    = { "Off Hand", 15805, "Quest: Kirtonos the Herald (Scholomance)" }
local BLOODSEEKER = { "Ranged",  19107,  "Alterac Valley quest: Korrak the Bloodrager / Hero of the Stormpike / Hero of the Frostwolf" }
local BONECREEPER = { "Wand",    13938,  "Scholomance: Darkmaster Gandling" }
local LIVING      = { "Head",    252561, LW }
local BDH         = { "Head",    252605, LW }
local SPELLWEAVER = { "Head",    22267,  "Upper Blackrock Spire: General Drakkisath" }
local DAWN        = { "Chest",   252483, LW }
local TIMBER_TUN  = { "Chest",   252484, LW }
local ROBE_VOID   = { "Chest",   14153,  TAILOR }
local DARK_SUMMON = { "Chest",   280057, "Blackmaw Hold: Impaan the Imprisoner" }
local DEV_GLOVES  = { "Hands",   15063,  LW }
local DEV_LEGS    = { "Legs",    15062,  LW }
local ARCHMAGE_BT = { "Waist",   18405,  TAILOR }
local IRONFEATHER = { "Legs",    252486, LW }
local TORMENT     = { "Legs",    22342,  "Upper Blackrock Spire: Lord Valthalak" }
local OMNICAST    = { "Feet",    11822,  "Blackrock Depths: Golem Lord Argelmach" }
local TIMBER_MANT = { "Shoulder", 19050, TAILOR }
local NETHERPEARL = { "Wrist",   254067, TAILOR }
local LIBRAM_FERV = { "Relic",   23203,  "World drop" }
local STORM_TOTEM = { "Relic",   272432, PIX50 }
-- Songstone of Ironforge (Alliance) and Eye of Orgrimmar (Horde) have the same stats
local SONGSTONE   = { "Finger",  12543,  "Quest: The Princess's Surprise (Blackrock Depths)", 12545, "Quest: The Princess Saved? (Blackrock Depths)" }

local guides = {
    -- WARRIOR
    { class = "WARRIOR", spec = "Arms", url = SRC .. "arms-warrior/", items = {
        { "Head",     12640,  BS },
        MARK,
        { "Shoulder", 22241,  "Blackrock Depths: Warder Stilgiss" },
        { "Back",    272414, PIX75 },
        TIMBER_TUN,
        { "Wrist",    12936,  "Upper Blackrock Spire: Warchief Rend Blackhand" },
        DEV_GLOVES,
        { "Waist",    272403, PIX100 },
        DEV_LEGS,
        { "Feet",     226857, D2_LEGS },
        DONJULIO,
        { "Finger",  260219, "Quest: Blackmaw Reclamation (Blackmaw Hold)" },
        { "Trinket", 19289,  "Darkmoon Faire: Elementals Deck" },
        WYRMTHALAK,
        { "Two Hand", 12790,  BS },
        BLOODSEEKER,
    } },
    { class = "WARRIOR", spec = "Fury", url = SRC .. "fury-warrior/", items = {
        { "Head",     12640,  BS },
        MARK,
        { "Shoulder", 22241,  "Blackrock Depths: Warder Stilgiss" },
        BLACK_BARON,
        TIMBER_TUN,
        { "Wrist",    12936,  "Upper Blackrock Spire: Warchief Rend Blackhand" },
        DEV_GLOVES,
        { "Waist",    272403, PIX100 },
        DEV_LEGS,
        { "Feet",     226857, D2_LEGS },
        DONJULIO,
        { "Finger",   260219, "Quest: Blackmaw Reclamation (Blackmaw Hold)" },
        WYRMTHALAK,
        { "Trinket", 19289,  "Darkmoon Faire: Elementals Deck" },
        { "Main Hand", 22384, BS },
        { "Off Hand", 12590,  "Upper Blackrock Spire: Warchief Rend Blackhand" },
        BLOODSEEKER,
    } },
    { class = "WARRIOR", spec = "Protection", url = SRC .. "protection-warrior/", items = {
        { "Head",     226869, D2_HEAD },
        HORN_VEHAN,
        { "Shoulder", 226867, D2_LEGS },
        STALWART_CL,
        { "Chest",    226862, D2_HEAD },
        { "Wrist",   226865, D2_WRIST },
        { "Hands",    226870, D2_HANDS },
        { "Waist",   272403, PIX100 },
        { "Legs",    13498,  "Upper Blackrock Spire: Goraluk Anvilcrack" },
        { "Feet",    226871, D2_LEGS },
        DONJULIO,
        CUTTHROAT,
        ADAPTIVE,
        { "Trinket",  18466,  "Quest: Codex of Defense (Dire Maul West)" },
        { "Main Hand", 11684, "Blackrock Depths: Emperor Dagran Thaurissan" },
        IMMOVABLE,
        { "Ranged",  18323,  "Dire Maul East: Zevrim Thornhoof" },
    } },

    -- PALADIN
    { class = "PALADIN", spec = "Holy", url = SRC .. "holy-paladin/", items = {
        { "Head",    226981, D2_HEAD },
        { "Neck",    18317,  "Dire Maul East: Hydrospawn" },
        { "Shoulder", 18720,  "Stratholme: Balnazzar" },
        HIDE_WILD,
        { "Chest",   250601, "Crafted: Blacksmithing" },
        { "Wrist",    226977, D2_WRIST },
        { "Hands",   273363, "PvP: Honor vendor" },
        ARCHMAGE_BT,
        { "Legs",     250600, BS },
        { "Feet",     226983, D2_LEGS },
        { "Finger",  18103,  "Upper Blackrock Spire: Warchief Rend Blackhand" },
        { "Finger",  22326,  "Scholomance: Kormok" },
        SERENITY,
        { "Trinket", 11832,  "Blackrock Depths: Ambassador Flamelash" },
        { "Main Hand", 22315, "Dire Maul East: Isalien" },
        { "Off Hand", 13205,  "Lower Blackrock Spire: Gizrul the Slavener" },
        { "Relic",    272436, PIX50 },
    } },
    { class = "PALADIN", spec = "Protection", url = SRC .. "protection-paladin/", items = {
        { "Head",    226989, D2_HEAD },
        HORN_VEHAN,
        { "Shoulder", 226969, D2_LEGS },
        STALWART_CL,
        { "Chest",    226992, D2_HEAD },
        { "Wrist",    226985, D2_WRIST },
        { "Hands",   250553, "Crafted: Blacksmithing" },
        { "Waist",   272405, PIX100 },
        { "Legs",     226988, D2_LEGS },
        { "Feet",     226991, D2_LEGS },
        DONJULIO,
        RUNEBAND,
        ADAPTIVE,
        WYRMTHALAK,
        SAGEBLADE,
        IMMOVABLE,
        LIBRAM_FERV,
    } },
    { class = "PALADIN", spec = "Retribution", url = SRC .. "retribution-paladin/", items = {
        { "Head",    12640,  BS },
        MARK,
        { "Shoulder", 226969, D2_LEGS },
        ARCANOWEAVE,
        { "Chest",   226973, D2_HEAD },
        { "Wrist",    226970, D2_WRIST },
        { "Hands",   226975, D2_HANDS },
        { "Waist",   226971, D2_HANDS },
        { "Legs",    252606, LW },
        { "Feet",     226974, D2_LEGS },
        DONJULIO,
        { "Finger",   22433,  "Scholomance: Darkmaster Gandling" },
        { "Trinket", 11815,  "Blackrock Depths: Emperor Dagran Thaurissan" },
        -- Rune of the Guard Captain is a Horde quest; the Alliance version of that quest chain gives Cleansed Vilebranch Medallion
        WYRMTHALAK,
        { "Two Hand", 13285,  "Lower Blackrock Spire: Spirestone Battle Lord" },
        LIBRAM_FERV,
    } },

    -- HUNTER
    { class = "HUNTER", spec = "Beast Mastery", url = SRC .. "beast-mastery-hunter/", items = {
        BDH,
        MARK,
        { "Shoulder", 16708,  "Stratholme: Cannon Master Willey" },
        BLACK_BARON,
        DAWN,
        { "Wrist",   226885, D2_WRIST },
        DEV_GLOVES,
        { "Waist",    22232,  "Lower Blackrock Spire: Urok Doomhowl" },
        DEV_LEGS,
        { "Feet",     226881, D2_LEGS },
        DONJULIO,
        CUTTHROAT,
        BREADTH,
        WYRMTHALAK,
        { "Two Hand", 279910, "Quest: Mapping the Way Forward (The Shaper's Terrace)" },
        { "Ranged",   13023,  "World drop" },
    } },
    { class = "HUNTER", spec = "Marksmanship", url = SRC .. "marksmanship-hunter/", items = {
        BDH,
        MARK,
        { "Shoulder", 16708,  "Stratholme: Cannon Master Willey" },
        BLACK_BARON,
        DAWN,
        { "Wrist",   226885, D2_WRIST },
        DEV_GLOVES,
        { "Waist",    22232,  "Lower Blackrock Spire: Urok Doomhowl" },
        DEV_LEGS,
        { "Feet",    226881, D2_LEGS },
        DONJULIO,
        CUTTHROAT,
        BREADTH,
        WYRMTHALAK,
        -- wowtbc now lists the two-hander; the one-hand pair stays as a weapon choice
        { "Two Hand", 279910, "Quest: Mapping the Way Forward (The Shaper's Terrace)" },
        { "Ranged",    13023,  "World drop" },
    } },
    { class = "HUNTER", spec = "Survival", url = SRC .. "survival-hunter/", items = {
        BDH,
        MARK,
        { "Shoulder", 272640, "PvP: Honor vendor" },
        BLACK_BARON,
        DAWN,
        { "Wrist",   226885, D2_WRIST },
        { "Hands",   272495, "PvP: Honor vendor" },
        { "Waist",    272397, PIX100 },
        { "Legs",    18736,  "World drop (binds when equipped, Auction House)" },
        { "Feet",    13967,  "Scholomance: Kirtonos the Herald" },
        DONJULIO,
        CUTTHROAT,
        WYRMTHALAK,
        BREADTH,
        { "Two Hand", 13285,  "Lower Blackrock Spire: Spirestone Battle Lord" },
        BLOODSEEKER,
    } },

    -- ROGUE
    { class = "ROGUE", spec = "Assassination", url = SRC .. "assassination-rogue/", items = {
        { "Head",     226829, D2_HEAD },
        MARK,
        { "Shoulder", 15058,  LW },
        BLACK_BARON,
        DAWN,
        { "Wrist",    226830, D2_WRIST },
        { "Hands",    21278,  LW },
        { "Waist",   226832, D2_HANDS },
        { "Legs",     15057,  LW },
        { "Feet",     226831, D2_LEGS },
        DONJULIO,
        CUTTHROAT,
        WYRMTHALAK,
        { "Trinket", 19289,  "Darkmoon Faire: Elementals Deck" },
        { "Main Hand", 12590, "Upper Blackrock Spire: Warchief Rend Blackhand" },
        { "Off Hand",  18392, "Dire Maul West: Prince Tortheldrin" },
        BLOODSEEKER,
    } },
    { class = "ROGUE", spec = "Combat", url = SRC .. "combat-rogue/", items = {
        { "Head",     226829, D2_HEAD },
        MARK,
        { "Shoulder", 226826, D2_LEGS },
        BLACK_BARON,
        DAWN,
        { "Wrist",    226830, D2_WRIST },
        DEV_GLOVES,
        { "Waist",    272395, PIX100 },
        DEV_LEGS,
        { "Feet",     226831, D2_LEGS },
        DONJULIO,
        CUTTHROAT,
        WYRMTHALAK,
        { "Trinket", 19289,  "Darkmoon Faire: Elementals Deck" },
        { "Main Hand", 22384,  BS },
        { "Off Hand", 12590,  "Upper Blackrock Spire: Warchief Rend Blackhand" },
        BLOODSEEKER,
    } },
    { class = "ROGUE", spec = "Subtlety", url = SRC .. "subtlety-rogue/", items = {
        { "Head",     226829, D2_HEAD },
        MARK,
        { "Shoulder", 226826, D2_LEGS },
        BLACK_BARON,
        DAWN,
        { "Wrist",    226830, D2_WRIST },
        DEV_GLOVES,
        { "Waist",    272395, PIX100 },
        DEV_LEGS,
        { "Feet",     226831, D2_LEGS },
        DONJULIO,
        CUTTHROAT,
        WYRMTHALAK,
        { "Trinket", 19289,  "Darkmoon Faire: Elementals Deck" },
        { "Main Hand", 22384,  BS },
        { "Off Hand", 12590,  "Upper Blackrock Spire: Warchief Rend Blackhand" },
        BLOODSEEKER,
    } },

    -- PRIEST
    { class = "PRIEST", spec = "Discipline", url = SRC .. "discipline-priest/", items = {
        { "Head",     226947, D2_HEAD },
        { "Neck",     18723,  "Stratholme: Ramstein the Gorger" },
        { "Shoulder", 14139,  TAILOR },
        HIDE_WILD,
        { "Chest",    226945, D2_HEAD },
        { "Wrist",    226949, D2_WRIST },
        { "Hands",    226950, D2_HANDS },
        { "Waist",    272394, PIX100 },
        { "Legs",     226946, D2_LEGS },
        { "Feet",     226952, D2_LEGS },
        MENDING,
        { "Finger",   272407, PIX75 },
        SERENITY,
        { "Trinket", 11832,  "Blackrock Depths: Ambassador Flamelash" },
        GIFT_MAGI,
        LEI,
        { "Wand",     22254,  "Blackrock Depths: Trash Drop" },
    } },
    { class = "PRIEST", spec = "Holy", url = SRC .. "holy-priest/", items = {
        { "Head",     226947, D2_HEAD },
        { "Neck",     18723,  "Stratholme: Ramstein the Gorger" },
        { "Shoulder", 14139,  TAILOR },
        HIDE_WILD,
        { "Chest",    226945, D2_HEAD },
        { "Wrist",    226949, D2_WRIST },
        { "Hands",    226950, D2_HANDS },
        { "Waist",    272394, PIX100 },
        { "Legs",     226946, D2_LEGS },
        { "Feet",     226952, D2_LEGS },
        MENDING,
        { "Finger",   272407, PIX75 },
        SERENITY,
        { "Trinket", 11832,  "Blackrock Depths: Ambassador Flamelash" },
        GIFT_MAGI,
        LEI,
        { "Wand",     22254,  "Blackrock Depths: Trash Drop" },
    } },
    { class = "PRIEST", spec = "Shadow", url = SRC .. "shadow-priest/", items = {
        SPELLWEAVER,
        NACREOUS,
        { "Shoulder", 226955, D2_LEGS },
        ARCANOWEAVE,
        { "Chest",   14136,  "Crafted: Tailoring" },
        NETHERPEARL,
        { "Hands",    14146,  TAILOR },
        ARCHMAGE_BT,
        TORMENT,
        { "Feet",     226959, D2_LEGS },
        RUNEBAND,
        CHANNELER,
        WEAKNESS,
        EYE_BEAST,
        { "Main Hand", 18372, "Dire Maul West: Immol'thar" },
        { "Off Hand",  19309, AV_EX },
        { "Wand",      13396, "Stratholme: Skul (rare)" },
    } },

    -- SHAMAN
    { class = "SHAMAN", spec = "Elemental", url = SRC .. "elemental-shaman/", items = {
        { "Head",     227002, D2_HEAD },
        NACREOUS,
        { "Shoulder", 227003, D2_LEGS },
        ARCANOWEAVE,
        DARK_SUMMON,
        { "Wrist",    227001, D2_WRIST },
        { "Hands",    227006, D2_HANDS },
        { "Waist",    227008, D2_HANDS },
        IRONFEATHER,
        { "Feet",     227007, D2_LEGS },
        CHANNELER,
        RUNEBAND,
        WEAKNESS,
        { "Trinket",  18471,  "Quest: Frost Shock and You (Dire Maul West)" },
        WITCHBLADE,
        THERAZANE,
        { "Relic",   23199,  "World drop" },
    } },
    { class = "SHAMAN", spec = "Enhancement", url = SRC .. "enhancement-shaman/", items = {
        { "Head",     227021, D2_HEAD },
        NACREOUS,
        { "Shoulder", 227003, D2_LEGS },
        ARCANOWEAVE,
        { "Chest",    227024, D2_HEAD },
        { "Wrist",    227017, D2_WRIST },
        { "Hands",    227022, D2_HANDS },
        { "Waist",    227018, D2_HANDS },
        { "Legs",     252606, LW },
        { "Feet",     14616,  "Scholomance: Drop" },
        DONJULIO,
        CHANNELER,
        WYRMTHALAK,
        BREADTH,
        { "Two Hand", 13285,  "Lower Blackrock Spire: Spirestone Battle Lord" },
        STORM_TOTEM,
    } },
    { class = "SHAMAN", spec = "Restoration", url = SRC .. "restoration-shaman/", items = {
        LIVING,
        { "Neck",    18317,  "Dire Maul East: Hydrospawn" },
        { "Shoulder", 227011, D2_LEGS },
        HIDE_WILD,
        { "Chest",    227016, D2_HEAD },
        { "Wrist",    227009, D2_WRIST },
        { "Hands",    227014, D2_HANDS },
        { "Waist",    227010, D2_HANDS },
        { "Legs",    12756,  "Quest: Leggings of Arcana (Winterspring)" },
        { "Feet",     227015, D2_LEGS },
        MENDING,
        { "Finger",  18395,  "Dire Maul West: Prince Tortheldrin" },
        SERENITY,
        { "Trinket", 11832,  "Blackrock Depths: Ambassador Flamelash" },
        GIFT_MAGI,
        PENELOPE,
        { "Relic",   22345,  "Dire Maul East: Isalien" },
    } },

    -- MAGE
    { class = "MAGE", spec = "Arcane", url = SRC .. "arcane-mage/", items = {
        { "Head",     226935, D2_HEAD },
        NACREOUS,
        { "Shoulder", 226936, D2_LEGS },
        ARCANOWEAVE,
        { "Chest",    14152,  TAILOR },
        { "Wrist",    226929, D2_WRIST },
        { "Hands",    226930, D2_HANDS },
        ARCHMAGE_BT,
        { "Legs",     226933, D2_LEGS },
        { "Feet",     226931, D2_LEGS },
        CHANNELER,
        SONGSTONE,
        EYE_BEAST,
        WEAKNESS,
        SAGEBLADE,
        THERAZANE,
        BONECREEPER,
    } },
    { class = "MAGE", spec = "Fire", url = SRC .. "fire-mage/", items = {
        { "Head",     226935, D2_HEAD },
        NACREOUS,
        { "Shoulder", 226936, D2_LEGS },
        ARCANOWEAVE,
        { "Chest",    14152,  TAILOR },
        { "Wrist",    226929, D2_WRIST },
        { "Hands",    226930, D2_HANDS },
        ARCHMAGE_BT,
        { "Legs",     226933, D2_LEGS },
        { "Feet",     226931, D2_LEGS },
        CHANNELER,
        RUNEBAND,
        WEAKNESS,
        EYE_BEAST,
        SAGEBLADE,
        { "Off Hand", 19311,  AV_EX },
        BONECREEPER,
    } },
    { class = "MAGE", spec = "Frost", url = SRC .. "frost-mage/", items = {
        { "Head",     226935, D2_HEAD },
        NACREOUS,
        { "Shoulder", 226936, D2_LEGS },
        ARCANOWEAVE,
        { "Chest",    14152,  TAILOR },
        { "Wrist",    226929, D2_WRIST },
        { "Hands",    226930, D2_HANDS },
        ARCHMAGE_BT,
        { "Legs",     226933, D2_LEGS },
        { "Feet",     226931, D2_LEGS },
        CHANNELER,
        RUNEBAND,
        WEAKNESS,
        EYE_BEAST,
        SAGEBLADE,
        { "Off Hand", 19310,  AV_EX },
        { "Wand",     19108,  "Alterac Valley quest: Korrak the Bloodrager / Hero of the Stormpike / Hero of the Frostwolf" },
    } },

    -- WARLOCK
    { class = "WARLOCK", spec = "Affliction", url = SRC .. "affliction-warlock/", items = {
        SPELLWEAVER,
        { "Neck",     18691,  "Scholomance: Vectus" },
        TIMBER_MANT,
        ARCANOWEAVE,
        ROBE_VOID,
        { "Wrist",   18497,  "Dire Maul North: Guard Mol'dar / Guard Fengus / Guard Slip'kik" },
        { "Hands",    18407,  TAILOR },
        ARCHMAGE_BT,
        TORMENT,
        OMNICAST,
        SONGSTONE,
        { "Finger",  22433,  "Scholomance: Darkmaster Gandling" },
        WEAKNESS,
        { "Trinket",  18467,  "Quest: Harnessing Shadows (Dire Maul West)" },
        SAGEBLADE,
        { "Off Hand", 19309,  AV_EX },
        { "Wand",     13396,  "Stratholme: Skul (rare)" },
    } },
    { class = "WARLOCK", spec = "Demonology", url = SRC .. "demonology-warlock/", items = {
        SPELLWEAVER,
        NACREOUS,
        TIMBER_MANT,
        ARCANOWEAVE,
        ROBE_VOID,
        { "Wrist",    18497,  "Dire Maul North: Guard Mol'dar / Guard Fengus / Guard Slip'kik" },
        { "Hands",    226911, D2_HANDS },
        ARCHMAGE_BT,
        { "Legs",     13170,  "Lower Blackrock Spire: Highlord Omokk" },
        OMNICAST,
        RUNEBAND,
        CHANNELER,
        WEAKNESS,
        EYE_BEAST,
        SAGEBLADE,
        { "Off Hand", 19311,  AV_EX },
        BONECREEPER,
    } },
    { class = "WARLOCK", spec = "Destruction", url = SRC .. "destruction-warlock/", items = {
        SPELLWEAVER,
        NACREOUS,
        TIMBER_MANT,
        ARCANOWEAVE,
        ROBE_VOID,
        { "Wrist",    18497,  "Dire Maul North: Guard Mol'dar / Guard Fengus / Guard Slip'kik" },
        { "Hands",   14146,  TAILOR },
        ARCHMAGE_BT,
        { "Legs",     13170,  "Lower Blackrock Spire: Highlord Omokk" },
        OMNICAST,
        CHANNELER,
        RUNEBAND,
        WEAKNESS,
        { "Trinket",  18467,  "Quest: Harnessing Shadows (Dire Maul West)" },
        SAGEBLADE,
        THERAZANE,
        BONECREEPER,
    } },

    -- DRUID
    { class = "DRUID", spec = "Balance", url = SRC .. "balance-druid/", items = {
        { "Head",     226773, D2_HEAD },
        NACREOUS,
        { "Shoulder", 226778, D2_LEGS },
        ARCANOWEAVE,
        { "Chest",    226776, D2_HEAD },
        { "Wrist",    226775, D2_WRIST },
        { "Hands",    226777, D2_HANDS },
        ARCHMAGE_BT,
        IRONFEATHER,
        { "Feet",     226774, D2_LEGS },
        RUNEBAND,
        CHANNELER,
        EYE_BEAST,
        WEAKNESS,
        { "Main Hand", 18048,  "Upper Blackrock Spire: Goraluk Anvilcrack" },
        THERAZANE,
        { "Relic",    272430, PIX50 },
    } },
    { class = "DRUID", spec = "Feral", url = SRC .. "feral-dps-druid/", items = {
        { "Head",     226792, D2_HEAD },
        { "Neck",    19491,  "Darkmoon Faire: 1,200 tickets" },
        { "Shoulder", 226790, D2_LEGS },
        BLACK_BARON,
        TIMBER_TUN,
        { "Wrist",   226788, D2_WRIST },
        { "Hands",    19049,  LW },
        { "Waist",    272396, PIX100 },
        { "Legs",     15065,  LW },
        { "Feet",    226794, D2_LEGS },
        DONJULIO,
        CUTTHROAT,
        BREADTH,
        { "Trinket",  280065, "Blackmaw Hold: Blackmaw Behemoth" },
        { "Two Hand", 19323,  AV_EX },
        { "Relic",    272427, PIX50 },
    } },
    { class = "DRUID", spec = "Feral Tank", url = SRC .. "feral-tank-druid/", items = {
        { "Head",    226801, D2_HEAD },
        HORN_VEHAN,
        { "Shoulder", 226798, D2_LEGS },
        STALWART_CL,
        { "Chest",    226804, D2_HEAD },
        { "Wrist",    226796, D2_WRIST },
        { "Hands",    226802, D2_HANDS },
        { "Waist",    287040, "World drop" },
        { "Legs",     226799, D2_LEGS },
        { "Feet",     226803, D2_LEGS },
        { "Finger",   15855,  "Quest: Hidden Treasures (Eastern Plaguelands)" },
        { "Finger",   260216, "Quest: Blackmaw Reclamation (Blackmaw Hold)" },
        ADAPTIVE,
        WYRMTHALAK,
        { "Two Hand", 18531,  "Dire Maul North: Mizzle the Crafty (tribute chest)" },
        { "Relic",    23198,  "Stratholme: Magistrate Barthilas" },
    } },
    { class = "DRUID", spec = "Restoration", url = SRC .. "restoration-druid/", items = {
        LIVING,
        { "Neck",     10829,  "Sunken Temple: Shade of Eranikus" },
        { "Shoulder", 226785, D2_LEGS },
        { "Back",     18350,  "Dire Maul West: Magister Kalendris" },
        { "Chest",    12462,  "Sunken Temple: Avatar of Hakkar (very rare)" },
        { "Wrist",    226782, D2_WRIST },
        { "Hands",    226784, D2_HANDS },
        { "Waist",    272398, PIX100 },
        { "Legs",     16694,  "Stratholme: Baron Rivendare" },
        { "Feet",     226781, D2_LEGS },
        { "Finger",   275740, "Quest: Work Well Done (Mount Hyjal)" },
        { "Finger",   284079, "Western Plaguelands: Scarlet High Clerist (rare)" },
        { "Trinket", 19288,  "Darkmoon Faire: Portals Deck" },
        SERENITY,
        GIFT_MAGI,
        PENELOPE,
        { "Relic",   22398,  "Lower Blackrock Spire: Mor Grayhoof" },
    } },
}

--[[
    2nd and 3rd place picks and the Realistic set come from Icy Veins' WoW
    Forever gear guides: Data/Phase1Options.lua (ns.Phase1Options), generated
    by tools/gen_options.py.
]]

-- Hunter quiver / ammo: the standard picks (item data from the Forever
-- databases). Bows and crossbows use a quiver and arrows, guns an ammo pouch
-- and bullets; the Gear tab ranks only the ones that fit your ranged weapon.
local AV_REP = "Alterac Valley: Revered with Stormpike Guard / Frostwolf Clan"
local HUNTER_AMMO = {
    items = {
        { "Quiver", 19319, AV_REP, note = "Best quiver (bows, crossbows), 15% ranged attack speed", ammo = "bow" },
        { "Quiver", 19320, AV_REP, note = "Best ammo pouch (guns), 15% ranged attack speed", ammo = "gun" },
        { "Ammo",   12654, "Lower Blackrock Spire: Shadow Hunter Vosh'gajin", note = "Best arrows (bows, crossbows), +20 dps", ammo = "bow" },
        { "Ammo",   13377, "Stratholme: Cannon Master Willey", note = "Best bullets (guns), +20.5 dps", ammo = "gun" },
    },
    alts = {
        { "Quiver", 2662, "Blackrock Depths: Ribbly Screwspigot", note = "Quiver, 14% attack speed", ammo = "bow" },
        { "Quiver", 2663, "Blackrock Depths: Ribbly Screwspigot", note = "Ammo pouch for guns, 14% attack speed", ammo = "gun" },
    },
    realistic = {
        { "Quiver", 19320, AV_REP, note = "Ammo pouch for guns, 15% attack speed", ammo = "gun" },
        { "Quiver", 19319, AV_REP, note = "Quiver for bows, 15% attack speed", ammo = "bow" },
        { "Ammo",   13377, "Stratholme: Cannon Master Willey", note = "Best bullets (guns), +20.5 dps", ammo = "gun" },
        { "Ammo",   12654, "Lower Blackrock Spire: Shadow Hunter Vosh'gajin", note = "Best arrows (bows, crossbows), +20 dps", ammo = "bow" },
    },
}

-- which ranged weapon each quiver / ammo item goes with (the Gear tab ranks
-- only the ones that match the hunter's bow or gun)
ns.AMMO_KIND = ns.AMMO_KIND or {}
for _, list in pairs(HUNTER_AMMO) do
    for _, row in ipairs(list) do ns.AMMO_KIND[row[2]] = row.ammo end
end

-- Tier 0.5 piece -> the Tier 0 piece its quest needs (kovarel.com)
local TIER0 = {
    [226773] = { 16720, "Scholomance: Darkmaster Gandling" },            -- Feralheart Cowl -> Wildheart Cowl
    [226774] = { 16715, "Lower Blackrock Spire: Mother Smolderweb" },    -- Feralheart Galoshes -> Wildheart Boots
    [226775] = { 16714, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Feralheart Wraps -> Wildheart Bracers
    [226776] = { 16706, "Upper Blackrock Spire: General Drakkisath" },   -- Feralheart Vest -> Wildheart Vest
    [226777] = { 16717, "Stratholme: The Unforgiven" },                  -- Feralheart Hands -> Wildheart Gloves
    [226778] = { 16718, "Lower Blackrock Spire: Gizrul the Slavener" },  -- Feralheart Spaulders -> Wildheart Spaulders
    [226780] = { 16716, "Scholomance: The Ravenian" },                   -- Feralheart Cord -> Wildheart Belt
    [226781] = { 16715, "Lower Blackrock Spire: Mother Smolderweb" },    -- Feralheart Sandals -> Wildheart Boots
    [226782] = { 16714, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Feralheart Bindings -> Wildheart Bracers
    [226784] = { 16717, "Stratholme: The Unforgiven" },                  -- Feralheart Gauntlets -> Wildheart Gloves
    [226785] = { 16718, "Lower Blackrock Spire: Gizrul the Slavener" },  -- Feralheart Mantle -> Wildheart Spaulders
    [226786] = { 16720, "Scholomance: Darkmaster Gandling" },            -- Feralheart Headdress -> Wildheart Cowl
    [226789] = { 16716, "Scholomance: The Ravenian" },                   -- Feralheart Girdle -> Wildheart Belt
    [226791] = { 16719, "Stratholme: Baron Rivendare" },                 -- Feralheart Trousers -> Wildheart Kilt
    [226792] = { 16720, "Scholomance: Darkmaster Gandling" },            -- Feralheart Cap -> Wildheart Cowl
    [226793] = { 16717, "Stratholme: The Unforgiven" },                  -- Feralheart Fists -> Wildheart Gloves
    [226794] = { 16715, "Lower Blackrock Spire: Mother Smolderweb" },    -- Feralheart Walkers -> Wildheart Boots
    [226795] = { 16706, "Upper Blackrock Spire: General Drakkisath" },   -- Feralheart Tunic -> Wildheart Vest
    [226796] = { 16714, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Feralheart Wristguards -> Wildheart Bracers
    [226797] = { 16716, "Scholomance: The Ravenian" },                   -- Feralheart Waistguard -> Wildheart Belt
    [226798] = { 16718, "Lower Blackrock Spire: Gizrul the Slavener" },  -- Feralheart Pauldrons -> Wildheart Spaulders
    [226799] = { 16719, "Stratholme: Baron Rivendare" },                 -- Feralheart Legguards -> Wildheart Kilt
    [226801] = { 16720, "Scholomance: Darkmaster Gandling" },            -- Feralheart Faceguard -> Wildheart Cowl
    [226802] = { 16717, "Stratholme: The Unforgiven" },                  -- Feralheart Grips -> Wildheart Gloves
    [226803] = { 16715, "Lower Blackrock Spire: Mother Smolderweb" },    -- Feralheart Treads -> Wildheart Boots
    [226804] = { 16706, "Upper Blackrock Spire: General Drakkisath" },   -- Feralheart Armor -> Wildheart Vest
    [226825] = { 16721, "Upper Blackrock Spire: General Drakkisath" },   -- Darkmantle Tunic -> Shadowcraft Tunic
    [226826] = { 16708, "Stratholme: Cannon Master Willey" },            -- Darkmantle Spaulders -> Shadowcraft Spaulders
    [226827] = { 16709, "Stratholme: Baron Rivendare / Madam Swyndle (vendor)" }, -- Darkmantle Pants -> Shadowcraft Pants
    [226828] = { 16712, "Lower Blackrock Spire: Shadow Hunter Vosh'gajin" }, -- Darkmantle Grips -> Shadowcraft Gloves
    [226829] = { 16707, "Scholomance: Darkmaster Gandling" },            -- Darkmantle Cap -> Shadowcraft Cap
    [226830] = { 16710, "Scholomance: Instructor Malicia" },             -- Darkmantle Bracers -> Shadowcraft Bracers
    [226831] = { 16711, "Scholomance: Rattlegore" },                     -- Darkmantle Footpads -> Shadowcraft Boots
    [226832] = { 16713, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Darkmantle Belt -> Shadowcraft Belt
    [226857] = { 16734, "Scholomance: Kirtonos the Herald" },            -- Battleboots of Heroism -> Boots of Valor
    [226858] = { 16733, "Upper Blackrock Spire: Warchief Rend Blackhand / Madam Swyndle (vendor)" }, -- Spaulders of Heroism -> Spaulders of Valor
    [226859] = { 16732, "Stratholme: Baron Rivendare" },                 -- Legplates of Heroism -> Legplates of Valor
    [226861] = { 16737, "Stratholme: Ramstein the Gorger" },             -- Gauntlets of Heroism -> Gauntlets of Valor
    [226862] = { 16730, "Upper Blackrock Spire: General Drakkisath" },   -- Breastplate of Heroism -> Breastplate of Valor
    [226864] = { 16736, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Belt of Heroism -> Belt of Valor
    [226865] = { 16735, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Wristguards of Heroism -> Bracers of Valor
    [226866] = { 16736, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Waistguard of Heroism -> Belt of Valor
    [226867] = { 16733, "Upper Blackrock Spire: Warchief Rend Blackhand / Madam Swyndle (vendor)" }, -- Pauldrons of Heroism -> Spaulders of Valor
    [226868] = { 16732, "Stratholme: Baron Rivendare" },                 -- Legguards of Heroism -> Legplates of Valor
    [226869] = { 16731, "Scholomance: Darkmaster Gandling" },            -- Faceguard of Heroism -> Helm of Valor
    [226870] = { 16737, "Stratholme: Ramstein the Gorger" },             -- Handguards of Heroism -> Gauntlets of Valor
    [226871] = { 16734, "Scholomance: Kirtonos the Herald" },            -- Sabatons of Heroism -> Boots of Valor
    [226872] = { 16730, "Upper Blackrock Spire: General Drakkisath" },   -- Chestguard of Heroism -> Breastplate of Valor
    [226881] = { 16675, "Stratholme: Nerub'enkan" },                     -- Beastmaster's Treads -> Beaststalker's Boots
    [226882] = { 16678, "Stratholme: Baron Rivendare" },                 -- Beastmaster's Pants -> Beaststalker's Pants
    [226883] = { 16676, "Lower Blackrock Spire: War Master Voone" },     -- Beastmaster's Gauntlets -> Beaststalker's Gloves
    [226884] = { 16679, "Lower Blackrock Spire: Overlord Wyrmthalak" },  -- Beastmaster's Mantle -> Beaststalker's Mantle
    [226885] = { 16681, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Beastmaster's Bindings -> Beaststalker's Bindings
    [226886] = { 16674, "Upper Blackrock Spire: General Drakkisath / Madam Swyndle (vendor)" }, -- Beastmaster's Tunic -> Beaststalker's Tunic
    [226887] = { 16677, "Scholomance: Darkmaster Gandling" },            -- Beastmaster's Cap -> Beaststalker's Cap
    [226905] = { 16702, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Deathmist Belt -> Dreadmist Belt
    [226907] = { 16703, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Deathmist Bracers -> Dreadmist Bracers
    [226908] = { 16704, "Stratholme: Baroness Anastari" },               -- Deathmist Sandals -> Dreadmist Sandals
    [226909] = { 16698, "Scholomance: Darkmaster Gandling" },            -- Deathmist Mask -> Dreadmist Mask
    [226910] = { 16699, "Stratholme: Baron Rivendare" },                 -- Deathmist Leggings -> Dreadmist Leggings
    [226911] = { 16705, "Scholomance: Lorekeeper Polkelt" },             -- Deathmist Wraps -> Dreadmist Wraps
    [226912] = { 16701, "Scholomance: Jandice Barov / Madam Swyndle (vendor)" }, -- Deathmist Mantle -> Dreadmist Mantle
    [226929] = { 16683, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Sorcerer's Bindings -> Magister's Bindings
    [226930] = { 16684, "Scholomance: Doctor Theolen Krastinov" },       -- Sorcerer's Gauntlets -> Magister's Gloves
    [226931] = { 16682, "Stratholme: Hearthsinger Forresten" },          -- Sorcerer's Sandals -> Magister's Boots
    [226932] = { 16688, "Upper Blackrock Spire: General Drakkisath / Madam Swyndle (vendor)" }, -- Sorcerer's Robes -> Magister's Robes
    [226933] = { 16687, "Stratholme: Baron Rivendare" },                 -- Sorcerer's Leggings -> Magister's Leggings
    [226934] = { 16685, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Sorcerer's Belt -> Magister's Belt
    [226935] = { 16686, "Scholomance: Darkmaster Gandling / Madam Swyndle (vendor)" }, -- Sorcerer's Crown -> Magister's Crown
    [226936] = { 16689, "Scholomance: Ras Frostwhisper" },               -- Sorcerer's Mantle -> Magister's Mantle
    [226945] = { 16690, "Upper Blackrock Spire: General Drakkisath" },   -- Virtuous Robe -> Devout Robe
    [226946] = { 16694, "Stratholme: Baron Rivendare" },                 -- Virtuous Skirt -> Devout Skirt
    [226947] = { 16693, "Scholomance: Darkmaster Gandling" },            -- Virtuous Crown -> Devout Crown
    [226949] = { 16697, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Virtuous Bracers -> Devout Bracers
    [226950] = { 16692, "Stratholme: Archivist Galford" },               -- Virtuous Mitts -> Devout Gloves
    [226951] = { 16695, "Upper Blackrock Spire: Solakar Flamewreath" },  -- Virtuous Mantle -> Devout Mantle
    [226952] = { 16691, "Stratholme: Maleki the Pallid" },               -- Virtuous Sandals -> Devout Sandals
    [226953] = { 16697, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Virtuous Wraps -> Devout Bracers
    [226954] = { 16696, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Virtuous Cord -> Devout Belt
    [226955] = { 16695, "Upper Blackrock Spire: Solakar Flamewreath" },  -- Virtuous Epaulets -> Devout Mantle
    [226956] = { 16694, "Stratholme: Baron Rivendare" },                 -- Virtuous Leggings -> Devout Skirt
    [226958] = { 16692, "Stratholme: Archivist Galford" },               -- Virtuous Hands -> Devout Gloves
    [226959] = { 16691, "Stratholme: Maleki the Pallid" },               -- Virtuous Slippers -> Devout Sandals
    [226969] = { 16729, "Upper Blackrock Spire: The Beast" },            -- Soulforge Spaulders -> Lightforge Spaulders
    [226970] = { 16722, "Scholomance: Lord Alexei Barov" },              -- Soulforge Bracers -> Lightforge Bracers
    [226971] = { 16723, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Soulforge Belt -> Lightforge Belt
    [226972] = { 16728, "Stratholme: Baron Rivendare" },                 -- Soulforge Legplates -> Lightforge Legplates
    [226973] = { 16726, "Upper Blackrock Spire: General Drakkisath" },   -- Soulforge Breastplate -> Lightforge Breastplate
    [226974] = { 16725, "Stratholme: Grand Crusader Dathrohan" },        -- Soulforge Warboots -> Lightforge Boots
    [226975] = { 16724, "Stratholme: Timmy the Cruel" },                 -- Soulforge Gauntlets -> Lightforge Gauntlets
    [226976] = { 16727, "Scholomance: Darkmaster Gandling" },            -- Soulforge Greathelm -> Lightforge Helm
    [226977] = { 16722, "Scholomance: Lord Alexei Barov" },              -- Soulforge Bindings -> Lightforge Bracers
    [226978] = { 16723, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Soulforge Cord -> Lightforge Belt
    [226979] = { 16729, "Upper Blackrock Spire: The Beast" },            -- Soulforge Epaulets -> Lightforge Spaulders
    [226980] = { 16728, "Stratholme: Baron Rivendare" },                 -- Soulforge Leggings -> Lightforge Legplates
    [226981] = { 16727, "Scholomance: Darkmaster Gandling" },            -- Soulforge Crown -> Lightforge Helm
    [226982] = { 16724, "Stratholme: Timmy the Cruel" },                 -- Soulforge Fists -> Lightforge Gauntlets
    [226983] = { 16725, "Stratholme: Grand Crusader Dathrohan" },        -- Soulforge Treads -> Lightforge Boots
    [226984] = { 16726, "Upper Blackrock Spire: General Drakkisath" },   -- Soulforge Embrace -> Lightforge Breastplate
    [226985] = { 16722, "Scholomance: Lord Alexei Barov" },              -- Soulforge Wristguards -> Lightforge Bracers
    [226986] = { 16723, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Soulforge Waistguard -> Lightforge Belt
    [226987] = { 16729, "Upper Blackrock Spire: The Beast" },            -- Soulforge Pauldrons -> Lightforge Spaulders
    [226988] = { 16728, "Stratholme: Baron Rivendare" },                 -- Soulforge Legguards -> Lightforge Legplates
    [226989] = { 16727, "Scholomance: Darkmaster Gandling" },            -- Soulforge Faceguard -> Lightforge Helm
    [226990] = { 16724, "Stratholme: Timmy the Cruel" },                 -- Soulforge Handguards -> Lightforge Gauntlets
    [226991] = { 16725, "Stratholme: Grand Crusader Dathrohan" },        -- Soulforge Sabatons -> Lightforge Boots
    [226992] = { 16726, "Upper Blackrock Spire: General Drakkisath" },   -- Soulforge Chestguards -> Lightforge Breastplate
    [227001] = { 16671, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Bindings of The Five Thunders -> Bindings of Elements
    [227002] = { 16667, "Scholomance: Darkmaster Gandling" },            -- Coif of The Five Thunders -> Coif of Elements
    [227003] = { 16669, "Upper Blackrock Spire: Gyth" },                 -- Pauldrons of The Five Thunders -> Pauldrons of Elements
    [227004] = { 16666, "Upper Blackrock Spire: General Drakkisath" },   -- Vest of The Five Thunders -> Vest of Elements
    [227005] = { 16668, "Stratholme: Baron Rivendare" },                 -- Kilt of The Five Thunders -> Kilt of Elements
    [227006] = { 16672, "Upper Blackrock Spire: Pyroguard Emberseer" },  -- Gauntlets of The Five Thunders -> Gauntlets of Elements
    [227007] = { 16670, "Lower Blackrock Spire: Highlord Omokk / Madam Swyndle (vendor)" }, -- Slippers of The Five Thunders -> Boots of Elements
    [227008] = { 16673, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Cord of The Five Thunders -> Cord of Elements
    [227009] = { 16671, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Bracers of The Five Thunders -> Bindings of Elements
    [227010] = { 16673, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Sash of The Five Thunders -> Cord of Elements
    [227011] = { 16669, "Upper Blackrock Spire: Gyth" },                 -- Mantle of The Five Thunders -> Pauldrons of Elements
    [227012] = { 16668, "Stratholme: Baron Rivendare" },                 -- Leggings of The Five Thunders -> Kilt of Elements
    [227013] = { 16667, "Scholomance: Darkmaster Gandling" },            -- Crown of The Five Thunders -> Coif of Elements
    [227014] = { 16672, "Upper Blackrock Spire: Pyroguard Emberseer" },  -- Grasp of The Five Thunders -> Gauntlets of Elements
    [227015] = { 16670, "Lower Blackrock Spire: Highlord Omokk / Madam Swyndle (vendor)" }, -- Greaves of The Five Thunders -> Boots of Elements
    [227016] = { 16666, "Upper Blackrock Spire: General Drakkisath" },   -- Tunic of The Five Thunders -> Vest of Elements
    [227017] = { 16671, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Bands of The Five Thunders -> Bindings of Elements
    [227018] = { 16673, "Random trash drop (Stratholme, Scholomance, Blackrock Spire)" }, -- Girdle of The Five Thunders -> Cord of Elements
    [227019] = { 16669, "Upper Blackrock Spire: Gyth" },                 -- Spaulders of The Five Thunders -> Pauldrons of Elements
    [227021] = { 16667, "Scholomance: Darkmaster Gandling" },            -- Face of The Five Thunders -> Coif of Elements
    [227022] = { 16672, "Upper Blackrock Spire: Pyroguard Emberseer" },  -- Fists of The Five Thunders -> Gauntlets of Elements
    [227024] = { 16666, "Upper Blackrock Spire: General Drakkisath" },   -- Chain of The Five Thunders -> Vest of Elements
}

-- Enchants per spec (wowtbc.gg), as the Forever enchant scroll / arcanum /
-- kit item. "Weapon" becomes Two Hand or Main Hand to match the spec's weapon.
local ENCHANTS = {
    ["WARLOCK:Affliction"] = {
        { "Head", 18330, "Quest: Libram of Focus (Dire Maul)", note = "+8 spell damage and healing" },
        { "Neck", 273631, "Enchanting", note = "+6 spell power" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Wrist", 273606, "Enchanting", note = "+16 spell power" },
        { "Hands", 273579, "Enchanting", note = "Shadow damage +20" },
        { "Legs", 18330, "Quest: Libram of Focus (Dire Maul)", note = "+8 spell damage and healing" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273629, "Enchanting", note = "Revelation" },
        { "Off Hand", 273598, "Enchanting", note = "Intellect +9" },
    },
    ["MAGE:Arcane"] = {
        { "Head", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Neck", 273631, "Enchanting", note = "+6 spell power" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 273560, "Enchanting", note = "Intellect +10" },
        { "Wrist", 273606, "Enchanting", note = "+16 spell power" },
        { "Hands", 273595, "Enchanting", note = "Arcane damage +20" },
        { "Legs", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273629, "Enchanting", note = "Revelation" },
        { "Off Hand", 273598, "Enchanting", note = "Intellect +9" },
    },
    ["WARRIOR:Arms"] = {
        { "Head", 11645, "Quest: Libram of Voracity (Burning Steppes)", note = "Strength +8" },
        { "Neck", 273630, "Enchanting", note = "Strength +5" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273547, "Enchanting", note = "Strength +9" },
        { "Hands", 273623, "Enchanting", note = "Strength +15" },
        { "Legs", 11645, "Quest: Libram of Voracity (Burning Steppes)", note = "Strength +8" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273566, "Enchanting", note = "Crusader proc: heal and +100 Strength" },
    },
    ["ROGUE:Assassination"] = {
        { "Head", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Neck", 273633, "Enchanting", note = "Agility +5" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273620, "Enchanting", note = "Agility +9" },
        { "Hands", 273549, "Enchanting", note = "Agility +10" },
        { "Legs", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273566, "Enchanting", note = "Crusader proc: heal and +100 Strength" },
        { "Off Hand", 273566, "Enchanting", note = "Crusader proc: heal and +100 Strength" },
    },
    ["DRUID:Balance"] = {
        { "Head", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Neck", 273631, "Enchanting", note = "+6 spell power" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Wrist", 273606, "Enchanting", note = "+16 spell power" },
        { "Hands", 273595, "Enchanting", note = "Arcane damage +20" },
        { "Legs", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273629, "Enchanting", note = "Revelation" },
        { "Off Hand", 273598, "Enchanting", note = "Intellect +9" },
    },
    ["HUNTER:Beast Mastery"] = {
        { "Head", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Neck", 273633, "Enchanting", note = "Agility +5" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273620, "Enchanting", note = "Agility +9" },
        { "Hands", 273549, "Enchanting", note = "Agility +10" },
        { "Legs", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273589, "Enchanting", note = "Agility +25" },
        { "Ranged", 279272, "Crafted: Engineering", note = "+2% ranged crit" },
    },
    ["ROGUE:Combat"] = {
        { "Head", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Neck", 273633, "Enchanting", note = "Agility +5" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273620, "Enchanting", note = "Agility +9" },
        { "Hands", 273549, "Enchanting", note = "Agility +10" },
        { "Legs", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273566, "Enchanting", note = "Crusader proc: heal and +100 Strength" },
        { "Off Hand", 273566, "Enchanting", note = "Crusader proc: heal and +100 Strength" },
    },
    ["WARLOCK:Demonology"] = {
        { "Head", 18330, "Quest: Libram of Focus (Dire Maul)", note = "+8 spell damage and healing" },
        { "Neck", 273631, "Enchanting", note = "+6 spell power" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Wrist", 273606, "Enchanting", note = "+16 spell power" },
        { "Hands", 273581, "Enchanting", note = "Fire damage +20" },
        { "Legs", 18330, "Quest: Libram of Focus (Dire Maul)", note = "+8 spell damage and healing" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273629, "Enchanting", note = "Revelation" },
        { "Off Hand", 273598, "Enchanting", note = "Intellect +9" },
    },
    ["WARLOCK:Destruction"] = {
        { "Head", 18330, "Quest: Libram of Focus (Dire Maul)", note = "+8 spell damage and healing" },
        { "Neck", 273631, "Enchanting", note = "+6 spell power" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Wrist", 273606, "Enchanting", note = "+16 spell power" },
        { "Hands", 273581, "Enchanting", note = "Fire damage +20" },
        { "Legs", 18330, "Quest: Libram of Focus (Dire Maul)", note = "+8 spell damage and healing" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273629, "Enchanting", note = "Revelation" },
        { "Off Hand", 273598, "Enchanting", note = "Intellect +9" },
    },
    ["PRIEST:Discipline"] = {
        { "Head", 11649, "Quest: Libram of Voracity (Burning Steppes)", note = "Spirit +8" },
        { "Neck", 273632, "Enchanting", note = "Healing +11, spell damage +4" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273575, "Enchanting", note = "Healing +24" },
        { "Hands", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Legs", 11649, "Quest: Libram of Voracity (Burning Steppes)", note = "Spirit +8" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273627, "Enchanting", note = "Insight" },
        { "Off Hand", 273599, "Enchanting", note = "Spirit +12" },
    },
    ["SHAMAN:Elemental"] = {
        { "Head", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Neck", 273631, "Enchanting", note = "+6 spell power" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Wrist", 273606, "Enchanting", note = "+16 spell power" },
        { "Hands", 273624, "Enchanting", note = "Nature damage +20" },
        { "Legs", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273629, "Enchanting", note = "Revelation" },
        { "Off Hand", 273598, "Enchanting", note = "Intellect +9" },
    },
    ["SHAMAN:Enhancement"] = {
        { "Head", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Neck", 273630, "Enchanting", note = "Strength +5" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273547, "Enchanting", note = "Strength +9" },
        { "Hands", 273623, "Enchanting", note = "Strength +15" },
        { "Legs", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273601, "Enchanting", note = "+65 spell power" },
    },
    ["DRUID:Feral"] = {
        { "Head", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Neck", 273633, "Enchanting", note = "Agility +5" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273620, "Enchanting", note = "Agility +9" },
        { "Hands", 273623, "Enchanting", note = "Strength +15" },
        { "Legs", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273562, "Enchanting", note = "Weapon damage +9" },
    },
    ["DRUID:Feral Tank"] = {
        { "Head", 11646, "Quest: Libram of Voracity (Burning Steppes)", note = "Stamina +8" },
        { "Neck", 273634, "Enchanting", note = "Defense +5" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273552, "Enchanting", note = "Armor +70" },
        { "Chest", 279258, "Crafted: Leatherworking", note = "Defense +4, stamina +10" },
        { "Wrist", 273626, "Enchanting", note = "Defense +9" },
        { "Hands", 279258, "Crafted: Leatherworking", note = "Defense +4, stamina +10" },
        { "Legs", 279258, "Crafted: Leatherworking", note = "Defense +4, stamina +10" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273566, "Enchanting", note = "Crusader proc: heal and +100 Strength" },
    },
    ["MAGE:Fire"] = {
        { "Head", 18330, "Quest: Libram of Focus (Dire Maul)", note = "+8 spell damage and healing" },
        { "Neck", 273631, "Enchanting", note = "+6 spell power" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Wrist", 273606, "Enchanting", note = "+16 spell power" },
        { "Hands", 273581, "Enchanting", note = "Fire damage +20" },
        { "Legs", 18330, "Quest: Libram of Focus (Dire Maul)", note = "+8 spell damage and healing" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273629, "Enchanting", note = "Revelation" },
        { "Off Hand", 273598, "Enchanting", note = "Intellect +9" },
    },
    ["MAGE:Frost"] = {
        { "Head", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Neck", 273631, "Enchanting", note = "+6 spell power" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Wrist", 273606, "Enchanting", note = "+16 spell power" },
        { "Hands", 273544, "Enchanting", note = "Haste +1%" },
        { "Legs", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273629, "Enchanting", note = "Revelation" },
        { "Off Hand", 273600, "Enchanting", note = "+6 Intellect, +5 Spirit" },
    },
    ["WARRIOR:Fury"] = {
        { "Head", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Neck", 273630, "Enchanting", note = "Strength +5" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273547, "Enchanting", note = "Strength +9" },
        { "Hands", 273623, "Enchanting", note = "Strength +15" },
        { "Legs", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273566, "Enchanting", note = "Crusader proc: heal and +100 Strength" },
        { "Off Hand", 273566, "Enchanting", note = "Crusader proc: heal and +100 Strength" },
    },
    ["PALADIN:Holy"] = {
        { "Head", 11648, "Quest: Libram of Voracity (Burning Steppes)", note = "Intellect +8" },
        { "Neck", 273632, "Enchanting", note = "Healing +11, spell damage +4" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 273560, "Enchanting", note = "Intellect +10" },
        { "Wrist", 273625, "Enchanting", note = "Intellect +9" },
        { "Hands", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Legs", 11648, "Quest: Libram of Voracity (Burning Steppes)", note = "Intellect +8" },
        { "Feet", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Weapon", 273629, "Enchanting", note = "Revelation" },
        { "Off Hand", 273605, "Enchanting", note = "+1% crit" },
    },
    ["PRIEST:Holy"] = {
        { "Head", 11649, "Quest: Libram of Voracity (Burning Steppes)", note = "Spirit +8" },
        { "Neck", 273632, "Enchanting", note = "Healing +11, spell damage +4" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273575, "Enchanting", note = "Healing +24" },
        { "Hands", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Legs", 11649, "Quest: Libram of Voracity (Burning Steppes)", note = "Spirit +8" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273627, "Enchanting", note = "Insight" },
        { "Off Hand", 273599, "Enchanting", note = "Spirit +12" },
    },
    ["HUNTER:Marksmanship"] = {
        { "Head", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Neck", 273633, "Enchanting", note = "Agility +5" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273620, "Enchanting", note = "Agility +9" },
        { "Hands", 273549, "Enchanting", note = "Agility +10" },
        { "Legs", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273589, "Enchanting", note = "Agility +25" },
        { "Ranged", 279272, "Crafted: Engineering", note = "+2% ranged crit" },
    },
    ["PALADIN:Protection"] = {
        { "Head", 11642, "Quest: Libram of Constitution (Burning Steppes)", note = "Health +150" },
        { "Neck", 273631, "Enchanting", note = "+6 spell power" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 279258, "Crafted: Leatherworking", note = "Defense +4, stamina +10" },
        { "Wrist", 273606, "Enchanting", note = "+16 spell power" },
        { "Hands", 273594, "Enchanting", note = "Holy damage +20" },
        { "Legs", 279258, "Crafted: Leatherworking", note = "Defense +4, stamina +10" },
        { "Feet", 279258, "Crafted: Leatherworking", note = "Defense +4, stamina +10" },
        { "Weapon", 273570, "Enchanting", note = "+30 spell power" },
        { "Off Hand", 273602, "Enchanting", note = "Stamina +12" },
    },
    ["WARRIOR:Protection"] = {
        { "Head", 11642, "Quest: Libram of Constitution (Burning Steppes)", note = "Health +150" },
        { "Neck", 273633, "Enchanting", note = "Agility +5" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 279258, "Crafted: Leatherworking", note = "Defense +4, stamina +10" },
        { "Wrist", 273548, "Enchanting", note = "Stamina +9" },
        { "Hands", 279258, "Crafted: Leatherworking", note = "Defense +4, stamina +10" },
        { "Legs", 279258, "Crafted: Leatherworking", note = "Defense +4, stamina +10" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273566, "Enchanting", note = "Crusader proc: heal and +100 Strength" },
        { "Off Hand", 273602, "Enchanting", note = "Stamina +12" },
    },
    ["DRUID:Restoration"] = {
        { "Head", 11649, "Quest: Libram of Voracity (Burning Steppes)", note = "Spirit +8" },
        { "Neck", 273632, "Enchanting", note = "Healing +11, spell damage +4" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273546, "Enchanting", note = "Spirit +9" },
        { "Hands", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Legs", 11649, "Quest: Libram of Voracity (Burning Steppes)", note = "Spirit +8" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273627, "Enchanting", note = "Insight" },
        { "Off Hand", 273599, "Enchanting", note = "Spirit +12" },
    },
    ["SHAMAN:Restoration"] = {
        { "Head", 11648, "Quest: Libram of Voracity (Burning Steppes)", note = "Intellect +8" },
        { "Neck", 273632, "Enchanting", note = "Healing +11, spell damage +4" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 273560, "Enchanting", note = "Intellect +10" },
        { "Wrist", 273575, "Enchanting", note = "Healing +24" },
        { "Hands", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Legs", 11648, "Quest: Libram of Voracity (Burning Steppes)", note = "Intellect +8" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273627, "Enchanting", note = "Insight" },
        { "Off Hand", 273600, "Enchanting", note = "+6 Intellect, +5 Spirit" },
    },
    ["PALADIN:Retribution"] = {
        { "Head", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Neck", 273631, "Enchanting", note = "+6 spell power" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273606, "Enchanting", note = "+16 spell power" },
        { "Hands", 273594, "Enchanting", note = "Holy damage +20" },
        { "Legs", 18329, "Quest: Libram of Rapidity (Dire Maul)", note = "Haste +1%" },
        { "Feet", 273556, "Enchanting", note = "Agility +7" },
        { "Weapon", 273566, "Enchanting", note = "Crusader proc: heal and +100 Strength" },
    },
    ["PRIEST:Shadow"] = {
        { "Head", 18330, "Quest: Libram of Focus (Dire Maul)", note = "+8 spell damage and healing" },
        { "Neck", 273631, "Enchanting", note = "+6 spell power" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Chest", 252487, "Crafted: Leatherworking", note = "Spell power +6, armor +40" },
        { "Wrist", 273606, "Enchanting", note = "+16 spell power" },
        { "Hands", 273579, "Enchanting", note = "Shadow damage +20" },
        { "Legs", 18330, "Quest: Libram of Focus (Dire Maul)", note = "+8 spell damage and healing" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273629, "Enchanting", note = "Revelation" },
        { "Off Hand", 273598, "Enchanting", note = "Intellect +9" },
    },
    ["ROGUE:Subtlety"] = {
        { "Head", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Neck", 273633, "Enchanting", note = "Agility +5" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273620, "Enchanting", note = "Agility +9" },
        { "Hands", 273549, "Enchanting", note = "Agility +10" },
        { "Legs", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273566, "Enchanting", note = "Crusader proc: heal and +100 Strength" },
        { "Off Hand", 273566, "Enchanting", note = "Crusader proc: heal and +100 Strength" },
    },
    ["HUNTER:Survival"] = {
        { "Head", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Neck", 273633, "Enchanting", note = "Agility +5" },
        { "Shoulder", 18182, "Vendor: Argent Dawn quartermasters (Exalted)", note = "+5 to all resistances" },
        { "Back", 273604, "Enchanting", note = "Agility +5" },
        { "Chest", 273558, "Enchanting", note = "All stats +4" },
        { "Wrist", 273620, "Enchanting", note = "Agility +9" },
        { "Hands", 273549, "Enchanting", note = "Agility +10" },
        { "Legs", 11647, "Quest: Libram of Voracity (Burning Steppes)", note = "Agility +8" },
        { "Feet", 289559, "Enchanting", note = "Movement speed +8%" },
        { "Weapon", 273589, "Enchanting", note = "Agility +25" },
        { "Ranged", 279272, "Crafted: Engineering", note = "+2% ranged crit" },
    },
}


-- Raid consumables per role (rankedboost.com WoW Forever consumables guide,
-- checked 2026-11-10 and again 2026-12-11; IDs verified on kovarel.com and
-- wowhead.com/forever). The Natural flasks (new with the raids) give 30 Stamina
-- everywhere and a 2% bonus only in Mount Hyjal, Hyjal Summit and the Barrow
-- Deeps; Wowhead's class writers say casters and healers may still prefer
-- Supreme Power / Distilled Wisdom. Flasks, elixirs for
-- different stats, food and a weapon buff all stack; potions share one
-- 2 minute cooldown, runes and healthstones another.
local AH = "Auction House"
local HYJAL = "Hyjal Summit and Barrow Deeps only, instead of your other flask"
local C = {
    TITANS    = { "Flask",  13510,  "Alchemy / " .. AH, note = "Lasts through death. Onyxia's Lair and elsewhere" },
    SUPREME   = { "Flask",  13512,  "Alchemy / " .. AH, note = "Lasts through death" },
    WISDOM    = { "Flask",  13511,  "Alchemy / " .. AH, note = "Lasts through death" },
    CHROMATIC = { "Flask",  13513,  "Alchemy / " .. AH, note = "Instead of Titans on magic-heavy fights" },
    -- Natural flasks: only one flask at a time, so these replace the one above in Hyjal Summit and the Barrow Deeps
    NAT_MELEE = { "Flask",  274274, "Alchemy / " .. AH, note = HYJAL .. ". Or Natural Precision" },
    NAT_HUNT  = { "Flask",  274274, "Alchemy / " .. AH, note = HYJAL .. ". Or Natural Accuracy if under the hit cap" },
    NAT_CAST  = { "Flask",  274276, "Alchemy / " .. AH, note = HYJAL .. ". Supreme Power is often still better" },
    NAT_HEAL  = { "Flask",  274276, "Alchemy / " .. AH, note = HYJAL .. ". Distilled Wisdom may still be better" },
    NAT_TANK  = { "Flask",  274275, "Alchemy / " .. AH, note = HYJAL .. ". Titans for the most health" },
    GRIZZLY   = { "Elixir", 250351, "Alchemy / " .. AH, note = "Or Elixir of the Mongoose, not both" },
    MONGOOSE  = { "Elixir", 13452,  "Alchemy / " .. AH },
    MONGOOSE_AGI = { "Elixir", 13452, "Alchemy / " .. AH, note = "Or Elixir of Ferocity, not both" },
    MONGOOSE_HUNT = { "Elixir", 13452, "Alchemy / " .. AH, note = "Or Elixir of Cunning, not both" },
    GAE       = { "Elixir", 13454,  "Alchemy / " .. AH },
    SHADOWP   = { "Elixir", 9264,   "Alchemy / " .. AH, note = "Shadow spells" },
    NATUREP   = { "Elixir", 250343, "Alchemy / " .. AH, note = "Nature spells" },
    FROSTP    = { "Elixir", 17708,  "Alchemy / " .. AH, note = "Frost spells" },
    FIREP     = { "Elixir", 6373,   "Alchemy / " .. AH, note = "Fire spells (+10 fire damage)" },
    OWL       = { "Elixir", 250337, "Alchemy / " .. AH },
    CLERIC    = { "Elixir", 250333, "Alchemy / " .. AH },
    MAGEBLOOD = { "Elixir", 250341, "Alchemy / " .. AH },
    PHALANX   = { "Elixir", 250329, "Alchemy / " .. AH, note = "Elixir of Greater Fortitude if you have none" },
    TROLLS    = { "Elixir", 20004,  "Alchemy / " .. AH },
    BRUTE     = { "Elixir", 13453,  "Alchemy / " .. AH },
    DUMPLINGS = { "Food",   20452,  "Cooking / " .. AH },
    STEAK     = { "Food",   250072, "Cooking / " .. AH },
    LOBSTER   = { "Food",   13933,  "Cooking / " .. AH },
    SAGE      = { "Food",   249870, "Cooking / " .. AH },
    TURTLE    = { "Food",   250068, "Cooking / " .. AH },
    FIREWATER = { "Other",  246948, AH },
    STONE     = { "Weapon", 18262,  "Blacksmithing / " .. AH, note = "2% crit, 30 min, one per weapon" },
    WIZARD    = { "Weapon", 20749,  "Enchanting / " .. AH, note = "30 min" },
    MANAOIL   = { "Weapon", 20748,  "Enchanting / " .. AH, note = "30 min" },
    FRENZY    = { "Potion", 250943, "Alchemy / " .. AH, note = "Burst" },
    RAGE      = { "Potion", 13442,  "Alchemy / " .. AH, note = "Rage users" },
    MANA      = { "Potion", 13444,  "Alchemy / " .. AH },
    SPELLBLAST= { "Potion", 250937, "Alchemy / " .. AH, note = "Burst" },
    MENDER    = { "Potion", 250949, "Alchemy / " .. AH, note = "Heaviest damage phase" },
    STONESHIELD = { "Potion", 13455, "Alchemy / " .. AH, note = "Heavy hits" },
    FIREPROT  = { "Potion", 13457,  "Alchemy / " .. AH, note = "Match the boss's damage school" },
    DEMONIC   = { "Rune",   12662,  "Drop: satyrs and demons (Felwood, Azshara, Winterspring, Dire Maul East)", note = "After a mana potion; costs health. Binds when picked up, so farm your own" },
    DARK      = { "Rune",   20520,  AH, note = "Low mana; costs health" },
}
local CONSUME_PROFILE = {
    strength = { C.TITANS, C.NAT_MELEE, C.GRIZZLY, C.DUMPLINGS, C.FIREWATER, C.STONE, C.FRENZY },
    agility  = { C.TITANS, C.NAT_MELEE, C.MONGOOSE_AGI, C.STEAK, C.FIREWATER, C.STONE, C.FRENZY },
    hunter   = { C.TITANS, C.NAT_HUNT, C.MONGOOSE_HUNT, C.STEAK, C.FRENZY, C.MANA },
    caster   = { C.SUPREME, C.NAT_CAST, C.GAE, C.OWL, C.LOBSTER, C.WIZARD, C.SPELLBLAST, C.MANA, C.DEMONIC },
    healer   = { C.WISDOM, C.NAT_HEAL, C.CLERIC, C.MAGEBLOOD, C.OWL, C.SAGE, C.MANAOIL, C.MENDER, C.MANA, C.DARK },
    tank     = { C.TITANS, C.CHROMATIC, C.NAT_TANK, C.PHALANX, C.TROLLS, C.BRUTE, C.TURTLE, C.STONESHIELD, C.FIREPROT },
}
local CONSUME_SPEC = {
    ["WARRIOR:Arms"] = "strength", ["WARRIOR:Fury"] = "strength", ["PALADIN:Retribution"] = "strength",
    ["SHAMAN:Enhancement"] = "strength",
    ["ROGUE:Assassination"] = "agility", ["ROGUE:Combat"] = "agility", ["ROGUE:Subtlety"] = "agility",
    ["DRUID:Feral"] = "agility",
    ["HUNTER:Beast Mastery"] = "hunter", ["HUNTER:Marksmanship"] = "hunter", ["HUNTER:Survival"] = "hunter",
    ["PRIEST:Shadow"] = "caster", ["SHAMAN:Elemental"] = "caster", ["MAGE:Arcane"] = "caster",
    ["MAGE:Fire"] = "caster", ["MAGE:Frost"] = "caster", ["WARLOCK:Affliction"] = "caster",
    ["WARLOCK:Demonology"] = "caster", ["WARLOCK:Destruction"] = "caster", ["DRUID:Balance"] = "caster",
    ["PALADIN:Holy"] = "healer", ["PRIEST:Discipline"] = "healer", ["PRIEST:Holy"] = "healer",
    ["SHAMAN:Restoration"] = "healer", ["DRUID:Restoration"] = "healer",
    ["WARRIOR:Protection"] = "tank", ["PALADIN:Protection"] = "tank", ["DRUID:Feral Tank"] = "tank",
}
-- school elixir for casters (goes after Greater Arcane Elixir)
local CONSUME_SCHOOL = {
    ["PRIEST:Shadow"] = C.SHADOWP, ["WARLOCK:Affliction"] = C.SHADOWP, ["WARLOCK:Demonology"] = C.SHADOWP,
    ["WARLOCK:Destruction"] = C.SHADOWP, ["MAGE:Fire"] = C.FIREP, ["MAGE:Frost"] = C.FROSTP,
    ["SHAMAN:Elemental"] = C.NATUREP, ["DRUID:Balance"] = C.NATUREP,
}
local function consumablesFor(g, key)
    local profile = CONSUME_PROFILE[CONSUME_SPEC[key] or ""]
    if not profile then return nil end
    local list = {}
    for _, row in ipairs(profile) do
        table.insert(list, row)
        if row == C.GAE and CONSUME_SCHOOL[key] then table.insert(list, CONSUME_SCHOOL[key]) end
    end
    if key == "WARRIOR:Arms" or key == "WARRIOR:Fury" then table.insert(list, C.RAGE) end
    return list
end

local function weaponSlot(g)
    local twoHand, mainHand
    for _, row in ipairs(g.items) do
        if row[1] == "Two Hand" then twoHand = true elseif row[1] == "Main Hand" then mainHand = true end
    end
    return (twoHand and not mainHand) and "Two Hand" or "Main Hand"
end

for _, g in ipairs(guides) do
    local key = g.class .. ":" .. g.spec
    local opt = ns.Phase1Options and ns.Phase1Options[key]
    if opt then
        g.alts = opt.alts
        g.realistic = opt.realistic
        g.altSource = "Icy Veins"
        g.realisticSource = "Icy Veins (Affordable set)"
        g.optionsUrl = opt.page
    end
    if g.class == "HUNTER" then
        for _, row in ipairs(HUNTER_AMMO.items) do table.insert(g.items, row) end
        g.alts = g.alts or {}
        for _, row in ipairs(HUNTER_AMMO.alts) do table.insert(g.alts, row) end
        if g.realistic then
            for _, row in ipairs(HUNTER_AMMO.realistic) do table.insert(g.realistic, row) end
        end
    end
    local ench = ENCHANTS[key]
    if ench then
        g.enchants = {}
        for _, row in ipairs(ench) do
            local slot = row[1] == "Weapon" and weaponSlot(g) or row[1]
            table.insert(g.enchants, { slot, row[2], row[3], note = row.note })
        end
        g.enchantSource = "wowtbc.gg"
    end
    g.consumables = consumablesFor(g, key)
    if g.consumables then g.consumableSource = "rankedboost.com, Wowhead" end
    -- Tier 0 pieces needed for Tier 0.5 quest upgrades
    g.prequest = TIER0
end

ns.RegisterPhase({
    id       = 1,
    label    = "Pre-raid",
    subtitle = "level 60 dungeons, before the raids open Dec 9, 2026",
    source   = "wowtbc.gg (IDs verified vs Forever DB)",
    checked  = "2026-12-29",
    guides   = guides,
})
