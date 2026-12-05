# Daily Amp CLI bump

Bump the Amp CLI in the dotfiles mise config and ship it.

1. In `/home/kimchi/dev/remote/github.com/yeskunall/dotfiles`: `git fetch origin`, `git switch main`, `git pull --ff-only`.
2. Run `mise upgrade --bump http:amp`.
3. If `.config/mise/config.toml` did not change, reply in one line that the Amp CLI is already current at the configured version and stop.
4. Otherwise record the old and new version of `http:amp`, create branch `chore/amp-cli-<newversion>`, stage `.config/mise/config.toml`, and commit it with the emppilaf identity and a signed commit.
5. Push, then open a PR titled ``chore(mise): Bump `amp` to <newversion>`` with a body giving old -> new.
6. Immediately after opening it, assign the PR to `yeskunall` and request a review from `yeskunall` so they get notified: `gh pr edit <number> --add-assignee yeskunall --add-reviewer yeskunall`.
7. Run `gh pr checks <number> --watch`. If the branch falls behind main, run `gh pr update-branch <number>` and keep waiting.
8. If every required check (`pullfrog`, `CodeRabbit`, `Socket Security: Pull Request Alerts`, `Socket Security: Project Report`) passed, run `gh pr merge <number> --squash --delete-branch`. If any failed, leave the PR open and report which check failed with the key log lines.
9. After a successful merge: `git switch main`, `git pull --ff-only`, copy `.config/mise/config.toml` to `~/.config/mise/config.toml`, run `mise install http:amp`, and confirm `amp version` reports the new version.
10. Report the PR URL, the old and new version, the merge result, and whether this machine picked it up. If `EMPPILAF_GH_TOKEN` is missing, say so in one line and stop.
