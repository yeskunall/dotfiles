<kbd>🍙 neovim</kbd>

A hand-written Neovim config inspired by
[kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim). It is not a fork:
everything lives in this repo and is meant to be read top to bottom.

## Requirements

- Neovim 0.12+ (uses the built-in `vim.pack` plugin manager)
- `git`
- A Nerd Font in the terminal (OpenMono Nerd)
- `tree-sitter` CLI (0.26.1 or later) and a C compiler, for building parsers

## Layout

- [`init.lua`](./init.lua) — options, keymaps, autocommands, and the plugin spec.

## Plugins

Installed and pinned by `vim.pack`; the revisions live in
[`nvim-pack-lock.json`](./nvim-pack-lock.json).

| Plugin | Provides | Loaded |
| --- | --- | --- |
| [github-nvim-theme](https://github.com/projekt0n/github-nvim-theme) | Colorscheme (GitHub Dark, matches Ghostty) | Startup |
| [mini.nvim](https://github.com/nvim-mini/mini.nvim) | Icons, file explorer, statusline | After startup (icons, statusline); first `<leader>e` (files) |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) (`main`) | Syntax highlighting | First buffer; parsers install on demand |

There is no LSP setup yet.

## Keymaps

| Key | Action |
| --- | --- |
| `<leader>e` | Toggle the file explorer |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | Move between windows |
| `<S-h>` `<S-l>` | Previous / next buffer |
| `<Esc>` | Clear search highlights |
| `<Esc><Esc>` | Leave terminal mode |

## Maintenance

- Update plugins: `:lua vim.pack.update()`
- Inspect plugins without updating: `:lua vim.pack.update(nil, { offline = true })`
- Treesitter parsers install themselves the first time a language is opened.
  Updating nvim-treesitter through `vim.pack.update()` rebuilds the installed
  parsers automatically; `:TSUpdate` and `:TSInstall <language>` also work.

## Notes

- `vim.loader` caches Lua bytecode between runs. The first start after a config
  change recompiles it, so it is slower than later starts.
- Ligatures are a terminal/font feature. Ghostty renders them for OpenMono Nerd;
  Neovim has no ligature option to set.
