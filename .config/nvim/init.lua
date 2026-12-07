-- Hand-written Neovim config inspired by kickstart.nvim
-- (https://github.com/nvim-lua/kickstart.nvim). Plugins are installed and
-- managed by the built-in `vim.pack` (`:help vim.pack`), so there is no plugin
-- manager to bootstrap.

-- Cache compiled Lua modules between runs.
vim.loader.enable()

-- Built-in and system plugins this config does not use; skipping their
-- `plugin/` scripts shortens startup.
for _, name in ipairs {
  "gzip", "tar", "zip", "matchit", "spellfile", "tohtml", "2html_plugin",
  "getscript", "getscriptPlugin", "logipat", "rrhelper", "vimball",
  "vimballPlugin", "tutor", "rplugin", "zipPlugin", "tarPlugin", "fzf",
} do
  vim.g["loaded_" .. name] = 1
end

-- The terminal uses OpenMono Nerd, so plugins may use icon glyphs.
vim.g.have_nerd_font = true

-- Leader keys must be set before any mapping is created.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- [[ Options ]]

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

-- nvim-tree replaces netrw, so do not pay for netrw at startup.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- [[ Keymaps & autocommands ]]

vim.keymap.set(
  "n",
  "<Esc>",
  "<cmd>nohlsearch<CR>",
  { desc = "Clear search highlights" }
)

vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Focus window left" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Focus window right" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Focus window down" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Focus window up" })

vim.keymap.set("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
vim.keymap.set("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })

-- Friendlier alternative to <C-\><C-n>.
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

vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking text",
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  callback = function() vim.hl.on_yank() end,
})

-- [[ Plugins ]]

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
local theme_compiled = vim.fs.joinpath(
  vim.fn.stdpath "cache",
  "github-theme",
  "github_dark_default_compiled"
)
local theme_plugin =
  vim.fs.joinpath(vim.fn.stdpath "data", "site", "pack", "core", "opt", "github-nvim-theme")
local theme_chunk = loadfile(theme_compiled)
local plugin_mtime = vim.fn.getftime(vim.fs.joinpath(theme_plugin, ".git"))
local compiled_mtime = vim.fn.getftime(theme_compiled)
if theme_chunk and (plugin_mtime == -1 or compiled_mtime >= plugin_mtime) then
  -- The plugin writes this compiled chunk on first use; use it only while it
  -- is at least as new as the plugin's .git, so an update recompiles.
  theme_chunk()
  require("github-theme.autocmds").set_autocmds()
else
  -- Compile only the active theme. `require("github-theme").setup()` compiles
  -- all 11 themes on first use, which costs ~20 ms of a cold start.
  local config = require "github-theme.config"
  config.set_theme "github_dark_default"
  require("github-theme.lib.compiler").compile { theme = "github_dark_default" }
  local chunk = loadfile(theme_compiled)
  if chunk then chunk() end
  require("github-theme.autocmds").set_autocmds()
end

-- [[ Icons and statusline ]]
-- nvim-web-devicons supplies file icons for nvim-tree, telescope, and the
-- statusline.
pack { gh "nvim-mini/mini.nvim", gh "nvim-tree/nvim-web-devicons" }

-- Telescope and its plenary dependency; loaded on first use.
pack { gh "nvim-lua/plenary.nvim", gh "nvim-telescope/telescope.nvim" }

local telescope_dir =
  vim.fs.joinpath(vim.fn.stdpath "data", "site", "pack", "core", "opt", "telescope.nvim")
local plenary_dir =
  vim.fs.joinpath(vim.fn.stdpath "data", "site", "pack", "core", "opt", "plenary.nvim")
-- Keep their plugin scripts off 'runtimepath' until the picker is opened.
vim.opt.rtp:remove(telescope_dir)
vim.opt.rtp:remove(plenary_dir)

-- nvim-tree and its icons; loaded on first use.
pack { gh "nvim-tree/nvim-tree.lua" }

local nvimtree_dir =
  vim.fs.joinpath(vim.fn.stdpath "data", "site", "pack", "core", "opt", "nvim-tree.lua")
local devicons_dir =
  vim.fs.joinpath(vim.fn.stdpath "data", "site", "pack", "core", "opt", "nvim-web-devicons")
-- Keep their plugin scripts off 'runtimepath' until the explorer is opened.
vim.opt.rtp:remove(nvimtree_dir)
vim.opt.rtp:remove(devicons_dir)

local icons_ready = false
local function setup_icons()
  if icons_ready then return end
  icons_ready = true
  vim.cmd.packadd "nvim-web-devicons"
  require("nvim-web-devicons").setup { default = true }
end

-- [[ Statusline ]]
-- A segmented line: a colored mode block, then the branch, diff and
-- diagnostics counts, then a muted right side. The GitHub Dark palette is
-- repeated here because the statusline draws with its own highlight groups.
local sl = {
  bg = "#0d1117",
  text = "#e6edf3",
  muted = "#8b949e",
  blue = "#58a6ff",
  green = "#3fb950",
  yellow = "#d29922",
  red = "#ff7b72",
  purple = "#bc8cff",
  cyan = "#39c5cf",
}

local arrow = vim.fn.nr2char(0xe0b0) -- powerline right arrow
local branch_icon = vim.fn.nr2char(0xe0a0) -- git branch

local function sl_hl(name, fg, bg, bold)
  vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg, bold = bold })
end

-- Every group the statusline references is defined once, here: changing
-- highlights while the statusline is evaluated makes Neovim redraw recursively.
sl_hl("Statusline", sl.text, sl.bg, false)
sl_hl("StatuslineNC", sl.muted, sl.bg, false)
sl_hl("StatuslineText", sl.text, sl.bg, true)
sl_hl("StatuslineMuted", sl.muted, sl.bg, false)
sl_hl("StatuslineBranch", sl.purple, sl.bg, false)
sl_hl("StatuslineAdd", sl.green, sl.bg, false)
sl_hl("StatuslineChange", sl.yellow, sl.bg, false)
sl_hl("StatuslineDelete", sl.red, sl.bg, false)
sl_hl("StatuslineError", sl.red, sl.bg, false)
sl_hl("StatuslineWarn", sl.yellow, sl.bg, false)

-- mode key -> { label, highlight suffix, color }
local sl_modes = {
  n = { "NORMAL", "Normal", sl.blue },
  i = { "INSERT", "Insert", sl.green },
  v = { "VISUAL", "Visual", sl.purple },
  V = { "V-LINE", "Visual", sl.purple },
  ["\22"] = { "V-BLOCK", "Visual", sl.purple },
  c = { "COMMAND", "Command", sl.yellow },
  R = { "REPLACE", "Replace", sl.red },
  t = { "TERM", "Term", sl.cyan },
}
for _, mode in pairs(sl_modes) do
  sl_hl("StatuslineMode" .. mode[2], sl.bg, mode[3], true)
  sl_hl("StatuslineSep" .. mode[2], mode[3], sl.bg, false)
end

-- Statusline text is a format string, so a literal % in a file name or count
-- would otherwise escape the highlight that follows it.
local function sl_part(group, text)
  return "%#" .. group .. "#" .. tostring(text):gsub("%%", "%%%%") .. "%#StatuslineText#"
end

-- Only use icons once nvim-web-devicons is loaded; requiring it here would pull
-- the plugin into startup through the first redraw.
local function sl_icon()
  local devicons = package.loaded["nvim-web-devicons"]
  if not devicons then return "" end
  return devicons.get_icon(vim.fn.expand "%:t", nil, { default = true }) or ""
end

local function statusline()
  local mode = sl_modes[vim.api.nvim_get_mode().mode:sub(1, 1)] or { "OTHER", "Normal", sl.muted }
  local name = vim.fn.expand "%:t"
  local left = {
    "%#StatuslineMode" .. mode[2] .. "#  " .. mode[1] .. "  %#StatuslineSep" .. mode[2] .. "#"
      .. arrow
      .. "%#StatuslineText# ",
    sl_part("StatuslineText", sl_icon() .. " " .. (name ~= "" and name or "[No Name]")),
    sl_part("StatuslineBranch", branch_icon .. " " .. (vim.b.gitsigns_head or "-")),
  }

  local diff = vim.b.gitsigns_status_dict or {}
  if (diff.added or 0) > 0 then left[#left + 1] = sl_part("StatuslineAdd", "+" .. diff.added) end
  if (diff.changed or 0) > 0 then left[#left + 1] = sl_part("StatuslineChange", "~" .. diff.changed) end
  if (diff.removed or 0) > 0 then left[#left + 1] = sl_part("StatuslineDelete", "-" .. diff.removed) end

  local diagnostics = vim.diagnostic.count(0)
  if (diagnostics[1] or 0) > 0 then
    left[#left + 1] = sl_part("StatuslineError", "E" .. diagnostics[1])
  end
  if (diagnostics[2] or 0) > 0 then
    left[#left + 1] = sl_part("StatuslineWarn", "W" .. diagnostics[2])
  end

  local clients = vim.lsp.get_clients { bufnr = 0 }
  if #clients > 0 then left[#left + 1] = sl_part("StatuslineMuted", clients[1].name) end

  local lines = math.max(vim.fn.line "$", 1)
  local right = {
    sl_part("StatuslineMuted", vim.bo.fileencoding ~= "" and vim.bo.fileencoding or "utf-8"),
    sl_part("StatuslineMuted", vim.bo.filetype ~= "" and vim.bo.filetype or "-"),
    sl_part("StatuslineMuted", vim.fn.line "." .. ":" .. vim.fn.col "."),
    sl_part("StatuslineMuted", math.floor(vim.fn.line "w0" / lines * 100) .. "%"),
  }

  return table.concat(left, "  ") .. "%=  " .. table.concat(right, "  ") .. " "
end

-- Icons and the statusline are not needed to draw the first frame. Set them up
-- after startup; `laststatus=3` above keeps the layout stable until then.
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    vim.schedule(function()
      setup_icons()
      require("mini.statusline").setup {
        use_icons = vim.g.have_nerd_font,
        content = { active = statusline },
      }
    end)
  end,
})

-- [[ File explorer ]]
-- nvim-tree, loaded on first use.
local nvimtree_ready = false
local function setup_nvimtree()
  if nvimtree_ready then return false end
  nvimtree_ready = true
  setup_icons()
  vim.cmd.packadd "nvim-tree.lua"
  require("nvim-tree").setup {
    disable_netrw = true,
    hijack_netrw = true,
    hijack_directories = { enable = true, auto_open = true },
    view = { width = 32 },
    renderer = { group_empty = true },
    git = { enable = true, ignore = false },
    filters = { dotfiles = false, git_ignored = false },
    update_focused_file = { enable = true },
  }
  return true
end

local function toggle_files()
  setup_nvimtree()
  local api = require "nvim-tree.api"
  local path = vim.api.nvim_buf_get_name(0)
  if vim.fn.filereadable(path) == 1 then
    -- nvim-tree drops a path that is not a directory, so an explorer left on
    -- another project keeps that root and cannot reveal this file. Keep the
    -- existing root when it already contains the file, which preserves its
    -- expanded folders; otherwise pass a directory so the tree re-roots: the
    -- working directory when it holds the file, the file's own directory when
    -- it does not.
    local dir = vim.fn.fnamemodify(path, ":h")
    local function within(parent, child)
      return child == parent or vim.fn.stridx(child, parent .. "/") == 0
    end
    local ok, root = pcall(function() return api.tree.get_nodes().absolute_path end)
    if not (ok and root and within(root, dir)) then
      path = within(vim.fn.getcwd(), dir) and vim.fn.getcwd() or dir
    end
  elseif vim.fn.isdirectory(path) ~= 1 then
    -- Terminal buffers and unsaved files have names that are not paths.
    path = vim.fn.getcwd()
  end
  api.tree.toggle { path = path, find_file = true }
end
vim.keymap.set("n", "<leader>e", toggle_files, { desc = "Toggle explorer" })

-- netrw is disabled above, so `nvim .` would otherwise show an empty buffer.
-- nvim-tree's hijack opens the explorer; load it only for directory sessions.
vim.api.nvim_create_autocmd("BufEnter", {
  callback = function(ev)
    local path = vim.api.nvim_buf_get_name(ev.buf)
    if vim.fn.isdirectory(path) ~= 1 then return end
    if not setup_nvimtree() then return end
    vim.schedule(function()
      if vim.api.nvim_get_current_buf() == ev.buf then
        require("nvim-tree.api").tree.open { path = path, find_file = true }
      end
    end)
  end,
})

-- [[ Telescope ]]
-- The picker loads on first use; it is not needed to draw the first frame.
local telescope_ready = false
local function setup_telescope()
  if telescope_ready then return end
  telescope_ready = true
  setup_icons()
  vim.cmd.packadd "plenary.nvim"
  vim.cmd.packadd "telescope.nvim"
  require("telescope").setup {
    defaults = {
      prompt_prefix = "  ",
      selection_caret = " ",
      path_display = { "smart" },
      file_ignore_patterns = { "%.git/" },
    },
  }
end

local function telescope(builtin, opts)
  setup_telescope()
  require("telescope.builtin")[builtin](opts)
end

vim.keymap.set(
  "n",
  "<leader>ff",
  function() telescope("find_files", { hidden = true }) end,
  { desc = "Find files" }
)
vim.keymap.set(
  "n",
  "<leader>fg",
  function() telescope("live_grep", { additional_args = { "--hidden", "--glob", "!.git/*" } }) end,
  { desc = "Live grep" }
)
vim.keymap.set("n", "<leader>fb", function() telescope "buffers" end, { desc = "Buffers" })
vim.keymap.set("n", "<leader>fh", function() telescope "help_tags" end, { desc = "Help tags" })
vim.keymap.set("n", "<leader>fr", function() telescope "oldfiles" end, { desc = "Recent files" })
vim.keymap.set("n", "<leader>fk", function() telescope "keymaps" end, { desc = "Keymaps" })

-- [[ Treesitter ]]
-- `main` builds parsers with the `tree-sitter` CLI; the legacy `master` branch
-- compiles them itself. Parsers install on demand the first time a language is
-- opened, so none of this costs startup time.
--
-- The `plugin/` scripts (commands, filetype aliases, query predicates) stay off
-- 'runtimepath' until the first buffer, so an empty session does not pay for
-- them; the wrappers below keep the commands usable.
pack(
  { { src = gh "nvim-treesitter/nvim-treesitter", version = "main" } },
  { load = false }
)

local ts_dir =
  vim.fs.joinpath(vim.fn.stdpath "data", "site", "pack", "core", "opt", "nvim-treesitter")
-- A fresh install may have loaded the plugin already (PackChanged); keep its
-- directory on rtp so its commands can require their modules. On a normal
-- start, remove it and load it with the first buffer.
if not vim.g.loaded_nvim_treesitter then vim.opt.rtp:remove(ts_dir) end

local treesitter_ready = false
local function load_treesitter()
  if treesitter_ready then return end
  treesitter_ready = true
  vim.opt.rtp:append(ts_dir)
  vim.cmd.packadd "nvim-treesitter"
end

-- On the first session after a fresh install the plugin may already be loaded
-- by the PackChanged hook, so its commands exist. Defining wrappers then would
-- shadow them and recurse when the wrapper re-invokes the command.
if not vim.g.loaded_nvim_treesitter then
  vim.api.nvim_create_user_command("TSUpdate", function(args)
    load_treesitter()
    vim.cmd("TSUpdate " .. args.args)
  end, { nargs = "*", bar = true, desc = "Update treesitter parsers" })
  vim.api.nvim_create_user_command("TSInstall", function(args)
    load_treesitter()
    vim.cmd("TSInstall" .. (args.bang and "!" or "") .. " " .. args.args)
  end, { nargs = "+", bang = true, bar = true, desc = "Install treesitter parsers" })
end

-- [[ Git signs ]]
-- gitsigns draws added, changed, and removed lines in the sign column. It
-- attaches per buffer, so it loads with the first file instead of at startup.
pack { gh "lewis6991/gitsigns.nvim" }

local gitsigns_dir =
  vim.fs.joinpath(vim.fn.stdpath "data", "site", "pack", "core", "opt", "gitsigns.nvim")
-- Keep its plugin scripts off 'runtimepath' until the first file.
vim.opt.rtp:remove(gitsigns_dir)

local gitsigns_ready = false
local function setup_gitsigns()
  if gitsigns_ready then return end
  gitsigns_ready = true
  vim.cmd.packadd "gitsigns.nvim"
  require("gitsigns").setup()
end

local function git(action, ...)
  setup_gitsigns()
  require("gitsigns")[action](...)
end

vim.keymap.set("n", "]c", function() git("nav_hunk", "next") end, { desc = "Next hunk" })
vim.keymap.set("n", "[c", function() git("nav_hunk", "prev") end, { desc = "Previous hunk" })
vim.keymap.set("n", "<leader>hp", function() git "preview_hunk" end, { desc = "Preview hunk" })
vim.keymap.set("n", "<leader>hs", function() git "stage_hunk" end, { desc = "Stage hunk" })
vim.keymap.set("n", "<leader>hr", function() git "reset_hunk" end, { desc = "Reset hunk" })
vim.keymap.set(
  "n",
  "<leader>hb",
  function() git "toggle_current_line_blame" end,
  { desc = "Toggle line blame" }
)

vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  desc = "Load gitsigns with the first file",
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" then return end
    -- Signs only matter once the frame is drawn, so keep the setup off the
    -- startup path; it runs as soon as the main loop gets to it.
    vim.schedule(setup_gitsigns)
  end,
})

local function treesitter_attach(buf, lang)
  if not vim.api.nvim_buf_is_valid(buf) then return false end
  if not vim.treesitter.language.add(lang) then return false end
  vim.treesitter.start(buf, lang)
  return true
end

local pending_parsers = {}

vim.api.nvim_create_autocmd("FileType", {
  desc = "Enable treesitter highlighting, installing the parser if needed",
  callback = function(ev)
    local buf, filetype = ev.buf, ev.match
    load_treesitter()
    local lang = vim.treesitter.language.get_lang(filetype)
    if not lang then return end

    -- Try the parsers Neovim already has first. `get_installed()` only looks
    -- in `<data>/site/parser`, so bundled languages such as lua and vim would
    -- otherwise be downloaded and rebuilt even though `language.add()` works.
    if treesitter_attach(buf, lang) then return end

    local TS = require "nvim-treesitter"
    if vim.tbl_contains(TS.get_available(), lang) then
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
    end
  end,
})
