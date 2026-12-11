"""Offline regression checks for the shipped Survival scripts. Run with python -B test/test_survival_flow.py."""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


def body(script, function):
    match = re.search(r"^" + function + r"\(.*?^}", script, re.M | re.S)
    assert match, function
    return match[0]


game = (ROOT / "gsc/2614.gsc").read_text()
menu = (ROOT / "tools/settings.py").read_text()


class Flow(unittest.TestCase):
    def test_wave_end_sound_and_self_revive_damage(self):
        self.assertIn('playsound( "ui_pip_on_hud_right" )', body(game, "logic"))
        self.assertIn("self thread self_revive();", body(game, "health_think"))
        sr = body(game, "self_revive")
        self.assertIn("allowstand( 0 )", sr)
        self.assertIn("self.ignoreme = 0;", sr)
        self.assertIn("self _meth_80CB( 0 );", sr)

    def test_countdown_sounds_and_resistance(self):
        r = body(game, "rest")
        self.assertIn("last_beep", r)
        self.assertIn('playsound( "helmet_critical_beep" )', r)
        self.assertNotIn("playlocalsound", game)
        roles = body(game, "roles")
        for name, minimum in (("recruit", 115), ("regular", 180), ("hardened", 280), ("elite", 420), ("heavy", 1400)):
            m = re.search(r'role\(\s*"' + name + r'",\s*"[^"]+",\s*\d+,\s*\d+,\s*\d+,\s*(\d+),', roles)
            self.assertIsNotNone(m, name)
            self.assertGreaterEqual(int(m.group(1)), minimum, name)
        self.assertIn("guy.health * 1.6", body(game, "one"))

    def test_playable_classic_waves(self):
        f = body(game, "classic_wave")
        self.assertIn('level.role == "enemy"', f)
        import ast
        selections = re.findall(r"repeats = (\d+);\s+rows = (\[.*?\]);", f, re.S)
        self.assertEqual(len(selections), 4)
        for (length, values), total, repeat, wave30 in zip(selections, (26, 27, 21, 22), (4, 6, 4, 6), (26, 24, 18, 18)):
            rows = ast.literal_eval(values)
            self.assertEqual((len(rows), int(length)), (total, repeat))
            self.assertEqual(total - repeat + (29 - total) % repeat + 1, wave30)
            for row in rows:
                self.assertEqual(len(row), 10)
                self.assertGreater(sum(row[1:9]), 0)
        tier1 = ast.literal_eval(selections[0][1])
        self.assertEqual(tier1[5][1:9], [0, 0, 0, 0, 0, 0, 0, 2])
        self.assertEqual(tier1[25][7:9], [3, 0])

    def test_classic(self):
        self.assertIn('"sv_preset"', menu)
        self.assertIn('option( "preset"', game)
        self.assertIn('level.set["cash"] = 0', game)
        self.assertIn("terminal_unlock", body(game, "use_think"))
        self.assertIn("classic_wave(", body(game, "run_wave"))
        self.assertIn("35 SECONDS", menu)
        self.assertNotIn("Hold F and V", menu)

    def test_guard_in_both_phases(self):
        self.assertIn("thread recover_stragglers()", body(game, "run_wave"))
        self.assertNotIn("quiet > 60000", body(game, "run_wave"))
        self.assertIn("m_gone", body(game, "paid"))
        guard = body(game, "recover_stragglers")
        for key in ("reachable(", "m_progress", "m_relocated", "m_hit", "distance"):
            self.assertIn(key, guard)

    def test_theme_and_cancel(self):
        self.assertIn("wanted( it )", body(game, "wave_theme"))
        self.assertIn("wanted( it )", body(game, "pick").split("list = [];")[0])
        self.assertIn('level endon( "wave_done" )', body(game, "boss_wave"))
        self.assertIn('level notify( "wave_done" )', body(game, "logic"))

    def test_ready(self):
        self.assertIn("level.next = 5", body(game, "rest"))
        self.assertIn("level.can_ready", body(game, "ready_wait"))


if __name__ == "__main__":
    unittest.main()
