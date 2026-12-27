---
name: fix-something
description: Fix a mistake in the Osijek game, such as a typo, a mission that can't be finished or a wrongly placed building ("popravi", "ne radi", "this is broken").
---

# Fix something

The person may not know Git or code. Talk about the game, never about files or Git. Use their language.

1. **Find out** what happened, where in the game, and what should have happened. Ask only for what is missing.
2. **Find the cause** before changing anything. Run the tests in `AGENTS.md` to see if they show it.
3. **Make the smallest change that fixes it.** Never change an existing `id`.
4. **If the cause is in `core/`, `tools/`, `tests/`, `web/` or `.github/`, do not change it.** Those parts affect everyone. Offer to report it to Ivan as an issue instead, with what you found.
5. **Test it** as described in `AGENTS.md`, and explain in one or two sentences what was wrong.
6. When they are happy, use the `send-to-ivan` skill.
