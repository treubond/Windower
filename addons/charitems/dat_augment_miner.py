#!/usr/bin/env python3
"""
dat_augment_miner - find which FFXI DAT files hold the per-rank stats of Path/Rank gear.

WHY
  For Nyame, Agwu's, Odyssey weapons, JSE necks and similar gear, Windower only tells us
  the item's Path (A-D) and Rank. The stat values for that path/rank are looked up by the
  game client from its own data files. This script finds those files so the table can be
  decoded once and reused (re-run only after a game update or when new items are added).

WHAT IT DOES (discovery stage)
  1. Finds your FFXI install (or use --ffxi-dir) and lists every .DAT under ROM*/.
  2. Reads your charitems exports (--data-dir) to learn, for every Path/Rank item you own,
     its item id, its per-item "augment id" (bytes 8-9 of extdata) and its name.
  3. Scans every DAT for three kinds of evidence:
       TEXT    stat-name strings (taken from Windower's extdata.lua) and your item names,
               in plain form and under 32 simple byte scrambles (rotate/xor) plus UTF-16.
       IDS     your (item id, augment id) pairs sitting next to each other in a table.
       POINTS  the reinforcement-points ladder 50,80,120,170,220,280,340,410,480,560,650,750,960,980.
  4. Ranks the files by evidence, profiles the best ones (header, record size guess,
     hex windows around the hits) and writes a small report you send back.

  Nothing in your game folder is modified. Python 3.8+, standard library only.

USAGE
  python dat_augment_miner.py scan --data-dir data              # auto-detect the game folder
  python dat_augment_miner.py scan --data-dir data --ffxi-dir "C:\\Program Files (x86)\\PlayOnline\\SquareEnix\\FINAL FANTASY XI"
  Output: dat_scan_report.txt and dat_scan_report.json (attach both).

  Follow-ups (only when asked):
  python dat_augment_miner.py find "Occ. atk. twice"            # which DATs contain this text
  python dat_augment_miner.py find --hex "BB 01 00 00"          # ...or these bytes
  python dat_augment_miner.py dump ROM/12/34.DAT --offset 0x400 --length 512 --stride 16
"""

from __future__ import annotations

import argparse
import json
import os
import re
import struct
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

# Stat-name strings from Windower's extdata.lua (augment_values / sp_390_augments).
STATS_JSON = r'''["/Mag. Dmg.", "/Mag. Eva.", "Accuracy", "Add.eff.:Blindness", "Add.eff.:Dark Dmg.", "Add.eff.:Disease", "Add.eff.:Earth Dmg.", "Add.eff.:Fire Dmg.", "Add.eff.:Flash", "Add.eff.:Ice Dmg.", "Add.eff.:Impairs evasion", "Add.eff.:Light Dmg.", "Add.eff.:Lightning Dmg.", "Add.eff.:Lowers acc.", "Add.eff.:Lowers mag.acc.", "Add.eff.:Lowers mag.atk.", "Add.eff.:Lowers mag.def.", "Add.eff.:Lowers mag.eva.", "Add.eff.:Paralysis", "Add.eff.:Poison", "Add.eff.:Silence", "Add.eff.:Sleep", "Add.eff.:Slow", "Add.eff.:Stun", "Add.eff.:Water Dmg.", "Add.eff.:Weakens atk.", "Add.eff.:Weakens def.", "Add.eff.:Wind Dmg.", "Afflatus Misery", "Afflatus Solace", "Aggressive Aim", "All Songs", "All songs", "Archery skill", "Arching Arrow:DMG:", "Assimilation", "Astral Flow", "Astral Flow: Ability delay", "Attack", "Aura Steal", "Automaton:", "Avatar perpetuation cost", "Avatar:", "Axe skill", "Azure Lore", "Azure Lore: Ability delay", "Backhand Blow:DMG:", "Barrage", "Beast Affinity", "Beast Healer", "Benediction", "Benediction: Ability delay", "Black Halo:DMG:", "Blade Bash", "Blade: Chi:DMG:", "Blade: Ku:DMG:", "Blade: Ten:DMG:", "Blade: To:DMG:", "Blast Arrow:DMG:", "Blood Boon", "Blood Pact Dmg.", "Blood Pact ab. del. II", "Blood Weapon", "Blood Weapon: Ability delay", "Blue Magic skill", "Brainshaker:DMG:", "Breath dmg. taken", "Burning Blade:DMG:", "Calamity:DMG:", "Cap. Point", "Chainspell", "Chainspell: Ability delay", "Chance of successful block", "Circle Blade:DMG:", "Closed Position", "Club skill", "Conserve MP", "Conserve TP", "Convergence", "Counter", "Crit. hit damage", "Crit. hit rate", "Crit.hit rate", "Curative Recantation", "Cyclone:DMG:", "Dagger skill", "Damage Taken", "Damage taken", "Dark Affin.:", "Dark Affinity", "Dark Affinity +1", "Dark Affinity: Avatar perp. cost", "Dark Affinity: Casting time", "Dark Affinity: Magic Accuracy", "Dark Affinity: Magic Accuracy +1", "Dark Affinity: Magic Damage", "Dark Affinity: Recast time", "Dark magic skill", "Dark resistance", "Dbl. Atk.", "Dbl.Atk.", "Decimation:DMG:", "Deep Breathing", "Delay:", "Desperate Blows", "Detonator:DMG:", "Diabolic Eye", "Divine magic skill", "Dragon Kick:DMG:", "Dual Wield", "Dulling Arrow:DMG:", "Eagle Eye Shot", "Eagle Eye Shot: Ability delay", "Earth Affin.:", "Earth Affinity", "Earth Affinity +1", "Earth Affinity: Avatar perp. cost", "Earth Affinity: Casting time", "Earth Affinity: Magic Accuracy", "Earth Affinity: Magic Accuracy +1", "Earth Affinity: Magic Damage", "Earth Affinity: Recast time", "Earth resistance", "Elem. magic skill", "Elemental Sforzo", "Elemental Siphon", "Embolden", "Empyreal Arrow:DMG:", "Enchainment", "Enemy crit. hit rate", "Enfb.mag. skill", "Enfeebling Magic duration", "Enh. Mag. eff. dur.", "Enh. Ninj. Mag. Acc/Cast Time Red.", "Enha.mag. skill", "Enhances", "Enhancing Magic duration", "Enlightenment", "Enmity", "Enspell Damage", "Evasion", "Evisceration:DMG:", "Familiar: Ability delay", "Fast Cast", "Feral Howl", "Fine-Tuning", "Fire Affin.:", "Fire Affinity", "Fire Affinity +1", "Fire Affinity: Avatar perp. cost", "Fire Affinity: Casting time", "Fire Affinity: Magic Accuracy", "Fire Affinity: Magic Accuracy +1", "Fire Affinity: Magic Damage", "Fire Affinity: Recast time", "Fire resistance", "Flashy Shot", "Focalization", "Formless Strikes", "Freezebite:DMG:", "Full Swing:DMG:", "Gale Axe:DMG:", "Geomancy Skill", "Gilfinder", "Great Axe skill", "Great Katana skill", "Great Sword skill", "Ground Strike:DMG:", "HP recovered while healing", "Hand-to-Hand skill", "Handbell Skill", "Healing magic skill", "Helix eff. dur.", "Hot Shot:DMG:", "Howling Fist:DMG:", "Hundred Fists", "Hundred Fists: Ability delay", "Ice Affin.:", "Ice Affinity", "Ice Affinity +1", "Ice Affinity: Avatar perp. cost", "Ice Affinity: Casting time", "Ice Affinity: Magic Accuracy", "Ice Affinity: Magic Accuracy +1", "Ice Affinity: Magic Damage", "Ice Affinity: Recast time", "Ice resistance", "Immunobreak Chance", "Impulse Drive:DMG:", "Increases Ancient Magic damage and magic burst damage", "Increases Aspir absorption amount", "Increases Elemental Magic accuracy", "Increases Elemental Magic debuff time and potency", "Increases Sp.", "Indi. eff. dur.", "Invigorate", "Invincible", "Invincible: Ability delay", "Iron Tempest:DMG:", "Judgment:DMG:", "Katana skill", "Keen Edge:DMG:", "Kick Attacks", "Killer Instinct", "Latent effect:", "Leg Sweep:DMG:", "Light Affin.:", "Light Affinity", "Light Affinity +1", "Light Affinity: Avatar perp. cost", "Light Affinity: Casting time", "Light Affinity: Magic Accuracy", "Light Affinity: Magic Accuracy +1", "Light Affinity: Magic Damage", "Light Affinity: Recast time", "Light resistance", "Lightning Affin.:", "Lightning Affinity", "Lightning Affinity +1", "Lightning Affinity: Avatar perp. cost", "Lightning Affinity: Casting time", "Lightning Affinity: Magic Accuracy", "Lightning Affinity: Magic Accuracy +1", "Lightning Affinity: Magic Damage", "Lightning Affinity: Recast time", "Lightning resistance", "Loaded Deck", "MP recovered while healing", "Mag. Acc", "Mag. Acc.", "Mag. Evasion", "Mag. crit. hit dmg.", "Mag.Atk.Bns.", "Mag.Def.Bns.", "Magic Accuracy", "Magic Damage", "Magic burst dmg.", "Magic crit. hit rate", "Magic damage", "Magic dmg. taken", "Magic skill", "Manafont: Ability delay", "Marksmanship skill", "Martial Arts", "Meditate eff. dur.", "Meikyo Shisui", "Meikyo Shisui: Ability delay", "Melee skill", "Mending Halation", "Might Strikes: Ability delay", "Mighty Strikes", "Mijin Gakure", "Mijin Gakure: Ability delay", "Movement speed +8%", "Muted Soul", "Nightingale", "Nightmare Scythe:DMG:", "Ninja Tool Expertise", "Ninja tool expertise", "Ninjutsu skill", "No Foot Rise", "Occ. atk. 2-3 times", "Occ. atk. 2-4 times", "Occ. atk. twice", "Occ. deals dbl. dmg.", "Occ. grants dmg. bonus based on TP", "Occ. inc. resist. to stat. ailments", "Occ. maximizes magic accuracy", "Occ. quickens spellcasting", "Occult Acumen", "Optimization", "Overdrive: Ability delay", "Parrying rate", "Perfect Dodge", "Perfect Dodge: Ability delay", "Pet: AGI", "Pet: Acc.", "Pet: Accuracy", "Pet: Atk.", "Pet: Attack", "Pet: Breath", "Pet: CHR", "Pet: Crit.hit rate", "Pet: DEF", "Pet: DEX", "Pet: Damage taken", "Pet: Enemy crit. hit rate", "Pet: Enmity", "Pet: Evasion", "Pet: HP", "Pet: Haste", "Pet: INT", "Pet: M.Acc.", "Pet: M.Dmg.", "Pet: MND", "Pet: MP", "Pet: Mag. Acc.", "Pet: Mag. Evasion", "Pet: Magic Damage", "Pet: Magic dmg. taken", "Pet: Phys. dmg. taken", "Pet: R.Acc.", "Pet: R.Atk.", "Pet: Rng. Acc.", "Pet: Rng.Acc.", "Pet: Rng.Atk.", "Pet: STR", "Pet: TP Bonus", "Pet: VIT", "Phalanx", "Phys. dmg. taken", "Polearm skill", "Primeval Zeal", "Quadruple Attack", "Radial Arcana", "Ranged skill", "Rapid Shot", "Recycle", "Reduces Sp.", "Refresh", "Resist Bind", "Resist Blind", "Resist Charm", "Resist Curse", "Resist Gravity", "Resist Paralyze", "Resist Petrify", "Resist Poison", "Resist Silence", "Resist Sleep", "Resist Slow", "Resist Stun", "Resist Virus", "Retribution:DMG:", "Rev. Flourish", "Rng.Acc.", "Rng.Atk.", "Rock Crusher:DMG:", "Role Reversal", "Saber Dance", "Savage Blade:DMG:", "Save TP", "Scythe skill", "Shadowstitch:DMG:", "Shell Crusher:DMG:", "Shield Mastery", "Shield skill", "Shining Blade:DMG:", "Shockwave:DMG:", "Sickle Moon:DMG:", "Singing skill", "Skewer:DMG:", "Sklchn.dmg.", "Skullbreaker:DMG:", "Sleight of Sword", "Snapshot", "Sniper Shot:DMG:", "Song recast delay", "Song spellcasting time", "Soul Voice", "Soul Voice: Ability delay", "Spell interruption rate down", "Spinning Attack:DMG:", "Spinning Axe:DMG:", "Spinning Scythe:DMG:", "Spiral Hell:DMG:", "Spirit Surge", "Spirit Surge: Ability delay", "Split Shot:DMG:", "Staff skill", "Stealth Shot", "Steel Cyclone:DMG:", "Store TP", "Stormsurge", "String instrument skill", "Sturmwind:DMG:", "Subtle Blow", "Summoning magic skill", "Sword enhancement spell damage", "Sword skill", "TP Bonus", "TP cost", "Tabula Rasa", "Tabula Rasa: Ability delay", "Tachi: Goten:DMG:", "Tachi: Jinpu:DMG:", "Tachi: Kasha:DMG:", "Tachi: Koki:DMG:", "Throwing skill", "Trance: Ability delay", "Tranquility", "Treasure Hunter", "Triple Atk.", "Troubadour", "Ventriloquy", "Viper Bite:DMG:", "Vorpal Scythe:DMG:", "Vorpal Thrust:DMG:", "Vs. Demons:", "Vs. Demons: Accuracy", "Vs. Demons: Attack", "Vs. Demons: DEF", "Vs. Demons: Evasion", "Vs. Demons: Mag. Acc.", "Vs. Demons: Mag. Evasion", "Vs. Demons: Rng.Acc.", "Vs. Demons: Rng.Atk.", "Vs. Empty: Accuracy", "Vs. Empty: Attack", "Vs. Empty: DEF", "Vs. Empty: Evasion", "Vs. Empty: Mag. Acc.", "Vs. Empty: Mag. Evasion", "Vs. Empty: Rng.Acc.", "Vs. Empty: Rng.Atk.", "Vs. Luminians:", "Vs. Luminians: Accuracy", "Vs. Luminians: Attack", "Vs. Luminians: DEF", "Vs. Luminians: Evasion", "Vs. Luminians: Mag. Acc.", "Vs. Luminians: Mag. Evasion", "Vs. Luminians: Rng.Acc.", "Vs. Luminians: Rng.Atk.", "Vs. amorphs:", "Vs. amorphs: Accuracy", "Vs. amorphs: Attack", "Vs. amorphs: DEF", "Vs. amorphs: Evasion", "Vs. amorphs: Mag. Acc.", "Vs. amorphs: Mag. Evasion", "Vs. amorphs: Rng.Acc.", "Vs. amorphs: Rng.Atk.", "Vs. aquans:", "Vs. aquans: Accuracy", "Vs. aquans: Attack", "Vs. aquans: DEF", "Vs. aquans: Evasion", "Vs. aquans: Mag. Acc.", "Vs. aquans: Mag. Evasion", "Vs. aquans: Rng.Acc.", "Vs. aquans: Rng.Atk.", "Vs. arcana:", "Vs. arcana: Accuracy", "Vs. arcana: Attack", "Vs. arcana: DEF", "Vs. arcana: Evasion", "Vs. arcana: Mag. Acc.", "Vs. arcana: Mag. Evasion", "Vs. arcana: Rng.Acc.", "Vs. arcana: Rng.Atk.", "Vs. beasts:", "Vs. beasts: Accuracy", "Vs. beasts: Attack", "Vs. beasts: DEF", "Vs. beasts: Evasion", "Vs. beasts: Mag. Acc.", "Vs. beasts: Mag. Evasion", "Vs. beasts: Rng.Acc.", "Vs. beasts: Rng.Atk.", "Vs. birds: Accuracy", "Vs. birds: Attack", "Vs. birds: DEF", "Vs. birds: Evasion", "Vs. birds: Mag. Acc.", "Vs. birds: Mag. Evasion", "Vs. birds: Rng.Acc.", "Vs. birds: Rng.Atk.", "Vs. dragons:", "Vs. dragons: Accuracy", "Vs. dragons: Attack", "Vs. dragons: DEF", "Vs. dragons: Evasion", "Vs. dragons: Mag. Acc.", "Vs. dragons: Mag. Evasion", "Vs. dragons: Rng.Acc.", "Vs. dragons: Rng.Atk.", "Vs. elementals:", "Vs. elementals: Accuracy", "Vs. elementals: Attack", "Vs. elementals: DEF", "Vs. elementals: Evasion", "Vs. elementals: Mag. Acc.", "Vs. elementals: Mag. Evasion", "Vs. elementals: Rng.Acc.", "Vs. elementals: Rng.Atk.", "Vs. lizards:", "Vs. lizards: Accuracy", "Vs. lizards: Attack", "Vs. lizards: DEF", "Vs. lizards: Evasion", "Vs. lizards: Mag. Acc.", "Vs. lizards: Mag. Evasion", "Vs. lizards: Rng.Acc.", "Vs. lizards: Rng.Atk.", "Vs. plantoids:", "Vs. plantoids: Accuracy", "Vs. plantoids: Attack", "Vs. plantoids: DEF", "Vs. plantoids: Evasion", "Vs. plantoids: Mag. Acc.", "Vs. plantoids: Mag. Evasion", "Vs. plantoids: Rng.Acc.", "Vs. plantoids: Rng.Atk.", "Vs. undead:", "Vs. undead: Accuracy", "Vs. undead: Attack", "Vs. undead: DEF", "Vs. undead: Evasion", "Vs. undead: Mag. Acc.", "Vs. undead: Mag. Evasion", "Vs. undead: Rng.Acc.", "Vs. undead: Rng.Atk.", "Vs. vermin:", "Vs. vermin: Accuracy", "Vs. vermin: Attack", "Vs. vermin: DEF", "Vs. vermin: Evasion", "Vs. vermin: Mag. Acc.", "Vs. vermin: Mag. Evasion", "Vs. vermin: Rng.Acc.", "Vs. vermin: Rng.Atk.", "Water Affin.:", "Water Affinity", "Water Affinity +1", "Water Affinity: Avatar perp. cost", "Water Affinity: Casting time", "Water Affinity: Magic Accuracy", "Water Affinity: Magic Accuracy +1", "Water Affinity: Magic Damage", "Water Affinity: Recast time", "Water resistance", "Weapon Skill Acc.", "Weapon Skill:DMG:", "Weapon skill damage", "Wild Card: Ability delay", "Wind Affin.:", "Wind Affinity", "Wind Affinity +1", "Wind Affinity: Avatar perp. cost", "Wind Affinity: Casting time", "Wind Affinity: Magic Accuracy", "Wind Affinity: Magic Accuracy +1", "Wind Affinity: Magic Damage", "Wind Affinity: Recast time", "Wind instrument skill", "Wind resistance", "Winning Streak", "Zanshin", "ability delay", "effect received", "magic burst dmg.", "magic crit. dmg.", "potency", "spellcasting time"]'''

# Potency arrays (index = rank-ish step 0..15) from extdata.lua for the Dynamis-D / JSE families.
POTENCY = json.loads(r'''{"attack": [4, 5, 6, 7, 8, 9, 10, 12, 12, 12, 12, 12, 12, 12, 12, 12], "defense": [2, 4, 6, 8, 10, 12, 15, 18, 18, 18, 18, 18, 18, 18, 18, 18], "accuracy": [2, 3, 4, 5, 7, 9, 12, 15, 15, 15, 15, 15, 15, 15, 15, 15], "evasion": [3, 4, 5, 6, 8, 10, 13, 16, 16, 16, 16, 16, 16, 16, 16, 16], "magic_bonus": [1, 1, 1, 2, 2, 3, 4, 6, 6, 6, 6, 6, 6, 6, 6, 6], "magic_accuracy": [2, 2, 3, 4, 5, 6, 7, 9, 9, 9, 9, 9, 9, 9, 9, 9], "sp_recast": [-1, -1, -1, -2, -2, -3, -3, -4, -4, -4, -4, -4, -4, -4, -4, -4]}''')

POINTS_LADDER = [50, 80, 120, 170, 220, 280, 340, 410, 480, 560, 650, 750, 960, 980]
DEFAULT_REPORT = "dat_scan_report"

# --------------------------------------------------------------------------
# Byte scrambles
# --------------------------------------------------------------------------


def _rol(b: int, k: int) -> int:
    return ((b << k) | (b >> (8 - k))) & 0xFF if k else b


def make_transforms() -> dict:
    """name -> (forward table, inverse table). forward(b) = rol(b, k) ^ x.

    A file that stores text as forward(text) is searched by forward-encoding the search
    string, so the (large) file never has to be decoded just to be searched.
    """
    out = {}
    for k in range(8):
        for x in (0x00, 0x53, 0xFF, 0x80):
            fwd = bytes(_rol(b, k) ^ x for b in range(256))
            inv = bytearray(256)
            for b in range(256):
                inv[fwd[b]] = b
            name = "plain" if (k == 0 and x == 0) else f"rol{k}^{x:02X}"
            out[name] = (fwd, bytes(inv))
    return out


TRANSFORMS = make_transforms()
UTF16 = "utf16le"
ALL_TRANSFORM_NAMES = list(TRANSFORMS) + [UTF16]


def encode_for(text_or_bytes, tname: str) -> bytes:
    """The bytes a file would contain if it stored this text under scramble `tname`."""
    if tname == UTF16:
        return text_or_bytes.encode("utf-16le") if isinstance(text_or_bytes, str) else b""
    raw = text_or_bytes.encode("latin-1", "replace") if isinstance(text_or_bytes, str) else text_or_bytes
    return raw.translate(TRANSFORMS[tname][0])


def decode_with(data: bytes, tname: str) -> bytes:
    if tname == UTF16 or tname not in TRANSFORMS:
        return data
    return data.translate(TRANSFORMS[tname][1])


# --------------------------------------------------------------------------
# Anchors and ground truth
# --------------------------------------------------------------------------

_STAT_RE = re.compile(r'''stat\s*=\s*(?:"([^"]*)"|'([^']*)')''')


def clean_anchor(s: str):
    best = max(re.split(r'["\\]', s), key=len).strip()
    return best if len(best) >= 6 and sum(c.isalpha() for c in best) >= 4 else None


def anchors_from_lua(text: str) -> list:
    found = set()
    for m in _STAT_RE.finditer(text):
        s = m.group(1) if m.group(1) is not None else m.group(2)
        a = clean_anchor(s)
        if a:
            found.add(a)
    return sorted(found)


def load_ground_truth(data_dir) -> list:
    """Path/Rank items from the charitems exports: [{id,name,path,rank,aug_id,hex}], unique."""
    seen, out = set(), []
    if not data_dir or not Path(data_dir).is_dir():
        return out
    for p in sorted(Path(data_dir).rglob("*.json")):
        try:
            j = json.loads(p.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        items = j.get("items") if isinstance(j, dict) else None
        if not isinstance(items, list):
            continue
        for it in items:
            if not isinstance(it, dict):
                continue
            hx, path, rank = it.get("extdata_hex"), it.get("path"), it.get("rank")
            if not hx or not path or rank is None:
                continue
            try:
                b = bytes.fromhex(hx)
            except ValueError:
                continue
            if len(b) < 10:
                continue
            aug = b[8] | (b[9] << 8)
            key = (it.get("id"), path, rank)
            if key in seen:
                continue
            seen.add(key)
            out.append({"id": it.get("id"), "name": it.get("name", "?"), "name_long": it.get("name_long", ""),
                        "path": path, "rank": rank, "aug_id": aug, "hex": hx})
    return out


def pair_patterns(gt: list, wide: bool = False) -> list:
    """(label, pattern bytes, key) for each distinct (item id, augment id), 16-bit layouts by default
    (`wide` adds 32-bit item/augment fields, which is 4x slower)."""
    pats, seen = [], set()
    for g in gt:
        i, a = g["id"], g["aug_id"]
        if i is None or (i, a) in seen:
            continue
        seen.add((i, a))
        for fmt_i, fmt_a, tag in ((("H", "H", "HH"), ("I", "H", "IH"), ("H", "I", "HI"), ("I", "I", "II"))
                                  if wide else (("H", "H", "HH"),)):
            if i >= 1 << (16 if fmt_i == "H" else 32) or a >= 1 << (16 if fmt_a == "H" else 32):
                continue
            pats.append((f"{i}/{a} item,aug <{tag}", struct.pack("<" + fmt_i + fmt_a, i, a), (i, a)))
            pats.append((f"{i}/{a} aug,item <{tag[::-1]}", struct.pack("<" + fmt_a + fmt_i, a, i), (i, a)))
    return pats


def potency_patterns() -> list:
    """Contiguous potency arrays as u8/u16/u32 (signed when negative): (label, bytes)."""
    out = []
    for fam, vals in POTENCY.items():
        signed = any(v < 0 for v in vals)
        for w, f in (("u8", "b" if signed else "B"), ("u16", "h" if signed else "H"), ("u32", "i" if signed else "I")):
            out.append((f"potency:{fam}:{w}", struct.pack("<%d%s" % (len(vals), f), *vals)))
    return out


_STRIDES = {"u8": (2, 3, 4, 6, 8, 12, 16), "u16": (4, 6, 8, 12, 16)}
_WIDTH = {"u8": ("B", 1), "u16": ("H", 2), "u32": ("I", 4)}


def potency_regexes() -> list:
    """First 8 potency values spaced `stride` bytes apart (the array stored inside bigger records)."""
    out = []
    for fam in ("attack", "defense", "accuracy", "evasion"):
        vals = POTENCY.get(fam)
        if not vals:
            continue
        for w, strides in _STRIDES.items():
            f, wb = _WIDTH[w]
            for st in strides:
                parts = [re.escape(struct.pack("<" + f, v)) + (b".{%d}" % (st - wb)) for v in vals[:7]]
                parts.append(re.escape(struct.pack("<" + f, vals[7])))
                out.append((f"potency_strided:{fam}:{w}:stride{st}", re.compile(b"".join(parts), re.S)))
    return out


def key_windows(gt: list) -> list:
    """Groups of 4-6 known augment ids lying close together (e.g. 413..417), as sorted tuples."""
    ids = sorted({g["aug_id"] for g in gt if g["aug_id"] < 1000})
    wins, seen = [], set()
    for i, a in enumerate(ids):
        w = tuple(x for x in ids[i:] if x < a + 30)[:6]
        if len(w) >= 4 and w not in seen:
            seen.add(w)
            wins.append(w)
    wins.sort(key=lambda w: (-len(w), w))
    return wins[:6]


_KEY_STRIDES = {"u16": (4, 6, 8, 10, 12, 16, 20, 24, 32, 48, 64), "u32": (8, 12, 16, 24, 32, 64)}


def key_regexes(gt: list) -> list:
    """Augment-id keys repeated at a fixed record size: id, id+d1, ... at stride*d bytes apart."""
    out = []
    for win in key_windows(gt):
        for w, strides in _KEY_STRIDES.items():
            f, wb = _WIDTH[w]
            for st in strides:
                parts = [re.escape(struct.pack("<" + f, win[0]))]
                for prev, cur in zip(win, win[1:]):
                    parts.append(b".{%d}" % ((cur - prev) * st - wb) + re.escape(struct.pack("<" + f, cur)))
                out.append((f"keys:{win[0]}-{win[-1]}:{w}:stride{st}", re.compile(b"".join(parts), re.S)))
    return out


def points_patterns() -> list:
    return [("u16", struct.pack("<%dH" % len(POINTS_LADDER), *POINTS_LADDER)),
            ("u32", struct.pack("<%dI" % len(POINTS_LADDER), *POINTS_LADDER))]


# --------------------------------------------------------------------------
# Locating the game
# --------------------------------------------------------------------------

_SUFFIX = ("PlayOnline", "SquareEnix", "FINAL FANTASY XI")


def find_ffxi_dir():
    cands = []
    env = os.environ.get("FFXI_DIR")
    if env:
        cands.append(Path(env))
    try:  # Windows registry
        import winreg  # type: ignore
        for hive, sub in (
            (winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\WOW6432Node\PlayOnline\SquareEnix\FinalFantasyXI"),
            (winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\PlayOnline\SquareEnix\FinalFantasyXI"),
            (winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\WOW6432Node\PlayOnline\InstallFolder"),
            (winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\PlayOnline\InstallFolder"),
        ):
            try:
                with winreg.OpenKey(hive, sub) as key:
                    for i in range(8):
                        try:
                            name, val, _ = winreg.EnumValue(key, i)
                        except OSError:
                            break
                        if isinstance(val, str) and val:
                            cands.append(Path(val))
                            cands.append(Path(val) / "SquareEnix" / "FINAL FANTASY XI")
            except OSError:
                continue
    except ImportError:
        pass
    drives = [f"{c}:\\" for c in "CDEFGH"] if os.name == "nt" else ["/"]
    for d in drives:
        for pf in ("Program Files (x86)", "Program Files", ""):
            base = Path(d) / pf if pf else Path(d)
            cands.append(base.joinpath(*_SUFFIX))
            cands.append(base / "SquareEnix" / "FINAL FANTASY XI")
            cands.append(base / "FINAL FANTASY XI")
    home = Path.home()
    cands += [home / ".wine/drive_c/Program Files (x86)" / "PlayOnline" / "SquareEnix" / "FINAL FANTASY XI"]
    for c in cands:
        try:
            if (c / "ROM").is_dir():
                return c
        except OSError:
            continue
    return None


def list_binaries(root: Path, max_bytes: int) -> list:
    """Game programs/libraries (FFXiMain.dll, ...) in the install folder and one level below."""
    out = []
    for dp, dn, fns in os.walk(root):
        depth = Path(dp).relative_to(root).parts
        if len(depth) > 1:
            dn[:] = []
            continue
        for fn in fns:
            if fn.lower().endswith((".dll", ".exe", ".bin")):
                fp = os.path.join(dp, fn)
                try:
                    sz = os.path.getsize(fp)
                except OSError:
                    continue
                if 4096 <= sz <= max_bytes:
                    out.append((fp, sz))
    return out


def list_dats(root: Path, max_bytes: int, min_bytes: int, include_all: bool, skipped=None) -> list:
    roots = []
    if not include_all:
        roots = [p for p in root.iterdir() if p.is_dir() and p.name.upper().startswith("ROM")]
    if not roots:
        roots = [root]
    files = []
    for r in sorted(roots):
        for dp, _dn, fns in os.walk(r):
            for fn in fns:
                if not fn.lower().endswith(".dat"):
                    continue
                fp = os.path.join(dp, fn)
                try:
                    sz = os.path.getsize(fp)
                except OSError:
                    continue
                if min_bytes <= sz <= max_bytes:
                    files.append((fp, sz))
                elif sz > max_bytes and skipped is not None:
                    skipped.append((sz, fp))
    return files


def rel_path(fp: str, root: str) -> str:
    try:
        return os.path.relpath(fp, root).replace("\\", "/")
    except ValueError:
        return fp.replace("\\", "/")


def fileid_guess(rel: str):
    """ROM/<dir>/<file>.DAT -> dir*128+file (the usual ROM numbering; unverified for ROM2+)."""
    m = re.fullmatch(r"(?i)(ROM\d*)/(\d+)/(\d+)\.dat", rel)
    return int(m.group(2)) * 128 + int(m.group(3)) if m and m.group(1).upper() == "ROM" else None


# --------------------------------------------------------------------------
# Worker (runs in pool processes)
# --------------------------------------------------------------------------

_W: dict = {}


def _init_worker(cfg: dict):
    anchors = cfg["anchors"]
    names = cfg["names"]
    pre_src = cfg["prefilter"]
    _W["full"] = {t: [(a, encode_for(a, t)) for a in anchors] for t in ALL_TRANSFORM_NAMES}
    _W["names"] = {t: [(n, encode_for(n, t)) for n in names] for t in ALL_TRANSFORM_NAMES}
    _W["pre"] = {t: [encode_for(a, t) for a in pre_src] for t in ALL_TRANSFORM_NAMES}
    _W["pairs"] = [(lab, pat, key) for lab, pat, key in cfg["pairs"]]
    _W["points"] = {t: [(lab, encode_for(p, t) if t != UTF16 else p) for lab, p in points_patterns()]
                    for t in TRANSFORMS}
    _W["numbers"] = cfg.get("numbers", False)
    _W["rx_max"] = int(cfg.get("rx_max", 16_000_000))
    _W["n4"] = sum(1 for lab, pat, key in _W["pairs"] if len(pat) == 4)
    if _W["numbers"]:
        _W["pot"] = potency_patterns()
        _W["potrx"] = potency_regexes()
        _W["keyrx"] = key_regexes(cfg["gt"])


def scan_file(item):
    fp, size = item
    try:
        with open(fp, "rb") as fh:
            data = fh.read()
    except OSError:
        return None
    ev = {"path": fp, "size": len(data), "text": {}, "names": {}, "pairs": [], "points": []}
    # TEXT: cheap prefilter per scramble, then count distinct anchors for scrambles that hit.
    for t in ALL_TRANSFORM_NAMES:
        if not any(data.find(p) >= 0 for p in _W["pre"][t]):
            continue
        hits = []
        for a, enc in _W["full"][t]:
            off = data.find(enc)
            if off >= 0:
                hits.append((a, off))
        if hits:
            ev["text"][t] = {"count": len(hits), "hits": hits[:12]}
        nh = [(n, data.find(enc)) for n, enc in _W["names"][t]]
        nh = [(n, o) for n, o in nh if o >= 0]
        if nh:
            ev["names"][t] = nh[:8]
    # POINTS ladder under every scramble.
    for t, pats in _W["points"].items():
        for lab, pat in pats:
            off = data.find(pat)
            if off >= 0:
                ev["points"].append({"transform": t, "width": lab, "offset": off})
    # IDS: (item id, augment id) pairs (unscrambled only).
    seen = {}
    for lab, pat, key in _W["pairs"]:
        off = data.find(pat)
        if off >= 0:
            seen.setdefault(key, []).append((lab, off))
    expected = _W["n4"] * len(data) / 2 ** 32          # chance hits from random bytes
    if len(seen) >= max(2, 2 + int(3 * expected)):
        ev["pairs"] = [{"pair": list(k), "hits": v[:4]} for k, v in seen.items()]
    ev["pair_chance"] = round(expected, 3)
    # NUMBERS: potency arrays (contiguous / inside records) and augment-id keys at a fixed record size.
    ev["numbers"] = []
    if _W["numbers"]:
        for lab, pat in _W["pot"]:
            off = data.find(pat)
            if off >= 0:
                ev["numbers"].append({"probe": lab, "offset": off, "weight": 60})
        if len(data) <= _W["rx_max"]:
            for lab, rx in _W["potrx"]:
                m = rx.search(data)
                if m:
                    ev["numbers"].append({"probe": lab, "offset": m.start(), "weight": 20})
            for lab, rx in _W["keyrx"]:
                m = rx.search(data)
                if m:
                    ev["numbers"].append({"probe": lab, "offset": m.start(), "weight": 25})
    best_text = max((v["count"] for v in ev["text"].values()), default=0)
    best_names = max((len(v) for v in ev["names"].values()), default=0)
    nscore = sum({n["probe"].rsplit(":stride", 1)[0]: n["weight"] for n in ev["numbers"]}.values())
    score = best_text * 2 + best_names * 3 + (25 + 5 * len(ev["pairs"]) if ev["pairs"] else 0) \
        + (40 if ev["points"] else 0) + nscore
    if best_text < 3 and not ev["pairs"] and not ev["points"] and best_names < 2 and not ev["numbers"]:
        return None
    ev["score"] = score
    return ev


def find_worker(item):
    fp, size = item
    try:
        with open(fp, "rb") as fh:
            data = fh.read()
    except OSError:
        return None
    hits = []
    for t, pat in _W["find"]:
        pos, n = 0, 0
        offs = []
        while n < 6:
            off = data.find(pat, pos)
            if off < 0:
                break
            offs.append(off)
            pos = off + 1
            n += 1
        if offs:
            hits.append({"transform": t, "offsets": offs})
    return {"path": fp, "size": len(data), "hits": hits} if hits else None


def _init_find(pats):
    _W["find"] = pats


# --------------------------------------------------------------------------
# Profiling (main process)
# --------------------------------------------------------------------------


def hexdump(data: bytes, base: int = 0, width: int = 16) -> list:
    rows = []
    for i in range(0, len(data), width):
        chunk = data[i:i + width]
        hx = " ".join(f"{b:02X}" for b in chunk)
        asc = "".join(chr(b) if 32 <= b < 127 else "." for b in chunk)
        rows.append(f"{base + i:08X}  {hx:<{width * 3}} {asc}")
    return rows


def estimate_stride(data: bytes, center: int, max_stride: int = 256, win: int = 8192) -> list:
    """Likely record size near `center`: strides where many (non-zero) bytes repeat."""
    start = max(0, center - win // 2)
    s = data[start:start + win]
    n = len(s)
    if n < 64:
        return []
    scores = []
    for st in range(2, min(max_stride, n // 3) + 1):
        eq = sum(1 for x, y in zip(s[st:], s) if x == y and x != 0)
        scores.append((eq / (n - st), st))
    scores.sort(reverse=True)
    return [{"stride": st, "repeat": round(sc, 3)} for sc, st in scores[:4]]


def printable(data: bytes) -> str:
    return "".join(chr(b) if 32 <= b < 127 else "." for b in data)


def profile(ev: dict, root: str) -> dict:
    fp = ev["path"]
    with open(fp, "rb") as fh:
        data = fh.read()
    rel = rel_path(fp, root)
    prof = {"file": rel, "size": len(data), "score": ev["score"], "fileid_guess": fileid_guess(rel),
            "header_hex": " ".join(f"{b:02X}" for b in data[:48]), "evidence": []}
    centers = []
    if ev["text"]:
        t = max(ev["text"], key=lambda k: ev["text"][k]["count"])
        info = ev["text"][t]
        sample = [a for a, _ in info["hits"][:8]]
        offs = sorted(o for _, o in info["hits"])
        ctx = decode_with(data[max(0, offs[0] - 96):offs[0] + 224], t)
        prof["evidence"].append({
            "kind": "text", "scramble": t, "distinct_stat_strings": info["count"],
            "examples": sample, "first_offset": offs[0],
            "decoded_preview": printable(ctx)})
        centers.append(offs[0])
    if ev["names"]:
        t = max(ev["names"], key=lambda k: len(ev["names"][k]))
        offs = sorted(o for _, o in ev["names"][t])
        ctx = decode_with(data[max(0, offs[0] - 64):offs[0] + 192], t)
        prof["evidence"].append({"kind": "item_names", "scramble": t, "names": [n for n, _ in ev["names"][t]],
                                 "first_offset": offs[0], "decoded_preview": printable(ctx)})
        centers.append(offs[0])
    by_probe = {}
    for n in ev["numbers"]:
        by_probe.setdefault(n["probe"].rsplit(":stride", 1)[0], []).append(n)
    for fam, hits in list(by_probe.items())[:6]:
        h = hits[0]
        lo = max(0, h["offset"] - 32)
        prof["evidence"].append({"kind": "numbers", "probe": h["probe"], "also_at_other_strides": len(hits) - 1,
                                 "offset": h["offset"], "hex": hexdump(data[lo:h["offset"] + 160], lo)})
        centers.append(h["offset"])
    for p in ev["points"][:3]:
        lo = max(0, p["offset"] - 32)
        prof["evidence"].append({
            "kind": "points_ladder", **p,
            "hex": hexdump(data[lo:p["offset"] + 80], lo)})
        centers.append(p["offset"])
    if ev["pairs"]:
        first = ev["pairs"][0]["hits"][0]
        lo = max(0, first[1] - 48)
        prof["evidence"].append({
            "kind": "id_pairs", "distinct_pairs": len(ev["pairs"]),
            "pairs": ev["pairs"][:10], "hex": hexdump(data[lo:first[1] + 96], lo)})
        centers.append(first[1])
    if centers:
        prof["stride_guess"] = estimate_stride(data, centers[0])
    return prof


# --------------------------------------------------------------------------
# Driver
# --------------------------------------------------------------------------


def run_pool(files, worker, init, initargs, jobs: int, label: str):
    total = sum(sz for _, sz in files) or 1
    done_b = done_f = 0
    t0 = time.time()
    last = 0.0
    results = []
    with ProcessPoolExecutor(max_workers=jobs, initializer=init, initargs=initargs) as ex:
        for (fp, sz), res in zip(files, ex.map(worker, files, chunksize=8)):
            done_b += sz
            done_f += 1
            if res:
                results.append(res)
            now = time.time()
            if now - last > 0.5 or done_f == len(files):
                last = now
                el = now - t0
                eta = el * (total - done_b) / done_b if done_b else 0
                sys.stderr.write(f"\r{label}: {done_f}/{len(files)} files  {done_b / 1e6:,.0f}/{total / 1e6:,.0f} MB"
                                 f"  elapsed {el:,.0f}s  eta {eta:,.0f}s   ")
                sys.stderr.flush()
    sys.stderr.write("\n")
    return results


def resolve_root(args) -> Path:
    root = Path(args.ffxi_dir) if args.ffxi_dir else find_ffxi_dir()
    if not root or not root.is_dir():
        sys.exit("Could not find the FFXI folder. Pass it with --ffxi-dir "
                 "(the folder that contains ROM, ROM2, ...).")
    return root


def pick_prefilter(anchors: list, names: list) -> list:
    longish = sorted(a for a in anchors if 12 <= len(a) <= 30)
    step = max(1, len(longish) // 16)
    pre = longish[::step][:16]
    # item names: the longest ones are the most distinctive; spread over different first words
    seen, picked = set(), []
    for n in sorted((n for n in names if len(n) >= 8), key=lambda n: -len(n)):
        w = n.split()[0].lower()
        if w not in seen:
            seen.add(w)
            picked.append(n)
    return pre + picked[:12]


def cmd_scan(args) -> int:
    root = resolve_root(args)
    print(f"FFXI folder: {root}")
    anchors = set(json.loads(STATS_JSON))
    if args.extdata_lua:
        anchors |= set(anchors_from_lua(Path(args.extdata_lua).read_text(encoding="utf-8", errors="replace")))
    anchors = sorted(anchors)
    gt = load_ground_truth(args.data_dir)
    names = sorted({n for g in gt for n in (g["name"], (g.get("name_long") or "").title()) if n and n != "?"})
    if gt:
        print(f"Ground truth: {len(gt)} Path/Rank items ({len(names)} distinct names) from {args.data_dir}")
    else:
        print("WARNING: no Path/Rank items found under --data-dir. Text and points probes still run, but the "
              "item-name and id-pair probes are skipped. Run //ci export in game first.")
    skipped: list = []
    files = list_dats(root, int(args.max_size_mb * 1e6), args.min_size, args.include_all, skipped)
    if not args.no_binaries:
        files += list_binaries(root, int(args.max_binary_mb * 1e6))
    if args.limit_files:
        files = files[:args.limit_files]
    if not files:
        sys.exit("No .DAT files found.")
    if skipped:
        print(f"Skipping {len(skipped):,} DAT files bigger than {args.max_size_mb:g} MB (raise --max-size-mb to include them).")
    print(f"Scanning {len(files):,} DAT files ({sum(s for _, s in files) / 1e9:.2f} GB) "
          f"with {len(anchors)} stat strings, {len(ALL_TRANSFORM_NAMES)} scrambles, {len(gt)} items...")
    if args.text != "all":
        anchors = []                     # stat-string probe already done in round 1
    if args.text == "none":
        names = []
    cfg = {"anchors": anchors, "names": names, "prefilter": pick_prefilter(anchors, names),
           "pairs": pair_patterns(gt, args.pairs_wide), "numbers": not args.no_numbers, "gt": gt,
           "rx_max": int(args.rx_max_mb * 1e6)}
    results = run_pool(files, scan_file, _init_worker, (cfg,), args.jobs, "scan")
    results.sort(key=lambda e: -e["score"])
    profiles = [profile(e, str(root)) for e in results[:args.top]]
    report = {
        "tool": "dat_augment_miner", "ffxi_dir_name": root.name,
        "files_scanned": len(files), "files_with_evidence": len(results), "version": 2,
        "skipped_big": [{"file": rel_path(f, str(root)), "size": sz} for sz, f in sorted(skipped, reverse=True)[:10]],
        "skipped_big_count": len(skipped),
        "ground_truth": [{k: g[k] for k in ("id", "name", "path", "rank", "aug_id", "hex")} for g in gt],
        "ranking": [{"file": rel_path(e["path"], str(root)), "score": e["score"], "size": e["size"],
                     "best_text": max((v["count"] for v in e["text"].values()), default=0),
                     "id_pairs": len(e["pairs"]), "points": bool(e["points"]),
                     "numbers": sorted({n["probe"].rsplit(":stride", 1)[0] for n in e["numbers"]})}
                    for e in results[:200]],
        "top": profiles,
    }
    out = Path(args.out_prefix)
    out.with_suffix(".json").write_text(json.dumps(report, indent=1), encoding="utf-8")
    out.with_suffix(".txt").write_text(render_text(report), encoding="utf-8")
    print(f"\nDone. {len(results)} files had evidence; the best {len(profiles)} were profiled.")
    print(f"Attach these two files: {out.with_suffix('.txt')}  and  {out.with_suffix('.json')}")
    if not results:
        print("No file matched. That is useful too: send the report anyway "
              "(see the 'next steps' section in it).")
    return 0


def render_text(rep: dict) -> str:
    L = [f"dat_augment_miner v2 report  (folder: {rep['ffxi_dir_name']})",
         f"files scanned: {rep['files_scanned']:,}   files with evidence: {rep['files_with_evidence']:,}", "",
         "Path/Rank items used as ground truth (id, aug_id from extdata bytes 8-9, path, rank):"]
    for g in rep["ground_truth"][:60]:
        L.append(f"  {g['id']:>6}  aug={g['aug_id']:<5} {g['path']} r{g['rank']:<3} {g['name']}   {g['hex']}")
    L += ["", "Ranking (score = 2*stat strings + 3*item names + 25+ id pairs + 40 points ladder):"]
    for r in rep["ranking"][:40]:
        L.append(f"  {r['score']:>5}  {r['file']:<28} {r['size']:>10,} B  strings={r['best_text']:<3} "
                 f"pairs={r['id_pairs']} points={'Y' if r['points'] else '-'} numbers={','.join(r.get('numbers', [])) or '-'}")
    for p in rep["top"]:
        L += ["", "=" * 78, f"{p['file']}   size={p['size']:,}   score={p['score']}   "
              f"file-id guess={p['fileid_guess']}", f"header: {p['header_hex']}"]
        if p.get("stride_guess"):
            L.append("record-size guesses: " + ", ".join(f"{s['stride']} ({s['repeat']})" for s in p["stride_guess"]))
        for e in p["evidence"]:
            if e["kind"] == "text":
                L += [f"TEXT under scramble '{e['scramble']}': {e['distinct_stat_strings']} stat strings, "
                      f"first at 0x{e['first_offset']:X}, e.g. {e['examples']}",
                      "  decoded around first hit: " + e["decoded_preview"]]
            elif e["kind"] == "item_names":
                L += [f"ITEM NAMES under '{e['scramble']}' at 0x{e['first_offset']:X}: {e['names']}",
                      "  decoded around first hit: " + e["decoded_preview"]]
            elif e["kind"] == "numbers":
                L += [f"NUMBERS {e['probe']} at 0x{e['offset']:X} (+{e['also_at_other_strides']} other strides)"] + \
                     ["  " + r for r in e["hex"]]
            elif e["kind"] == "points_ladder":
                L += [f"POINTS ladder ({e['width']}, scramble '{e['transform']}') at 0x{e['offset']:X}"] + \
                     ["  " + r for r in e["hex"]]
            elif e["kind"] == "id_pairs":
                L += [f"ID PAIRS: {e['distinct_pairs']} distinct (item,aug) pairs, e.g. {e['pairs'][:3]}"] + \
                     ["  " + r for r in e["hex"]]
    if not rep["top"]:
        L += ["", "No file matched any probe.", "next steps: run  find \"<some stat text>\"  and  find --hex ...  "
              "with strings you know are in the game, so we learn how the client stores data."]
    return "\n".join(L) + "\n"


def cmd_find(args) -> int:
    root = resolve_root(args)
    pats = []
    if args.hex:
        raw = bytes.fromhex(args.hex.replace(" ", ""))
        pats = [(t, encode_for(raw, t)) for t in TRANSFORMS]
    else:
        pats = [(t, encode_for(args.text, t)) for t in ALL_TRANSFORM_NAMES]
    files = list_dats(root, int(args.max_size_mb * 1e6), args.min_size, args.include_all)
    res = run_pool(files, find_worker, _init_find, (pats,), args.jobs, "find")
    for r in res[:200]:
        for h in r["hits"]:
            print(f"{rel_path(r['path'], str(root)):<30} {h['transform']:<10} " + " ".join(f"0x{o:X}" for o in h["offsets"]))
    print(f"{len(res)} file(s) matched.")
    return 0


def cmd_strings(args) -> int:
    """Print every printable string in a file (after un-scrambling) with its offset."""
    data = Path(args.file).read_bytes()
    dec = decode_with(data, args.transform) if args.transform else data
    rx = re.compile(rb"[\x20-\x7e]{%d,}" % args.min_len)
    lines = [f"{m.start():08X}\t{m.group().decode('ascii')}" for m in rx.finditer(dec)]
    if args.grep:
        lines = [ln for ln in lines if args.grep.lower() in ln.lower()]
    text = "\n".join(lines[:args.limit]) + "\n"
    if args.out:
        Path(args.out).write_text(text, encoding="utf-8")
        print(f"{min(len(lines), args.limit)} strings written to {args.out}")
    else:
        print(text, end="")
    return 0


def cmd_dump(args) -> int:
    data = Path(args.file).read_bytes()
    off = int(str(args.offset), 0)
    chunk = decode_with(data[off:off + args.length], args.transform) if args.transform else data[off:off + args.length]
    print("\n".join(hexdump(chunk, off, args.stride)))
    return 0


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="Find the FFXI DATs that hold per-rank stats of Path/Rank gear.")
    sub = ap.add_subparsers(dest="cmd")

    def common(p):
        p.add_argument("--ffxi-dir", help="folder containing ROM, ROM2, ... (auto-detected if omitted)")
        p.add_argument("--max-size-mb", type=float, default=32.0, help="skip bigger DATs (default 32)")
        p.add_argument("--min-size", type=int, default=64)
        p.add_argument("--include-all", action="store_true", help="scan every .DAT under the folder, not just ROM*")
        p.add_argument("--jobs", type=int, default=max(1, (os.cpu_count() or 2) - 1))

    s = sub.add_parser("scan", help="scan all DATs and write the report")
    common(s)
    s.add_argument("--data-dir", default="data", help="charitems export folder (default ./data)")
    s.add_argument("--extdata-lua", help="path to extdata.lua for extra stat strings")
    s.add_argument("--out-prefix", default=DEFAULT_REPORT)
    s.add_argument("--text", choices=["names", "all", "none"], default="names",
                   help="text probes: item names only (default), also stat strings, or neither")
    s.add_argument("--pairs-wide", action="store_true", help="also look for 32-bit item/augment ids (slower)")
    s.add_argument("--no-numbers", action="store_true", help="skip the potency/key number probes")
    s.add_argument("--no-binaries", action="store_true", help="do not scan FFXiMain.dll and other programs")
    s.add_argument("--max-binary-mb", type=float, default=400.0)
    s.add_argument("--rx-max-mb", type=float, default=16.0,
                   help="the in-record number probes only run on files up to this size (default 16)")
    s.add_argument("--top", type=int, default=25, help="files to profile in detail")
    s.add_argument("--limit-files", type=int, default=0, help="debug: only scan the first N files")
    f = sub.add_parser("find", help="which DATs contain this text / hex bytes")
    common(f)
    f.add_argument("text", nargs="?")
    f.add_argument("--hex")
    t = sub.add_parser("strings", help="list the printable strings in a file (optionally un-scrambled)")
    t.add_argument("file")
    t.add_argument("--transform", choices=list(TRANSFORMS), help="e.g. rol0^FF")
    t.add_argument("--min-len", type=int, default=3)
    t.add_argument("--grep")
    t.add_argument("--limit", type=int, default=20000)
    t.add_argument("--out")
    d = sub.add_parser("dump", help="hex-dump part of a file")
    d.add_argument("file")
    d.add_argument("--offset", default="0")
    d.add_argument("--length", type=int, default=256)
    d.add_argument("--stride", type=int, default=16)
    d.add_argument("--transform", choices=list(TRANSFORMS))
    args = ap.parse_args(argv)
    if args.cmd is None:
        ap.print_help()
        return 1
    if args.cmd == "find" and not (args.text or args.hex):
        ap.error("find needs text or --hex")
    return {"scan": cmd_scan, "find": cmd_find, "dump": cmd_dump, "strings": cmd_strings}[args.cmd](args)


if __name__ == "__main__":
    sys.exit(main())
