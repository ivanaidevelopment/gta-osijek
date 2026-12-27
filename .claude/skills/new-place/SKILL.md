---
name: new-place
description: Add a place to a kvart in the Osijek game, such as a building, bakery, kiosk, park, playground, bench, fountain or tram stop, in Croatian or English ("dodaj zgradu", "napravi park", "build a school").
---

# New place

The person describes a place. You do everything else. Talk about the game, not about files, code or Git, and use their language.

## 1. Understand it

You need the kvart, what it is, and roughly where. Ask at most 2 questions in one message, each with your own suggestion. If they don't care where, choose a good spot yourself.

## 2. Find room

Run `tools/game.sh map <kvart>`, or `tools/game.sh map <kvart> <x> <z>` to look somewhere else. Leave at least 4 metres of free ground around the place, and don't cover characters or mission targets.

## 3. Build it

Write `places/<kvart>/<short-name>/place.json`. The format is under "A place" in `CONTRIBUTING.md`. Read `reference/building.md` in this skill's folder for real sizes and recipes. `places/jug2/bus-stop/place.json` is an example.

Aim for 5 to 25 parts. People should recognise it from 20 metres away by its shape and 2 or 3 colours.

- Invent the names on signs. No real companies or logos.
- Don't copy from Google Maps or Street View. OpenStreetMap is fine if you add it to `CREDITS.md`.
- Don't change places that are already there.

## 4. Look at it

1. Run `tools/game.sh test` until it ends with `ALL GOOD`. It also finds places that block a mission.
2. Run `tools/game.sh picture <kvart> <x> <z>` with the position of the place, and open both pictures. Check that nothing floats, sinks or sticks out, that the front faces the player, and that it looks like what they asked for. Fix it and look again.
3. If pictures don't work on this computer, check the numbers once more: the bottom of each part is the `at` height, and parts that touch must share an edge.

## 5. Show it

Show the person the picture if you can. Say in 2 lines what it is and where to find it. Change it until they are happy, then use the `send-to-ivan` skill.
