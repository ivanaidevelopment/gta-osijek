#!/usr/bin/env python3
"""Checks that the code keeps the structure of docs/ARCHITECTURE.md.

Run: python3 tools/check_structure.py
Every message says what is wrong and what to do instead.
"""
import re
import sys
from pathlib import Path

# What each part of core/ may use. A part can always use itself.
# Adding a line here is a decision for Ivan, not a way to make a check pass.
MAY_USE = {
    "content": set(),
    "platform": set(),
    "player": set(),
    "progress": set(),
    "world": {"content"},
    "missions": {"content", "progress"},
    "ui": {"content", "missions"},
    "main": {"content", "platform", "player", "progress", "world", "missions", "ui"},
}
CONTENT_FOLDERS = ("city", "missions", "places", "characters")
CODE_FOLDERS = ("core", "tests", "tools")
SKIPPED_FOLDERS = {".git", ".godot", "build"}
MAX_LINES = 250

FORBIDDEN = (
    (r"""["']/root\b""", "reaches for a fixed node path. Let core/main/main.gd pass the node in"),
    (r"""\$"?%?\.\.|get_node(_or_null)?\(\s*["']\.\.|\bget_parent\(|\bget_tree\(\)\.(root|current_scene)\b""",
     "reaches up the scene tree. Emit a signal, or let the parent pass the node in"),
    (r"@warning_ignore", "hides a warning. Fix the cause instead"),
    (r"\bset_script\(|\bGDScript\.new\(|\bExpression\.new\(", "builds code while the game runs"),
    (r"\bOS\.(execute|create_process|shell_open)\b", "starts something outside the game"),
    (r"\b(HTTPRequest|HTTPClient|WebSocketPeer|StreamPeerTCP)\b", "uses the network, which needs an agreed issue"),
)


def without_comments(source):
    """Blanks comments, so that rules look only at code. Keeps line numbers."""
    pattern = re.compile(r'"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|#[^\n]*')
    return pattern.sub(lambda match: "" if match[0].startswith("#") else match[0], source)


def snake_case(name):
    return re.sub(r"(?<=[a-z0-9])(?=[A-Z])|(?<=[A-Z])(?=[A-Z][a-z])", "_", name).lower()


def project_files(root):
    for path in sorted(root.rglob("*")):
        relative = path.relative_to(root)
        if path.is_file() and not SKIPPED_FOLDERS & set(relative.parts):
            yield path, relative


def part_of(relative):
    """The part of core/ a file belongs to, or None outside core/."""
    parts = relative.parts
    return parts[1] if parts[0] == "core" and len(parts) > 2 else None


def script_problems(relative, source):
    code = without_comments(source)
    problems = []
    if relative.parts[0] not in CODE_FOLDERS:
        problems.append("scripts belong in core/, tests/ or tools/. Content folders hold only content")
    if relative.parts[0] == "core":
        class_name = re.search(r"^class_name (\w+)", code, re.M)
        if not class_name:
            problems.append("needs a class_name, so that others can use it with its type")
        elif snake_case(class_name[1]) != relative.stem:
            problems.append(f"must be called {snake_case(class_name[1])}.gd, like its class {class_name[1]}")
        for pattern, reason in FORBIDDEN:
            for match in re.finditer(pattern, code):
                problems.append(f"line {code[:match.start()].count(chr(10)) + 1} {reason}")
        if "JavaScriptBridge" in code and part_of(relative) != "platform":
            problems.append("talks to the web page. Only core/platform/ does that")
    if not re.search(r"^## ", source, re.M):
        problems.append("needs a ## comment under extends that says what the script is for")
    if source.count("\n") > MAX_LINES:
        problems.append(f"is longer than {MAX_LINES} lines. Split it by responsibility")
    return problems


def used_parts(source, classes):
    """The parts of core/ that a script or scene uses, by class name or path."""
    code = without_comments(source)
    in_strings = set(re.findall(r"res://core/(\w+)/", code))
    words = set(re.findall(r"\b[A-Z]\w*\b", re.sub(r'"[^"\n]*"', '""', code)))
    return in_strings | {classes[word] for word in words if word in classes}


def dependency_problems(relative, source, classes):
    part = part_of(relative)
    if part not in MAY_USE:
        return []
    return [f"core/{part}/ must not use core/{other}/. Connect them in core/main/main.gd with a signal"
            for other in sorted(used_parts(source, classes) - MAY_USE[part] - {part})]


def scene_problems(relative, source):
    problems = []
    if re.search(r'type="GDScript"|script/source', source):
        problems.append("has a script inside the scene. Save it as its own .gd file")
    if relative.parts[0] in CONTENT_FOLDERS and re.search(r'type="Script"', source):
        problems.append("runs a script. Scenes of kvarts and characters hold only looks and collisions")
    if relative.parts[0] == "core" and not re.search(r'^\[gd_(scene|resource) [^\]]*uid="uid://', source, re.M):
        problems.append("has no uid. Save it once in the Godot editor")
    return problems


def settings_problems(source):
    problems = []
    if re.search(r"^\[autoload\]", source, re.M):
        problems.append("adds an autoload. Create the object in core/main/main.gd and pass it to who needs it")
    if re.search(r"^\[editor_plugins\]", source, re.M):
        problems.append("turns on a plugin, which needs an agreed issue")
    for name, level in re.findall(r"^gdscript/warnings/(\w+)=(\w+)", source, re.M):
        if level != "2":
            problems.append(f"makes the warning {name} weaker. Fix the code instead")
    if len(re.findall(r"^gdscript/warnings/\w+=2", source, re.M)) < 40:
        problems.append("no longer treats every GDScript warning as an error")
    return problems


def check(root):
    root = Path(root)
    texts = {}
    problems = []
    for path, relative in project_files(root):
        if relative.parts[0] in ("core", "tests") and relative.as_posix() != relative.as_posix().lower():
            problems.append(f"{relative}: file and folder names use small letters, like mission_runner.gd")
        if relative.parts[0] == "core" and part_of(relative) not in MAY_USE:
            problems.append(f"{relative}: core/ has these parts: {', '.join(MAY_USE)}. A new part is Ivan's decision")
        if relative.parts[0] == "addons":
            problems.append(f"{relative}: plugins need an agreed issue")
        if path.suffix in (".gd", ".tscn", ".tres", ".cs"):
            texts[relative] = path.read_text(encoding="utf-8")
    classes = {}
    for relative, source in texts.items():
        name = re.search(r"^class_name (\w+)", source, re.M)
        if name and part_of(relative):
            classes[name[1]] = part_of(relative)
    for relative, source in texts.items():
        found = dependency_problems(relative, source, classes)
        if relative.suffix == ".gd":
            found += script_problems(relative, source)
        elif relative.suffix == ".cs":
            found.append("is C#, which cannot run in the browser version")
        else:
            found += scene_problems(relative, source)
        problems += [f"{relative.as_posix()}: {problem}" for problem in found]
    settings = root / "project.godot"
    if settings.is_file():
        problems += [f"project.godot: {problem}" for problem in settings_problems(settings.read_text(encoding="utf-8"))]
    return problems


def main():
    problems = check(Path(__file__).resolve().parent.parent)
    for problem in problems:
        print(f"STRUCTURE PROBLEM {problem}")
    if not problems:
        print("STRUCTURE_OK")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
