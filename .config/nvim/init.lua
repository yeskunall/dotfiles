-- Neovim configuration for this dotfiles repo.
--
-- The structure and the ideas come from kickstart.nvim
-- (https://github.com/nvim-lua/kickstart.nvim), but this is a hand-written
-- config rather than a fork of it. Plugins are installed and managed by
-- Neovim's built-in `vim.pack` (`:help vim.pack`), so there is no plugin
-- manager to bootstrap.
--
-- Lazy loading: plugins are installed into `site/pack/core/opt` and added to
-- 'runtimepath' without sourcing their `plugin/` scripts. Only the colorscheme,
-- the icon set, and the statusline run at startup; everything else loads the
-- first time it is actually needed.

-- The terminal is set up with a Nerd Font (OpenMono Nerd), so plugins are
-- allowed to use icon glyphs.
vim.g.have_nerd_font = true

-- Leader keys must be set before any mapping is created.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- ============================================================
-- SECTION 1: OPTIONS
-- ============================================================

vim.o.number = true
vim.o.relativenumber = true

vim.o.mouse = "a"
vim.o.showmode = false
vim.o.termguicolors = true
vim.o.winborder = "rounded"

-- Sync with the system clipboard after startup, where it cannot delay it.
vim.schedule(function() vim.o.clipboard = "unnamedplus" end)

vim.o.breakindent = true
vim.o.undofile = true
vim.o.cursorline = true

-- Case-insensitive search unless the pattern has capitals or \C.
vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.signcolumn = "yes"
vim.o.updatetime = 250
vim.o.timeoutlen = 300

vim.o.splitright = true
vim.o.splitbelow = true

-- Show whitespace so indentation mistakes are visible.
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Preview substitutions as they are typed.
vim.o.inccommand = "split"

vim.o.scrolloff = 4
vim.o.confirm = true
vim.o.wrap = false
vim.o.laststatus = 3
vim.opt.fillchars = { eob = " " }
vim.opt.shortmess:append "I"

-- Match the 2-space style used across the dotfiles.
vim.o.expandtab = true
vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.shiftwidth = 2

-- mini.files replaces netrw, so do not pay for netrw at startup.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- ============================================================
-- SECTION 2: KEYMAPS & AUTOCOMMANDS
-- ============================================================

-- Clear search highlights on <Esc>.
vim.keymap.set(
  "n",
  "<Esc>",
  "<cmd>nohlsearch<CR>",
  { desc = "Clear search highlights" }
)

-- Move between splits with Ctrl + hjkl.
vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Focus window left" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Focus window right" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Focus window down" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Focus window up" })

-- Cycle buffers without leaving the home row.
vim.keymap.set("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
vim.keymap.set("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })

-- <Esc><Esc> leaves terminal mode (the default <C-\><C-n> is hard to guess).
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal" })

-- Keep the cursorline on the focused window only.
vim.api.nvim_create_autocmd({ "InsertLeave", "WinEnter" }, {
  callback = function()
    if vim.w.auto_cursorline then
      vim.wo.cursorline = true
      vim.w.auto_cursorline = nil
    end
  end,
})
vim.api.nvim_create_autocmd({ "InsertEnter", "WinLeave" }, {
  callback = function()
    if vim.wo.cursorline then
      vim.w.auto_cursorline = true
      vim.wo.cursorline = false
    end
  end,
})

-- Briefly highlight yanked text.
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking text",
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  callback = function() vim.hl.on_yank() end,
})

-- ============================================================
-- SECTION 3: PLUGINS
-- ============================================================

local function gh(repo) return "https://github.com/" .. repo end

-- Install plugins into `opt/` and add them to 'runtimepath' without sourcing
-- their `plugin/` scripts. `require()` works immediately; the rest of each
-- plugin is loaded by the callers below, only when it is needed.
local function pack(specs, opts)
  opts = vim.tbl_extend("force", { load = false, confirm = false }, opts or {})
  vim.pack.add(specs, opts)
end

-- Parsers are versioned separately from the plugin, so rebuild them whenever
-- nvim-treesitter itself is installed or updated. Register this before the
-- first `vim.pack.add()`: the first call installs every plugin listed in
-- `nvim-pack-lock.json`, including nvim-treesitter, so the install event would
-- otherwise fire before this hook exists.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local kind = ev.data.kind
    if ev.data.spec.name ~= "nvim-treesitter" then return end
    if kind ~= "install" and kind ~= "update" then return end
    if not ev.data.active then vim.cmd.packadd "nvim-treesitter" end
    vim.cmd "TSUpdate"
  end,
})

-- [[ Colorscheme ]]
-- The one plugin that has to load during startup: a colorscheme applied after
-- the first redraw would flash the default theme. GitHub Dark matches the
-- Ghostty theme in `.config/ghostty/themes/github-dark`.
pack { gh "projekt0n/github-nvim-theme" }
require("github-theme").setup { theme = "github_dark_default" }
vim.cmd.colorscheme "github_dark_default"

-- [[ Icons ]]
-- mini.icons provides the filetype glyphs used by the file explorer and the
-- statusline, and doubles as a drop-in for plugins that expect
-- nvim-web-devicons.
pack { gh "nvim-mini/mini.nvim" }
require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

-- [[ Statusline ]]
require("mini.statusline").setup { use_icons = vim.g.have_nerd_font }

-- [[ File explorer ]]
-- mini.files opens a column-based explorer with devicons. Loaded on first use.
local minifiles_ready = false
local function setup_minifiles()
  if minifiles_ready then return false end
  minifiles_ready = true
  require("mini.files").setup()
  return true
end

local function toggle_files()
  local MiniFiles = require "mini.files"

  -- `close()` returns true when it closed, false when the user declined, and
  -- nil when no explorer was open. Only the last case should open one.
  if MiniFiles.close() ~= nil then return end

  setup_minifiles()
  local path = vim.api.nvim_buf_get_name(0)
  if vim.fn.filereadable(path) == 0 and vim.fn.isdirectory(path) == 0 then
    -- Terminal buffers and unsaved files have names that are not paths.
    path = vim.fn.getcwd()
  end
  MiniFiles.open(path, false)
end
vim.keymap.set("n", "<leader>e", toggle_files, { desc = "Toggle explorer" })

-- netrw is disabled above, so `nvim .` would otherwise show an empty buffer.
-- Load mini.files only when a directory is opened; file sessions stay lazy.
vim.api.nvim_create_autocmd("BufEnter", {
  callback = function(ev)
    local path = vim.api.nvim_buf_get_name(ev.buf)
    if vim.fn.isdirectory(path) ~= 1 then return end
    -- When setup already ran, its own directory handler opens the explorer.
    if not setup_minifiles() then return end
    -- Mirror mini.files' own directory preparation, which does not run for the
    -- event that triggered this setup.
    vim.b[ev.buf].minifiles_processed_dir = true
    vim.bo[ev.buf].bufhidden = "wipe"
    vim.schedule(function()
      if vim.api.nvim_get_current_buf() == ev.buf then
        require("mini.files").open(path, false)
      end
    end)
  end,
})

-- [[ Treesitter ]]
-- The `main` branch builds parsers with the `tree-sitter` CLI (the legacy
-- `master` branch compiles them itself). Parsers are installed on demand the
-- first time a language is opened, so none of this costs startup time.
--
-- Its `plugin/` scripts only register `:TSInstall`/`:TSUpdate` and the
-- filetype-to-parser mappings, so they are cheap enough to source at startup.
-- The modules that do the actual work stay lazy.
pack(
  { { src = gh "nvim-treesitter/nvim-treesitter", version = "main" } },
  { load = true }
)

local function treesitter_attach(buf, lang)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  if not vim.treesitter.language.add(lang) then return end
  vim.treesitter.start(buf, lang)
end

local pending_parsers = {}

vim.api.nvim_create_autocmd("FileType", {
  desc = "Enable treesitter highlighting, installing the parser if needed",
  callback = function(ev)
    local buf, filetype = ev.buf, ev.match
    local lang = vim.treesitter.language.get_lang(filetype)
    if not lang then return end

    local TS = require "nvim-treesitter"
    if vim.tbl_contains(TS.get_installed "parsers", lang) then
      treesitter_attach(buf, lang)
    elseif vim.tbl_contains(TS.get_available(), lang) then
      -- Build the parser once per language. A second install while one is in
      -- flight makes nvim-treesitter block in vim.wait(), so queue the buffer
      -- on the first build instead.
      local waiting = pending_parsers[lang]
      if waiting then
        waiting[#waiting + 1] = { buf = buf, filetype = filetype }
        return
      end

      waiting = { { buf = buf, filetype = filetype } }
      pending_parsers[lang] = waiting
      TS.install(lang):await(function()
        pending_parsers[lang] = nil
        -- Parsers land in `<data>/site`, which a fresh session's cached
        -- runtime path may not include yet, so refresh it before attaching.
        vim.o.rtp = vim.o.rtp
        vim.schedule(function()
          for _, item in ipairs(waiting) do
            local valid = vim.api.nvim_buf_is_valid(item.buf)
            if valid and vim.bo[item.buf].filetype == item.filetype then
              treesitter_attach(item.buf, lang)
            end
          end
        end)
      end)
    else
      -- A parser bundled with Neovim or installed elsewhere.
      treesitter_attach(buf, lang)
    end
  end,
})
