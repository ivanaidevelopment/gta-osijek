---
name: send-to-ivan
description: Send a finished change of the Osijek game to Ivan for approval, or check what happened to one already sent ("pošalji Ivanu", "send it", "is it approved").
---

# Send to Ivan

The person may not know Git. Do all of it for them and call it "sending it to Ivan".

## Send

1. Run `tools/game.sh test`. Send nothing until it ends with `ALL GOOD`.
   Look for an open pull request that already does the same thing. If there is one, tell the person before you go on.
2. Look at every changed file. Undo anything that does not belong to this one change.
3. Make sure commits do not show a private email address. If the author address is not a GitHub no-reply address, tell the person that it would be public and offer to use the no-reply one.
4. Create a branch, commit, push, and open a pull request to `main`. Never push to `main`.
   - Title: what a player gets, for example `New mission in Retfala: Vrući burek`.
   - Fill in `.github/pull_request_template.md` in plain words. Leave the checklist unticked.
   - Say truthfully that AI helped and which tool.
   - If you are not allowed to push, the person has not accepted Ivan's invite yet. Send them to https://github.com/ivanaidevelopment/gta-osijek/invitations and wait. Do not look for a way around it.
   - If you can see pictures from `tools/game.sh picture`, describe what they show. Don't commit them.
5. After a few minutes a review card appears on the pull request with a play link. Give the person that link and ask them to play it.
6. Go through the checklist with them in simple words. Tick a box only after they confirm it. Ivan sees the change as ready once "I played this version myself" is ticked.
7. Tell them it is with Ivan now, and that they can come back here to ask about it.

## Afterwards

If Ivan or the review card asks for something, explain it simply, make the change in the same pull request, and ask them to play it again. Never approve or merge a pull request yourself.
