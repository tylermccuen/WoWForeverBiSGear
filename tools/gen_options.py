import json, re
import os
W = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'data', 'icyveins') + '/'
ivc = json.load(open(W+'ivc.json'))
ivt = json.load(open(W+'ivt.json'))
known = json.load(open(W+'sources.json'))
src = {int(k): v[0] for k, v in known.items()}
kslot = {int(k): v[1] for k, v in known.items()}
for line in open(W+'newsrc.tsv'):
    i, s = line.rstrip('\n').split('\t'); src.setdefault(int(i), s)

SPECS = [  # our key, icy page, set variant
 ("WARRIOR:Arms","arms-warrior-melee-dps",""),("WARRIOR:Fury","fury-warrior-melee-dps",""),
 ("WARRIOR:Protection","protection-warrior-tank","Balanced Gear"),
 ("PALADIN:Holy","holy-paladin-healer",""),("PALADIN:Protection","protection-paladin-tank",""),
 ("PALADIN:Retribution","retribution-paladin-melee-dps","Unsealed Wrath Gear"),
 ("HUNTER:Beast Mastery","beast-mastery-hunter-ranged-dps",""),("HUNTER:Marksmanship","marksmanship-hunter-ranged-dps",""),
 ("HUNTER:Survival","survival-hunter-melee-dps","Weaving Gear"),
 ("ROGUE:Assassination","assassination-rogue-melee-dps",""),("ROGUE:Combat","combat-rogue-melee-dps",""),
 ("ROGUE:Subtlety","subtlety-rogue-melee-dps",""),
 ("PRIEST:Discipline","holy-priest-healer",""),("PRIEST:Holy","holy-priest-healer",""),("PRIEST:Shadow","shadow-priest-ranged-dps",""),
 ("SHAMAN:Elemental","elemental-shaman-ranged-dps",""),("SHAMAN:Enhancement","enhancement-shaman-melee-dps",""),
 ("SHAMAN:Restoration","restoration-shaman-healer",""),
 ("MAGE:Arcane","arcane-mage-ranged-dps",""),("MAGE:Fire","fire-mage-ranged-dps",""),("MAGE:Frost","frost-mage-ranged-dps",""),
 ("WARLOCK:Affliction","affliction-warlock-ranged-dps",""),("WARLOCK:Demonology","demonology-warlock-ranged-dps",""),
 ("WARLOCK:Destruction","destruction-warlock-ranged-dps",""),
 ("DRUID:Balance","balance-druid-ranged-dps",""),("DRUID:Feral","feral-druid-melee-dps-and-tank","Feral Cat DPS Gear"),
 ("DRUID:Feral Tank","feral-druid-melee-dps-and-tank","Bear Tank Defensive Gear"),("DRUID:Restoration","restoration-druid-healer",""),
]
SETSLOT = {"Helm":"Head","Hands":"Hands","Neck":"Neck","Waist":"Waist","Shoulders":"Shoulder","Legs":"Legs","Cloak":"Back",
           "Feet":"Feet","Chest":"Chest","Ring":"Finger","Trinket":"Trinket","Bracers":"Wrist"}
def optslot(h, ident, page=""):
    if '@MH' in ident: return "Main Hand"
    if '@OH' in ident: return "Off Hand"
    first = int(ident.split('@')[0].split('/')[0])
    H = h.lower()
    # a weapon we already know the slot of keeps it (guides file two-handers
    # under "Main Hand" for Enhancement, for example)
    if kslot.get(first) in ("Two Hand", "Main Hand", "Off Hand") and any(w in H for w in ("hand", "weapon", "stave")) \
            and "shield" not in H and "off hand" not in H:
        return kslot[first]
    table = [("shoulder","Shoulder"),("head","Head"),("back","Back"),("chest","Chest"),("wrist","Wrist"),("hands","Hands"),
             ("waist","Waist"),("legs","Legs"),("feet","Feet"),("neck","Neck"),("ring","Finger"),("trinket","Trinket"),
             ("idol","Relic"),("relic","Relic"),("libram","Relic"),("totem","Relic"),("wand","Wand"),("shield","Off Hand"),
             ("off hand","Off Hand"),("two","Two Hand"),("stave","Two Hand"),("ranged","Ranged"),("main hand","Main Hand")]
    for k, v in table:
        if k in H: return v
    # "Weapons" / "Melee Weapon" / "Unsealed Wrath Weapons": use the slot we know, else Two Hand
    return kslot.get(first) if kslot.get(first) in ("Two Hand","Main Hand","Off Hand") else "Two Hand"

# Alliance item -> Horde item, for pairs the guides list as two separate
# options (or in Horde-first order). Checked against Wowhead item names.
PAIRS = {270275: 19120, 19104: 19103, 12543: 12545, 19086: 19085, 19094: 19090,
         271956: 272106, 274198: 273336, 22750: 22741, 20439: 20429,
         21119: 21120, 270276: 270225}
HORDE = {h: a for a, h in PAIRS.items()}
# "a/b" rows that aren't faction pairs: keep the first item only
# (18473/18471 list the class book with the seal; 18709 the Arena Spoils box;
#  9449 has a second copy of the same weapon)
FIRST_ONLY = {18473, 18471, 18709, 9449}
# "a/b" rows that are two different choices for the slot: one row each
SPLIT = {272393}

def normalize(ident):
    """-> list of (allianceID, hordeID or None)"""
    ids = [int(x) for x in ident.split('@')[0].split('/')]
    if ids[0] in FIRST_ONLY: ids = ids[:1]
    if ids[0] in SPLIT: return [(i, None) for i in ids]
    a = ids[0]; h = ids[1] if len(ids) > 1 else None
    if a in PAIRS: return [(a, PAIRS[a])]
    if a in HORDE: return [(HORDE[a], a)]
    return [(a, h)]

mismatch = set()
missing = set()
def row(slot, pair):
    ids = [i for i in pair if i]
    for i in ids:
        k = kslot.get(i)
        if k and k != slot and not (k in ("Main Hand","Off Hand","Two Hand") and slot in ("Main Hand","Off Hand","Two Hand")):
            mismatch.add((i, k, slot))
    for i in ids:
        if i not in src: missing.add(i)
    a = ids[0]; h = ids[1] if len(ids) > 1 else None
    s = lambda i: json.dumps(src.get(i, "Source not confirmed in Forever yet"), ensure_ascii=False)
    if h: return '{ "%s", %d, %s, %d, %s }' % (slot, a, s(a), h, s(h))
    return '{ "%s", %d, %s }' % (slot, a, s(a))

out = ['local _, ns = ...', '',
 '--[[',
 '    2nd and 3rd place picks for the Pre-raid lists, and the Realistic set.',
 '    Source: Icy Veins WoW Forever gear guides (icy-veins.com/wow-forever),',
 '    collected 3 December 2026: the "Complete Pre-Raid Best in Slot" set, the',
 '    "Affordable Pre-Raid Best in Slot" set and "Other Options by Slot", in the',
 '    order the guides list them. Generated by tools/gen_options.py; edit the',
 '    JSON in tools/data/icyveins/ and run it again rather than editing here.',
 '',
 '    alts:      Complete set items that differ from our 1st place, then the',
 '               Affordable set, then each slot\'s other options.',
 '    realistic: the Affordable set (the "Realistic" list: quicker to collect).',
 '    Row format: { slot, itemID, source [, hordeItemID, hordeSource] }',
 ']]', '', 'ns.Phase1Options = {']
for key, page, var in SPECS:
    sets = ivc[page]['s']
    def pick(n):
        for s in sets:
            if s['n'] == n and (s['v'] == var or not var or s['v'] == ''):
                if var and s['v'] != var: continue
                return s
        for s in sets:
            if s['n'] == n: return s
    C, A = pick('C'), pick('A')
    opts = ivt.get(page) or ivc[page]['o']
    alts, real, seen = [], [], set()
    def setrows(S):
        r = []
        for e in S['i']:
            sl, ids = e.split(':')
            if not ids: continue
            r.append((SETSLOT[sl], ids))
        return r
    for sl, ids in setrows(C): alts.append((sl, ids))
    for sl, ids in setrows(A): alts.append((sl, ids)); real.append((sl, ids))
    for o in opts:
        for ident in o['r']:
            sl = optslot(o['h'], ident, page)
            # Enhancement's "Main Hand" list is two-handers (pre-raid Enhancement runs a 2H)
            if page.startswith("enhancement") and sl == "Main Hand": sl = "Two Hand"
            alts.append((sl, ident))
    dedup = []
    for sl, ident in alts:
        for pair in normalize(ident):
            k = (sl, pair)
            if k in seen: continue
            seen.add(k); dedup.append((sl, pair))
    realrows = []
    for sl, ident in real:
        realrows.extend((sl, p) for p in normalize(ident))
    out.append('    ["%s"] = {' % key)
    out.append('        page = "https://www.icy-veins.com/wow-forever/%s-pve-gear-best-in-slot",' % page)
    out.append('        alts = {')
    for sl, pair in dedup: out.append('            ' + row(sl, pair) + ',')
    out.append('        },')
    out.append('        realistic = {')
    for sl, pair in realrows: out.append('            ' + row(sl, pair) + ',')
    out.append('        },')
    out.append('    },')
out.append('}')
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'Data', 'Phase1Options.lua'), 'w').write('\n'.join(out) + '\n')
print("missing sources:", sorted(missing))
print("slot differs from our data:", sorted(mismatch))
