import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import check_structure
from check_content import check
from pr_report import report


class CheckContent(unittest.TestCase):
    def setUp(self):
        self.root = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.root)
        for area in ("city", "places", "missions", "characters"):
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

    def test_place_details(self):
        file = "places/jug2/bus-stop/place.json"
        good = {"shape": "box", "size": [1, 1, 1], "at": [0, 0, 0], "color": "#ffffff"}
        self.assertEqual("", self.errors_after(file, parts=[good]))
        for change, problem in (
            ({"shape": "car"}, "shape must"),
            ({"size": [1, 0, 1]}, "size must"),
            ({"at": [0, 0]}, "at must"),
            ({"color": "red"}, "color must"),
            ({"shape": "sign"}, "a sign needs text"),
        ):
            self.assertIn(problem, self.errors_after(file, parts=[{**good, **change}]))
        self.assertIn("1 to 60 parts", self.errors_after(file, parts=[good] * 61))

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
    def risk(self, *files, result="success", by_owner=False):
        return report(list(files), result, "https://x/pr-1/", by_owner).split("risk:")[1].split()[0]

    def test_new_mission_with_its_character_is_low_risk(self):
        files = [changed("missions/retfala/race/mission.json"), changed("characters/ana/character.json"), changed("CREDITS.md", "modified")]
        self.assertEqual("low", self.risk(*files))
        self.assertIn("https://x/pr-1/?mission=retfala.race\n", report(files, "success", "https://x/pr-1/"))

    def test_play_link_for_a_kvart(self):
        self.assertIn("?kvart=jug2\n", report([changed("city/jug2/jug2.tscn", "modified")], "success", "https://x/"))

    def test_new_place_is_low_risk(self):
        file = changed("places/retfala/park/place.json")
        self.assertEqual("low", self.risk(file))
        self.assertIn("?kvart=retfala\n", report([file], "success", "https://x/"))

    def test_failed_checks_are_high_risk_without_play_link(self):
        text = report([changed("city/jug2/kvart.json")], "failure", "https://x")
        self.assertIn("risk:high", text)
        self.assertNotIn("Play it:", text)

    def test_shared_parts_are_only_for_the_owner(self):
        for name in ("core/main.gd", "tools/check_content.py", ".github/workflows/check.yml", "web/ai.js", "AGENTS.md"):
            self.assertEqual("high", self.risk(changed(name)), name)
            self.assertEqual("medium", self.risk(changed(name), by_owner=True), name)

    def test_medium_risks(self):
        for files in (
            [changed("city/jug2/tram.gd")],
            [changed("missions/jug2/a/mission.json"), changed("missions/jug2/b/mission.json")],
            [changed("missions/jug2/a/mission.json"), changed("city/jug2/jug2.tscn", "modified")],
            [changed("characters/barista/character.json", "modified")],
            [changed("city/jug2/old.tscn", "removed")],
            [changed("city/retfala/CLAUDE.md")],
            [changed("missions/jug2/x/.claude/settings.json")],
        ):
            self.assertEqual("medium", self.risk(*files), files)

    def test_move_out_of_core_is_flagged(self):
        moved = {"filename": "city/jug2/a.gd", "previous_filename": "core/a.gd", "status": "renamed"}
        self.assertEqual("high", self.risk(moved))

    def test_file_names_cannot_inject(self):
        text = report([changed("characters/@all|[x](y)/a.png"), changed("missions/a/--> risk:low/mission.json")], "success", "https://x/")
        self.assertNotIn("@all", text)
        self.assertNotIn("](", text)
        self.assertEqual(1, text.count("risk:"))


class CheckStructure(unittest.TestCase):
    GOOD = "class_name {name}\nextends Node\n## What it is for.\n\n\n{body}\n"

    def problems(self, file, body="", name=None):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            shutil.copytree(ROOT / "core", root / "core")
            path = root / file
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(self.GOOD.format(name=name, body=body) if name else body, encoding="utf-8")
            return "\n".join(check_structure.check(root))

    def test_repository_is_clean(self):
        self.assertEqual([], check_structure.check(ROOT))

    def test_good_script_passes(self):
        self.assertEqual("", self.problems("core/ui/phone_screen.gd", "var mission: MissionData", "PhoneScreen"))
        self.assertEqual("", self.problems("core/ui/phone_screen.gd", "# see World and get_parent()", "PhoneScreen"))

    def test_scenes_and_resources_need_a_uid(self):
        for kind, file in (("gd_scene", "core/ui/phone.tscn"), ("gd_resource type=\"Theme\"", "core/ui/phone.tres")):
            self.assertEqual("", self.problems(file, f'[{kind} format=3 uid="uid://a"]', None))
            self.assertIn("has no uid", self.problems(file, f"[{kind} format=3]", None))

    def test_messy_scripts_are_caught(self):
        for file, body, name, expected in (
            ("core/ui/phone.gd", "var world: World", "Phone", "must not use core/world/"),
            ("core/ui/phone.gd", "var x := load('res://core/player/player.tscn')", "Phone", "must not use core/player/"),
            ("core/ui/phone.gd", "var x := get_parent()", "Phone", "line 6 reaches up the scene tree"),
            ("core/ui/phone.gd", 'var x := $"../Player"', "Phone", "reaches up the scene tree"),
            ("core/ui/phone.gd", 'var x := get_node("/root/Main")', "Phone", "fixed node path"),
            ("core/ui/phone.gd", '@warning_ignore("unused_variable")', "Phone", "hides a warning"),
            ("core/ui/phone.gd", "var x := JavaScriptBridge", "Phone", "Only core/platform/"),
            ("core/ui/phone.gd", "\n" * 300, "Phone", "longer than 250 lines"),
            ("core/ui/telephone.gd", "", "Phone", "must be called phone.gd"),
            ("core/ui/phone.gd", "extends Node", None, "needs a class_name"),
            ("core/utils/phone.gd", "", "Phone", "A new part is Ivan's decision"),
            ("core/phone.gd", "", "Phone", "A new part is Ivan's decision"),
            ("missions/jug2/x/phone.gd", "", "Phone", "Content folders hold only content"),
            ("city/jug2/a.tscn", '[ext_resource type="Script" path="res://x.gd"]', None, "runs a script"),
            ("city/jug2/a.tscn", '[sub_resource type="GDScript" id="1"]', None, "script inside the scene"),
            ("addons/x/plugin.cfg", "", None, "plugins need an agreed issue"),
            ("core/ui/Phone.gd", "", "Phone", "small letters"),
        ):
            with self.subTest(expected=expected, body=body[:40]):
                self.assertIn(expected, self.problems(file, body, name))

    def test_settings_stay_strict(self):
        settings = (ROOT / "project.godot").read_text(encoding="utf-8")
        for changed_settings, expected in (
            (settings + "\n[autoload]\n\nGame=\"*res://x.gd\"\n", "autoload"),
            (settings.replace("untyped_declaration=2", "untyped_declaration=0"), "untyped_declaration weaker"),
            (settings.replace("gdscript/warnings/", "gdscript/other/"), "every GDScript warning"),
        ):
            self.assertIn(expected, "\n".join(check_structure.settings_problems(changed_settings)))


class Roles(unittest.TestCase):
    def test_roles_are_for_one_kvart_and_keep_the_owner(self):
        lines = (ROOT / ".github/CODEOWNERS").read_text(encoding="utf-8").splitlines()
        rules = [line.split() for line in lines if line.strip() and not line.startswith("#")]
        self.assertEqual(["*", "@ivanaidevelopment"], rules[0])
        kvarts = {path.name for path in (ROOT / "city").iterdir()}
        for path, *owners in rules[1:]:
            area, kvart = path.strip("/").split("/")
            self.assertIn(area, ("missions", "places"))
            self.assertIn(kvart, kvarts)
            self.assertEqual("@ivanaidevelopment", owners[0])
        self.assertEqual(len(rules), len({rule[0] for rule in rules}), "a folder is listed twice")


class Website(unittest.TestCase):
    def test_every_kvart_can_be_chosen(self):
        page = (ROOT / "web/project.js").read_text(encoding="utf-8")
        for file in (ROOT / "city").glob("*/kvart.json"):
            kvart = json.loads(file.read_text(encoding="utf-8"))
            self.assertRegex(page, rf'"?{kvart["id"]}"?: "{kvart["name"]}"')


if __name__ == "__main__":
    unittest.main()
