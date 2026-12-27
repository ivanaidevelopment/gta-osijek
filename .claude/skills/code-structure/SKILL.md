---
name: code-structure
description: Write, change, move or review any GDScript, scene or project setting in the Osijek game. Load this before touching core/, tests/, tools/ or project.godot, so the code stays separated, typed, stable and upgradable, without hacks.
---

# Code structure

Ivan's rule: nice separation, clean code, never anything hacky, always stable and upgradable. A small clean version beats a big quick one.

Read `docs/ARCHITECTURE.md` first. It says which part does what and which parts may use each other. `reference/godot_patterns.md` in this skill's folder shows the right pattern next to the hack it replaces.

## Before writing

1. **Say the job in one sentence.** Then find its part in `core/`. If the sentence needs two parts, it is two scripts that `main.gd` connects.
2. **Read the whole part** you will change, and `core/main/main.gd`. Use what is there. Never write a second way to do the same thing.
3. **Look up Godot features** you are not certain about in the documentation for the version in `tools/godot_version.txt`. Prefer a built-in node or setting to your own code. Don't use answers for Godot 3.
4. **Clean first, then add.** If the feature doesn't fit, make the structure ready in one commit that changes no behaviour, and add the feature in the next.

## While writing

- Send needs down as arguments, send news up as signals.
- Give everything a type. Turn dictionaries into a class at the edge.
- Build fixed things as scenes. Create only things that depend on content in code.
- Name things after what they are in the game. No `Manager`, `Helper`, `Utils`, `data2` or `temp`.
- Comments explain why. Delete unused code instead of keeping it.

## It is a hack if

- it waits some frames or seconds so that something else is ready
- it checks for one certain mission, character, place or kvart
- it copies code, or adds a flag that switches a function between two jobs
- it hides a warning, an error or a failing test
- it weakens a check, or adds a line to `MAY_USE` only to make the check pass
- its comment says "for now" or "workaround"

If you see no clean way, stop. Tell Ivan the clean option, what it costs, and the smaller version that can be done cleanly today. If Godot itself has a bug, link its issue in the comment and put the code in one place.

## Before you say it is done

1. Add a unit test for every new rule of the game. For a bug, write the failing test first.
2. Run `tools/game.sh format`, then `tools/game.sh test` until it ends with `ALL GOOD`.
3. Read your whole change once as a stranger: could a new person find each thing where the page says it is?
4. If a part, connection or decision changed, update `docs/ARCHITECTURE.md`.
