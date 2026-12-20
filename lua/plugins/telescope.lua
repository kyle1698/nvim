-- Fuzzy finder. Searches from Neovim's current directory, so start Neovim from your
-- project root (`nvim .`) or `:cd` there. Inside a picker: type to filter,
-- Ctrl-j/k or arrows to move, Enter to open, Ctrl-v / Ctrl-x to open in a split, Esc to close.
local function builtin(name, opts)
  return function() require("telescope.builtin")[name](opts) end
end

return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" }, -- faster sorting
  },
  keys = {
    { "<leader><leader>", builtin("buffers", { sort_mru = true, ignore_current_buffer = true }), desc = "Switch open file" },
    { "<leader>ff", builtin("find_files"), desc = "Find file" },
    { "<leader>fr", builtin("oldfiles", { only_cwd = true }), desc = "Recent files (this project)" },
    { "<leader>fR", builtin("oldfiles"), desc = "Recent files (everywhere)" },
    { "<leader>fg", builtin("live_grep"), desc = "Search text in project" },
    { "<leader>fw", builtin("grep_string"), desc = "Search word under cursor" },
    { "<leader>/", builtin("current_buffer_fuzzy_find"), desc = "Search in current file" },
    { "<leader>fd", builtin("diagnostics"), desc = "Diagnostics" },
    { "<leader>fs", builtin("lsp_document_symbols"), desc = "Symbols in file" },
    { "<leader>fh", builtin("help_tags"), desc = "Neovim help" },
    { "<leader>fk", builtin("keymaps"), desc = "Keymaps" },
    { "<leader>f.", builtin("resume"), desc = "Reopen last search" },
  },
  config = function()
    local telescope = require("telescope")
    local actions = require("telescope.actions")
    telescope.setup({
      defaults = {
        path_display = { "truncate" },
        mappings = {
          i = { ["<C-j>"] = actions.move_selection_next, ["<C-k>"] = actions.move_selection_previous },
        },
      },
      pickers = {
        -- include dotfiles, but skip .git internals
        find_files = { find_command = { "fd", "--type", "f", "--hidden", "--exclude", ".git" } },
      },
    })
    pcall(telescope.load_extension, "fzf")
  end,
}
