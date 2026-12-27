---
name: new-mission
description: Make a new mission for the Osijek game. Use when someone wants a mission, quest, task, delivery, race against time or story to play in a kvart, in Croatian or English ("napravi misiju", "make me a mission"), even if they give only a vague idea.
---

# New mission

The person describes an idea. You do everything else. Talk about the game, not about files, code or Git, and use their language.

## 1. Turn the idea into a plan

You need the kvart, who gives the mission, and what the player does. Choose the rest yourself.

- Clear idea: don't ask anything. Go on.
- Something important is missing: ask at most 2 questions in one message, each with your own suggestion, so "yes" is enough of an answer.
- "Anything": offer three one-line ideas for that kvart and let them pick.

The game can do this today: walk somewhere, pick something up, talk to someone, and a time limit on any step. It has no cars, fights, police, choices or saving. If the idea needs one of those, say so in one sentence and offer the closest version that works. "A car chase" can become "catch the tram on foot before it leaves".

## 2. Look at the kvart

Run `tools/game.sh map <kvart>`. It shows walls, characters and existing targets. Put new points on free cells, not next to a wall, and at least 6 metres from other characters. If the kvart is empty, that is fine: it has ground to walk on.

Read `characters/` to see who already lives there. Reuse someone who fits before making a new one.

## 3. Write it

Read `reference/writing.md` in this skill's folder first. It has the rules for good steps, times and dialogue, and a full example.

- Mission: `missions/<kvart>/<short-name>/mission.json`
- New giver or helper, if needed: `characters/<name>/character.json` with a `position`

The format is under "A mission" and "A character" in `CONTRIBUTING.md`. Names of folders use lowercase letters without č, ć, đ, š, ž, plus digits and dashes. Don't change missions or characters that are already there.

For `authors`, use the person's GitHub name. If you can't see it, ask.

## 4. Test it

Run `tools/game.sh test` until it ends with `ALL GOOD`. Then run the map again around the mission and check that the way between points is not blocked by a long wall.

## 5. Show it

Tell the story in 3 to 6 lines as the player will live it, with the actual dialogue. Ask one question: "Is this good, or should I change something?" Change it until they are happy.

Then use the `send-to-ivan` skill.
