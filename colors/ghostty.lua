-- `:colorscheme ghostty` — matches Ghostty's built-in default theme
-- (background #282c34, foreground #ffffff, Tomorrow Night ANSI palette).
-- Built with mini.base16, which turns these 16 colors into highlights for
-- syntax, tree-sitter, LSP, Telescope, completion menus, etc.
local c = {
  bg = "#282c34", -- Ghostty background
  fg = "#ffffff", -- Ghostty foreground
  red = "#cc6666", green = "#b5bd68", yellow = "#f0c674", blue = "#81a2be",
  purple = "#b294bb", cyan = "#8abeb7", orange = "#de935f", brown = "#a3685a",
}

require("mini.base16").setup({
  palette = {
    base00 = c.bg,      -- background
    base01 = "#31353f", -- lighter bg (status line, popups)
    base02 = "#3e4451", -- selection
    base03 = "#7f848e", -- comments
    base04 = "#b4b7b4", -- dark foreground (status line text)
    base05 = c.fg,      -- default text
    base06 = "#e0e0e0",
    base07 = "#ffffff",
    base08 = c.red,     -- variables, tags, errors
    base09 = c.orange,  -- numbers, constants
    base0A = c.yellow,  -- types, classes, search
    base0B = c.green,   -- strings
    base0C = c.cyan,    -- escapes, regex, support
    base0D = c.blue,    -- functions
    base0E = c.purple,  -- keywords
    base0F = c.brown,   -- misc
  },
  use_cterm = true,
})
vim.g.colors_name = "ghostty"

-- Current line: clearly visible full-width bar; current line number bold yellow.
local hl = vim.api.nvim_set_hl
local line_bg = "#3a3f4b"
hl(0, "CursorLine", { bg = line_bg })
hl(0, "CursorLineNr", { fg = c.yellow, bg = line_bg, bold = true })
hl(0, "CursorLineSign", { bg = line_bg })
hl(0, "CursorLineFold", { bg = line_bg })
-- Other (relative) numbers muted, on the normal background (no separate gutter color).
for _, g in ipairs({ "LineNr", "LineNrAbove", "LineNrBelow" }) do
  hl(0, g, { fg = "#676e7b", bg = c.bg })
end
hl(0, "SignColumn", { bg = c.bg })
