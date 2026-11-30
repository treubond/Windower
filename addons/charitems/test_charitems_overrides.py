"""Tests for charitems_overrides. Run:  python -m unittest test_charitems_overrides -v"""

import json
import tempfile
import unittest
from pathlib import Path

import charitems_overrides as ov
import charitems_search as cs_search
import charitems_stats as st

PIGACHES = {"id": 23787, "name": "Agwu's Pigaches", "path": "A", "rank": 15, "bag": "wardrobe",
            "slot": 18, "augments": [], "description": "DEF:99 HP+27\n\"Magic Atk. Bonus\"+35"}
WRIST = {"id": 27118, "name": "Adhemar Wrist. +1", "path": "A", "rank": 15, "bag": "wardrobe",
         "slot": 34, "augments": ["DEX+12", "AGI+12", "Accuracy+20"], "description": "DEF:93"}
PLAIN = {"id": 1, "name": "Null Shawl", "bag": "wardrobe", "slot": 2, "augments": []}


class Detection(unittest.TestCase):
    def test_needs_override(self):
        self.assertTrue(ov.needs_override(PIGACHES))
        self.assertFalse(ov.needs_override(WRIST))      # real augments already decoded
        self.assertFalse(ov.needs_override(PLAIN))      # no path/rank

    def test_key_includes_rank(self):
        self.assertEqual(ov.rank_key(PIGACHES), "23787:A:15")
        self.assertEqual(ov.rank_key(dict(PIGACHES, rank=30)), "23787:A:30")
        self.assertIsNone(ov.rank_key(PLAIN))


class Report(unittest.TestCase):
    def test_groups_duplicates_and_status(self):
        items = [PIGACHES, dict(PIGACHES, bag="sack", slot=3), WRIST, PLAIN]
        groups, unused = ov.build_report(items, {})
        self.assertEqual(len(groups), 1)
        self.assertEqual(groups[0]["status"], "needed")
        self.assertEqual(groups[0]["locations"], ["wardrobe#18", "sack#3"])
        self.assertEqual(unused, [])

    def test_done_and_unused(self):
        overrides = {"23787:A:15": {"add": {"Store TP": 5}}, "999:A:1": {"description": "STR+1"}}
        groups, unused = ov.build_report([PIGACHES], overrides)
        self.assertEqual(groups[0]["status"], "done")
        self.assertEqual(unused, ["999:A:1"])

    def test_rank_change_makes_it_needed_again(self):
        overrides = {"23787:A:15": {"add": {"Store TP": 5}}}
        groups, unused = ov.build_report([dict(PIGACHES, rank=16)], overrides)
        self.assertEqual(groups[0]["status"], "needed")
        self.assertEqual(unused, ["23787:A:15"])


class Template(unittest.TestCase):
    def test_write_keeps_filled_entries_and_ignored_when_empty(self):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "rank_overrides.json"
            filled = {"name": "Other", "path": "A", "rank": 1, "description": "STR+1"}
            groups, _ = ov.build_report([PIGACHES], {"5:A:1": filled})
            added = ov.write_template(groups, {"5:A:1": filled}, path)
            self.assertEqual(added, 1)
            data = json.loads(path.read_text(encoding="utf-8"))
            self.assertEqual(data["5:A:1"], filled)
            self.assertEqual(data["23787:A:15"]["description"], "")
            self.assertIn("_readme", data)
            # empty template entries are ignored on load, filled ones kept
            loaded = ov.load_overrides(path)
            self.assertIsNone(ov.find(PIGACHES, loaded))
            self.assertIsNotNone(ov.find(dict(PIGACHES, id=5, rank=1), loaded))

    def test_second_write_adds_nothing(self):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "r.json"
            groups, _ = ov.build_report([PIGACHES], {})
            ov.write_template(groups, {}, path)
            groups2, _ = ov.build_report([PIGACHES], ov.load_overrides(path))
            self.assertEqual(ov.write_template(groups2, ov.load_overrides(path), path), 0)


class Applying(unittest.TestCase):
    def _load(self, overrides):
        with tempfile.TemporaryDirectory() as d:
            char = Path(d) / "Tester"
            char.mkdir()
            (char / "wardrobe.json").write_text(json.dumps({"bag": "wardrobe", "items": [dict(PIGACHES)]}))
            items, _ = cs_search.load_character(Path(d), "Tester", overrides)
        return items[0]

    def test_no_override_uses_exported_description(self):
        it = self._load({})
        self.assertEqual(it["parsed"]["stats"], {"DEF": 99, "HP": 27, "Magic Atk. Bonus": 35})
        self.assertFalse(it.get("rank_override"))

    def test_description_replaces(self):
        it = self._load({"23787:A:15": {"description": 'DEF:99 HP+27 "Magic Atk. Bonus"+50'}})
        self.assertEqual(it["parsed"]["stats"]["Magic Atk. Bonus"], 50)
        self.assertTrue(it["rank_override"])
        self.assertIn("+35", it["exported_description"])

    def test_add_on_top_of_description(self):
        it = self._load({"23787:A:15": {"add": {"mab": 10, "Store TP": 3}}})
        self.assertEqual(it["parsed"]["stats"]["Magic Atk. Bonus"], 45)
        self.assertEqual(it["parsed"]["stats"]["Store TP"], 3)

    def test_confirmed_marks_done_without_changing_stats(self):
        it = self._load({"23787:A:15": {"confirmed": True}})
        self.assertEqual(it["parsed"]["stats"], {"DEF": 99, "HP": 27, "Magic Atk. Bonus": 35})
        groups, _ = ov.build_report([PIGACHES], {"23787:A:15": {"confirmed": True}})
        self.assertEqual(groups[0]["status"], "done")

    def test_validate_flags_unknown_stat_and_bad_key(self):
        problems = ov.validate({"bad": {"add": {"Nonsense": 1}}}, st.canon)
        self.assertEqual(len(problems), 2)


if __name__ == "__main__":
    unittest.main()
