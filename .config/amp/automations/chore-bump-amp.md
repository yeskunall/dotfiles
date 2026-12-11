# Daily Amp CLI bump

Bump the Amp CLI in the dotfiles mise config and ship it.

This file is the source of truth for the daily run. The Amp schedule's prompt must point at it, not carry a copy of these steps.

1. In `/home/kimchi/dev/remote/github.com/yeskunall/dotfiles`: `git fetch origin`, `git switch main`, `git pull --ff-only`.
2. Run `mise upgrade --bump http:amp`.
3. If `.config/mise/config.toml` did not change, reply in one line that the Amp CLI is already current at the configured version and stop.
4. Otherwise record the old and new version of `http:amp`, create branch `chore/amp-cli-<newversion>`, stage `.config/mise/config.toml`, and commit it with the emppilaf identity and a signed commit.
5. Push, then open a PR titled ``chore(mise): Bump `amp` to <newversion>`` with a body giving old -> new.
6. Immediately after opening it, assign the PR to `yeskunall` and request a review from `yeskunall` so they get notified: `gh pr edit <number> --add-assignee yeskunall --add-reviewer yeskunall`.
7. Run `gh pr checks <number> --watch`. If the branch falls behind main, run `gh pr update-branch <number>` and keep waiting. If a required check failed, leave the PR open, report which check failed with the key log lines, and stop without merging.
8. Do not merge on your own. Once the required checks (`pullfrog`, `CodeRabbit`, `Socket Security: Pull Request Alerts`, `Socket Security: Project Report`) have passed, wait for `yeskunall`'s approval for as long as it takes. Poll `gh pr view <number> --json reviews -q '[.reviews[] | select(.author.login=="yeskunall")] | last | .state'` every minute or so (`sleep 60` between reads) and keep waiting while that is not `APPROVED`; do not end the run just because the approval has not arrived yet.
9. If that latest review is `CHANGES_REQUESTED`, address the feedback, push, and go back to step 7; a push dismisses the earlier approval, so wait for a new one. If the PR is closed or merged by someone else, stop and report that.
10. Only once that latest review is `APPROVED` and the required checks still pass, merge with squash: `gh pr merge <number> --squash --delete-branch`. If GitHub refuses because a requirement is not met yet, such as a check still running or the branch having fallen behind main, go back to step 7 and retry after it clears. Never bypass the requirement: do not call the REST merge endpoint (`gh api -X PUT .../pulls/<number>/merge`), do not use `gh pr merge --admin`, and do not push to `main` directly. A refusal is the signal to wait, not to work around it.
11. After a successful merge: `git switch main`, `git pull --ff-only`, copy `.config/mise/config.toml` to `~/.config/mise/config.toml`, run `mise install http:amp`, and confirm `amp version` reports the new version.
12. Report the PR URL, the old and new version, that you waited for `yeskunall`'s approval, the merge result, and whether this machine picked it up. If `EMPPILAF_GH_TOKEN` is missing, say so in one line and stop.
