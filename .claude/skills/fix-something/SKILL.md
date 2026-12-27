---
name: fix-something
description: Fix a mistake in the Osijek game, such as a typo, a mission that can't be finished, a time limit that is too short or a badly placed building ("popravi", "ne radi", "zapeo sam", "this is broken").
---

# Fix something

Talk about the game, not about files, code or Git, and use the person's language.

1. **Find out** where in the game it happened, what they did and what they expected. Ask only for what is missing.
2. **See it yourself before you change anything.** Run `tools/game.sh test`, and `tools/game.sh map` or `picture` around the spot. If you can't reproduce it, say so and ask for a screenshot.
3. **Make the smallest change that fixes the cause.** Never change an existing `id`. When you change someone else's mission or place, keep their idea and wording.
4. **If the cause is in a shared part** (`core/`, `tools/`, `tests/`, `web/`, `.github/`, `.claude/`), don't change it. Offer to report it to Ivan as an issue with what happened, how to repeat it and what you think the cause is.
5. **Check the fix** with `tools/game.sh test` and the same map or picture as before. Explain in one or two sentences what was wrong.

Then use the `send-to-ivan` skill.
