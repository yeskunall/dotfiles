# Weekly mise dependency bump

Bump every mise-managed tool except the Amp CLI in the dotfiles mise config and ship it.

1. Work in a fresh clone so the user's working checkout is never touched: `rm -rf /tmp/dotfiles-mise-bump`, then `git clone https://github.com/yeskunall/dotfiles.git /tmp/dotfiles-mise-bump`, then `cd /tmp/dotfiles-mise-bump`.
2. Set the automation identity in the clone: `git config user.name emppilaf`, `git config user.email 116995379+emppilaf@users.noreply.github.com`, `git config gpg.format ssh`, `git config user.signingkey /home/kimchi/.ssh/id_ed25519_emppilaf.pub`, `git config commit.gpgsign true`, `git config gpg.ssh.program ssh-keygen`, `git config gpg.ssh.allowedSignersFile ~/.ssh/allowed_signers`.
3. Point mise at the tracked config so `.miserc.toml` does not redirect the bump to `~/.config/mise/config.toml`: `mise trust .config/mise/config.toml`, then `MISE_CONFIG_FILE=.config/mise/config.toml mise upgrade --bump --exclude http:amp`.
4. If `.config/mise/config.toml` did not change, reply in one line that every mise tool is already current and stop.
5. Otherwise record the old and new version of each changed tool. Create branch `chore/mise-deps-<YYYYMMDD>`, stage `.config/mise/config.toml`, and commit it with a signed commit.
6. Push, then open a PR titled `chore(mise): Bump mise dependencies to <YYYY-MM-DD>` with a body listing each tool's old -> new version.
7. Immediately after opening it, assign the PR to `yeskunall` and request a review from `yeskunall` so they get notified: `env -u GH_TOKEN gh pr edit <number> --add-assignee yeskunall --add-reviewer yeskunall`. Unset `GH_TOKEN` here so gh uses its stored OAuth token, which has `read:org`; the injected `EMPPILAF_GH_TOKEN` PAT does not.
8. Run `gh pr checks <number> --watch`. If the branch falls behind main, run `gh pr update-branch <number>` and keep waiting. If that conflicts in `.config/mise/config.toml`, keep the newer version of each tool and push.
9. If every required check (`pullfrog`, `CodeRabbit`, `Socket Security: Pull Request Alerts`, `Socket Security: Project Report`) passed, run `gh pr merge <number> --squash --delete-branch`. If a check failed, or the merge is blocked by branch protection, leave the PR open and report which check failed or that it needs approval.
10. After a successful merge: `git switch main`, `git pull --ff-only`, copy `.config/mise/config.toml` to `~/.config/mise/config.toml`, run `mise install`, and confirm the changed tools report their new versions with `mise ls`.
11. Report the PR URL, the old -> new versions, the merge result, and whether this machine picked it up. If `EMPPILAF_GH_TOKEN` is missing, say so in one line and stop.