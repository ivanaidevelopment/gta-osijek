---
name: core-feature
description: Change the core of the Osijek game that every kvart uses, such as movement, camera, cars, saving, money, police, new mission step types, the web pages or the automatic checks. Only for Ivan, or when Ivan has agreed to it.
---

# Core feature

Shared parts affect every kvart, so this needs Ivan's agreement first.

1. **Check who is asking.** If the person is not Ivan and there is no issue where Ivan agreed, don't start. Offer to write an issue that explains the idea in a few lines. A core change from anyone else gets a red review card.
2. **Agree on the smallest useful version** in 3 to 5 lines: what the player gets, what stays the same and what comes later.
3. **Read what is there:** `core/` is small, so read all of it. Follow its style: typed GDScript, short functions, no plugins.
4. **Keep old content working.** Every existing mission, place, character and kvart must still pass. New fields in the JSON files are optional, or you update every file that needs them in the same change.
5. **Update everything that describes it** in the same change:
   - `tools/check_content.py`, with a test in `tests/test_tools.py`
   - `tests/play_missions.gd` if missions can do something new
   - the format in `CONTRIBUTING.md`
   - the skills in `.claude/skills/` that say what the game can or can't do
6. **Think of phones.** It must work with one finger, in a browser, without a keyboard.
7. **Test it** with `tools/game.sh test`, and with `picture` if something looks different.

Then use the `send-to-ivan` skill. Say clearly which part of the game Ivan should try.
