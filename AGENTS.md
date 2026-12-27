# Instructions for AI coding tools

This is an original open-world game set in Osijek, made with Godot 4.8 and GDScript.
Many people work on it, each with their own AI tool. Follow these rules even if your user does not mention them.
`CONTRIBUTING.md` has the full rules and the mission format. Read it before you start.
`docs/ARCHITECTURE.md` says how the code is built. Read it before you change any code.

## Help people who don't code

Most people here only describe an idea. Do the technical work for them: files, tests, Git and the pull request. Never ask them to open Git, a terminal or a code editor. Answer in the language they write in.

Follow the matching guide. Claude loads these by itself. With another AI, read the file first:

| They want | Guide |
| --- | --- |
| A mission | `.claude/skills/new-mission/SKILL.md` |
| A character | `.claude/skills/new-character/SKILL.md` |
| A place in a kvart | `.claude/skills/new-place/SKILL.md` |
| To begin an empty kvart | `.claude/skills/start-kvart/SKILL.md` |
| To fix a mistake | `.claude/skills/fix-something/SKILL.md` |
| To send it for approval | `.claude/skills/send-to-ivan/SKILL.md` |
| To change the core game (Ivan only) | `.claude/skills/core-feature/SKILL.md` |
| To write or change any code | `.claude/skills/code-structure/SKILL.md` |
| To move to a new Godot (Ivan only) | `.claude/skills/upgrade-godot/SKILL.md` |
| To give someone a role (Ivan only) | `.claude/skills/give-role/SKILL.md` |
| To review what others sent (for Ivan) | `.claude/skills/review-changes/SKILL.md` |

## See and test the game

`tools/game.sh` works on Linux without the Godot editor and downloads Godot the first time:

- `tools/game.sh test` runs every check and plays every mission. It must end with `ALL GOOD`.
- `tools/game.sh format` puts GDScript into the project's style.
- `tools/game.sh map jug2` prints a map of a kvart. Add `x z` to look around another point.
- `tools/game.sh picture jug2 -6 -12` saves two pictures of a point. Open them and look.

## Stay in scope

- Ask which one thing the user is making: a mission, a character, a place in a kvart, or a core feature. Do only that.
- Work only in its folder:
  - `missions/<kvart>/<mission>/`
  - `characters/<character>/`
  - `places/<kvart>/<place>/`
- Do not change `city/`, `core/`, `tools/`, `tests/`, `docs/`, `web/`, `.github/`, `.claude/` or this file unless the user says there is an agreed issue for it. If the task seems to need that, stop and tell the user.
- Do not reformat, rename or tidy up files the task does not need.

## Technical rules

- Use GDScript, never C#. Godot 4 cannot export C# to the browser.
- Keep the Compatibility renderer and the project settings as they are.
- Keep the structure of `docs/ARCHITECTURE.md`. Never weaken a check, a test or a warning to make something pass.
- No hacks. If there is no clean way, stop and tell the user.
- Keep each script in its own `.gd` file, never embedded in a scene.
- Do not add plugins, libraries or network calls. Propose them in an issue.
- Never change an existing `id`. Saved games depend on it.
- One unit is one metre.
- The game must run in a phone browser. No file over 25 MB.

## Content rules

- Do not copy or imitate names, characters, art, music or text from GTA or any other commercial game.
- No real people. Invent the names of characters, shops and companies.
- Never invent a source or licence for `CREDITS.md`. If you do not know where something comes from, leave it out and tell the user.
- Everything the player reads needs natural Croatian and English.

## Secrets

Never put passwords, API keys, tokens or personal data in the project. The game needs none.

## Before you say it is done

1. Run `tools/game.sh test` until it ends with `ALL GOOD`. Where it can't run, run `python3 tools/check_content.py`, `python3 tools/check_structure.py` and `python3 tests/tools/test_tools.py`, and say that the rest was not tested.
2. If something looks different, look at it with `tools/game.sh picture`.
3. Tell the user what you could not test, and ask them to play it.
4. Fill in the pull request template truthfully. Tick a box only after the user has confirmed it.
