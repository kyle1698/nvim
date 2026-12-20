local map = vim.keymap.set

-- ── System clipboard ────────────────────────────────────────────────────────
-- Regular y/p still use Vim's internal registers. These go to the macOS clipboard.
-- Cmd+C reaches Neovim because Ghostty's config uses `performable:super+c=...`
-- (it only grabs Cmd+C itself when there's a terminal-level selection).
map("v", "<D-c>", '"+y', { desc = "Copy selection to clipboard" })
map("n", "<D-c>", '"+yy', { desc = "Copy line to clipboard" })
-- Cmd+V is handled by Ghostty as a paste and works in every mode already.

map({ "n", "v" }, "<leader>y", '"+y', { desc = "Yank to clipboard" })
map("n", "<leader>Y", '"+Y', { desc = "Yank line to clipboard" })
map({ "n", "v" }, "<leader>p", '"+p', { desc = "Paste from clipboard" })

-- ── General ─────────────────────────────────────────────────────────────────
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Move between splits with Ctrl+h/j/k/l
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Keep selection when indenting in visual mode
map("v", "<", "<gv")
map("v", ">", ">gv")

map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic under cursor" })
