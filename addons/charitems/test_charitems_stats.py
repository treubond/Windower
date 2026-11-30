"""Tests for charitems_stats. Run:  python -m unittest test_charitems_stats -v

Cases are taken from real exported items so regressions show up as real gear breaking.
"""

import unittest

import charitems_stats as cs


class ParseText(unittest.TestCase):
    def test_basic_and_quoted_names(self):
        r = cs.parse_text('DEF:18 "Store TP"+6 Haste+4% "Magic Atk. Bonus"+35')
        self.assertEqual(r["stats"], {"DEF": 18, "Store TP": 6, "Haste": 4, "Magic Atk. Bonus": 35})

    def test_multiple_lines_and_multiword_names(self):
        r = cs.parse_text("Accuracy+50 Ranged Accuracy+50\nMagic Accuracy+50\nEvasion+100 Magic Evasion+100")
        self.assertEqual(r["stats"], {"Accuracy": 50, "Ranged Accuracy": 50, "Magic Accuracy": 50,
                                      "Evasion": 100, "Magic Evasion": 100})

    def test_unsigned_haste_with_percent(self):
        # Null Masque prints "Haste10%" with no plus sign.
        self.assertEqual(cs.parse_text('Haste10% "Regen"+3')["stats"], {"Haste": 10, "Regen": 3})

    def test_negative_values(self):
        r = cs.parse_text("STR+15 DEX-20\nDamage taken-10%\nEnmity-3\nStore TP-10")
        self.assertEqual(r["stats"], {"STR": 15, "DEX": -20, "Damage Taken": -10, "Enmity": -3, "Store TP": -10})

    def test_spell_interruption_is_always_a_reduction(self):
        self.assertEqual(cs.parse_text("Spell interruption rate down 7%")["stats"], {"Spell Interruption Rate": -7})
        self.assertEqual(cs.parse_text("Spell interruption rate down-10%")["stats"], {"Spell Interruption Rate": -10})

    def test_weapon_skill_rank_is_not_magic_accuracy(self):
        r = cs.parse_text("Magic Accuracy+40\nMagic Accuracy skill +255\nHand-to-Hand skill +242")
        self.assertEqual(r["stats"], {"Magic Accuracy": 40, "Magic Accuracy Skill": 255, "Hand-to-Hand Skill": 242})

    def test_dmg_and_delay_are_not_stats(self):
        r = cs.parse_text("DMG:+119 Delay:+84 Accuracy+10\nDMG:286 Delay:412")
        self.assertEqual(r["stats"], {"Accuracy": 10})

    def test_augment_spellings(self):
        for raw, key in [
            ('"Mag.Atk.Bns."+15', "Magic Atk. Bonus"), ("Mag. Acc.+15", "Magic Accuracy"),
            ('"Dbl.Atk."+3', "Double Attack"), ("Rng.Atk.+20", "Ranged Attack"),
            ("Phys. dmg. taken-10%", "Physical Damage Taken"), ("Breath dmg. taken -1%", "Breath Damage Taken"),
            ("TP Bonus +250", "TP Bonus"), ("Weapon skill damage +10%", "Weapon Skill Damage"),
        ]:
            self.assertIn(key, cs.parse_text(raw)["stats"], raw)

    def test_combined_augment_string(self):
        self.assertEqual(cs.parse_text("Accuracy+20 Attack+20")["stats"], {"Accuracy": 20, "Attack": 20})

    def test_pet_lines_are_sticky_in_descriptions(self):
        r = cs.parse_text('Accuracy+10\n"Store TP"+5\nPet: Accuracy+10\nRanged Accuracy+10\n"Store TP"+5')
        self.assertEqual(r["stats"], {"Accuracy": 10, "Store TP": 5})
        self.assertEqual(r["pet"], {"Accuracy": 10, "Ranged Accuracy": 10, "Store TP": 5})

    def test_pet_augment(self):
        r = cs.parse_text('Pet: "Mag.Atk.Bns."+29', pet_sticky=False)
        self.assertEqual((r["stats"], r["pet"]), ({}, {"Magic Atk. Bonus": 29}))

    def test_conditional_lines_stay_out_of_stats(self):
        r = cs.parse_text('DEF:10\nLatent effect: "Refresh"+1\nSet: Increases Accuracy')
        self.assertEqual(r["stats"], {"DEF": 10})
        self.assertEqual([c["condition"] for c in r["conditional"]], ["Latent effect", "Set"])
        self.assertEqual(r["conditional"][0]["stats"], {"Refresh": 1})

    def test_unity_ranking_uses_highest_value(self):
        r = cs.parse_text("Haste+9%\nUnity Ranking: Attack+10～15")
        self.assertEqual(r["stats"], {"Haste": 9, "Attack": 15})
        self.assertEqual(r["unity"], {"Attack": 15})
        self.assertEqual(r["conditional"], [])

    def test_unity_ranking_real_items(self):
        # Ghastly Tathlum +1 and Marin Staff +1
        self.assertEqual(cs.parse_text("MP+35 Magic Damage+11\nUnity Ranking: INT+2～6")["stats"],
                         {"MP": 35, "Magic Damage": 11, "INT": 6})
        self.assertEqual(cs.parse_text('"Fast Cast"+3%\nUnity Ranking: INT+10～15')["stats"],
                         {"Fast Cast": 3, "INT": 15})

    def test_right_ear_stats_are_slot_only(self):
        # Lethargy Earring +1
        r = cs.parse_text('Right ear: "Fast Cast"+8%\nEnhancing magic duration +8%')
        self.assertEqual(r["stats"], {"Enhancing Magic Duration": 8})
        self.assertEqual(r["slot_stats"], {"Right Ear": {"Fast Cast": 8}})

    def test_effective_stats_by_slot(self):
        p = cs.parse_item({"description": 'Right ear: "Fast Cast"+8%\nEnhancing magic duration +8%'})
        self.assertEqual(cs.effective_stats(p), {"Enhancing Magic Duration": 8})
        self.assertEqual(cs.effective_stats(p, "Left Ear"), {"Enhancing Magic Duration": 8})
        self.assertEqual(cs.effective_stats(p, "right ear"), {"Enhancing Magic Duration": 8, "Fast Cast": 8})

    def test_elemental_header_makes_next_line_conditional(self):
        r = cs.parse_text('"Fast Cast"+3%\nWind Elemental\n"Magic Atk. Bonus"+11')
        self.assertEqual(r["stats"], {"Fast Cast": 3})
        self.assertEqual(r["conditional"][0]["stats"], {"Magic Atk. Bonus": 11})

    def test_prose_numbers_are_ignored(self):
        r = cs.parse_text("1-15 based on distance to target\nOccasionally attacks twice or thrice")
        self.assertEqual((r["stats"], r["unknown"]), ({}, []))

    def test_mp_to_hp_conversion(self):
        self.assertEqual(cs.parse_text("DEF:20 VIT+10\nConverts 150 MP to HP")["stats"],
                         {"DEF": 20, "VIT": 10, "Convert MP to HP": 150})

    def test_unknown_names_are_reported_not_counted(self):
        r = cs.parse_text("Totally Made Up Stat+7")
        self.assertEqual(r["stats"], {})
        self.assertEqual(r["unknown"], ["Totally Made Up Stat+7"])


class ParseItem(unittest.TestCase):
    def test_description_and_augments_are_summed(self):
        # Ankou's Mantle (augmented)
        item = {
            "description": 'DEF:18\n"Last Resort" effect duration +15\n"Absorb" effect duration +10%',
            "augments": ["STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Phys. dmg. taken-10%"],
        }
        r = cs.parse_item(item)
        self.assertEqual(r["stats"]["STR"], 30)
        self.assertEqual(r["stats"]["DEF"], 18)
        self.assertEqual(r["stats"]["Physical Damage Taken"], -10)
        self.assertEqual(r["from_augments"], {"STR": 30, "Accuracy": 20, "Attack": 20,
                                              "Weapon Skill Damage": 10, "Physical Damage Taken": -10})

    def test_same_stat_in_description_and_augment_adds(self):
        # Carmine Finger Gauntlets +1: base MAB+30 plus augment MAB+12
        r = cs.parse_item({"description": '"Magic Atk. Bonus"+30', "augments": ['"Mag.Atk.Bns."+12']})
        self.assertEqual(r["stats"], {"Magic Atk. Bonus": 42})

    def test_no_description_no_augments(self):
        r = cs.parse_item({"name": "Mystery"})
        self.assertEqual(r["stats"], {})
        self.assertEqual(r["unresolved_augments"], 0)

    def test_unresolved_augments_are_counted_separately(self):
        r = cs.parse_item({"description": "", "augments": ["Mag. Acc.+14"],
                           "unresolved_augments": ["System: 1 ID: 1676 Val: 0"]})
        self.assertEqual(r["stats"], {"Magic Accuracy": 14})
        self.assertEqual(r["unresolved_augments"], 1)


class Canon(unittest.TestCase):
    def test_user_spellings(self):
        self.assertEqual(cs.canon("dbl atk"), "Double Attack")
        self.assertEqual(cs.canon("STORE TP"), "Store TP")
        self.assertEqual(cs.canon("mab"), "Magic Atk. Bonus")
        self.assertIsNone(cs.canon("nonsense"))


if __name__ == "__main__":
    unittest.main()
