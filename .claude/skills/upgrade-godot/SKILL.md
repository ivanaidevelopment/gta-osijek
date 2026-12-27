---
name: upgrade-godot
description: Move the Osijek game to a newer Godot version or newer style tools, or decide whether to. Only for Ivan, or when Ivan has agreed to it.
---

# Upgrade Godot

An upgrade is its own pull request with nothing else in it.

1. **Decide.** Only finished versions, never beta or RC. A fix version such as 4.8.1 is usually worth it. For a new version such as 4.9, wait for the first fix version unless Ivan needs something in it.
2. **Read** the official "Upgrading from ..." page of the documentation and the release notes. List what touches this game: web export, the Compatibility renderer, GDScript, physics, text and input.
3. **Take pictures before** with `tools/game.sh picture jug2`, and copy them out of `build/`.
4. **Change the version in one place:** `tools/godot_version.txt`. If the main version changed, also change `config/features` in `project.godot` and the links and names in `README.md`, `AGENTS.md` and `docs/ARCHITECTURE.md`. Look for a `gdtoolkit` that supports it and set it in `tools/requirements.txt`.
5. **Run** `tools/game.sh test`. Fix the cause of each problem with the new recommended way. Turn on new GDScript warnings as errors too.
6. **Compare** the same pictures again. Commit only changes in files that the upgrade needs.
7. **Send it** with the `send-to-ivan` skill. Ask Ivan to play it on a phone, because browsers can't be tested here completely. List what changed for people who have Godot installed.

To go back, undo that one pull request.
