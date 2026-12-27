#!/usr/bin/env python3
"""Turns the list of files changed in a pull request into one short review card.

Usage: pr_report.py FILES_JSON CHECK_RESULT PLAY_URL
FILES_JSON is the GitHub API answer for /pulls/N/files (a list, or a list of pages).
"""
import json
import re
import sys

AREAS = {"city": "City", "missions": "Mission", "characters": "Character", "core": "Core game"}
MAX_SHOWN = 15
AI_FILES = re.compile(r"(^|/)(AGENTS|CLAUDE|GEMINI)[^/]*\.md$|(^|/)\.(claude|cursor|gemini|codex)/|(^|/)(\.cursorrules|\.mcp\.json|copilot-instructions\.md)$", re.I)


def classify(path):
    parts = path.split("/")
    if parts[0] == "city" and len(parts) > 2:
        return "City", parts[1]
    if parts[0] == "missions" and len(parts) > 3:
        return "Mission", f"{parts[1]} / {parts[2]}"
    if parts[0] == "characters" and len(parts) > 2:
        return "Character", parts[1]
    return AREAS.get(parts[0], "Project setup"), ""


def clean(text):
    """File names come from strangers: keep them from acting as Markdown or mentions."""
    return re.sub(r"[^\w./ -]", "?", text)


def report(files, result, url):
    touched = {}
    for item in files:
        for path in {item["filename"], item.get("previous_filename", item["filename"])}:
            touched.setdefault(classify(path), 0)
        touched[classify(item["filename"])] += 1
    areas = {area for area, _ in touched}
    removed = [f["filename"] for f in files if f["status"] == "removed"]
    passed = result == "success"
    look = []
    if not passed:
        look.append("Checks failed. The author needs to fix this first.")
    if areas & {"Core game", "Project setup"}:
        look.append("Changes shared parts of the game, so it can affect every kvart. Review the code.")
    if len(touched) > 1:
        look.append("Touches more than one part. Consider asking for separate pull requests.")
    if any(f["filename"].endswith((".gd", ".gdshader", ".cs")) for f in files) and "Core game" not in areas:
        look.append("Contains code, not only content. Review the code.")
    if any(AI_FILES.search(p) for f in files for p in (f["filename"], f.get("previous_filename", ""))):
        look.append("Changes instructions for AI tools. Read them, because they steer everyone's AI.")
    if removed:
        look.append(f"Deletes {len(removed)} file(s).")
    if len(files) >= 3000:
        look.append("Too many files for GitHub to list, so this card is incomplete.")
    lines = ["<!-- review-card -->", "## Review card", ""]
    lines.append(f"**Checks:** {'✅ passed' if passed else '❌ failed'}")
    if passed and url:
        lines.append(f"**Play it:** {url}")
    lines += ["", "| Part | Which | Files |", "| --- | --- | --- |"]
    ordered = sorted(touched.items())
    lines += [f"| {area} | {clean(which) or 'shared'} | {count} |" for (area, which), count in ordered[:MAX_SHOWN]]
    if len(ordered) > MAX_SHOWN:
        lines.append(f"| … | {len(ordered) - MAX_SHOWN} more | |")
    lines += ["", "**Look closer at:**" if look else "**Stays inside one part and all checks pass.** Play it, then approve."]
    lines += [f"- {point}" for point in look]
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    data = json.load(open(sys.argv[1], encoding="utf-8"))
    if data and isinstance(data[0], list):
        data = [item for page in data for item in page]
    sys.stdout.write(report(data, sys.argv[2], sys.argv[3]))
