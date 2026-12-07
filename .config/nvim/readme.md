<kbd>🍙 neovim</kbd>

A hand-written Neovim config inspired by
[kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim). It is not a fork:
everything lives in this repo and is meant to be read top to bottom.

## Requirements

- Neovim 0.12+ (uses the built-in `vim.pack` plugin manager)
- `git`
- `rg` and `fd` for telescope's live grep and file finder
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
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Git signs for changed hunks | First file |
| [mini.nvim](https://github.com/nvim-mini/mini.nvim) | Statusline | After startup |
| [nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua) | File explorer | First `<leader>e` or `nvim .` |
| [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | File icons | First `<leader>e`/`<leader>ff` or after startup |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) (`main`) | Syntax highlighting | First buffer; parsers install on demand |
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | Fuzzy finder (files, grep, buffers, help, keymaps) | First `<leader>ff`/`<leader>fg`/`<leader>fb`/`<leader>fh`/`<leader>fr`/`<leader>fk` |
| [plenary.nvim](https://github.com/nvim-lua/plenary.nvim) | Telescope dependency | With telescope |

There is no LSP setup yet.

## Keymaps

| Key | Action |
| --- | --- |
| `<leader>e` | Toggle the file explorer |
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fb` | Buffers |
| `<leader>fh` | Help tags |
| `<leader>fr` | Recent files |
| `<leader>fk` | Keymaps |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | Move between windows |
| `<S-h>` `<S-l>` | Previous / next buffer |
| `]c` `[c` | Next / previous git hunk |
| `<leader>hp` `<leader>hs` `<leader>hr` | Preview / stage / reset hunk |
| `<leader>hb` | Toggle line blame |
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
