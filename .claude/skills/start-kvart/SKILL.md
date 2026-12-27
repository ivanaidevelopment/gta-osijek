---
name: start-kvart
description: Start building an empty kvart of the Osijek game, or plan what a kvart needs next. Use when someone wants to take over or begin Retfala, Sjenjak, Novi grad, Gornji grad, Tvrđa, Donji grad or Industrijska četvrt ("želim raditi Retfalu", "start my kvart").
---

# Start a kvart

A whole kvart is too big for one change. Help the person make one small corner that is fun, then grow from there. Use their language and don't talk about files or Git.

1. **See what exists.** Run `tools/game.sh map <kvart>` and look at the open pull requests, so two people don't build the same thing.
2. **Find the heart of it.** Ask: "Which one spot in this kvart should people see first?" Offer two suggestions you are sure are really there, or say that you don't know the kvart well.
3. **Agree on a small first corner,** about 60 by 60 metres: one main place, 2 or 3 smaller ones, one character and one short mission.
4. **Do it in separate steps,** each sent on its own, so Ivan can approve them quickly:
   1. The main place and the smaller ones, up to 3 places in one change. Use `new-place`.
   2. The character with their first mission. Use `new-mission`.
5. After each step, say what is done and what comes next.

Leave `city/<kvart>/kvart.json` alone. Ivan decides who looks after a kvart and when it becomes active. If the person wants to be its maintainer, say so in the pull request.
