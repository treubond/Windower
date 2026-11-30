#!/usr/bin/env python3
"""
charitems_overrides - hand-entered stats for items whose stats depend on Path/Rank.

Why
  For many items (Agwu's, Odyssey weapons, JSE necks, Limbus gear, ...) Windower can
  only tell us the item's Path and Rank. The actual stat values for that rank are
  looked up by the game client and are not in the exported data. Until they can be
  read automatically, they are entered by hand in a small JSON file.

The file  <data-dir>/rank_overrides.json
    {
      "_readme": "...ignored...",
      "23787:A:15": {                       # "<item id>:<path>:<rank>"
        "name": "Agwu's Pigaches",          # for humans, ignored by the loader
        "description": "DEF:99 HP+27 ...",  # optional: replaces the exported description text
        "add": {"Magic Atk. Bonus": 10},    # optional: stats added on top of the description
        "confirmed": true                   # optional: exported description checked in game, as is
      }
    }
  The key includes the rank, so when an item is upgraded its old entry stops
  matching and the item shows up in the report as needed again.
  An entry with none of "description", "add" or "confirmed" is an unfilled template and is ignored.

Which items need an entry
  Items that have a Path and a Rank but no decoded augments of their own. Items that
  carry real augment text (Adhemar Wrist. +1, Akademos, Midnights) already have their
  stats and do not need one.

Standard library only.
"""

from __future__ import annotations

import json
from pathlib import Path

README = (
    "Hand-entered stats for rank-dependent gear. Key is '<item id>:<path>:<rank>'. "
    "Fill in 'description' (the stat text exactly as the game shows it, which replaces the "
    "exported description) and/or 'add' (stats added on top of the exported description, "
    "e.g. {\"Magic Atk. Bonus\": 25}). If the exported description already matches the game, set "
    "\"confirmed\": true instead. Entries with none of these are ignored. "
    "'exported_description' is only there to compare against; it is never read."
)


def rank_key(it: dict) -> str | None:
    """'<id>:<path>:<rank>' for an item with a path or rank, else None."""
    if it.get("id") is None or (not it.get("path") and it.get("rank") is None):
        return None
    return f"{it['id']}:{it.get('path', '')}:{it.get('rank', '')}"


def needs_override(it: dict) -> bool:
    """True for Path/Rank items whose own augments Windower could not decode."""
    return bool(it.get("path")) and it.get("rank") is not None and not it.get("augments")


def is_filled(entry: dict) -> bool:
    """Filled in, or marked "confirmed": true (the exported description was checked and is right)."""
    return bool(entry.get("description") or entry.get("add") or entry.get("confirmed"))


# --------------------------------------------------------------------------
# Loading / applying
# --------------------------------------------------------------------------

def default_path(data_dir: Path) -> Path:
    return Path(data_dir) / "rank_overrides.json"


def load_overrides(path: Path) -> dict:
    """Return {key: entry}. Missing file -> {}. Raises ValueError on bad JSON."""
    path = Path(path)
    if not path.is_file():
        return {}
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        raise ValueError(f"Could not read {path}: {exc}") from exc
    if not isinstance(data, dict):
        raise ValueError(f"{path} must contain a JSON object")
    return {k: v for k, v in data.items() if not k.startswith("_") and isinstance(v, dict)}


def validate(overrides: dict, canon) -> list[str]:
    """Problems in the file (unknown stat names in 'add', bad key shapes)."""
    problems = []
    for key, entry in overrides.items():
        if key.count(":") != 2:
            problems.append(f"{key}: key should look like '<item id>:<path>:<rank>'")
        add = entry.get("add", {})
        if not isinstance(add, dict):
            problems.append(f"{key}: 'add' must be an object like {{\"Store TP\": 5}}")
            continue
        for stat, val in add.items():
            if canon(stat) is None:
                problems.append(f"{key}: unknown stat '{stat}' in 'add'")
            if not isinstance(val, (int, float)):
                problems.append(f"{key}: value for '{stat}' must be a number")
    return problems


def find(it: dict, overrides: dict | None) -> dict | None:
    """The filled-in override entry for this item, if any."""
    if not overrides:
        return None
    k = rank_key(it)
    entry = overrides.get(k) if k else None
    return entry if entry and is_filled(entry) else None


def apply_description(it: dict, entry: dict) -> None:
    """Swap in the hand-entered description (call before parsing)."""
    if entry.get("description"):
        it["exported_description"] = it.get("description")
        it["description"] = entry["description"]


def apply_add(parsed: dict, entry: dict, canon) -> None:
    """Add the hand-entered stats to a parsed record (call after parsing)."""
    for stat, val in (entry.get("add") or {}).items():
        key = canon(stat)
        if key is None or not isinstance(val, (int, float)):
            continue
        total = parsed["stats"].get(key, 0) + val
        parsed["stats"][key] = int(total) if float(total).is_integer() else total


# --------------------------------------------------------------------------
# Report / template
# --------------------------------------------------------------------------

def build_report(items, overrides: dict | None):
    """Group rank-dependent items by key.

    Returns (groups, unused_keys). Each group has: key, id, name, path, rank, locations,
    exported_description, status ('needed' or 'done'). Needed entries sort first.
    """
    overrides = overrides or {}
    groups: dict[str, dict] = {}
    for it in items:
        if not (needs_override(it) or find(it, overrides)):
            continue
        k = rank_key(it)
        g = groups.setdefault(k, {
            "key": k, "id": it["id"], "name": it.get("name", "?"),
            "path": it.get("path", ""), "rank": it.get("rank"),
            "locations": [],
            "exported_description": it.get("exported_description") or it.get("description") or "",
        })
        g["locations"].append(f"{it.get('bag', '?')}#{it.get('slot', '?')}")
    for g in groups.values():
        entry = overrides.get(g["key"])
        g["status"] = "done" if entry and is_filled(entry) else "needed"
    unused = sorted(k for k in overrides if k not in groups and is_filled(overrides[k]))
    ordered = sorted(groups.values(), key=lambda g: (g["status"] != "needed", g["name"].lower(), g["rank"] or 0))
    return ordered, unused


def write_template(groups, overrides: dict | None, path: Path) -> int:
    """Create or update the override file, adding an empty entry for every needed item.

    Existing entries are never changed. Returns how many entries were added.
    """
    overrides = dict(overrides or {})
    added = 0
    for g in groups:
        if g["key"] in overrides:
            continue
        overrides[g["key"]] = {
            "name": g["name"], "path": g["path"], "rank": g["rank"],
            "description": "", "add": {}, "confirmed": False,
            "exported_description": g["exported_description"],
        }
        added += 1
    body = {"_readme": README}
    body.update(dict(sorted(overrides.items(), key=lambda kv: (kv[1].get("name", ""), kv[0]))))
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    Path(path).write_text(json.dumps(body, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return added
