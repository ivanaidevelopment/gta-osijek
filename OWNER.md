# For the owner

## Set up GitHub once

Make the repository public first. On GitHub's free plan, Pages and rulesets do not work in private repositories.

1. **Settings > Actions > General:** require approval for all outside contributors before their checks run.
2. **Settings > Rules > Rulesets:** add a ruleset for `main`. Require a pull request with 1 approval, review from code owners, and the `check` status check. Block force pushes. Add yourself to the bypass list, because GitHub does not let you approve your own pull request.
3. **Settings > Pages:** after the first `Publish` run, deploy from the `gh-pages` branch, folder `/`.
4. **Settings > Advanced Security:** turn on secret scanning and push protection, which stop many leaked keys.

## Approve a change from your phone

1. Open the pull request and read the review card.
2. Tap **Play it** and try what the author describes.
3. If the card has nothing under "Look closer at", approve and merge. If it lists something, read those files first.

If a pull request changes `.github/`, `tools/` or `tests/`, its green check proves less, because it can change the checks themselves. The card marks these as "Project setup".

If the card says a change edits instructions for AI tools, read that file. It steers the AI of everyone who works on the project.

Close a pull request without a long review if it does many things at once or the author cannot explain it. Ask for a smaller one.

## Hand over a kvart

After a few good pull requests, give the person write access, set `maintainer` and `status` in the kvart's `kvart.json`, and add their line in `.github/CODEOWNERS`.
