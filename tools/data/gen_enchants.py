# Writes the ENCHANTS table of Data/Phase1.lua and RAID_ENCHANTS of Data/Phase2.lua.
# Run from the repo root: python3 tools/data/gen_enchants.py
# wowtbc.gg enchant spell/enchant IDs per spec -> Forever item IDs (verified on kovarel;
# the ones added Dec 30, 2026 on wowhead.com/forever)
E = {
 22844:(18330,"Quest: Libram of Focus (Dire Maul)","+8 spell damage and healing"),
 15397:(11645,"Quest: Libram of Voracity (Burning Steppes)","Strength +8"),
 15400:(11646,"Quest: Libram of Voracity (Burning Steppes)","Stamina +8"),
 15402:(11647,"Quest: Libram of Voracity (Burning Steppes)","Agility +8"),
 15404:(11648,"Quest: Libram of Voracity (Burning Steppes)","Intellect +8"),
 15406:(11649,"Quest: Libram of Voracity (Burning Steppes)","Spirit +8"),
 1249057:(273631,"Enchanting","+6 spell power"),
 1249019:(273630,"Enchanting","Strength +5"),
 1249059:(273633,"Enchanting","Agility +5"),
 1249058:(273632,"Enchanting","Healing +11, spell damage +4"),
 1219587:(273604,"Enchanting","Agility +5"),
 20015:(273552,"Enchanting","Armor +70"),
 20025:(273558,"Enchanting","All stats +4"),
 20028:(273560,"Enchanting","Intellect +10"),
 1254770:(252487,"Crafted: Leatherworking","Spell power +6, armor +40"),
 1306907:(279258,"Crafted: Leatherworking","Defense +4, stamina +10"),
 1220624:(273606,"Enchanting","+16 spell power"),
 20010:(273547,"Enchanting","Strength +9"),
 1248599:(273620,"Enchanting","Agility +9"),
 20011:(273548,"Enchanting","Stamina +9"),
 23802:(273575,"Enchanting","Healing +24"),
 20009:(273546,"Enchanting","Spirit +9"),
 20013:(273550,"Enchanting","Strength +10"),
 20012:(273549,"Enchanting","Agility +10"),
 20023:(273556,"Enchanting","Agility +7"),
 20024:(273557,"Enchanting","Spirit +5"),
 1248805:(273629,"Enchanting","Revelation"),
 20034:(273566,"Enchanting","Crusader proc: heal and +100 Strength"),
 27837:(273589,"Enchanting","Agility +25"),
 23800:(273573,"Enchanting","Agility +15"),
 1248757:(273627,"Enchanting","Insight"),
 23803:(273576,"Enchanting","Spirit +22"),
 1219579:(273600,"Enchanting","+6 Intellect, +5 Spirit"),
 1219581:(273602,"Enchanting","Stamina +12"),
 1307050:(279272,"Crafted: Engineering","+2% ranged crit"),
 22840:(18329,"Quest: Libram of Rapidity (Dire Maul)","Haste +1%"),
 15389:(11642,"Quest: Libram of Constitution (Burning Steppes)","Health +150"),
 22599:(18182,"Vendor: Argent Dawn quartermasters (Exalted)","+5 to all resistances"),
 1249060:(273634,"Enchanting","Defense +5"),
 1328948:(289559,"Enchanting","Movement speed +8%"),
 25073:(273579,"Enchanting","Shadow damage +20"),
 25078:(273581,"Enchanting","Fire damage +20"),
 1213626:(273595,"Enchanting","Arcane damage +20"),
 1213622:(273594,"Enchanting","Holy damage +20"),
 1248645:(273624,"Enchanting","Nature damage +20"),
 1248640:(273623,"Enchanting","Strength +15"),
 13948:(273544,"Enchanting","Haste +1%"),
 1248665:(273626,"Enchanting","Defense +9"),
 1248661:(273625,"Enchanting","Intellect +9"),
 1219580:(273601,"Enchanting","+65 spell power"),
 20030:(273562,"Enchanting","Weapon damage +9"),
 22749:(273570,"Enchanting","+30 spell power"),
 1219577:(273598,"Enchanting","Intellect +9"),
 1219578:(273599,"Enchanting","Spirit +12"),
 1220623:(273605,"Enchanting","+1% crit"),
 16623:(12645,"Crafted: Blacksmithing","20-30 damage when you block"),
}
# pre-raid.enchants of every spec (wowtbc.gg page data, 2026-12-30)
RAW = """affliction-warlock|head:22844,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:25073,legs:22844,feet:1328948,weapon:1248805,off hand:1219577
arcane-mage|head:22840,neck:1249057,shoulder:22599,chest:20028,wrist:1220624,hands:1213626,legs:22840,feet:1328948,weapon:1248805,off hand:1219577
arms-warrior|head:15397,neck:1249019,shoulder:22599,back:1219587,chest:20025,wrist:20010,hands:1248640,legs:15397,feet:1328948,weapon:20034
assassination-rogue|head:15402,neck:1249059,shoulder:22599,back:1219587,chest:20025,wrist:1248599,hands:20012,legs:15402,feet:1328948,weapon:20034,off hand:20034
balance-druid|head:22840,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:1213626,legs:22840,feet:1328948,weapon:1248805,off hand:1219577
beast-mastery-hunter|head:15402,neck:1249059,shoulder:22599,back:1219587,chest:20025,wrist:1248599,hands:20012,legs:15402,feet:1328948,weapon:27837,ranged:1307050
combat-rogue|head:15402,neck:1249059,shoulder:22599,back:1219587,chest:20025,wrist:1248599,hands:20012,legs:15402,feet:1328948,weapon:20034,off hand:20034
demonology-warlock|head:22844,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:25078,legs:22844,feet:1328948,weapon:1248805,off hand:1219577
destruction-warlock|head:22844,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:25078,legs:22844,feet:1328948,weapon:1248805,off hand:1219577
discipline-priest|head:15406,neck:1249058,shoulder:22599,chest:20025,wrist:23802,hands:1254770,legs:15406,feet:1328948,weapon:1248757,off hand:1219578
elemental-shaman|head:22840,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:1248645,legs:22840,feet:1328948,weapon:1248805,off hand:1219577
enhancement-shaman|head:22840,neck:1249019,shoulder:22599,back:1219587,chest:20025,wrist:20010,hands:1248640,legs:22840,feet:1328948,weapon:1219580
feral-dps-druid|head:15402,neck:1249059,shoulder:22599,back:1219587,chest:20025,wrist:1248599,hands:1248640,legs:15402,feet:1328948,weapon:20030
feral-tank-druid|head:15400,neck:1249060,shoulder:22599,back:20015,chest:1306907,wrist:1248665,hands:1306907,legs:1306907,feet:1328948,weapon:20034
fire-mage|head:22844,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:25078,legs:22844,feet:1328948,weapon:1248805,off hand:1219577
frost-mage|head:22840,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:13948,legs:22840,feet:1328948,weapon:1248805,off hand:1219579
fury-warrior|head:22840,neck:1249019,shoulder:22599,back:1219587,chest:20025,wrist:20010,hands:1248640,legs:22840,feet:1328948,weapon:20034,off hand:20034
holy-paladin|head:15404,neck:1249058,shoulder:22599,chest:20028,wrist:1248661,hands:1254770,legs:15404,feet:1254770,weapon:1248805,off hand:1220623
holy-priest|head:15406,neck:1249058,shoulder:22599,chest:20025,wrist:23802,hands:1254770,legs:15406,feet:1328948,weapon:1248757,off hand:1219578
marksmanship-hunter|head:15402,neck:1249059,shoulder:22599,back:1219587,chest:20025,wrist:1248599,hands:20012,legs:15402,feet:1328948,weapon:27837,ranged:1307050
protection-paladin|head:15389,neck:1249057,shoulder:22599,back:1219587,chest:1306907,wrist:1220624,hands:1213622,legs:1306907,feet:1306907,weapon:22749,off hand:1219581
protection-warrior|head:15389,neck:1249059,shoulder:22599,back:1219587,chest:1306907,wrist:20011,hands:1306907,legs:1306907,feet:1328948,weapon:20034,off hand:1219581
restoration-druid|head:15406,neck:1249058,shoulder:22599,chest:20025,wrist:20009,hands:1254770,legs:15406,feet:1328948,weapon:1248757,off hand:1219578
restoration-shaman|head:15404,neck:1249058,shoulder:22599,chest:20028,wrist:23802,hands:1254770,legs:15404,feet:1328948,weapon:1248757,off hand:1219579
retribution-paladin|head:22840,neck:1249057,shoulder:22599,back:1219587,chest:20025,wrist:1220624,hands:1213622,legs:22840,feet:20023,weapon:20034
shadow-priest|head:22844,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:25073,legs:22844,feet:1328948,weapon:1248805,off hand:1219577
subtlety-rogue|head:15402,neck:1249059,shoulder:22599,back:1219587,chest:20025,wrist:1248599,hands:20012,legs:15402,feet:1328948,weapon:20034,off hand:20034
survival-hunter|head:15402,neck:1249059,shoulder:22599,back:1219587,chest:20025,wrist:1248599,hands:20012,legs:15402,feet:1328948,weapon:27837,ranged:1307050"""
# t1.enchants, only the specs where they differ from pre-raid
RAID = """affliction-warlock|head:22844,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:25073,legs:22844,feet:1328948,weapon:1219580
arcane-mage|head:22840,neck:1249057,shoulder:22599,chest:20028,wrist:1220624,hands:1213626,legs:22840,feet:1328948,weapon:1219580
balance-druid|head:22840,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:1213626,legs:22840,feet:1328948,weapon:1219580
demonology-warlock|head:22844,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:25078,legs:22844,feet:1328948,weapon:1219580
destruction-warlock|head:22844,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:25078,legs:22844,feet:1328948,weapon:1219580
elemental-shaman|head:22840,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:1248645,legs:22840,feet:1328948,weapon:1248805,off hand:1220623
enhancement-shaman|head:22840,neck:1249019,shoulder:22599,back:1219587,chest:20025,wrist:1220624,hands:1248640,legs:22840,feet:1328948,weapon:1219580
fire-mage|head:22844,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:25078,legs:22844,feet:1328948,weapon:1219580
frost-mage|head:22840,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:13948,legs:22840,feet:1328948,weapon:1219580
protection-warrior|head:15389,neck:1249059,shoulder:22599,back:1219587,chest:1306907,wrist:20011,hands:1306907,legs:1306907,feet:1328948,weapon:20034,off hand:16623
restoration-shaman|head:15404,neck:1249058,shoulder:22599,chest:20028,wrist:23802,hands:1254770,legs:15404,feet:1328948,weapon:1248757,off hand:1219578
shadow-priest|head:22844,neck:1249057,shoulder:22599,chest:1254770,wrist:1220624,hands:25073,legs:22844,feet:1328948,weapon:1219580"""
import re
SPEC = {"feral-dps":"DRUID:Feral","feral-tank":"DRUID:Feral Tank","beast-mastery":"HUNTER:Beast Mastery"}
SLOT = {"head":"Head","neck":"Neck","shoulder":"Shoulder","back":"Back","chest":"Chest","wrist":"Wrist","hands":"Hands","legs":"Legs","feet":"Feet","weapon":"Weapon","off hand":"Off Hand","ranged":"Ranged"}
def table(name, raw):
    out = ["local %s = {" % name]
    for line in raw.splitlines():
        slug, data = line.split("|")
        parts = slug.split("-"); cls = parts[-1].upper(); sp = "-".join(parts[:-1])
        key = SPEC.get(sp) or (cls + ":" + " ".join(w.capitalize() for w in sp.split("-")))
        out.append('    ["%s"] = {' % key)
        for kv in data.split(","):
            s, eid = kv.split(":"); item, src, note = E[int(eid)]
            out.append('        { "%s", %d, "%s", note = "%s" },' % (SLOT[s], item, src, note))
        out.append("    },")
    return "\n".join(out + ["}"]) + "\n"
for path, name, raw in (("Data/Phase1.lua", "ENCHANTS", RAW), ("Data/Phase2.lua", "RAID_ENCHANTS", RAID)):
    text = open(path).read()
    text, n = re.subn(r"local %s = \{\n.*?\n\}\n" % name, lambda m: table(name, raw), text, count=1, flags=re.S)
    assert n == 1, path + ": no " + name + " table"
    open(path, "w").write(text)
    print(path, len(raw.splitlines()), "specs")
