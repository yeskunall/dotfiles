## What is this?

This is my opinionated minimal config (setup), tailored to work with macOS with as little as possible while providing the best possible DX and performance.

## 🎯 Goals

- **Minimal.** A setup that is close to metal. Try to work with OS built-ins, and rely on very few [applications & binaries](./.config/mise/config.toml).
- **Performance is paramount.** Prioritize startup and run-time performance. Try not to _automatically_ install dependencies. Lazy-load them wherever possible to make everything feel snappier.
- **Replicable, and recognizable.** Every environment should feel familiar, or as close to `$HOME` as possible.

## 🛠 Developer Tools

- Browser
  - [Brave](https://brave.com/)
- Terminal Emulator
  - [Ghostty](http://ghostty.org/)

## OpenCode commit attribution

The global OpenCode configuration enables `opencode-attribution` for the CLI
and desktop app's local server. Its commit tool adds the OpenCode bot as a
co-author while preserving your Git author. The Git config sets the bot
identity; repositories can override `opencode.coauthor`.

The plugin redirects direct `git commit` shell commands to its commit tool,
but shell wrappers such as `bash -c` can bypass that redirect. It also omits
attribution when `agent.autonomous` is enabled. Commits from your own terminal
are unaffected.
