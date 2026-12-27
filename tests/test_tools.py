import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).parent.parent
sys.path.insert(0, str(ROOT / "tools"))
from check_content import check
from pr_report import report


class CheckContent(unittest.TestCase):
    def setUp(self):
        self.root = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.root)
        for area in ("city", "missions", "characters"):
            shutil.copytree(ROOT / area, self.root / area)

    def errors_after(self, file, **changes):
        path = self.root / file
        path.write_text(json.dumps({**json.loads(path.read_text()), **changes}))
        return "\n".join(check(self.root)[0])

    def test_repository_is_valid(self):
        self.assertEqual(check(self.root)[0], [])

    def test_mission_mistakes(self):
        file = "missions/jug2/first-coffee/mission.json"
        self.assertIn("unknown character", self.errors_after(file, giver="nobody"))
        self.assertIn("step 1 type", self.errors_after(file, giver="barista", steps=[{"type": "fly"}]))
        self.assertIn("id must be", self.errors_after(file, id="other"))
        self.assertIn("missing or wrong type", self.errors_after(file, title="x"))

    def test_mission_details(self):
        file = "missions/jug2/first-coffee/mission.json"
        text = {"hr": "Kreni", "en": "Go"}
        good = {"type": "go_to", "target": [1, 2], "text": text}
        self.assertEqual("", self.errors_after(file, steps=[good]))
        for change, problem in (
            ({"text": {"hr": "Kreni"}}, "text in hr and en"),
            ({"target": [1]}, "needs target"),
            ({"time_limit": 0}, "time_limit"),
            ({"say": ["hi"]}, "say must be"),
            ({"type": "talk_to", "character": "main-character"}, "no position"),
        ):
            self.assertIn(problem, self.errors_after(file, steps=[{**good, **change}]))
        self.assertIn("reward money", self.errors_after(file, steps=[good], reward={"money": 10**6}))

    def test_character_details(self):
        file = "characters/barista/character.json"
        self.assertIn("needs position", self.errors_after(file, position=None))
        self.assertIn("color must", self.errors_after(file, position=[1, 1], color="red"))
        self.assertIn("same folder", self.errors_after(file, color="#ffffff", scene="../x.tscn"))

    def test_real_people_and_missing_scene(self):
        self.assertIn("fictional", self.errors_after("characters/barista/character.json", fictional=False))
        self.assertIn("does not exist", self.errors_after("city/jug2/kvart.json", scene="no.tscn"))

    def test_script_hidden_in_scene(self):
        (self.root / "city/jug2/x.tscn").write_text('[sub_resource type="GDScript" id="1"]')
        self.assertIn("own .gd file", "\n".join(check(self.root)[0]))

    def test_broken_and_misplaced_json(self):
        (self.root / "characters/barista/character.json").write_text("{")
        (self.root / "missions/jug2/stray.json").write_text("{}")
        text = "\n".join(check(self.root)[0])
        self.assertIn("not valid JSON", text)
        self.assertIn("expected place", text)


def changed(name, status="added"):
    return {"filename": name, "status": status}


class PrReport(unittest.TestCase):
    def test_single_mission_is_simple(self):
        text = report([changed("missions/retfala/race/mission.json")], "success", "https://x/pr-1/")
        self.assertIn("Stays inside one part", text)
        self.assertIn("retfala / race", text)

    def test_code_in_content_is_flagged(self):
        self.assertIn("Contains code", report([changed("city/jug2/tram.gd")], "success", ""))

    def test_ai_instructions_are_flagged(self):
        for name in ("AGENTS.md", "city/retfala/CLAUDE.md", "missions/jug2/x/.claude/settings.json"):
            self.assertIn("instructions for AI", report([changed(name)], "success", ""))
        self.assertNotIn("instructions for AI", report([changed("city/jug2/a.png")], "success", ""))

    def test_risky_change_is_flagged(self):
        text = report([changed("core/main.gd", "removed"), changed("city/jug2/kvart.json")], "failure", "https://x")
        for part in ("Checks failed", "every kvart", "more than one part", "Deletes 1"):
            self.assertIn(part, text)
        self.assertNotIn("Play it", text)

    def test_move_out_of_core_is_flagged(self):
        moved = {"filename": "city/jug2/a.gd", "previous_filename": "core/a.gd", "status": "renamed"}
        self.assertIn("every kvart", report([moved], "success", ""))

    def test_file_names_cannot_inject(self):
        text = report([changed("characters/@all|[x](y)/a.png")], "success", "")
        self.assertNotIn("@all", text)
        self.assertNotIn("](", text)


if __name__ == "__main__":
    unittest.main()
