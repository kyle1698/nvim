local opt = vim.opt

-- Line numbers: relative everywhere, absolute number shown on the current line.
-- (Colors for the current line number live in lua/plugins/colorscheme.lua.)
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes" -- always reserve the gutter so text doesn't jump when diagnostics appear

-- Highlight the whole current line (text area + line number).
opt.cursorline = true
opt.cursorlineopt = "both"

-- Indentation
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 0 -- 0 = follow tabstop
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true -- case-sensitive once you type a capital letter

-- Behaviour
opt.undofile = true
opt.splitbelow = true
opt.splitright = true
opt.mouse = "a"
opt.scrolloff = 8
opt.updatetime = 250
opt.termguicolors = true
opt.wrap = false

-- Docker Compose files get their own filetype so the compose language server
-- attaches (the YAML server and YAML highlighting still apply too).
vim.filetype.add({
  filename = {
    ["docker-compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["compose.yml"] = "yaml.docker-compose",
    ["compose.yaml"] = "yaml.docker-compose",
  },
  pattern = { ["docker%-compose%..*%.ya?ml"] = "yaml.docker-compose" }, -- docker-compose.dev.yml etc.
})

-- Diagnostics (errors/warnings from language servers)
vim.diagnostic.config({
  virtual_text = true, -- show message at end of line
  severity_sort = true,
  float = { border = "rounded" },
})

-- Briefly flash yanked text so you can see what was copied.
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() vim.hl.on_yank({ timeout = 150 }) end,
})
