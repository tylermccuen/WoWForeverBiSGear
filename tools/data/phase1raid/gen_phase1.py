#!/usr/bin/env python3
"""Build the Phase 1 raid lists (Data/Phase2.lua `guides`) from wowtbc.gg's T1 lists.

Inputs (this folder):
  picks.tsv        CLASS|Spec|slot|item name|source (wowtbc.gg T1 lists, checked 2026-12-29)
  loot_hyjal.txt   boss|item|id  (wowtbc.gg Hyjal Summit loot table page data)
  loot_barrow.txt  boss|item|id  (wowtbc.gg Barrow Deeps loot table page data)
  ids.json         item name -> Forever item ID (loot tables, tools/data/namemap.json,
                   wowtbc.gg spec page data for tier pieces, Onyxia and pre-raid items)

Writes the block between the GUIDES markers in Data/Phase2.lua.
Run from the repo root: python3 tools/data/phase1raid/gen_phase1.py
"""
import json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
ids = json.load(open(os.path.join(HERE, "ids.json")))

raid_of = {}
for fname, raid in (("loot_hyjal.txt", "Hyjal Summit"), ("loot_barrow.txt", "Barrow Deeps")):
    for line in open(os.path.join(HERE, fname)):
        boss, name, _ = line.rstrip("\n").split("|")
        raid_of.setdefault(name, (raid, boss))

TWO_HAND = {
    "Temerabor, Greatsword of Reckoning", "Blackmaw Chopper", "Strataspike", "Wyr'raendor, the Rotcleaver",
    "Soulrip Staff", "Sorlandris, Branch of a Thousand Shapes", "Halberd of Regret", "Taldramir, the Whispering Wood",
    "Key to the Kingdom", "Hexcalibur", "Gallowsbough", "Parallax", "Worldspine Maul",
    "Abysswalker Greathammer", "Drazhuul, Harvester of Empires", "Dreampiercer", "Ancient Verdict",
}
SLOT = {
    "head": "Head", "neck": "Neck", "shoulder": "Shoulder", "back": "Back", "chest": "Chest",
    "wrist": "Wrist", "hands": "Hands", "waist": "Waist", "legs": "Legs", "feet": "Feet",
    "finger": "Finger", "trinket": "Trinket", "main hand": "Main Hand", "off hand": "Off Hand",
    "ranged": "Ranged", "wand": "Wand", "relic": "Relic",
}

# Pre-raid sources, worded like Data/Phase1.lua
PIX = "Pix Xizzix (Booty Bay): %d Tarnished Undermine Real"
PRE = {
    "Don Julio's Band": "Stormpike Guard / Frostwolf Clan (Exalted)",
    "Lei of the Lifegiver": "Stormpike Guard / Frostwolf Clan (Exalted)",
    "Blackhand's Breadth": "Quest: For The Horde! / General Drakkisath's Demise (Blackrock Spire)",
    "Heart of Wyrmthalak": "Lower Blackrock Spire: Overlord Wyrmthalak",
    "Hand of Justice": "Blackrock Depths: Emperor Dagran Thaurissan",
    "Ironfoe": "Blackrock Depths: Emperor Dagran Thaurissan",
    "Burst of Knowledge": "Blackrock Depths: Ambassador Flamelash",
    "Felstriker": "Upper Blackrock Spire: Warchief Rend Blackhand",
    "Mindtap Talisman": "Dire Maul West: Magister Kalendris",
    "Totem of Tides": "Dire Maul East: Isalien",
    "Idol of Brutality": "Stratholme: Magistrate Barthilas",
    "Embrace of the Wind Serpent": "Sunken Temple: Shade of Hakkar",
    "Behemoth Bones": "Blackmaw Hold: Blackmaw Behemoth",
    "Penelope's Rose": "Quest: Kirtonos the Herald (Scholomance)",
    "Darkmoon Card: Maelstrom": "Quest: Darkmoon Elementals Deck (Darkmoon Faire)",
    "Darkmoon Card: Blue Dragon": "Quest: Darkmoon Beast Deck (Darkmoon Faire)",
    "Dragonslayer's Signet": "Quest: For All To See / Celebrating Good Times (Head of Onyxia)",
    "Adaptive Combat Assistant": PIX % 125, "Weakness Analyzer": PIX % 125, "Serenity Field": PIX % 125,
    "Libram of Economy": PIX % 50, "Totem of the Maelstrom": PIX % 50, "Swarming Idol": PIX % 50,
    "Channeler's Ring": PIX % 75,
    "Libram of Fervor": "World drop", "Totem of the Storm": "World drop",
    "Warden's Signet of Vigilance": "The Watchers (Exalted)", "Warden's Signet of Resolve": "The Watchers (Exalted)",
    "Warden's Signet of Brilliance": "The Watchers (Exalted)",
    "Dryad's Wrist Bindings": "Silverwing Sentinels / Warsong Outriders (Exalted)",
    "Virtuous Robe": "Dungeon Set 2 quest: Saving the Best for Last",
    "Virtuous Bracers": "Dungeon Set 2 quest: An Earnest Proposition",
    "Virtuous Mitts": "Dungeon Set 2 quest: Just Compensation",
    "Virtuous Sandals": "Dungeon Set 2 quest: Anthion's Parting Words",
    "Black Dragonscale Helm": "Crafted: Leatherworking", "Dawn Armor": "Crafted: Leatherworking",
    "Belt of the Archmage": "Crafted: Tailoring", "Robe of the Archmage": "Crafted: Tailoring",
    "Robe of the Void": "Crafted: Tailoring",
    "Evergreen Shield": "Crafted: Blacksmithing", "Sageblade": "Crafted: Blacksmithing",
    "Torch of Light": "Crafted: Enchanting", "Idol of Swiftness": "Crafted: Enchanting",
}
ROYAL_SEAL = {"WARRIOR": (18466, "Quest: Codex of Defense (Dire Maul West)"),
              "WARLOCK": (18467, "Quest: Harnessing Shadows (Dire Maul West)")}
ONYXIA = {"Deathbringer", "Matron's Call", "Bracers of Royal Authority", "Black Court Bindings", "Regent's Veil", "Key to the Kingdom"}
TOKEN_BOSS = {"Head": "Onyxia", "Shoulder": "Kathris the Haunted", "Chest": "The Wild King",
              "Hands": "Ravus and Darlissa", "Legs": "Sonya Darkhallow", "Feet": "Tracker Stillwind"}
TOKEN_RAID = {"Onyxia": "Onyxia's Lair", "Kathris the Haunted": "Hyjal Summit", "The Wild King": "Hyjal Summit",
              "Ravus and Darlissa": "Barrow Deeps", "Sonya Darkhallow": "Barrow Deeps", "Tracker Stillwind": "Hyjal Summit"}
SET_WORDS = ("Glory", "Justice ", "Wildstalker's", "Grimstitch", "Spiritcaller", "Manaflare", "Demonheart", "Grovekeeper")

URL = {
    ("WARRIOR", "Arms"): "arms-warrior/", ("WARRIOR", "Fury"): "fury-warrior/", ("WARRIOR", "Protection"): "protection-warrior/",
    ("PALADIN", "Holy"): "holy-paladin/", ("PALADIN", "Protection"): "protection-paladin/", ("PALADIN", "Retribution"): "retribution-paladin/",
    ("HUNTER", "Beast Mastery"): "beast-mastery-hunter/", ("HUNTER", "Marksmanship"): "marksmanship-hunter/", ("HUNTER", "Survival"): "survival-hunter/",
    ("ROGUE", "Assassination"): "assassination-rogue/", ("ROGUE", "Combat"): "combat-rogue/", ("ROGUE", "Subtlety"): "subtlety-rogue/",
    ("PRIEST", "Discipline"): "discipline-priest/", ("PRIEST", "Holy"): "holy-priest/", ("PRIEST", "Shadow"): "shadow-priest/",
    ("SHAMAN", "Elemental"): "elemental-shaman/", ("SHAMAN", "Enhancement"): "enhancement-shaman/", ("SHAMAN", "Restoration"): "restoration-shaman/",
    ("MAGE", "Arcane"): "arcane-mage/", ("MAGE", "Fire"): "fire-mage/", ("MAGE", "Frost"): "frost-mage/",
    ("WARLOCK", "Affliction"): "affliction-warlock/", ("WARLOCK", "Demonology"): "demonology-warlock/", ("WARLOCK", "Destruction"): "destruction-warlock/",
    ("DRUID", "Balance"): "balance-druid/", ("DRUID", "Feral"): "feral-dps-druid/", ("DRUID", "Feral Tank"): "feral-tank-druid/", ("DRUID", "Restoration"): "restoration-druid/",
}

def lua(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


# ---- 2nd / 3rd place: Icy Veins raid lists (iv/<page>.txt, checked 2026-12-22;
# Protection Warrior, Discipline Priest, Holy Paladin, Elemental and Restoration Shaman 2026-12-30) ----
raid_by_id = {}
for fname, raid in (("loot_hyjal.txt", "Hyjal Summit"), ("loot_barrow.txt", "Barrow Deeps")):
    for line in open(os.path.join(HERE, fname)):
        boss, name, iid = line.rstrip("\n").split("|")
        raid_by_id.setdefault(int(iid), (raid, boss, name))
ONYXIA_IDS = {17068, 278551, 278549, 279047, 278553, 278550, 228166}
known_src = {int(k): v[0] for k, v in json.load(open(os.path.join(ROOT, "tools", "data", "icyveins", "sources.json"))).items()}
known_slot = {int(k): v[1] for k, v in json.load(open(os.path.join(ROOT, "tools", "data", "icyveins", "sources.json"))).items()}
p1 = open(os.path.join(ROOT, "Data", "Phase1.lua")).read()
for m in re.finditer(r'\{\s*"([A-Za-z ]+)",\s*(\d+),\s*"([^"]+)"', p1):
    known_src.setdefault(int(m.group(2)), m.group(3)); known_slot.setdefault(int(m.group(2)), m.group(1))
for name, src in PRE.items():
    if name in ids: known_src.setdefault(ids[name], src)
# sources Icy Veins gives on its pages, for items the addon hadn't listed before
BOE = "World drop (binds when equipped, Auction House)"
for iid, src in {18404: "Quest: For All To See / Celebrating Good Times (Head of Onyxia)",
                 647: BOE, 871: BOE, 2099: BOE, 2100: BOE, 1728: BOE,
                 12784: "Crafted: Blacksmithing"}.items():
    known_src.setdefault(iid, src)
TIER_WORDS = SET_WORDS + ("Conviction", "Grovekeeper")
TWO_HAND_IDS = {228166, 278229, 278664, 278671, 278477, 278228, 280206, 278217, 278478, 278427, 278202, 266153,
                278669, 278614, 278661, 278678, 278991, 250619, 279910, 12784, 647, 272604, 272851,
                18534, 13937, 944, 20220, 19102, 272858, 272682}
IV_PAGE = {}   # spec page -> page whose list it borrows

def alt_source(iid, name, slot, ivsrc):
    if 280400 <= iid <= 281100 and any(w in name for w in TIER_WORDS):
        boss = TOKEN_BOSS.get(slot)
        return boss and "%s: %s (tier token)" % (TOKEN_RAID[boss], boss)
    if 273900 <= iid <= 273999:
        return "Crafted tier piece (pattern from Guardians of Hyjal)"
    if iid in raid_by_id:
        raid, boss, _ = raid_by_id[iid]
        return raid + (": trash" if boss == "Trash" else ("" if boss == "Unknown" else ": " + boss))
    if iid in ONYXIA_IDS:
        return "Onyxia's Lair: Onyxia"
    if iid in known_src:
        return known_src[iid]
    return ivsrc or None

def alt_slot(iid, slot, mainSlots):
    if slot in ("Weapon", "Main Hand"):
        if iid in TWO_HAND_IDS or known_slot.get(iid) == "Two Hand":
            return "Two Hand"
        return "Main Hand"
    if slot == "Ranged" and ("Libram" in mainSlots or False):
        return "Relic"
    return slot

def build_alts(key, first_rows):
    page = IV_PAGE.get(URL[key][:-1], URL[key][:-1])
    path = os.path.join(HERE, "iv", page + ".txt")
    if not os.path.exists(path):
        return [], "no Icy Veins raid list"
    firsts = {}
    for s, iid, _, _ in first_rows:
        firsts.setdefault(s, set()).add(iid)
    mainSlots = set(firsts)
    out, seen, dropped = [], set(), []
    for line in open(path):
        parts = line.rstrip("\n").split("|")
        if len(parts) < 4: continue
        kind, slot, iid, name = parts[0], parts[1], int(parts[2]), parts[3]
        ivsrc = parts[4] if len(parts) > 4 else ""
        slot = alt_slot(iid, slot, mainSlots)
        if slot not in mainSlots:      # a slot this list doesn't use (two-hander list, no off hand)
            continue
        if iid in firsts[slot] or (slot, iid) in seen:
            continue
        src = alt_source(iid, name, slot, ivsrc)
        if not src:
            dropped.append(name); continue
        seen.add((slot, iid))
        out.append((slot, iid, src, name))
    return out, dropped

problems = []
specs = {}
for line in open(os.path.join(HERE, "picks.tsv")):
    cls, spec, slot, name, src = line.rstrip("\n").split("|")
    specs.setdefault((cls, spec), []).append((slot, name, src))

out = []
for key in URL:
    rows = []
    for slot, name, src in specs[key]:
        s = SLOT.get(slot)
        if slot == "weapon":
            s = "Two Hand" if name in TWO_HAND else "Main Hand"
        if name == "Taldramir, the Whispering Wood":
            s = "Two Hand"
        iid = ids.get(name)
        if name == "Royal Seal of Eldre'Thalas":
            iid, source = ROYAL_SEAL[key[0]]
        elif any(w in name for w in SET_WORDS) and iid and iid >= 280000:
            boss = TOKEN_BOSS[s]
            source = "%s: %s (tier token)" % (TOKEN_RAID[boss], boss)
        elif name in raid_of:
            raid, boss = raid_of[name]
            if boss == "Trash":
                source = raid + ": trash"
            elif boss == "Unknown":
                source = raid
            else:
                source = "%s: %s" % (raid, boss)
        elif name in ONYXIA:
            source = "Onyxia's Lair: Onyxia"
        elif name == "Taldramir, the Whispering Wood":
            source = "Hyjal Summit: Nythus the Dreambound (legendary)"
        elif name in PRE:
            source = PRE[name]
        else:
            source = src
            problems.append("no source wording: %s / %s" % (name, src))
        if not iid:
            problems.append("no ID: " + name)
            continue
        rows.append((s, iid, source, name))
    # a two-hander leaves no off hand
    if any(r[0] == "Two Hand" for r in rows):
        dropped = [r for r in rows if r[0] == "Off Hand"]
        if dropped:
            problems.append("%s %s: off hand dropped next to a two-hander (%s)" % (key[0], key[1], dropped[0][3]))
        rows = [r for r in rows if r[0] != "Off Hand"]
    out.append('    { class = "%s", spec = "%s", url = SRC .. "%s", items = {' % (key[0], key[1], URL[key]))
    for s, iid, source, name in rows:
        out.append('        { %-11s %6d, %s },   -- %s' % (lua(s) + ",", iid, lua(source), name))
    alts, dropped = build_alts(key, rows)
    if isinstance(dropped, str):
        problems.append("%s %s: %s" % (key[0], key[1], dropped))
    elif dropped:
        problems.append("%s %s: no source known, left out: %s" % (key[0], key[1], ", ".join(dropped)))
    if alts:
        out.append("    }, alts = {   -- Icy Veins raid list, then its other options")
        for s, iid, source, name in alts:
            out.append('        { %-11s %6d, %s },   -- %s' % (lua(s) + ",", iid, lua(source), name))
    out.append("    } },")

path = os.path.join(ROOT, "Data", "Phase2.lua")
text = open(path).read()
block = "-- GUIDES (generated by tools/data/phase1raid/gen_phase1.py)\n" + "\n".join(out) + "\n-- /GUIDES\n"
new, n = re.subn(r"-- GUIDES \(generated.*?-- /GUIDES\n", lambda m: block, text, flags=re.S)
if n == 0:
    new, n = re.subn(r"(local guides = \{\n).*?(\n\})", lambda m: m.group(1) + block + m.group(2)[1:], text, count=1, flags=re.S)
if n == 0:
    sys.exit("couldn't find the guides table")
open(path, "w").write(new)
print("specs:", len(out) and len(URL))
print("\n".join(problems) or "no problems")
