#!/usr/bin/env python3
"""Turns the list of files changed in a pull request into one short review card.

Usage: pr_report.py FILES_JSON CHECK_RESULT PLAY_URL AUTHOR OWNER
FILES_JSON is the GitHub API answer for /pulls/N/files (a list, or a list of pages).
"""
import json
import re
import sys

AREAS = {"city": "City", "missions": "Mission", "places": "Place", "characters": "Character", "core": "Core game"}
MAX_SHOWN = 15
RISKS = {"low": "🟢 Low risk", "medium": "🟡 Look before approving", "high": "🔴 Don't approve yet"}
AI_FILES = re.compile(r"(^|/)(AGENTS|CLAUDE|GEMINI)[^/]*\.md$|(^|/)\.(claude|cursor|gemini|codex)/|(^|/)(\.cursorrules|\.mcp\.json|copilot-instructions\.md)$", re.I)


def classify(path):
    parts = path.split("/")
    if parts[0] == "city" and len(parts) > 2:
        return "City", parts[1]
    if parts[0] in ("missions", "places") and len(parts) > 3:
        return AREAS[parts[0]], f"{parts[1]} / {parts[2]}"
    if parts[0] == "characters" and len(parts) > 2:
        return "Character", parts[1]
    if path == "CREDITS.md":
        return "Credits", ""
    return AREAS.get(parts[0], "Project setup"), ""


def clean(text):
    """File names come from strangers: keep them from acting as Markdown or mentions."""
    return re.sub(r"[^\w./ -]", "?", text)


def start_link(files):
    """Lets the play link begin at the new mission or in the changed kvart."""
    missions, kvarts = set(), set()
    for item in files:
        parts = item["filename"].split("/")
        if item["status"] != "removed" and all(re.fullmatch(r"[a-z0-9-]+", part) for part in parts[1:-1]):
            if parts[0] == "missions" and len(parts) == 4:
                missions.add(f"{parts[1]}.{parts[2]}")
            elif (parts[0], len(parts)) in (("city", 3), ("places", 4)):
                kvarts.add(parts[1])
    if len(missions) == 1:
        return f"mission={missions.pop()}"
    return f"kvart={kvarts.pop()}" if len(kvarts) == 1 and not missions else ""


def find_problems(files, touched, passed, by_owner):
    """Returns (stop, look): reasons not to approve yet, and things to check first."""
    areas = [area for area, _ in touched]
    shared = {"Core game", "Project setup"} & set(areas)
    stop, look = [], []
    if not passed:
        stop.append("Checks failed. The author needs to fix this first.")
    if shared:
        text = "Changes shared parts of the game, so it can affect every kvart."
        if by_owner:
            look.append(text)
        else:
            stop.append(f"{text} Only approve it if you agreed to this before.")
    if any(AI_FILES.search(p) for f in files for p in (f["filename"], f.get("previous_filename", ""))):
        look.append("Changes instructions for AI tools. Read them, because they steer everyone's AI.")
    if any(f["filename"].endswith((".gd", ".gdshader", ".cs")) for f in files) and "Core game" not in areas:
        look.append("Contains code, not only content. Review the code.")
    if "City" in areas:
        look.append("Changes the ground map or details of a kvart, which others build on.")
    if areas.count("Mission") > 1 or areas.count("Place") > 3 or areas.count("City") > 1 or len({"City", "Place", "Mission"} & set(areas)) > 1:
        look.append("Does more than one thing. Consider asking for separate pull requests.")
    if any(f["status"] != "added" and f["filename"].startswith(("missions/", "places/", "characters/")) for f in files):
        look.append("Changes a mission, place or character that was already in the game.")
    removed = sum(f["status"] == "removed" for f in files)
    if removed:
        look.append(f"Deletes {removed} file(s).")
    if len(files) >= 3000:
        stop.append("Too many files for GitHub to list, so this card is incomplete.")
    return stop, look


def report(files, result, url, by_owner=False):
    touched = {}
    for item in files:
        for path in {item["filename"], item.get("previous_filename", item["filename"])}:
            touched.setdefault(classify(path), 0)
        touched[classify(item["filename"])] += 1
    passed = result == "success"
    stop, look = find_problems(files, touched, passed, by_owner)
    risk = "high" if stop else "medium" if look else "low"
    start = start_link(files)
    lines = ["<!-- review-card -->", f"<!-- risk:{risk} start:{start} -->", f"## {RISKS[risk]}", ""]
    lines.append(f"**Checks:** {'✅ passed' if passed else '❌ failed'}")
    if passed and url:
        lines.append(f"**Play it:** {url}{'?' + start if start else ''}")
    lines += ["", "| Part | Which | Files |", "| --- | --- | --- |"]
    ordered = sorted(touched.items())
    lines += [f"| {area} | {clean(which) or 'shared'} | {count} |" for (area, which), count in ordered[:MAX_SHOWN]]
    if len(ordered) > MAX_SHOWN:
        lines.append(f"| … | {len(ordered) - MAX_SHOWN} more | |")
    lines += ["", "**Look closer at:**" if stop or look else "Only new content, no code, and all checks pass. Play it, then approve."]
    lines += [f"- {point}" for point in stop + look]
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    data = json.load(open(sys.argv[1], encoding="utf-8"))
    if data and isinstance(data[0], list):
        data = [item for page in data for item in page]
    sys.stdout.write(report(data, sys.argv[2], sys.argv[3], sys.argv[4] == sys.argv[5]))
