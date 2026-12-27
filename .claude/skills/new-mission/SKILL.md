---
name: new-mission
description: Make a new mission for the Osijek game. Use when someone wants a mission, quest, task or story to play in a kvart, in Croatian or English ("napravi misiju", "make me a mission").
---

# New mission

The person may not know Git or code. Talk about the game, never about files or Git. Use their language.

1. **Understand the idea.** You need: the kvart, who gives the mission, and what the player does. Ask at most 3 short questions, and only for what you can't sensibly choose yourself. Offer a suggestion with each question.
2. **Check it is possible.** Steps can be: go somewhere, pick something up, talk to someone, each with an optional time limit. There are no cars, fights, police or saved games yet. If the idea needs one of these, say so and suggest the closest version that works now.
3. **Read** the "A mission" and "A character" parts of `CONTRIBUTING.md`, and `missions/jug2/first-coffee/mission.json` as the example.
4. **Write** `missions/<kvart>/<short-name>/mission.json`. Use lowercase letters, digits and dashes in the name. If the giver is new, also add `characters/<name>/character.json`. Do not change missions or characters that are already there.
   - 2 to 6 steps. Keep the way between two steps under 150 metres.
   - A fair time limit is about twice the walking time at 6 metres per second.
   - Every line in natural Croatian and English. Short, funny and local beats long.
   - Do not use real people, real company names, or names and characters from GTA.
5. **Test it** as described in `AGENTS.md`. `tools/get_godot.sh` downloads Godot on Linux. Fix every problem the mission test reports.
6. **Tell the person the story in 3 to 5 lines** and ask if they want changes.
7. When they are happy, use the `send-to-ivan` skill.
