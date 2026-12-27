#!/usr/bin/env python3
"""Checks every kvart, mission and character file. Run: python3 tools/check_content.py"""
import json
import re
import sys
from pathlib import Path

STEP_TYPES = {"go_to": "target", "talk_to": "character", "drive_to": "target", "collect": "item"}
FIELDS = {
    "city": {"id": str, "name": str, "status": str, "maintainer": str, "scene": str, "origin": list},
    "missions": {"id": str, "title": dict, "kvart": str, "giver": str, "steps": list, "reward": dict, "authors": list},
    "characters": {"id": str, "name": str, "role": str, "kvart": str, "fictional": bool},
}
FILES = {"city": "*/kvart.json", "missions": "*/*/mission.json", "characters": "*/character.json"}
MAX_FILE_MB = 25


def is_point(value):
    return isinstance(value, list) and len(value) == 2 and all(type(n) in (int, float) for n in value)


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
            wanted = f"{folder.parent.name}.{folder.name}" if area == "missions" else folder.name
            if data["id"] != wanted or not re.fullmatch(r"[a-z0-9.-]+", wanted):
                errors.append(f"{name}: id must be \"{wanted}\" (lowercase, digits and dashes)")
            found[area][wanted] = (name, data)

    for name, kvart in found["city"].values():
        if kvart["status"] not in ("open", "active"):
            errors.append(f"{name}: status must be open or active")
        if not is_point(kvart["origin"]):
            errors.append(f"{name}: origin must be [x, z] in metres")
        if kvart["scene"] and not (root / name).parent.joinpath(kvart["scene"]).is_file():
            errors.append(f"{name}: scene {kvart['scene']} does not exist")
        if kvart["status"] == "active" and not (kvart["scene"] and kvart["maintainer"]):
            errors.append(f"{name}: an active kvart needs a scene and a maintainer")
    for name, character in found["characters"].values():
        if character["kvart"] not in found["city"]:
            errors.append(f"{name}: unknown kvart {character['kvart']}")
        if not character["fictional"]:
            errors.append(f"{name}: characters must be fictional, not real people")
    for name, mission in found["missions"].values():
        if mission["kvart"] != Path(name).parts[1]:
            errors.append(f"{name}: kvart must match its folder")
        if mission["kvart"] not in found["city"]:
            errors.append(f"{name}: unknown kvart {mission['kvart']}")
        if mission["giver"] not in found["characters"]:
            errors.append(f"{name}: unknown character {mission['giver']}")
        if not all(mission["title"].get(lang) for lang in ("hr", "en")):
            errors.append(f"{name}: title needs hr and en")
        if not mission["steps"]:
            errors.append(f"{name}: needs at least one step")
        for number, step in enumerate(mission["steps"], 1):
            kind = step.get("type") if isinstance(step, dict) else None
            if kind not in STEP_TYPES:
                errors.append(f"{name}: step {number} type must be one of {', '.join(STEP_TYPES)}")
                continue
            value = step.get(STEP_TYPES[kind])
            if STEP_TYPES[kind] == "target" and not is_point(value):
                errors.append(f"{name}: step {number} needs target [x, z]")
            elif kind == "talk_to" and value not in found["characters"]:
                errors.append(f"{name}: step {number} has unknown character {value}")
            elif kind == "collect" and not value:
                errors.append(f"{name}: step {number} needs an item")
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
