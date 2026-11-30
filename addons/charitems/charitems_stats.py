#!/usr/bin/env python3
"""
charitems_stats - turn FFXI item description text and augment strings into numbers.

Input is one item record from the charitems exporter (it uses the 'description'
and 'augments' fields). Output is a plain dict, safe to dump as JSON:

    {
      "stats":       {"Store TP": 10, "Accuracy": 40, "Damage Taken": -10, ...},
      "pet":         {"Accuracy": 15, ...},          # lines under "Pet:"
      "conditional": [{"condition": "Latent effect", "text": "...", "stats": {...}}],
      "from_augments": {"STR": 30, ...},             # the part of "stats" that came from augments
      "unknown":     ["day +2%"],                    # numbers we could not classify
      "unresolved_augments": 1,                      # augments Windower could not name
    }

Conventions
  * Values are signed exactly as the game states them: "Damage taken-10%" is -10,
    "Enmity-3" is -3, "Spell interruption rate down 7%" is -7. Whether a negative
    is good or bad is for the optimizer's weights to decide, not the parser.
  * Percent and flat values share one number per stat (Double Attack +3% -> 3,
    Store TP +10 -> 10). A given stat is always one or the other in game.
  * Description stats and augment stats are summed into "stats".
  * Lines that only apply in some situation ("Set:", "Latent effect:",
    "Right ear:", "Unity Ranking:", ...) are kept out of "stats" and listed under
    "conditional" so nothing is lost and nothing is silently counted.
  * "DMG:" and "Delay:" are not stats; the exporter keeps them as item fields.
  * NOT applied: bonuses that depend on an item's Path or Rank. If the
    description text already reflects them, they are in the numbers; if not,
    they are missing. See the project notes.

Standard library only. Importable, and runnable for a quick check:
    python charitems_stats.py 'DEF:18 "Store TP"+6 Haste+4%'
"""

from __future__ import annotations

import re
import sys
from collections import Counter

# --------------------------------------------------------------------------
# Canonical stat names and their spellings
# --------------------------------------------------------------------------
# Spellings are matched after lower-casing, replacing "." with a space and
# collapsing whitespace, so "Mag.Atk.Bns." and "Mag. Atk. Bns." both become
# "mag atk bns". Add new spellings here when the coverage report shows them.

ALIASES: dict[str, list[str]] = {
    # base attributes
    "HP": ["hp"], "MP": ["mp"],
    "STR": ["str"], "DEX": ["dex"], "VIT": ["vit"], "AGI": ["agi"],
    "INT": ["int"], "MND": ["mnd"], "CHR": ["chr"],
    "DEF": ["def"],
    # accuracy / attack / evasion
    "Accuracy": ["accuracy", "acc"],
    "Attack": ["attack", "atk"],
    "Ranged Accuracy": ["ranged accuracy", "rng acc", "racc"],
    "Ranged Attack": ["ranged attack", "rng atk", "ratk"],
    "Magic Accuracy": ["magic accuracy", "mag acc", "macc"],
    "Magic Atk. Bonus": ["magic atk bonus", "magic attack bonus", "mag atk bns", "mab"],
    "Magic Damage": ["magic damage", "mag dmg"],
    "Evasion": ["evasion", "eva"],
    "Magic Evasion": ["magic evasion", "mag eva"],
    "Magic Def. Bonus": ["magic def bonus", "mag def bns"],
    # melee tempo
    "Haste": ["haste"],
    "Double Attack": ["double attack", "dbl atk"],
    "Triple Attack": ["triple attack", "trp atk"],
    "Quadruple Attack": ["quadruple attack", "quad atk"],
    "Dual Wield": ["dual wield"],
    "Store TP": ["store tp"],
    "TP Bonus": ["tp bonus"],
    "Subtle Blow": ["subtle blow"],
    "Subtle Blow II": ["subtle blow ii"],
    "Weapon Skill Damage": ["weapon skill damage", "weaponskill damage"],
    "Critical Hit Rate": ["critical hit rate", "crit hit rate"],
    "Critical Hit Damage": ["critical hit damage", "crit hit dmg", "crit hit damage"],
    "Physical Damage Limit": ["physical damage limit"],
    "Kick Attacks Attack": ["kick attacks attack"],
    "Martial Arts": ["martial arts"],
    "Skillchain Bonus": ["skillchain bonus"],
    "Weapon Skill Accuracy": ["weapon skill accuracy"],
    # magic
    "Fast Cast": ["fast cast"],
    "Quick Cast": ["quick cast"],
    "Magic Burst Damage": ["magic burst damage", "magic burst dmg"],
    "Conserve MP": ["conserve mp"],
    "Cure Potency": ["cure potency"],
    "Cure Potency II": ["cure potency ii"],
    "Drain/Aspir Potency": ["drain and aspir potency"],
    "Regen Potency": ["regen potency"],
    "Enmity": ["enmity"],
    "Enfeebling Magic Duration": ["enfeebling magic duration"],
    "Enhancing Magic Duration": ["enhancing magic duration"],
    "Absorb Effect Duration": ["absorb effect duration"],
    "Last Resort Effect Duration": ["last resort effect duration"],
    "Occult Acumen": ["occult acumen"],
    "Elemental Magic Accuracy": ["elemental magic accuracy"],
    # ranged
    "Snapshot": ["snapshot"],
    "Rapid Shot": ["rapid shot"],
    "True Shot": ["true shot"],
    "Recycle": ["recycle"],
    # damage taken, as the game states it (negative is reduction)
    "Damage Taken": ["damage taken"],
    "Physical Damage Taken": ["physical damage taken", "phys dmg taken"],
    "Magic Damage Taken": ["magic damage taken", "magical damage taken", "mag dmg taken"],
    "Breath Damage Taken": ["breath damage taken", "breath dmg taken"],
    "Spell Interruption Rate": ["spell interruption rate down", "spell interruption rate"],
    # recovery
    "Regen": ["regen"], "Refresh": ["refresh"], "Regain": ["regain"],
    "Convert MP to HP": ["convert mp to hp"],
    # movement, defense extras
    "Movement Speed": ["movement speed"],
    "Resist All Status": ["resistance to all status ailments"],
    "Chance of Block": ["chance of successful block"],
    "Reduces Knockback": ["reduces distance knocked back"],
    "Killer Effects": ["killer effects"],
    "Monster Correlation": ["monster correlation effects"],
    "Efflux TP Bonus": ["efflux tp bonus"],
    "Maneuver Effects": ["maneuver effects"],
    "Overload Rate": ["overload rate"],
    "Geomancy": ["geomancy"],
    "Inquartata": ["inquartata"],
    "Phalanx": ["phalanx"],
    "Sneak Attack": ["sneak attack"],
    "Trick Attack": ["trick attack"],
    "Counter": ["counter"],
    "Waltz Potency": ["waltz potency"],
    "Treasure Hunter": ["treasure hunter"],
}

_ELEMENTS = ("fire", "ice", "wind", "earth", "lightning", "water", "light", "dark")


def _norm(name: str) -> str:
    return re.sub(r"\s+", " ", name.replace(".", " ").replace("'", "").lower()).strip()


_LOOKUP: dict[str, str] = {}
for _canon, _spellings in ALIASES.items():
    _LOOKUP[_norm(_canon)] = _canon
    for _s in _spellings:
        _LOOKUP[_norm(_s)] = _canon


def canon(name: str) -> str | None:
    """Return the canonical stat name for a raw spelling, or None if unknown."""
    n = _norm(name)
    if n in _LOOKUP:
        return _LOOKUP[n]
    # "<X> skill": weapon, combat and magic skills.  Checked as a whole name, so
    # "Magic Accuracy skill" (a weapon's skill rank) never collides with Magic Accuracy.
    if n.endswith(" skill"):
        return n[: -len(" skill")].title().replace("Hand-To-Hand", "Hand-to-Hand") + " Skill"
    if n.startswith("resist "):
        return "Resist " + n[len("resist "):].title()
    for el in _ELEMENTS:
        pre = el + " elemental "
        if n.startswith(pre):
            rest = n[len(pre):]
            return f"{el.title()} Elemental " + (_LOOKUP.get(rest) or rest.title())
    return None


# --------------------------------------------------------------------------
# Tokenizer
# --------------------------------------------------------------------------
# Matches one "name value" pair.  Three shapes occur in the game text:
#   DEF:18   DMG:+119            colon form
#   Accuracy+20   Enmity -3      signed form (optionally with %)
#   Haste10%   rate down 7%      unsigned, only when a % follows
# A sign is required otherwise, so prose like "Converts 150 MP to HP" is ignored.

_TOKEN = re.compile(
    r"""
    (?P<name>[A-Za-z][A-Za-z.'\- ]*?)
    \s*
    (?:
        :\s*(?P<csign>[+-])?\s*(?P<cval>\d+(?:\.\d+)?)
      | (?P<sign>[+-])\s*(?P<val>\d+(?:\.\d+)?)
      | (?P<uval>\d+(?:\.\d+)?)(?=%)
    )
    """,
    re.X,
)

# Line prefixes that make everything after them situational.
_COND_PREFIXES = (
    "latent effect", "set", "unity ranking", "right ear", "left ear", "main hand",
    "sub", "parry", "luopan", "wyvern", "automaton", "avatar", "enchantment",
    "aftermath", "master", "spell",
)
_COND_PREFIX_RE = re.compile(r"^\s*([A-Za-z][A-Za-z ]*?)\s*:\s*(.*)$")
_ELEMENT_HEADER_RE = re.compile(r"^\s*(%s) elemental\s*$" % "|".join(_ELEMENTS), re.I)
_PET_RE = re.compile(r"^\s*pet\s*:\s*(.*)$", re.I)

_SKIP_NAMES = {"dmg", "delay"}      # exporter keeps these as item fields

# Line labels whose stats apply only when the item sits in that exact slot.
_SLOT_LABELS = {"right ear": "Right Ear", "left ear": "Left Ear"}

_RANGE_RE = re.compile(r"(\d+(?:\.\d+)?)\s*[～~]\s*(\d+(?:\.\d+)?)")


def _range_max(text: str) -> str:
    """'INT+2～6' -> 'INT+6' (keep the highest end of every range)."""
    return _RANGE_RE.sub(lambda m: m.group(2), text)


# Phrasings that carry a number but do not fit "name +value".
_SPECIALS = [
    (re.compile(r"Converts\s+(\d+)\s+MP\s+to\s+HP", re.I), "Convert MP to HP"),
]


def _tokenize(fragment: str):
    """Yield (raw_name, value, matched_text) for each numeric token in fragment."""
    for rx, name in _SPECIALS:
        for m in rx.finditer(fragment):
            yield name, float(m.group(1)), m.group(0)
        fragment = rx.sub(" ", fragment)
    for m in _TOKEN.finditer(fragment):
        name = m.group("name").strip()
        if m.group("cval") is not None:
            val = float(m.group("cval"))
            if m.group("csign") == "-":
                val = -val
        elif m.group("val") is not None:
            val = float(m.group("val"))
            if m.group("sign") == "-":
                val = -val
        else:
            val = float(m.group("uval"))
        # "Spell interruption rate down 7%" and "...down-10%" both mean a reduction.
        if name.lower().endswith(" down"):
            val = -abs(val)
        yield name, val, m.group(0).strip()


def _num(v: float):
    return int(v) if float(v).is_integer() else v


def _add(target: dict, key: str, val: float) -> None:
    target[key] = _num(target.get(key, 0) + val)


def parse_text(text: str, *, pet_sticky: bool = True) -> dict:
    """Parse one block of text (a description, or a single augment string).

    Returns {"stats", "pet", "conditional", "unknown"} for that block alone.
    """
    out = {"stats": {}, "pet": {}, "conditional": [], "unknown": [],
           "unity": {}, "slot_stats": {}}
    if not text:
        return out

    text = text.replace('"', "").replace("’", "'")
    in_pet = False
    next_line_condition: str | None = None

    for raw_line in text.split("\n"):
        line = raw_line.strip()
        if not line:
            continue

        # "Wind Elemental" header: the next line is a situational bonus.
        if _ELEMENT_HEADER_RE.match(line):
            next_line_condition = line
            continue

        target_kind = "pet" if (in_pet and pet_sticky) else "stats"
        condition = next_line_condition
        next_line_condition = None
        body = line

        pm = _PET_RE.match(line)
        if pm:
            in_pet = True
            target_kind = "pet"
            body = pm.group(1)
        else:
            cm = _COND_PREFIX_RE.match(line)
            if cm and not re.match(r"^(def|dmg|delay)$", cm.group(1), re.I):
                label = cm.group(1).strip()
                if label.lower() in _COND_PREFIXES or label.lower().startswith("during "):
                    condition = label
                    body = cm.group(2)

        if condition is not None:
            label_l = condition.lower()

            # Unity Ranking: the value is a range by rank ("INT+2～6"). By project rule the
            # highest value is assumed, and it counts as a normal always-on stat.
            if label_l == "unity ranking":
                for name, val, matched in _tokenize(_range_max(body)):
                    key = canon(name)
                    if key is None:
                        out["unknown"].append(matched)
                    elif name.lower() not in _SKIP_NAMES:
                        _add(out["stats"], key, val)
                        _add(out["unity"], key, val)
                continue

            # "Right ear:" / "Left ear:" stats only work in that exact slot.
            if label_l in _SLOT_LABELS:
                bucket = out["slot_stats"].setdefault(_SLOT_LABELS[label_l], {})
                for name, val, matched in _tokenize(body):
                    key = canon(name)
                    if key is None:
                        out["unknown"].append(matched)
                    elif name.lower() not in _SKIP_NAMES:
                        _add(bucket, key, val)
                continue

            entry = {"condition": condition, "text": body, "stats": {}}
            for name, val, matched in _tokenize(body):
                key = canon(name)
                if key and name.lower() not in _SKIP_NAMES:
                    _add(entry["stats"], key, val)
            out["conditional"].append(entry)
            continue

        for name, val, matched in _tokenize(body):
            if name.lower() in _SKIP_NAMES:
                continue
            key = canon(name)
            if key is None:
                out["unknown"].append(matched)
            else:
                _add(out[target_kind], key, val)

    return out


# --------------------------------------------------------------------------
# Whole item
# --------------------------------------------------------------------------

def parse_item(item: dict) -> dict:
    """Combine an item's description and augments into one stats record."""
    desc = parse_text(item.get("description") or "")

    stats = dict(desc["stats"])
    pet = dict(desc["pet"])
    conditional = list(desc["conditional"])
    unknown = list(desc["unknown"])
    unity = dict(desc["unity"])
    slot_stats = {slot: dict(d) for slot, d in desc["slot_stats"].items()}
    from_aug: dict = {}

    for aug in item.get("augments", []):
        a = parse_text(aug, pet_sticky=False)
        for k, v in a["stats"].items():
            _add(stats, k, v)
            _add(from_aug, k, v)
        for k, v in a["pet"].items():
            _add(pet, k, v)
        for slot, d in a["slot_stats"].items():
            for k, v in d.items():
                _add(slot_stats.setdefault(slot, {}), k, v)
        conditional.extend(a["conditional"])
        unknown.extend(a["unknown"])

    return {
        "stats": stats,
        "pet": pet,
        "slot_stats": slot_stats,
        "conditional": conditional,
        "from_augments": from_aug,
        "unity": unity,
        "unknown": unknown,
        "unresolved_augments": len(item.get("unresolved_augments", [])),
    }


def effective_stats(parsed: dict, slot: str | None = None) -> dict:
    """Stats an item provides when equipped in 'slot' (e.g. 'Right Ear').

    Always-on stats, plus any "Right ear:" / "Left ear:" bonuses that belong to
    that slot. With slot=None only the always-on stats are returned.
    """
    out = dict(parsed.get("stats", {}))
    if slot:
        for s, d in parsed.get("slot_stats", {}).items():
            if s.lower() == slot.lower():
                for k, v in d.items():
                    _add(out, k, v)
    return out


def coverage(items) -> dict:
    """Summarise what the parser could and could not classify across items.

    Returns {"items", "with_stats", "unknown": Counter of leftover tokens,
             "no_description": [item names]}.
    """
    unknown: Counter = Counter()
    no_desc: list[str] = []
    with_stats = 0
    n = 0
    for it in items:
        n += 1
        parsed = it.get("parsed") or parse_item(it)
        if parsed["stats"]:
            with_stats += 1
        # Items such as Moonshade Earring have no description and only augment stats; that is fine.
        if not it.get("description") and not it.get("augments"):
            no_desc.append(it.get("name", "?"))
        unknown.update(parsed["unknown"])
    return {"items": n, "with_stats": with_stats, "unknown": unknown, "no_description": no_desc}


def format_stats(stats: dict) -> str:
    """Compact one-line rendering: 'STR +30, Store TP +10, Damage Taken -10'."""
    return ", ".join(f"{k} {v:+g}" for k, v in stats.items())


if __name__ == "__main__":
    import json
    sample = " ".join(sys.argv[1:]) or 'DEF:18 "Store TP"+6 Haste+4% Damage taken-10%'
    print(json.dumps(parse_text(sample), indent=2))
