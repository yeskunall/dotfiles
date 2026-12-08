-- Rex "Phosphor Archive" for Neovim.
--
-- Colors come from Rex's SuperDesignTokens bundle: the terminal ANSI palette and
-- the semantic UI tokens for the same theme. Tweak the palette below first; the
-- groups are written in terms of these names so the theme stays coherent.

vim.o.background = "dark"
vim.cmd "hi clear"
if vim.g.syntax_on then vim.cmd "syntax reset" end
vim.g.colors_name = "phosphor-archive"

local p = {
  bg = "#0a120c",
  bg_pane = "#0f1610",
  sidebar = "#111913",
  raised = "#1a221c",
  border = "#243526",
  border_strong = "#344a36",
  text = "#a8e5a8",
  text_secondary = "#689069",
  text_tertiary = "#527253",
  accent = "#58f158",
  accent_container = "#172f18",
  selection = "#1e4020",
  selection_fg = "#d2f5d2",
  danger = "#cf9a5f",
  danger_container = "#252518",
  success = "#4fd24f",
  success_container = "#152c17",
  warning = "#a5dc5f",
  warning_container = "#1e2d19",
  info = "#55b884",
  info_container = "#15281c",
  ansi0 = "#142314",
  ansi1 = "#cf9a5f",
  ansi2 = "#4fd24f",
  ansi3 = "#a5dc5f",
  ansi4 = "#55b884",
  ansi5 = "#8fce74",
  ansi6 = "#5fdcb0",
  ansi7 = "#8fc48f",
  ansi8 = "#3f6b3f",
  ansi9 = "#e5b578",
  ansi10 = "#74e874",
  ansi11 = "#bfeb82",
  ansi12 = "#77d1a2",
  ansi13 = "#aade92",
  ansi14 = "#82edc6",
  ansi15 = "#d2f5d2",
}

local function hl(name, spec) vim.api.nvim_set_hl(0, name, spec) end
local function link(name, target) vim.api.nvim_set_hl(0, name, { link = target }) end

-- Editor chrome
hl("Normal", { fg = p.text, bg = p.bg })
hl("NormalNC", { fg = p.text, bg = p.bg })
hl("NormalFloat", { fg = p.text, bg = p.raised })
hl("FloatBorder", { fg = p.border, bg = p.raised })
hl("FloatTitle", { fg = p.accent, bg = p.raised, bold = true })
hl("FloatFooter", { fg = p.text_secondary, bg = p.raised })
hl("Cursor", { fg = p.bg, bg = p.accent })
link("lCursor", "Cursor")
link("TermCursor", "Cursor")
hl("CursorLine", { bg = p.sidebar })
hl("CursorColumn", { bg = p.sidebar })
hl("ColorColumn", { bg = p.raised })
hl("LineNr", { fg = p.text_tertiary })
hl("CursorLineNr", { fg = p.accent, bold = true })
hl("SignColumn", { fg = p.text_tertiary, bg = p.bg })
hl("FoldColumn", { fg = p.text_tertiary, bg = p.bg })
hl("Folded", { fg = p.text_secondary, bg = p.raised })
hl("WinSeparator", { fg = p.border })
link("VertSplit", "WinSeparator")
hl("StatusLine", { fg = p.text, bg = p.raised })
hl("StatusLineNC", { fg = p.text_tertiary, bg = p.bg })
hl("TabLine", { fg = p.text_secondary, bg = p.sidebar })
hl("TabLineFill", { fg = p.text_secondary, bg = p.bg })
hl("TabLineSel", { fg = p.accent, bg = p.raised, bold = true })
hl("Pmenu", { fg = p.text, bg = p.raised })
hl("PmenuSel", { fg = p.accent, bg = p.accent_container, bold = true })
hl("PmenuSbar", { bg = p.border })
hl("PmenuThumb", { bg = p.border_strong })
link("WildMenu", "PmenuSel")
hl("Visual", { fg = p.selection_fg, bg = p.selection })
hl("Search", { fg = p.bg, bg = p.warning })
hl("IncSearch", { fg = p.bg, bg = p.accent })
link("CurSearch", "IncSearch")
hl("MatchParen", { fg = p.accent, bold = true, underline = true })
hl("QuickFixLine", { bg = p.accent_container })
hl("Directory", { fg = p.ansi4, bold = true })
hl("Title", { fg = p.accent, bold = true })
hl("NonText", { fg = p.border_strong })
hl("Whitespace", { fg = p.border })
hl("SpecialKey", { fg = p.border_strong })
hl("EndOfBuffer", { fg = p.bg })
hl("MsgArea", { fg = p.text })
hl("ModeMsg", { fg = p.text, bold = true })
hl("MoreMsg", { fg = p.success })
hl("Question", { fg = p.info })
hl("ErrorMsg", { fg = p.danger })
hl("WarningMsg", { fg = p.warning })
hl("Error", { fg = p.danger, bg = p.danger_container })
hl("Todo", { fg = p.bg, bg = p.warning, bold = true })

-- Syntax
hl("Comment", { fg = p.text_secondary, italic = true })
hl("Constant", { fg = p.ansi9 })
hl("String", { fg = p.ansi3 })
link("Character", "String")
hl("Number", { fg = p.ansi9 })
hl("Boolean", { fg = p.ansi9 })
hl("Float", { fg = p.ansi9 })
hl("Identifier", { fg = p.ansi7 })
hl("Function", { fg = p.ansi2 })
hl("Statement", { fg = p.ansi6 })
hl("Conditional", { fg = p.ansi6 })
hl("Repeat", { fg = p.ansi6 })
hl("Label", { fg = p.ansi6 })
hl("Operator", { fg = p.text })
hl("Keyword", { fg = p.ansi6 })
hl("Exception", { fg = p.danger })
hl("PreProc", { fg = p.ansi5 })
hl("Include", { fg = p.ansi5 })
hl("Define", { fg = p.ansi5 })
hl("Macro", { fg = p.ansi5 })
hl("PreCondit", { fg = p.ansi5 })
hl("Type", { fg = p.ansi3 })
hl("StorageClass", { fg = p.ansi6 })
hl("Structure", { fg = p.ansi3 })
hl("Typedef", { fg = p.ansi3 })
hl("Special", { fg = p.ansi14 })
hl("SpecialChar", { fg = p.ansi14 })
hl("Tag", { fg = p.ansi6 })
hl("Delimiter", { fg = p.text_secondary })
hl("SpecialComment", { fg = p.text_secondary, italic = true })
hl("Debug", { fg = p.danger })
hl("Underlined", { underline = true })
hl("Ignore", { fg = p.text_tertiary })
hl("Added", { fg = p.success })
hl("Changed", { fg = p.warning })
hl("Removed", { fg = p.danger })

-- Diffs
hl("DiffAdd", { fg = p.success, bg = p.success_container })
hl("DiffChange", { fg = p.warning, bg = p.warning_container })
hl("DiffDelete", { fg = p.danger, bg = p.danger_container })
hl("DiffText", { fg = p.bg, bg = p.accent, bold = true })

-- Diagnostics
hl("DiagnosticError", { fg = p.danger })
hl("DiagnosticWarn", { fg = p.warning })
hl("DiagnosticInfo", { fg = p.info })
hl("DiagnosticHint", { fg = p.text_secondary })
hl("DiagnosticOk", { fg = p.success })
hl("DiagnosticVirtualTextError", { fg = p.danger, bg = p.danger_container })
hl("DiagnosticVirtualTextWarn", { fg = p.warning, bg = p.warning_container })
hl("DiagnosticVirtualTextInfo", { fg = p.info, bg = p.info_container })
hl("DiagnosticVirtualTextHint", { fg = p.text_secondary, bg = p.raised })
hl("DiagnosticVirtualTextOk", { fg = p.success, bg = p.success_container })
hl("DiagnosticUnderlineError", { undercurl = true, sp = p.danger })
hl("DiagnosticUnderlineWarn", { undercurl = true, sp = p.warning })
hl("DiagnosticUnderlineInfo", { undercurl = true, sp = p.info })
hl("DiagnosticUnderlineHint", { undercurl = true, sp = p.text_secondary })
hl("DiagnosticUnderlineOk", { undercurl = true, sp = p.success })
hl("DiagnosticDeprecated", { fg = p.text_tertiary, strikethrough = true })
hl("DiagnosticUnnecessary", { fg = p.text_tertiary })

-- LSP
hl("LspReferenceText", { bg = p.raised })
hl("LspReferenceRead", { bg = p.raised })
hl("LspReferenceWrite", { bg = p.raised, underline = true })
hl("LspSignatureActiveParameter", { fg = p.accent, bg = p.accent_container })
hl("LspCodeLens", { fg = p.text_tertiary })
hl("LspInlayHint", { fg = p.text_tertiary, bg = p.bg, italic = true })
link("LspInfoBorder", "FloatBorder")

-- Treesitter
hl("@variable", { fg = p.text })
hl("@variable.builtin", { fg = p.ansi14 })
hl("@variable.parameter", { fg = p.ansi7 })
hl("@variable.member", { fg = p.ansi7 })
hl("@constant", { fg = p.ansi9 })
hl("@constant.builtin", { fg = p.ansi9 })
hl("@module", { fg = p.ansi4 })
hl("@label", { fg = p.ansi6 })
hl("@string", { fg = p.ansi3 })
hl("@string.escape", { fg = p.ansi14 })
hl("@string.special", { fg = p.ansi14 })
hl("@character", { fg = p.ansi3 })
hl("@number", { fg = p.ansi9 })
hl("@boolean", { fg = p.ansi9 })
hl("@float", { fg = p.ansi9 })
hl("@function", { fg = p.ansi2 })
hl("@function.builtin", { fg = p.ansi2 })
hl("@function.call", { fg = p.ansi2 })
hl("@function.method", { fg = p.ansi2 })
hl("@constructor", { fg = p.ansi3 })
hl("@operator", { fg = p.text })
hl("@keyword", { fg = p.ansi6 })
hl("@keyword.function", { fg = p.ansi6 })
hl("@keyword.import", { fg = p.ansi5 })
hl("@keyword.return", { fg = p.ansi6 })
hl("@conditional", { fg = p.ansi6 })
hl("@repeat", { fg = p.ansi6 })
hl("@exception", { fg = p.danger })
hl("@type", { fg = p.ansi3 })
hl("@type.builtin", { fg = p.ansi3 })
hl("@attribute", { fg = p.ansi11 })
hl("@property", { fg = p.ansi7 })
hl("@field", { fg = p.ansi7 })
hl("@parameter", { fg = p.ansi7 })
hl("@namespace", { fg = p.ansi4 })
hl("@comment", { fg = p.text_secondary, italic = true })
hl("@punctuation", { fg = p.text_secondary })
hl("@punctuation.bracket", { fg = p.text_secondary })
hl("@punctuation.delimiter", { fg = p.text_secondary })
hl("@tag", { fg = p.ansi6 })
hl("@tag.attribute", { fg = p.ansi11 })
hl("@tag.delimiter", { fg = p.text_secondary })
hl("@diff.plus", { fg = p.success })
hl("@diff.minus", { fg = p.danger })
hl("@diff.delta", { fg = p.warning })
hl("@markup.heading", { fg = p.accent, bold = true })
hl("@markup.strong", { bold = true })
hl("@markup.italic", { italic = true })
hl("@markup.link", { fg = p.ansi4, underline = true })
hl("@markup.raw", { fg = p.ansi3 })
hl("@markup.list", { fg = p.ansi6 })

-- Telescope: every pane uses the editor background so the float blends in;
-- the border keeps the raised stroke color for separation.
hl("TelescopeNormal", { fg = p.text, bg = p.bg })
hl("TelescopeBorder", { fg = p.border, bg = p.bg })
hl("TelescopeTitle", { fg = p.accent, bg = p.bg, bold = true })
hl("TelescopePromptNormal", { fg = p.text, bg = p.bg })
hl("TelescopePromptBorder", { fg = p.border, bg = p.bg })
hl("TelescopePromptTitle", { fg = p.bg, bg = p.accent, bold = true })
hl("TelescopeResultsNormal", { fg = p.text, bg = p.bg })
hl("TelescopeResultsBorder", { fg = p.border, bg = p.bg })
hl("TelescopeResultsTitle", { fg = p.accent, bg = p.bg, bold = true })
hl("TelescopePreviewNormal", { fg = p.text, bg = p.bg })
hl("TelescopePreviewBorder", { fg = p.border, bg = p.bg })
hl("TelescopePreviewTitle", { fg = p.accent, bg = p.bg, bold = true })
hl("TelescopeSelection", { fg = p.accent, bg = p.accent_container, bold = true })
hl("TelescopeSelectionCaret", { fg = p.accent, bg = p.accent_container })
hl("TelescopeMatching", { fg = p.accent, bold = true })
hl("TelescopePromptPrefix", { fg = p.accent })
link("TelescopeResultsComment", "Comment")

-- nvim-tree
hl("NvimTreeNormal", { fg = p.text, bg = p.bg })
hl("NvimTreeNormalNC", { fg = p.text, bg = p.bg })
hl("NvimTreeWinSeparator", { fg = p.border, bg = p.bg })
hl("NvimTreeRootFolder", { fg = p.accent, bold = true })
hl("NvimTreeFolderIcon", { fg = p.ansi4 })
hl("NvimTreeFolderName", { fg = p.text })
hl("NvimTreeOpenedFolderName", { fg = p.ansi4, bold = true })
hl("NvimTreeEmptyFolderName", { fg = p.text_tertiary })
hl("NvimTreeIndentMarker", { fg = p.border })
hl("NvimTreeGitDirty", { fg = p.warning })
hl("NvimTreeGitNew", { fg = p.success })
hl("NvimTreeGitDeleted", { fg = p.danger })
hl("NvimTreeGitStaged", { fg = p.success })
hl("NvimTreeGitMerge", { fg = p.ansi13 })
hl("NvimTreeGitRenamed", { fg = p.info })
hl("NvimTreeSpecialFile", { fg = p.ansi14, underline = true })
hl("NvimTreeCursorLine", { bg = p.raised })

-- gitsigns
hl("GitSignsAdd", { fg = p.success })
hl("GitSignsChange", { fg = p.warning })
hl("GitSignsDelete", { fg = p.danger })
hl("GitSignsTopdelete", { fg = p.danger })
hl("GitSignsChangedelete", { fg = p.warning })
hl("GitSignsUntracked", { fg = p.info })

-- Statusline groups this config defines itself, so switching themes at runtime
-- repaints the whole bar instead of only its base groups.
hl("StatuslineText", { fg = p.text, bg = p.bg_pane, bold = true })
hl("StatuslineMuted", { fg = p.text_secondary, bg = p.bg_pane })
hl("StatuslineBranch", { fg = p.ansi5, bg = p.bg_pane })
hl("StatuslineAdd", { fg = p.success, bg = p.bg_pane })
hl("StatuslineChange", { fg = p.warning, bg = p.bg_pane })
hl("StatuslineDelete", { fg = p.danger, bg = p.bg_pane })
hl("StatuslineError", { fg = p.danger, bg = p.bg_pane })
hl("StatuslineWarn", { fg = p.warning, bg = p.bg_pane })
for name, color in pairs {
  Normal = p.info,
  Insert = p.success,
  Visual = p.ansi5,
  Command = p.warning,
  Replace = p.danger,
  Term = p.ansi6,
} do
  hl("StatuslineMode" .. name, { fg = p.bg_pane, bg = color, bold = true })
  hl("StatuslineSep" .. name, { fg = color, bg = p.bg_pane })
end

-- Terminal colors, so `:terminal` matches the palette.
local term = {
  p.ansi0, p.ansi1, p.ansi2, p.ansi3, p.ansi4, p.ansi5, p.ansi6, p.ansi7,
  p.ansi8, p.ansi9, p.ansi10, p.ansi11, p.ansi12, p.ansi13, p.ansi14, p.ansi15,
}
for i, color in ipairs(term) do
  vim.g["terminal_color_" .. (i - 1)] = color
end
