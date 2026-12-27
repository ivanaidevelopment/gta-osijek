---
name: new-place
description: Add a place to a kvart in the Osijek game, such as a building, kiosk, park, playground or tram stop. Also for starting an empty kvart ("dodaj zgradu", "build a park").
---

# New place in a kvart

The person may not know Git or code. Talk about the game, never about files or Git. Use their language.

1. **Understand the idea.** You need: the kvart, what the place is, and roughly where it is. Ask at most 3 short questions and offer suggestions.
2. **Look at what is there.** Read `city/<kvart>/kvart.json` and its scene. If `scene` is empty, the kvart has not been started: make `city/<kvart>/<kvart>.tscn` with only this place and name it in `scene`. Leave `status`, `maintainer` and `origin` as they are.
3. **Build it** from simple shapes in the kvart's scene, as `city/jug2/jug2.tscn` does. One unit is one metre. Everything solid needs a collision shape. Do not move or remove what others made.
4. **Do not use** real company names or logos, and do not copy from Google Maps or Street View. OpenStreetMap is fine if you add it to `CREDITS.md`.
5. **Test it** as described in `AGENTS.md`. The mission test also shows if the new place blocks a mission.
6. **Describe the place** and how to find it, and ask if they want changes.
7. When they are happy, use the `send-to-ivan` skill.
