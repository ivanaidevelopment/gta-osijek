---
name: new-character
description: Make a new character for the Osijek game. Use when someone wants a person, neighbour, shopkeeper, villain or mission giver in a kvart, or wants to describe who lives there ("napravi lika", "add a character").
---

# New character

The person describes someone. You do everything else. Talk about the game, not about files, code or Git, and use their language.

## 1. Find the character

You need the kvart and one thing that makes this person memorable: a habit, a worry, a way of talking. Ask at most 2 questions in one message, each with your own suggestion. Choose the rest.

- **Keep it invented.** If it is a famous person or someone they know, keep the idea and change the name, job and details. Say why in one friendly sentence.
- No characters from GTA or other games, films or shows.
- Don't build a character on a stereotype about a nation, religion or group.

## 2. Place them

Run `tools/game.sh map <kvart>`. Choose a free cell where this person would really stand, at least 6 metres from other characters and 2 metres from walls.

## 3. Write it

`characters/<short-name>/character.json`, as described under "A character" in `CONTRIBUTING.md`. `characters/barista/character.json` is an example. Use `"role": "mission_giver"` if they will give missions, otherwise `"resident"`. Choose a `color` that differs from characters close by.

Be honest about the look: today a character is a coloured shape with a name above it. A 3D model is welcome if the person made it or its licence allows it. It then goes in `CREDITS.md`.

## 4. Test and show

Run `tools/game.sh test` until it ends with `ALL GOOD`. Describe the character in 2 or 3 lines, with one thing they might say, and ask if it is right.

A character alone only stands there. Offer to make a first mission for them with the `new-mission` skill. A character and their mission can be sent together.

Then use the `send-to-ivan` skill.
