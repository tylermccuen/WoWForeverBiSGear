local _, ns = ...

--[[
    Boss fights, TL;DR: one or two lines per boss to jog your memory before
    the pull. Shown on the Bosses tab.
    Blackmaw Hold and The Shaper's Terrace (new in Forever): from
    warcrafttavern.com's Forever dungeon guides (checked 2026-11-28).
    Older dungeons: the Classic tactics, which Forever's guides still use;
    Forever may have changed some bosses.
    [dungeon] = { { boss, "tip", "tip" }, ... } in the order you meet them
]]

ns.DungeonOrder = {
    "Blackrock Depths", "Lower Blackrock Spire", "Upper Blackrock Spire",
    "Dire Maul East", "Dire Maul West", "Dire Maul North",
    "Stratholme", "Scholomance", "Blackmaw Hold", "The Shaper's Terrace",
    "Maraudon", "Sunken Temple",
}

ns.BossTips = {
    ["Blackrock Depths"] = {
        { "Lord Roccor", "Tank and spank. Ground Tremor stuns anyone close: ranged stay back." },
        { "Warder Stilgiss", "Comes with Verek, his hound. Kill Stilgiss, then Verek (he frenzies). Watch for Frost Nova." },
        { "Hurley Blackbreath", "Shows up when you break the ale kegs. Flame Breath in front: tank turns him away." },
        { "Ribbly Screwspigot", "In the Grim Guzzler with three cronies. Pulling him doesn't anger the bar. Burn him, then the adds." },
        { "Ambassador Flamelash", "Burning Spirits walk to him from the runes and power him up: kill or slow them before they arrive." },
        { "Golem Lord Argelmach", "Wakes the golems around him: clear them first. Interrupt his Chain Lightning." },
        { "General Angerforge", "Calls Anvilrage reinforcements at low health: burn him fast and CC or AoE the adds." },
        { "Ok'thor the Breaker", "Arcane caster: interrupt, and dispel Polymorph and Slow." },
        { "Magmus", "Statues along the hall shoot fire: fight him at the far end. War Stomp hits melee." },
        { "Princess Moira Bronzebeard", "Heals the Emperor: interrupt her. Alliance on the Princess quest: don't kill her." },
        { "Emperor Dagran Thaurissan", "Hand of Thaurissan stuns. Tank and spank while Moira's heals are interrupted." },
    },
    ["Lower Blackrock Spire"] = {
        { "Highlord Omokk", "Clear his ogre guards first. Knock Away: tank with your back to a wall." },
        { "Shadow Hunter Vosh'gajin", "Hex and curses: dispel and interrupt. Otherwise tank and spank." },
        { "War Master Voone", "Mortal Strike on the tank and thrown axes: healers keep the tank topped." },
        { "Mother Smolderweb", "Poison and spiderlings: cure poison, AoE the hatchlings, burn her." },
        { "Urok Doomhowl", "Summoned at his tribute pile. Waves of ogres first: AoE or kite them, then Urok hits hard." },
        { "Halycon", "Worg den. Tank and spank; Gizrul appears when she dies." },
        { "Gizrul the Slavener", "Comes after Halycon. Frenzies: burn him, tank uses a cooldown if needed." },
        { "Overlord Wyrmthalak", "Two Spirestone Warlords join at half health: offtank or CC them. Cleave: melee behind." },
        { "Spirestone Battle Lord", "Rare. Whirlwinds: melee step out when he spins." },
    },
    ["Upper Blackrock Spire"] = {
        { "Pyroguard Emberseer", "Kill the Blackhand Incarcerators to free him. Fire damage all over: fire resistance helps." },
        { "Solakar Flamewreath", "Use the Father Flame: waves of whelps and handlers, then Solakar. AoE the whelps." },
        { "Jed Runewatcher", "Rare spawn in the Rookery hall. Easy." },
        { "Goraluk Anvilcrack", "Tank and spank." },
        { "Warchief Rend Blackhand", "Arena event: waves of orcs and dragonkin, then Gyth with Rend. Gyth's breaths: tank turns him away. Rend whirlwinds." },
        { "Gyth", "Breath attacks in front: tank faces him away from the group." },
        { "The Beast", "Terrifying Roar fears: Tremor Totem / Fear Ward. Flame Break knocks back: tank against a wall." },
        { "General Drakkisath", "Two Chromatic Elite Guards: offtank or kill them first. Conflagration disorients the tank: be ready to taunt. Spread for Flamestrike." },
        { "Lord Valthalak", "Tier 0.5 quest summon. Spectral Assassins come at low health: kill them. Interrupt Shadow Bolt Volley." },
    },
    ["Dire Maul East"] = {
        { "Zevrim Thornhoof", "Sacrifice drains a random player: heal them through it." },
        { "Isalien", "Tier 0.5 quest summon. Her pet Empyrean: offtank or kill it. Starfall hurts: spread." },
        { "Alzzin the Wildshaper", "Changes forms and calls treants: AoE the adds, then finish him." },
    },
    ["Dire Maul West"] = {
        { "Illyanna Ravenoak", "Hunter with Ferra, her bear: tank both, burn her. Watch traps and Volley." },
        { "Magister Kalendris", "Shadow priest: interrupt Mind Flay / Mind Blast; CC anyone he mind controls." },
        { "Immol'thar", "Shut down the five pylons to reach him. Kill the Eyes he spawns; heal the tank through Infected Bite." },
        { "Prince Tortheldrin", "Whirlwinds and knocks back: melee step out, tank keeps him away from the group." },
    },
    ["Dire Maul North"] = {
        { "Guard Mol'dar", "Easy. For the tribute run, don't kill the other guards' friends." },
        { "Guard Slip'kik", "Easy (on a tribute run, walk past with the trap trick)." },
        { "Cho'Rush the Observer", "Caster with King Gordok: interrupt or kill him first." },
        { "King Gordok", "War Stomp and Mortal Strike. Kill him (and Cho'Rush) for the King's tribute." },
    },
    ["Stratholme"] = {
        { "Hearthsinger Forresten", "Rare ghost. Fears: easy otherwise." },
        { "Skul", "Rare. Frost caster: interrupt, easy." },
        { "The Unforgiven", "Ghost adds come first: kill them, then him. Frost Nova and fear." },
        { "Timmy the Cruel", "Appears when Market Row's adds are dead. Tank and spank." },
        { "Cannon Master Willey", "Calls riflemen: kill them. Knock Away: tank against a wall." },
        { "Archivist Galford", "Fire Nova and burning: fire resistance helps, tank and spank." },
        { "Crimson Hammersmith", "Appears when you loot the blacksmith plans. Easy." },
        { "Grand Crusader Dathrohan", "Turns into Balnazzar at low health." },
        { "Balnazzar", "Mind Control: CC the controlled player. Dispel Sleep. Tank and spank." },
        { "Magistrate Barthilas", "Undead side gate. Mighty Blow knocks back: tank against a wall." },
        { "Nerub'enkan", "Webs and scarab adds: cure poison, AoE the scarabs." },
        { "Baroness Anastari", "Possesses a player: don't kill them, burn her. Interrupt her wail." },
        { "Maleki the Pallid", "Frost caster: interrupt Frostbolt, heal through Drain Life." },
        { "Ramstein the Gorger", "Knockback and trample: tank against a wall. A wave of guards comes after him." },
        { "Baron Rivendare", "Raises skeletons and eats them to heal (Death Pact): AoE the skeletons fast." },
    },
    ["Scholomance"] = {
        { "Kirtonos the Herald", "Summoned with the Blood of Innocents. Switches forms; Disarms the tank." },
        { "Jandice Barov", "Splits into many illusions: AoE or find the real one. Curse of Blood: decurse." },
        { "Rattlegore", "Knockback and War Stomp: tank against a wall." },
        { "Vectus", "Fire Nova with Marduk: AoE the students, then tank and spank." },
        { "Ras Frostwhisper", "Frostbolt, fear and freeze: interrupt Frostbolt, frost resistance helps." },
        { "Instructor Malicia", "Tank and spank; dispel what you can." },
        { "Doctor Theolen Krastinov", "The Butcher: rends and frenzies. Burn him." },
        { "Lorekeeper Polkelt", "Diseases and acid breath: cure disease, tank turns him away." },
        { "The Ravenian", "Cleave and trample: tank faces it away, melee from behind." },
        { "Lord Alexei Barov", "Tank and spank; dispel the shadow debuffs." },
        { "Lady Illucia Barov", "Fear and silence: Tremor Totem / Fear Ward helps." },
        { "Kormok", "Tier 0.5 quest summon. Skeleton mages: kill them; interrupt Shadow Bolt Volley." },
        { "Death Knight Darkreaver", "Quest summon. Tank and spank." },
        { "Darkmaster Gandling", "Shadow Portal sends a player to a side room full of skeletons: they fight out, the door opens when the adds die. Tank against a wall." },
    },
    ["Blackmaw Hold"] = {
        { "Withermaw", "Keeps spawning Flesh Maggots: tank picks them up. Fear and diseases: have a fear answer and cure disease." },
        { "Bonesnout the Unbroken", "Starts immune: kill the four Legashi Ritualists first (each one dead removes 25%). Stomp stuns everyone close." },
        { "Impaan the Imprisoner", "Shouts \"Imps!!\" and summons a pack of imps: AoE them down." },
        { "Unbound Spirit", "Talk to Elder Bramblesnap to start. Kill the spirit adds while the three totems come down; the boss is easy after." },
        { "Elder Shaman Bloodmane", "Kill the Devotees around him first. Interrupt Chain Lightning (Purge can't be interrupted)." },
        { "Blackmaw Behemoth", "Kill Clawbert first: his Restore heals the Behemoth to full. Interrupt Bestial Roar, then Thunder Roar after he eats Clawbert." },
        { "Varrox Bleakhoof", "Crimson Wrest pulls a player to him and explodes: tank positions him well, everyone gets out of the void zone." },
    },
    ["The Shaper's Terrace"] = {
        { "Cinder", "Clear the fire elementals first. Fire resistance helps (Fire Resistance Aura)." },
        { "Titanosaur", "Fears the party: clear the arena's adds first. Tremor Totem makes it easy." },
        { "Snowtalon", "Frost Nova + Cone of Cold: tank pulls him out of the cave and turns him away from the group." },
        { "Tor'Rel", "Raptor pair with Izha'Rel: kill Tor'Rel (fire) first. Ravasaur Stalkers at low health: tank grabs them." },
        { "Vitrix", "Can wipe the group: skip it unless you have a plan (the crystals are enough to progress)." },
        { "Direhorn Matriarch", "Clear the adds first. Tail swipe behind her and charges: stack around her, not behind." },
        { "Thunderhoof", "Interrupt the lightning casts; nature resistance if you can't." },
        { "Venomridge", "Poison on the whole party: dispel or heal through it (Poison Cleansing Totem)." },
        { "Bolt", "Chain Lightning on random players: spread out." },
        { "Nanaya", "Final boss after all four panels. Changes damage type as she energizes; AoE stun around her: ranged stay back." },
    },
    ["Maraudon"] = {
        { "Lord Vyletongue", "Blinks and uses smoke bombs; kill his satyr adds." },
        { "Princess Theradras", "Knock Away: tank against a wall. Dust Field around her: ranged spread." },
    },
    ["Sunken Temple"] = {
        { "Avatar of Hakkar", "Event: put out the blood flames to summon him. Mind controls and curses: dispel and CC." },
        { "Shade of Eranikus", "Sleep (dispel it) and Acid Breath in front: tank turns him away." },
    },
}
