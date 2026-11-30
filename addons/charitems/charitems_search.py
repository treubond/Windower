#!/usr/bin/env python3
"""
charitems_search - search one character's exported FFXI items (with augments).

Reads the JSON written by the charitems Windower add-on:
    <data-dir>/<Character>/<bag>.json

Examples
    python charitems_search.py --characters
    python charitems_search.py --bags -c Myname
    python charitems_search.py "taeon"
    python charitems_search.py -j WAR -s head --augmented
    python charitems_search.py -a "Accuracy+" -a "Store TP" -b wardrobe
    python charitems_search.py "^Herc" --regex --format json

  Stats (parsed from descriptions + augments by charitems_stats.py):
    python charitems_search.py -s back --stats
    python charitems_search.py -j WAR --sort-by "Store TP" --limit 10
    python charitems_search.py --sort-by "Damage Taken" --ascending --limit 5
    python charitems_search.py --where "Store TP>=5" --where "Accuracy>=10"
    python charitems_search.py --coverage

  Rank-dependent gear (Agwu's, JSE necks, ...): list what needs hand-entered stats,
  create rank_overrides.json to fill in, and the values are used automatically:
    python charitems_search.py --rank-report
    python charitems_search.py --rank-report --write-rank-template

The functions load_character() and search() are importable for later tools.
Standard library only.
"""

from __future__ import annotations

import argparse
import csv
import json
import os
import re
import sys
import time
from pathlib import Path

import charitems_overrides as overrides_mod
import charitems_stats as stats_mod


# --------------------------------------------------------------------------
# Loading
# --------------------------------------------------------------------------

def default_data_dir() -> Path:
    env = os.environ.get("CHARITEMS_DATA")
    if env:
        return Path(env)
    return Path(__file__).resolve().parent / "data"


def list_characters(data_dir: Path) -> list[str]:
    if not data_dir.is_dir():
        return []
    return sorted(p.name for p in data_dir.iterdir() if p.is_dir())


def _find_character_dir(data_dir: Path, character: str) -> Path:
    exact = data_dir / character
    if exact.is_dir():
        return exact
    for name in list_characters(data_dir):
        if name.lower() == character.lower():
            return data_dir / name
    raise FileNotFoundError(
        f"No export found for '{character}' in {data_dir}. "
        f"Available: {', '.join(list_characters(data_dir)) or 'none'}"
    )


_PATH_RE = re.compile(r"^Path:\s*([A-Za-z])$")
_UNRESOLVED_RE = re.compile(r"^System:\s*\d+\s+ID:\s*\d+")


def normalize_item(it: dict) -> None:
    """Clean up augment strings in place.

    - "Path: A" entries are moved into the 'path' field (the exporter already
      records it there, so it would otherwise be shown twice).
    - "System: 1 ID: 1676 Val: 0" style entries are augments Windower's
      resources could not name; they go into 'unresolved_augments' so they
      never get mistaken for real stats.
    """
    augs, unresolved = [], []
    for a in it.get("augments", []):
        m = _PATH_RE.match(a)
        if m:
            it.setdefault("path", m.group(1).upper())
        elif _UNRESOLVED_RE.match(a):
            unresolved.append(a)
        else:
            augs.append(a)
    it["augments"] = augs
    it["unresolved_augments"] = unresolved


def load_character(data_dir: Path, character: str, overrides: dict | None = None):
    """Return (items, bag_info) for one character.

    items:    list of item dicts, each with a 'bag' key
    bag_info: {bag_name: {"count": int, "exported_at": epoch or None}}
    """
    char_dir = _find_character_dir(Path(data_dir), character)
    items: list[dict] = []
    bag_info: dict[str, dict] = {}
    for path in sorted(char_dir.glob("*.json")):
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError) as exc:
            print(f"warning: could not read {path.name}: {exc}", file=sys.stderr)
            continue
        bag = data.get("bag", path.stem)
        entries = data.get("items", [])
        for it in entries:
            it.setdefault("bag", bag)
            it.setdefault("augments", [])
            normalize_item(it)
            ov = overrides_mod.find(it, overrides)
            if ov:
                overrides_mod.apply_description(it, ov)
            it["parsed"] = stats_mod.parse_item(it)
            if ov:
                overrides_mod.apply_add(it["parsed"], ov, stats_mod.canon)
                it["rank_override"] = True
        items.extend(entries)
        bag_info[bag] = {
            "count": len(entries),
            "exported_at": data.get("exported_at"),
        }
    return items, bag_info


# --------------------------------------------------------------------------
# Searching
# --------------------------------------------------------------------------

_WHERE_RE = re.compile(r"^\s*(.+?)\s*(>=|<=|>|<|=)\s*(-?\d+(?:\.\d+)?)\s*$")
_OPS = {
    ">=": lambda a, b: a >= b, "<=": lambda a, b: a <= b,
    ">": lambda a, b: a > b, "<": lambda a, b: a < b, "=": lambda a, b: a == b,
}


def resolve_stat(name: str) -> str:
    """Canonical stat name for user input ('dbl atk' -> 'Double Attack'). Raises ValueError."""
    key = stats_mod.canon(name)
    if key is None:
        raise ValueError(f"Unknown stat '{name}'. Run with --coverage or see ALIASES in charitems_stats.py.")
    return key


def parse_where(expr: str):
    """'Store TP>=5' -> ('Store TP', '>=', 5.0). Raises ValueError."""
    m = _WHERE_RE.match(expr)
    if not m:
        raise ValueError(f"Bad --where '{expr}'. Use e.g. \"Store TP>=5\" (operators: >= <= > < =).")
    return resolve_stat(m.group(1)), m.group(2), float(m.group(3))


def stat_value(it: dict, stat: str):
    return (it.get("parsed") or {}).get("stats", {}).get(stat, 0)


def search(
    items,
    query: str | None = None,
    regex: bool = False,
    in_description: bool = False,
    augments: list[str] | None = None,
    bags: list[str] | None = None,
    slot: str | None = None,
    job: str | None = None,
    augmented_only: bool = False,
    equipped_only: bool = False,
    where: list[tuple[str, str, float]] | None = None,
    sort_by: str | None = None,
    ascending: bool = False,
):
    """Filter items. 'where' is a list of (canonical_stat, op, value) from parse_where();
    'sort_by' is a canonical stat name (highest first unless ascending=True)."""
    pattern = None
    if query:
        pattern = re.compile(query if regex else re.escape(query), re.IGNORECASE)

    aug_terms = [a.lower() for a in (augments or [])]
    bag_set = {b.lower() for b in (bags or [])}
    slot_l = slot.lower() if slot else None
    job_u = job.upper() if job else None

    results = []
    for it in items:
        if bag_set and it.get("bag", "").lower() not in bag_set:
            continue
        if equipped_only and not it.get("equipped"):
            continue
        if augmented_only and not (
            it.get("augments") or it.get("path") or it.get("unresolved_augments")
        ):
            continue
        # Substring match so "ring" finds "Left Ring"/"Right Ring", "ear" finds both ears.
        if slot_l and not any(slot_l in s.lower() for s in it.get("slots", [])):
            continue
        if job_u and job_u not in it.get("jobs", []):
            continue
        if pattern:
            haystack = [it.get("name", ""), it.get("name_long") or ""]
            if in_description:
                haystack.append(it.get("description") or "")
            if not any(pattern.search(h) for h in haystack):
                continue
        if aug_terms:
            augs = [a.lower() for a in it.get("augments", [])]
            if not all(any(t in a for a in augs) for t in aug_terms):
                continue
        if where and not all(_OPS[op](stat_value(it, stat), val) for stat, op, val in where):
            continue
        results.append(it)

    if sort_by:
        sign = 1 if ascending else -1
        results.sort(key=lambda i: (sign * stat_value(i, sort_by), i.get("name", "").lower(), i.get("bag", "")))
    else:
        results.sort(key=lambda i: (i.get("name", "").lower(), i.get("bag", "")))
    return results


# --------------------------------------------------------------------------
# Output
# --------------------------------------------------------------------------

def notes_for(it: dict) -> str:
    bits = list(it.get("augments", []))
    if it.get("path"):
        p = str(it["path"])
        bits.append(p if p.lower().startswith("path") else f"Path: {p}")
    if it.get("rank") is not None:
        bits.append(f"Rank {it['rank']}")
    n_unres = len(it.get("unresolved_augments", []))
    if n_unres:
        bits.append(f"[{n_unres} unresolved augment(s)]")
    if it.get("rank_override"):
        bits.append("[rank override]")
    return ", ".join(bits)


def age_text(epoch) -> str:
    if not epoch:
        return "unknown"
    secs = max(0, int(time.time() - epoch))
    for unit, size in (("d", 86400), ("h", 3600), ("m", 60)):
        if secs >= size:
            return f"{secs // size}{unit} ago"
    return "just now"


def print_table(results, show_stats: bool = False, sort_stat: str | None = None):
    rows = []
    for it in results:
        name = it.get("name", "?")
        if it.get("count", 1) > 1:
            name += f" x{it['count']}"
        val = f"{stat_value(it, sort_stat):g}" if sort_stat else ""
        rows.append((
            name,
            it.get("bag", ""),
            "*" if it.get("equipped") else "",
            val,
            notes_for(it),
            it.get("parsed") or {},
        ))
    if not rows:
        print("No matching items.")
        return
    w_name = max(len(r[0]) for r in rows)
    w_bag = max(len(r[1]) for r in rows)
    w_val = max(len(r[3]) for r in rows)
    for name, bag, eq, val, notes, parsed in rows:
        head = f"{name:<{w_name}}  {bag:<{w_bag}}  {eq:1}"
        if sort_stat:
            head += f"  {val:>{w_val}}"
        if show_stats:
            print(head.rstrip())
            if notes:
                print(f"    aug:  {notes}")
            print(f"    stat: {stats_mod.format_stats(parsed.get('stats', {})) or '(none parsed)'}")
            if parsed.get("pet"):
                print(f"    pet:  {stats_mod.format_stats(parsed['pet'])}")
            for slot, d in parsed.get("slot_stats", {}).items():
                print(f"    {slot} only: {stats_mod.format_stats(d)}")
            if parsed.get("unity"):
                print(f"    unity (max rank assumed): {stats_mod.format_stats(parsed['unity'])}")
            for c in parsed.get("conditional", []):
                shown = stats_mod.format_stats(c["stats"]) or c["text"]
                if shown:
                    print(f"    if {c['condition']}: {shown}")
            if parsed.get("unknown"):
                print(f"    ?:    {'; '.join(parsed['unknown'])}")
        else:
            print(f"{head}  {notes}".rstrip())
    print(f"\n{len(rows)} item(s).  (* = currently equipped)")


def print_csv(results):
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow([
        "id", "name", "count", "bag", "slot", "equipped", "level",
        "item_level", "slots", "jobs", "augments", "path", "rank", "stats",
    ])
    for it in results:
        writer.writerow([
            it.get("id"), it.get("name"), it.get("count"), it.get("bag"),
            it.get("slot"), it.get("equipped"), it.get("level"),
            it.get("item_level"), "/".join(it.get("slots", [])),
            "/".join(it.get("jobs", [])), " | ".join(it.get("augments", [])),
            it.get("path", ""), it.get("rank", ""),
            stats_mod.format_stats((it.get("parsed") or {}).get("stats", {})),
        ])


def print_coverage(items):
    c = stats_mod.coverage(items)
    print(f"{c['with_stats']} of {c['items']} items have at least one parsed stat.")
    if c["no_description"]:
        print(f"No description in Windower's data, so base stats are unknown ({len(c['no_description'])}): "
              f"{', '.join(sorted(c['no_description']))}")
    if c["unknown"]:
        print("\nNumbers the parser could not classify (add spellings to ALIASES in charitems_stats.py):")
        for tok, n in c["unknown"].most_common():
            print(f"  {n:>3}  {tok}")
    else:
        print("\nEvery numeric token was classified.")
    unresolved = sum(1 for i in items if (i.get("parsed") or {}).get("unresolved_augments"))
    if unresolved:
        print(f"\n{unresolved} item(s) carry augments Windower could not name; their stats are NOT counted.")


def print_bags(character: str, bag_info: dict):
    print(f"Character: {character}")
    if not bag_info:
        print("  (no bag files found)")
        return
    width = max(len(b) for b in bag_info)
    for bag, info in sorted(bag_info.items()):
        print(f"  {bag:<{width}}  {info['count']:>4} items   exported {age_text(info['exported_at'])}")


# --------------------------------------------------------------------------
# CLI
# --------------------------------------------------------------------------

def print_rank_report(groups, unused, override_path: Path, written: int | None = None):
    needed = [g for g in groups if g["status"] == "needed"]
    print(f"{len(groups)} item(s) have stats that depend on Path/Rank: "
          f"{len(needed)} still needed, {len(groups) - len(needed)} done.")
    if groups:
        w_name = max(len(g["name"]) for g in groups)
        print()
        for g in groups:
            where = ", ".join(g["locations"])
            print(f"  {g['status']:<6}  {g['name']:<{w_name}}  Path {g['path'] or '-'}  R{g['rank']:<3} {where}")
    if unused:
        print(f"\n{len(unused)} override entr{'y' if len(unused) == 1 else 'ies'} no longer match any item "
              f"(item gone or rank changed): {', '.join(unused)}")
    if written is not None:
        print(f"\nTemplate: added {written} empty entr{'y' if written == 1 else 'ies'} to {override_path}")
    elif needed:
        print(f"\nRun again with --write-rank-template to create/update {override_path}")


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(
        description="Search one FFXI character's exported items and augments.")
    p.add_argument("query", nargs="?", help="item name to search for (substring, case-insensitive)")
    p.add_argument("-c", "--character", help="character name (optional if only one export exists)")
    p.add_argument("-d", "--data-dir", type=Path, default=default_data_dir(),
                   help="folder holding <Character>/<bag>.json (default: ./data next to this script, "
                        "or $CHARITEMS_DATA)")
    p.add_argument("-r", "--regex", action="store_true", help="treat query as a regular expression")
    p.add_argument("--in-description", action="store_true", help="also match the query against item descriptions")
    p.add_argument("-a", "--augment", action="append", default=[],
                   help="augment text that must be present (repeatable, all must match)")
    p.add_argument("-b", "--bag", action="append", default=[], help="only this bag (repeatable)")
    p.add_argument("-s", "--slot", help="equipment slot, e.g. head, body, ring, back")
    p.add_argument("-j", "--job", help="three-letter job, e.g. WAR")
    p.add_argument("--augmented", action="store_true", help="only items that have augments")
    p.add_argument("--equipped", action="store_true", help="only currently equipped items")
    p.add_argument("--stats", action="store_true", help="show each item's parsed stats under its row")
    p.add_argument("--sort-by", metavar="STAT", help="sort by a stat, highest first (e.g. \"Store TP\", \"dbl atk\")")
    p.add_argument("--ascending", action="store_true", help="with --sort-by: lowest first (useful for Damage Taken)")
    p.add_argument("--where", action="append", default=[], metavar="EXPR",
                   help="stat filter such as \"Store TP>=5\" (repeatable, all must hold)")
    p.add_argument("--coverage", action="store_true", help="report what the stat parser could not classify, then exit")
    p.add_argument("--overrides", type=Path, metavar="FILE",
                   help="rank override file (default: <data-dir>/rank_overrides.json)")
    p.add_argument("--rank-report", action="store_true",
                   help="list Path/Rank items whose real stats must be entered by hand, then exit")
    p.add_argument("--write-rank-template", action="store_true",
                   help="with --rank-report: add an empty entry for each needed item to the override file")
    p.add_argument("--format", choices=["table", "json", "csv"], default="table")
    p.add_argument("--limit", type=int, help="maximum number of results")
    p.add_argument("--characters", action="store_true", help="list characters with exports and exit")
    p.add_argument("--bags", action="store_true", help="show per-bag item counts and export age, then exit")
    return p


def main(argv=None) -> int:
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except (AttributeError, ValueError):
            pass

    args = build_parser().parse_args(argv)
    chars = list_characters(args.data_dir)

    if args.characters:
        if chars:
            print("\n".join(chars))
            return 0
        print(f"No character exports found in {args.data_dir}", file=sys.stderr)
        return 1

    character = args.character
    if not character:
        if len(chars) == 1:
            character = chars[0]
        else:
            print(f"Specify a character with -c. Available: {', '.join(chars) or 'none'} "
                  f"(looked in {args.data_dir})", file=sys.stderr)
            return 1

    override_path = args.overrides or overrides_mod.default_path(args.data_dir)
    try:
        overrides = overrides_mod.load_overrides(override_path)
    except ValueError as exc:
        print(exc, file=sys.stderr)
        return 1
    for problem in overrides_mod.validate(overrides, stats_mod.canon):
        print(f"warning ({override_path.name}): {problem}", file=sys.stderr)

    try:
        items, bag_info = load_character(args.data_dir, character, overrides)
    except FileNotFoundError as exc:
        print(exc, file=sys.stderr)
        return 1

    if args.rank_report:
        groups, unused = overrides_mod.build_report(items, overrides)
        written = None
        if args.write_rank_template:
            written = overrides_mod.write_template(groups, overrides, override_path)
        print_rank_report(groups, unused, override_path, written)
        return 0

    if args.bags:
        print_bags(character, bag_info)
        return 0

    if args.coverage:
        print_coverage(items)
        return 0

    try:
        where = [parse_where(w) for w in args.where]
        sort_stat = resolve_stat(args.sort_by) if args.sort_by else None
    except ValueError as exc:
        print(exc, file=sys.stderr)
        return 1

    try:
        results = search(
            items,
            query=args.query,
            regex=args.regex,
            in_description=args.in_description,
            augments=args.augment,
            bags=args.bag,
            slot=args.slot,
            job=args.job,
            augmented_only=args.augmented,
            equipped_only=args.equipped,
            where=where,
            sort_by=sort_stat,
            ascending=args.ascending,
        )
    except re.error as exc:
        print(f"Invalid regular expression: {exc}", file=sys.stderr)
        return 1

    if args.limit:
        results = results[: args.limit]

    if args.format == "json":
        print(json.dumps(results, indent=2, ensure_ascii=False))
    elif args.format == "csv":
        print_csv(results)
    else:
        print_table(results, show_stats=args.stats, sort_stat=sort_stat)
    return 0


if __name__ == "__main__":
    sys.exit(main())
