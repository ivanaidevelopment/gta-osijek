# For the owner

## Set up GitHub once

Make the repository public first. On GitHub's free plan, Pages and rulesets do not work in private repositories.

1. **Settings > Actions > General:** require approval for all outside contributors before their checks run.
2. **Settings > Rules > Rulesets:** add a ruleset for `main`. Require a pull request with 1 approval, review from code owners, and the `check` status check. Block force pushes. Add yourself to the bypass list, because GitHub does not let you approve your own pull request.
3. **Settings > Pages:** after the first `Publish` run, deploy from the `gh-pages` branch, folder `/`.
4. **Settings > Advanced Security:** turn on secret scanning and push protection, which stop many leaked keys.

## Approve a change from your phone

Ask Claude in the project to tell you about new changes and to merge the ones you like, or do it yourself:

1. Open [Requests](https://ivanaidevelopment.github.io/gta-osijek/requests.html) from the game, and tap **Play**.
2. 🟢 means new content only, no code, and all checks passed. 🟡 means read the points on the card first. 🔴 means don't approve yet.
3. Tap **Approve on GitHub**, then approve and merge.

The colours come from fixed rules, not from anyone reading the change, so 🟢 is not a promise.

If a pull request changes `.github/`, `tools/` or `tests/`, its green check proves less, because it can change the checks themselves. The card marks these as "Project setup".

If the card says a change edits instructions for AI tools, read that file. It steers the AI of everyone who works on the project.

Close a pull request without a long review if it does many things at once or the author cannot explain it. Ask for a smaller one.

## Hand over a kvart

After a few good pull requests, give the person write access, set `maintainer` and `status` in the kvart's `kvart.json`, and add their line in `.github/CODEOWNERS`.
