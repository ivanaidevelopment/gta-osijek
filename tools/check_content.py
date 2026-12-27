#!/usr/bin/env python3
"""Checks every kvart, mission and character file. Run: python3 tools/check_content.py"""
import json
import re
import sys
from pathlib import Path

STEP_TYPES = ("go_to", "talk_to", "collect")
MAX_REWARD = 1000
SHAPES = ("box", "roof", "cylinder", "cone", "ball", "sign")
MAX_PARTS = 60
COLOR = re.compile(r"#[0-9a-fA-F]{6}")
FIELDS = {
    "city": {"id": str, "name": str, "status": str, "maintainer": str, "scene": str, "origin": list},
    "missions": {"id": str, "title": dict, "kvart": str, "giver": str, "steps": list, "reward": dict, "authors": list},
    "places": {"id": str, "name": dict, "kvart": str, "position": list, "parts": list, "authors": list},
    "characters": {"id": str, "name": str, "role": str, "kvart": str, "fictional": bool},
}
FILES = {"city": "*/kvart.json", "missions": "*/*/mission.json", "places": "*/*/place.json", "characters": "*/character.json"}
MAX_FILE_MB = 25


def is_point(value):
    return isinstance(value, list) and len(value) == 2 and all(type(n) in (int, float) for n in value)


def is_text(value):
    return isinstance(value, dict) and all(isinstance(value.get(lang), str) and value[lang].strip() for lang in ("hr", "en"))


def is_lines(value):
    return isinstance(value, list) and all(is_text(line) for line in value)


def is_number(value, low, high):
    return type(value) in (int, float) and low <= value <= high


def scene_problem(folder, scene):
    if not isinstance(scene, str) or not re.fullmatch(r"[a-z0-9_-]+\.tscn", scene):
        return "scene must be a .tscn file name in the same folder"
    return "" if (folder / scene).is_file() else f"scene {scene} does not exist"


def step_problems(step, characters):
    if not isinstance(step, dict) or step.get("type") not in STEP_TYPES:
        return [f"type must be one of {', '.join(STEP_TYPES)}"]
    problems = []
    if not is_text(step.get("text")):
        problems.append("needs text in hr and en")
    if step["type"] == "talk_to":
        if step.get("character") not in characters:
            problems.append(f"has unknown character {step.get('character')}")
        elif not is_point(characters[step["character"]][1].get("position")):
            problems.append("talks to a character that has no position")
    elif not is_point(step.get("target")):
        problems.append("needs target [x, z]")
    if step["type"] == "collect" and not step.get("item"):
        problems.append("needs an item")
    if "say" in step and not is_lines(step["say"]):
        problems.append("say must be a list of lines with hr and en")
    if "time_limit" in step and not is_number(step["time_limit"], 5, 600):
        problems.append("time_limit must be 5 to 600 seconds")
    return problems


def part_problems(part):
    if not isinstance(part, dict) or part.get("shape") not in SHAPES:
        return [f"shape must be one of {', '.join(SHAPES)}"]
    problems = []
    size, at = part.get("size"), part.get("at")
    if not (isinstance(size, list) and len(size) == 3 and all(is_number(n, 0.05, 200) for n in size)):
        problems.append("size must be [width, height, depth], each 0.05 to 200 metres")
    if not (isinstance(at, list) and len(at) == 3 and all(is_number(n, -200, 200) for n in at)):
        problems.append("at must be [x, height above ground, z]")
    if not COLOR.fullmatch(str(part.get("color"))):
        problems.append("color must look like #8c5a3c")
    if not is_number(part.get("turn", 0), -360, 360):
        problems.append("turn must be degrees")
    if not isinstance(part.get("solid", True), bool):
        problems.append("solid must be true or false")
    if part["shape"] == "sign" and not (isinstance(part.get("text"), str) and 0 < len(part["text"]) <= 40):
        problems.append("a sign needs text of 1 to 40 letters")
    return problems


def check(root):
    root = Path(root)
    errors, found = [], {area: {} for area in FIELDS}
    for area, pattern in FILES.items():
        expected = set((root / area).glob(pattern))
        for path in sorted((root / area).rglob("*.json")):
            name = path.relative_to(root).as_posix()
            if path not in expected:
                errors.append(f"{name}: not in the expected place ({area}/{pattern})")
                continue
            try:
                data = json.loads(path.read_text(encoding="utf-8"))
            except ValueError as error:
                errors.append(f"{name}: not valid JSON ({error})")
                continue
            if not isinstance(data, dict):
                errors.append(f"{name}: must be a JSON object")
                continue
            bad = [key for key, kind in FIELDS[area].items() if not isinstance(data.get(key), kind)]
            if bad:
                errors.append(f"{name}: missing or wrong type: {', '.join(bad)}")
                continue
            folder = path.parent
            wanted = f"{folder.parent.name}.{folder.name}" if area in ("missions", "places") else folder.name
            if data["id"] != wanted or not re.fullmatch(r"[a-z0-9.-]+", wanted):
                errors.append(f"{name}: id must be \"{wanted}\" (lowercase, digits and dashes)")
            found[area][wanted] = (name, data)

    for name, kvart in found["city"].values():
        if kvart["status"] not in ("open", "active"):
            errors.append(f"{name}: status must be open or active")
        if not is_point(kvart["origin"]):
            errors.append(f"{name}: origin must be [x, z] in metres")
        if kvart["scene"] and scene_problem((root / name).parent, kvart["scene"]):
            errors.append(f"{name}: {scene_problem((root / name).parent, kvart['scene'])}")
        if kvart["status"] == "active" and not (kvart["scene"] and kvart["maintainer"]):
            errors.append(f"{name}: an active kvart needs a scene and a maintainer")
    for name, character in found["characters"].values():
        if character["kvart"] not in found["city"]:
            errors.append(f"{name}: unknown kvart {character['kvart']}")
        if not character["fictional"]:
            errors.append(f"{name}: characters must be fictional, not real people")
        if character["role"] != "player" and not is_point(character.get("position")):
            errors.append(f"{name}: needs position [x, z] inside its kvart")
        if "color" in character and not COLOR.fullmatch(str(character["color"])):
            errors.append(f"{name}: color must look like #8c5a3c")
        if "scene" in character and scene_problem((root / name).parent, character["scene"]):
            errors.append(f"{name}: {scene_problem((root / name).parent, character['scene'])}")
    for name, place in found["places"].values():
        if place["kvart"] != Path(name).parts[1] or place["kvart"] not in found["city"]:
            errors.append(f"{name}: kvart must match its folder and exist")
        if not is_text(place["name"]):
            errors.append(f"{name}: name needs hr and en")
        if not is_point(place["position"]):
            errors.append(f"{name}: position must be [x, z] inside its kvart")
        if not is_number(place.get("turn", 0), -360, 360):
            errors.append(f"{name}: turn must be degrees")
        if not 1 <= len(place["parts"]) <= MAX_PARTS:
            errors.append(f"{name}: needs 1 to {MAX_PARTS} parts")
        for number, part in enumerate(place["parts"], 1):
            errors += [f"{name}: part {number} {problem}" for problem in part_problems(part)]
    for name, mission in found["missions"].values():
        if mission["kvart"] != Path(name).parts[1]:
            errors.append(f"{name}: kvart must match its folder")
        if mission["kvart"] not in found["city"]:
            errors.append(f"{name}: unknown kvart {mission['kvart']}")
        if mission["giver"] not in found["characters"]:
            errors.append(f"{name}: unknown character {mission['giver']}")
        elif not is_point(found["characters"][mission["giver"]][1].get("position")):
            errors.append(f"{name}: the giver has no position")
        if "intro" in mission and not is_lines(mission["intro"]):
            errors.append(f"{name}: intro must be a list of lines with hr and en")
        if not is_number(mission["reward"].get("money"), 0, MAX_REWARD):
            errors.append(f"{name}: reward money must be 0 to {MAX_REWARD}")
        if not is_text(mission["title"]):
            errors.append(f"{name}: title needs hr and en")
        if not mission["steps"]:
            errors.append(f"{name}: needs at least one step")
        for number, step in enumerate(mission["steps"], 1):
            errors += [f"{name}: step {number} {problem}" for problem in step_problems(step, found["characters"])]
    for path in root.rglob("*"):
        parts = path.relative_to(root).parts
        if parts[0] not in (".git", ".godot", "build") and path.is_file() and path.stat().st_size > MAX_FILE_MB * 2**20:
            errors.append(f"{'/'.join(parts)}: larger than {MAX_FILE_MB} MB")
        if path.suffix in (".tscn", ".tres") and parts[0] != ".godot" and 'type="GDScript"' in path.read_text(encoding="utf-8", errors="replace"):
            errors.append(f"{'/'.join(parts)}: keep scripts in their own .gd file so they can be reviewed")
    return errors, {area: len(items) for area, items in found.items()}


if __name__ == "__main__":
    problems, counts = check(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).parent.parent)
    print("\n".join(f"ERROR {p}" for p in problems) or f"OK {counts}")
    sys.exit(bool(problems))
