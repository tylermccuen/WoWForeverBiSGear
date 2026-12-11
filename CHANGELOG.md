# Forever Best In Slot

## 1.11.3
- **Craft dial:** the mini guide beside your profession window now shows a dial for crafting steps. The ring shows how much of the step is left, with the time to go in the middle; beside it are the crafts left, the time per craft (marked "your speed" once the addon has timed you) and the crafting time for the rest of the guide. Start crafting the step's recipe and the dial counts down live, second by second ("crafting" in green); stop and it freezes until you start again. The line under it just says what to make, so the panel is quicker to read.

## 1.11.2
- **How long the crafting takes:** the mini guide beside your profession window now shows how long each craft takes, the time left for the step you're on, and the crafting time for the rest of the guide (for example "3.5s each · 15 crafts = 53s for this step. Rest of the guide: 1h 12m of crafting"). It starts from the recipe's cast time and learns your own speed as you craft (shown as "your average"). Gathering, buying and travel aren't included.
- **Easier-to-read craft panel for "path" steps:** when a step is a path (for example Enchanting's Strange Dust path: Chest - Inferior Stamina to 85, Bracer - Minor Stamina to 100, then Cloak - Minor Protection to 109), the mini guide beside your profession window now names the option you picked instead of "A, or B", says which part you're on ("Step 2 of 3: make about 8 more Enchant Bracer - Minor Stamina until 100"), shows the parts as a checklist (done ones greyed, yours marked) and lists the materials for just that part with have/need. The full guide step shows the same checklist. The panel also sizes itself to fit, so text no longer runs under its buttons.
- **Tier List looks like the Gear tab:** the Tier List tab now sits right next to Gear and shows each tier as a card, like the gear podium: the tier letter on a coloured block (S orange, A purple, B blue, C green, D grey) with each spec's icon and name. Your own spec is ringed and marked "you". Each role also gets a podium on top, like the Gear cards: 1st, 2nd and 3rd place with the gold, silver and bronze trophies (the top three in the list's order). Hover a spec for its tier and the list's date; click it to open that spec's gear.

## 1.11.1
- **Tier List tab:** which specs are strongest right now for DPS, tanks and healers (S to D), from Icy Veins' PvE tier lists, with the date the list was last updated. Your own spec is marked.
- **How current the lists are:** a line under the gear list now says when the lists were last checked and which part of the game they cover (pre-raid, before the Dec 4 class tuning). Hover it for each list's source and date, and your game client version. The Tier List and About tabs show the same dates.
- **Alliance and Horde versions:** a few 2nd and 3rd place picks showed the other faction's version of an item (for example an Alliance-only ring to a Horde player). Each faction now sees its own item.
- **No more doubled items:** a Tier 0 piece that's also a 2nd or 3rd place pick now shows once, with its place.
- **Hunter pets:** the S/A letters on pet families are gone (they came from a site that sells gold); the Pet tab's picks and sources are otherwise the same.
- **Where to learn a recipe:** when the profession guide's current step uses a recipe you haven't learned yet, the mini guide beside your profession window, the tracker and the step itself now say so first, and where to learn it: which trainer (with their city), the Triage doctor for the last First Aid bandages (Hammerfall or Theramore), or which book to get or read. It goes away as soon as you learn it.
- **Sizzle! removed:** the crafting mini-game is gone, along with its setting and key binding.
- **New source for 2nd and 3rd place:** the 2nd and 3rd place picks, the Realistic set and the hit cap numbers now come from Icy Veins' WoW Forever gear guides (their Complete and Affordable pre-raid sets and Other Options by Slot), cross-checked with Wowhead. A site we used before turned out to sell gold and boosts, so everything taken from it has been removed. Nearly every slot still has a 2nd and 3rd place: 415 of 418 slots have a 2nd and 409 have a 3rd. 1st place (the BiS list) hasn't changed.
- **Smoother profession guide window:** the mouse wheel scrolls a couple of rows at a time instead of jumping half a page, and works anywhere over the list or the step details, not just over a row. The window now moves only by its title bar, so clicking in the lists can't drag it, and rows no longer shift under your cursor while you're clicking (background updates wait until you let go).
- **Inspecting someone else's profession:** looking at another player's (or a guild member's) profession window no longer opens your profession mini guide, and their recipes are no longer counted as yours in the Recipes list.
- **One addon, one name:** the profession guides now go by "Profession Guides" everywhere (window title, tracker, tooltips, chat messages and the Keybindings menu), so nothing refers to the old separate addon. `/fc` still opens them.

## 1.11.0
- **Profession guides built in:** step-by-step leveling guides for Cooking, Fishing, Mining, Herbalism, Skinning, First Aid and every crafting profession, with map pins, camp tiers, the Cooking recipe list and a catch log. Open them with the new **Professions** tab or `/fc`; the guide window's "Gear (BiS)" button brings you back. If you used the older separate profession guide addon, your settings and progress carry over; disable that addon, since while it's enabled Best In Slot leaves the guides to it.
- **Mini guide beside your profession window:** open a profession (Cooking, Enchanting, Tailoring and the rest) and a small panel appears next to it, like the Raid Check beside the character window. It shows your skill, the step you're on, what to craft now, each material with how many you have and need, and what comes next. An "Other recipe" button switches between recipes when a step has more than one, and "Full guide" opens the whole guide. Close it with its X or the "Craft panel" box, and bring it back with `/fc panel`.

## 1.10.1
- **Enchant details in the Raid Check:** hover an enchant in the Raid Check (the tab or the panel by the character window) to see what it does, its materials with how many you have, and where to get the recipe.
- **Finds more of your gear:** a quiver or ammo pouch you have equipped, and items in your bank's bags, now count as owned (open your bank once so the addon can see it).
- **Bosses tab:** raid boss fights in a line or two each, to jog your memory before the pull. Onyxia's Lair is there now (all three phases); Barrow Deeps and Hyjal Summit get their bosses once the raids open on December 9.
- **Item links in chat:** Shift-clicking an item in the addon now puts a fresh link from the game into chat, so the message sends (a link kept from earlier could be out of date, and chat refused to send it).
- **Controller friendly:** the addon's windows work with the ConsolePort addon's cursor (move between buttons, checkboxes and rows with the controller). New key bindings (Options > Keybindings > AddOns > Forever Best In Slot) let you put opening the browser, the raid check and resetting the window on a controller button or key. Settings has a Reset window button, so nothing needs a right-click.
- **Resizing fixed:** dragging the resize corner now follows your mouse from where you grabbed it, stops at your screen's edge, and stops when you let go anywhere. The window can no longer grow off screen, and a size saved too big for your screen is shrunk to fit.
- **`/bis reset`:** puts the window back to its normal size in the middle of the screen (right-clicking the resize corner does the same).

## 1.10.0
- **Bigger 1st place on the podium:** the 1st place item's icon is larger than 2nd and 3rd, so the best pick stands out.
- **Longer holiday season:** the holiday theme now turns on by itself the day before Thanksgiving (this year: November 25) and runs until January 2.
- **"Hide finished" says what it's hiding:** with it ticked, the label shows how many finished slots are hidden, for example "Hide finished (3 hidden)", so a slot you own (like your quiver or ammo pouch) doesn't seem to have gone missing.
- **Trophies on the podium steps:** the podium steps are taller and show the gold, silver and bronze trophies (or the holiday tree, snowman and gingerbread man) in place of the 1, 2, 3, on a deeper shade so the trophy stands out. The drop chance stays in the step's corner.
- **A little celebration:** when a slot becomes done (you get the item or tick it), gold sprinkles down over it; during the holiday theme it snows instead.
- **Gold, silver and bronze slots:** on the Gear tab, a slot's row (and its podium card) takes the color of the best place you have for it: gold for 1st, silver for 2nd, bronze for 3rd. When you have the 1st place item, little gold stars twinkle over its podium card and on the gold step.
- **Brighter trophies:** the 1st place trophy is a little brighter, and in the holiday theme the Christmas tree's star glows.
- **Holiday button:** a holly button next to View turns the holiday theme on or off; right-click sets it back to automatic.
- **Shorter item notes:** on the gear lists and podium, notes no longer repeat stats the item's own tooltip shows ("1% hit", "Agility +8", "15% ranged attack speed"). Notes that add something stay, such as "Best quiver (bows, crossbows)" or "tank version". The Enchants and Consumables tabs still show each one's effect.
- **Currency you have:** sources that cost Tarnished Undermine Real or Merchant's Favor now show how many you have next to the price, for example "75 Tarnished Undermine Real (have 40)": green when you have enough, yellow when you don't. It updates as you earn more.
- **Drop chance on the podium:** each podium step shows the item's drop chance, and hovering the item adds a word on your odds, from "practically yours" down to "pray to RNG".
- **Materials and sources you can read:** on the Enchants and Consumables tabs each material gets its own line, with its icon, the amount needed and how many you have (green when you have enough). Where to get it is split the same way: who sells or drops it, then the price, zone or reputation, then the effect, each on its own line. Rows grow to fit, so nothing is cut off.
- **Pet training (hunters):** the Pet tab checks every skill on the pet you have out against the best rank known in Forever, and says where to get the next rank: the beast to tame (level, zone and map coordinates) or the Pet Trainer. For example "Claw rank 6: rank 7 from Mongress (level 50 bear, Felwood 43.4, 77.6)". It also flags a missing Bite, Claw (for families that learn it) or Great Stamina, checks level, loyalty, happiness and unspent training points, lists where to learn the best ranks, and gives a raid training plan for the 300 points. The Raid Check's Pet tile says how many training tips there are.
- **Hunters: two-handers and one-handers:** hunters can fight with either, so the Gear tab now shows both. Marksmanship (best with Main Hand + Off Hand) gets a Two Hand group, "instead of one-handers": 1st Barkskin Burrow's two-hander, 2nd Beastslayer's Trident from The Shaper's Terrace. Survival gets Main Hand and Off Hand groups next to its two-hander.
- **About tab:** a new tab at the end with the addon's version, links, slash commands and a short list of what's new in each recent update (the full notes stay on CurseForge).
- **"Why this place?" explains the item:** hovering a place on the podium now says what the item gives your spec (for example "21 Agility, 38 Intellect, 1% crit") and, for 2nd and 3rd place, why you might take it over 1st (a guaranteed quest reward, craftable, drops more often, and so on), instead of which website ranked it. A new "What players say" section shows feedback from players who've used the item.
- **Hunter Head picks:** Mask of the Unforgiven is no longer 3rd place for Beast Mastery and Marksmanship hunters (in Forever it carries Defense, a tank stat). Backwood Helm from the Dire Maul library quest takes its place.
- **Podium says where trash drops come from:** podium cards now name the dungeon for drops that aren't from a boss, for example "Dire Maul East: Trash Drop (satyrs)" for Marksman Bands, instead of just "Trash Drop (satyrs)".
- **Hunter Pet tab:** when you're playing a hunter you get a **Pet** tab (whatever class the browser is showing, and for your own spec) with the raid pet for their spec (Beast Mastery: Cat or Raptor; Marksmanship: Lone Wolf, or a Wolf or Tallstrider; Survival: Wolf or Raptor), why, whether the pet you have out is a good pick, what each pet family brings, and where to tame a Wolf with the raid rank of Furious Howl. The Raid Check shows a Pet tile too.
- **Phase 1 planning page:** the Phase menu has a new "Coming up" entry, **Phase 1 - raids open Dec 9, 2026**. It shows a countdown, the three raids (Barrow Deeps, Hyjal Summit, Onyxia's Lair), your class's tier set, the WoW Forever timeline through summer 2027, and how to get ready (Onyxia attunement, Guardians of Hyjal reputation, crafted tier professions). The real Phase 1 lists replace it once the raids are out. Pick Pre-raid or a bottom tab to go back to the lists.

## 1.9.0
- **More 2nd and 3rd place picks:** every spec's slots were checked against community WoW Forever guides, and easier-to-get options (dungeon blues, quest rewards, crafted and reputation items) now fill 2nd and 3rd place. 406 of 413 gear slots now have a 2nd place pick and 367 have a 3rd (before: 249 and 58).
- **Why it ranks there:** hover a place in podium view to see what the item gives, whether it's in the Realistic set, and its drop chance.
- **1st, 2nd and 3rd place:** the BiS and Realistic tabs are now one **Gear** tab. Each slot shows its 1st place item with a gold trophy and a sparkle; click **+2 more** to see 2nd (silver) and 3rd (bronze) place under it, or tick **2nd & 3rd** to open every slot. 1st place comes from the BiS list (rings and trinkets have two, since you wear both), then the Alternatives, then the Realistic set. Some slots have fewer than three picks for now.
- **Podium view:** the **View** button on the Gear tab switches to podium cards: one card per slot with 2nd, 1st and 3rd place standing on silver, gold and bronze steps. Hover an item for its dungeon, boss and drop chance; right-click to copy its link.
- **Sleek window:** a flat dark window with a thin gold border, a slim title bar and flat buttons and tabs. Settings has "Sleek window style" to go back to the game's stone frame (type /reload after changing it).
- **Cleaner Gear list:** 1st place has a bold gold glow with slowly turning rays, 2nd and 3rd place hang off their slot with a branch line, the dungeon column is quieter, and the Enchant column moved off the Gear tab (it's still on the Enchants tab).
- **Raid Check by place:** the gear section shows how many of your slots have their 1st, 2nd or 3rd place item, and which of them are ready to enchant (2nd place items count too).
- **Hunter ammo for your weapon:** quivers and ammo are ranked for the bow or gun you're using.
- **Dire Maul wings:** every Dire Maul source names its wing (East, West or North).
- **Holiday theme:** during the Feast of Winter Veil (Dec 15 to Jan 2) the trophies become a Christmas tree, a snowman and a gingerbread man, with a string of Christmas lights draped along the top of the window, holly by the title, and snowy trees, a moose and the odd flight of Santa's sleigh in the footer. Settings has **Holiday theme: Auto / Always on / Off**, and `/bis holiday` switches between them.

## 1.8.0
- **One window at a time by the character screen:** with the browser open, opening the character window now shows just the shrunk browser beside it, without the raid check panel as well. The raid check panel shows there when the browser is closed (and the Raid Check tab is in the shrunk browser too).
- **Tier 0 to Tier 0.5 is clearer:** when you have the Tier 0 piece a Tier 0.5 quest needs, the Tier 0.5 row says "Tier 0 ready", and the "Needs:" row under it stays visible (showing where you have it) even with "Missing only" ticked.
- **Plays nicer with other windows:** the browser, the raid check panel and the boss window now sit on the same layer as the game's own windows, so the guild window, quest log and others come to the front when you click them, and the browser comes back to the front when you click it.
- **Open quests from the list:** click a quest you already have (the green "On quest" rows) to open it in your quest log. Shift-click still pins the quest giver on the map.
- **Tidier source names:** "trash drop", "rare drop" and similar now read "Trash Drop", "Rare Drop", "World Drop" and so on.
- **Says why a slot is done:** when a slot counts as done because of an item from the other list, the row now says so, for example "BiS equipped" on the Realistic tab or "Realistic in bags" on the BiS tab, instead of just "Done". Hovering the tick names the item.
- **Spec detection:** reads more of the ways the game can report your talent trees, so Marksmanship hunters (and others) aren't shown as their class's first spec. `/bis spec` prints what the game reports, to help fix detection if it's still wrong. Right-clicking the gold-ringed icon to pick your spec still works.
- **Consumable stock:** the Consumables tab shows how many of each you have (bags and bank) against how many to keep on hand: green when you're stocked, yellow when you're short, red when you have none. The addon recommends an amount for a raid night (2 flasks, 4 elixirs, 10 food, 5 potions, 6 weapon oils or stones, 5 runes); click the count to change it, or to stop tracking an item. Hover it to see bags vs bank and how many more to buy. The top right counts how many are stocked, and "Missing only" shows what you still need.
- **Boss window shows the right boss:** opening a boss after closing another one no longer sometimes shows the previous boss's model.

## 1.7.3
- **"Pre-raid" instead of "Phase 1":** the lists are pre-raid lists for level 60 dungeons; WoW Forever's first raids (Barrow Deeps, Hyjal Summit, Onyxia's Lair) open December 9, 2026, and raid lists will come as their own phase after that.
- **Done ticks follow list updates:** a slot you ticked done is remembered together with the items the BiS and Realistic lists had for it (or the enchant). If a later update changes that slot's pick, the tick is cleared and a chat message says which slots changed, so you can check the new items. Slots you own the item for still tick themselves.
- **Done ticks are easier to keep:** the browser opens on your real spec (from your talents), so it no longer sometimes opens on another spec that has its own, separate ticks. A tick also shows on your class's other specs when they list the same item for that slot.
- **Enchants and Consumables columns:** these tabs now have separate SKILL (profession and skill level), WHERE TO GET IT (where the recipe comes from) and MATERIALS columns. Click ITEM, SKILL or WHERE TO GET IT to sort. Each material shows its icon so you can spot it on the auction house.
- **Pin quest givers on the map:** click a quest in the Boss / Source (or Where to get it) column to put a map pin on the quest giver for your faction, the same pin you'd set yourself on the world map. If TomTom is installed it gets an arrow too. When a row has more than one giver, a menu lets you pick.
- **Up to 5 saved specs:** save up to 5 specs for quick switching (was 3); your own spec is still always first. The spec icons now sit in the title bar, so they no longer run into the checkboxes.
- **Quest rows:** quest rewards no longer show "Quest" twice. The Dungeon column now names the place (for example Blackrock Spire for the Drakkisath quest trinkets), so they also sort with that dungeon. Reputation rewards (like Darkspear / Theramore Epaulets or The Watchers ring) say "Reputation", Alterac Valley rewards say "Alterac Valley", and world drops say "World drop", instead of leaving the column blank.
- **Raid check next to the character window:** the panel (and the shrunk browser) now sits to the right of the character window's new side buttons instead of covering them, and the "things to fix" heading no longer runs under the Refresh button.
- **Your spec is read from your talents:** the gold-ringed "your spec" icon now follows the talent tree you've put the most points in (it could show Beast Mastery for a Marksmanship hunter). If it's ever wrong, right-click it to choose your spec. Its tooltip also says how the spec was picked.
- **Lower memory use:** the addon only keeps track of items that are on a list (not your whole bags and bank), and skips redrawing when a bag change doesn't touch any of them. Lists are built once and reused, and item tooltips are read once per equipped item instead of on every refresh. Hovering items and looting now make roughly half the memory churn or less, and the saved bank list is much smaller.

## 1.7.2
- **Dungeon, Boss and Drop columns:** on the BiS and Realistic tabs, "Where to get it" is split into a Dungeon column, a Boss / Source column and a Drop column with the drop chance (from kovarel.com's WoW Forever database).
- **Sorting:** click the ITEM, DUNGEON, BOSS / SOURCE or DROP header to sort the list; click again to reverse it. Sort by dungeon to see everything one run can give you, or by drop to see the best odds first. Alternatives and Tier 0 pieces stay under their item.
- **Boss window:** bosses get a skull icon; click one to see the boss's 3D model (drag to turn it) so you recognise it in the dungeon, and its dungeon. Recipes that drop from a boss (like Flask of the Titans from General Drakkisath) work too. 73 dungeon bosses are included.

- **Quest pickup info:** hover a quest in Boss / Source to see who gives it, where (zone and map coordinates, your faction first) and the level needed. Tier 0.5 set quests also say which Tier 0 pieces they upgrade, and the Dungeon column now says "Tier 0.5 set" instead of "Dungeon Set 2".

- **Easier to close in combat:** the boss window and the browser close reliably during combat. Right-click the boss window, or click the same boss again, to close it.

- **Hunter quivers:** every hunter list now shows both Alterac Valley options as the best picks, Harpy Hide Quiver for bows and Gnoll Skin Bandolier for guns (15% ranged attack speed, Revered with Stormpike Guard / Frostwolf Clan), with Ribbly's Quiver and Bandolier as alternatives.

- **Raid Check tab:** the raid check is now its own tab at the bottom of the browser (next to Consumables), and the "Raid check" button is gone. When you open your character window, the raid check panel opens right beside it (and the compact browser lines up next to that); it closes with the character window. Turn the panel off in Settings. `/bis raid` opens the Raid Check tab.

- **Raid check redesign:** a status banner (green "Raid ready" or red "N things to fix"), tiles for your key numbers with progress bars toward the hit and defense targets, an enchant checklist (unenchanted slots first, with what to put on them) and coloured bars comparing your gear with the pre-raid BiS set. Side by side on the Raid Check tab, stacked in the panel beside the character window.
- **Guild announcements removed:** the addon no longer posts in guild chat, and the setting is gone.

- **Your specs:** class icons at the top right of the browser for quick switching. The first is always your own current spec (gold ring); save up to 3 more with the "+" icon (any class and spec, e.g. an alt or an off-spec) and right-click one to remove it. The same list is at the top of the Spec menu.

## 1.7.1
- **Recipes and materials:** the Consumables and Enchants tabs now show how each item is made: the profession and skill, the recipe and where it comes from (for example "Recipe: Flask of the Titans: Drop: General Drakkisath"), and a Materials column ("30 Gromsblood, 10 Stonescale Oil, 1 Black Lotus, 1 Crystal Vial"). Hover the materials to see how many of each you already have. Data from kovarel.com's and Wowhead's WoW Forever databases.
- **Ready to enchant:** on the Enchants tab, a yellow check means you have that slot's BiS or Realistic item, so you could enchant it now; a green check means the equipped item is already enchanted (and the slot is ticked done).
- **Easier to read:** "Where to get it" uses a larger font, gets more room and wraps onto a second line instead of being cut off. The Tier 0 "Needs:" rows drop the long turn-in note (the "For T0.5 quest" label already says it), and the window is a little wider by default. The same goes for the narrower window beside the character window, which now keeps a proper two-line "Where to get it" column.
- **On quest:** when an item comes from a quest that's in your quest log, its "where to get it" text turns green and says "On quest".
- **Enchant column:** the "Avoid grouping with" column is gone. In its place, the BiS and Realistic tabs show your spec's enchant for each item's slot, so gear and enchants read as one checklist. The enchant gets a green tick when that item is equipped and already enchanted. Hover an enchant to see what it does, where to get it and what's currently on your equipped item.

## 1.7.0
- **Beside the character window:** opening your character window shrinks the browser and moves it right next to it so you can compare your gear; closing the character window puts it back. Turn it off in Settings.
- **Guild announcements (optional):** turn on "Announce new BiS items in guild chat" in Settings and the addon posts in guild chat, with the item link, when you get an item from your spec's BiS list for the first time. Items you already had are never announced.
- **Avoid grouping with:** the "Also BiS" line under each item is now its own column on the BiS and Realistic tabs, listing the other specs (class-coloured) that have the item as a BiS pick, so you know who would roll against you.
- **Smoother resizing:** dragging the bottom-right corner no longer makes the window jump; it now grows from its top-left corner. Right-click the corner to reset the size (it used to be a double-click, which was easy to trigger by accident).
- **List tabs:** BiS, Realistic, Enchants and Consumables are now tabs along the bottom of the window instead of a dropdown.
- **Tick slots done:** every row in the BiS, Realistic and Enchants lists has a "done" checkbox. Ticking a slot marks it finished in both the BiS and Realistic lists, so you can mix them: finish your head with the Realistic pick and it shows as done while you look at BiS. Slots where you own the BiS or Realistic item are ticked automatically, and you can untick any slot to mark it not done. The counter now shows how many slots are done, and **Hide finished** hides every done slot. Ticks are saved per character and spec.
- **Consumables list:** open the Consumables tab for a raid shopping list for your spec: flask, elixirs, food, weapon oil or sharpening stone, potions and runes (from rankedboost.com's WoW Forever consumables guide). Casters get the elixir for their spell school. The counter shows how many you already have in your bags, and hovering a consumable tells you if it's on your list.
- **Raid check:** a companion panel docked to the right side of the browser. It opens and moves with the browser; the "Raid check" button (or `/bis raid`) turns it on or off. It checks whether your character is ready to raid, for the spec selected in the browser or your active spec:
  - Hit chance against raid bosses, read the same way as the character panel's Hit Chance (gear's "+1% hit" effects plus hit on gear): ranged hit for hunters, melee hit for melee and tanks (8% needed), spell hit for casters (17%). Healers are skipped, heals can't miss. Dual wielders also see the auto-attack figure.
  - Defense 440 for tanks, so raid bosses can't crit you.
  - Empty gear slots.
  - Enchants, slot by slot: what's on each enchanted slot (for example "Head: +8 Agility"), and the recommended enchant for any slot that isn't enchanted.
  - How many BiS and Realistic items you have equipped.
  - Your gear's key stats for your role (for example healing and intellect for healers, spell damage for casters, agility and attack power for hunters) compared with the full pre-raid BiS set. Hit and crit are shown as your real percentages instead, since they come from "Equip: +1%" effects.
  The check updates when you change gear or spec.

## 1.6.0
- **Enchants:** every spec now has an Enchants list (pick "Enchants" from the list button) with the enchant, arcanum, armor kit or scope for each slot, from wowtbc.gg. Hovering an enchant scroll, arcanum or kit tells you if it's your BiS enchant.
- **Quiver and ammo for hunters:** new Quiver and Ammo slots. Every hunter list shows the best arrows (Doomshot) and the best bullets (Miniature Cannon Balls), so you can pick the one for your bow or gun. Bows get Harpy Hide Quiver; the Realistic set's rifle gets Ribbly's Bandolier; alternatives cover the other quivers and ammo pouches.
- **Tier 0 pieces for Tier 0.5 quests:** wherever a list has a Tier 0.5 piece (like Beastmaster's Cap), the blue Tier 0 piece its quest needs (like Beaststalker's Cap) is listed right under it with where it drops. The row disappears once you own the Tier 0.5 piece. Tooltips on Tier 0 pieces say which Tier 0.5 piece they turn into.
- **Hide finished:** a new checkbox hides a slot once you own either its BiS item or its Realistic item.

## 1.5.0
- **Realistic pre-raid sets:** every spec now has a second list of gear that's quicker to collect. Switch between "BiS (best available)" and "Realistic (quick to collect)" with the new list button in the browser.
- Tooltips say "Realistic pick for you" for items in your realistic set, show your main BiS pick for that slot, and label realistic specs with "(realistic)".

## 1.4.0
- **Gear alternatives:** every spec now lists alternative items per slot under the main BiS pick. Toggle them with the "Alternatives" checkbox in the browser. Tooltips say "Alternative for you" and name your main pick for that slot.
- **Resizable window:** drag the bottom-right corner to resize the browser; columns stretch to fit and the size is remembered. Double-click the corner to reset it.
- Horde Arcane Mages and Affliction Warlocks now get Eye of Orgrimmar, the Horde version of Songstone of Ironforge.

## 1.3.0
- **BiS verdict on tooltips:** hovering an item or clicking an item link now starts the tooltip with "BiS for you" (green) or "Not BiS for you" plus your BiS item for that slot, with markers for items you already own. Both lines can be turned off in Settings.

## 1.2.0
- First release: pre-raid (level 60) BiS lists for all specs, item browser with filters, tooltips, copy-paste item links, minimap button and phase support.
