-- Autocomplete popup (from language servers, file paths, snippets, words in the buffer).
--   Tab / Shift-Tab   move through suggestions
--   Enter             accept
--   Ctrl-Space        open the menu manually / toggle docs
--   Ctrl-e            close the menu
return {
  "saghen/blink.cmp",
  version = "*", -- use a release tag so a prebuilt binary is downloaded
  event = "InsertEnter",
  dependencies = { "rafamadriz/friendly-snippets" },
  opts = {
    keymap = {
      preset = "enter",
      ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
      ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
    },
    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 200 },
      list = { selection = { preselect = false, auto_insert = true } },
    },
    signature = { enabled = true }, -- show function signature while typing arguments
    sources = {
      default = { "lazydev", "lsp", "path", "snippets", "buffer" },
      providers = {
        lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
      },
    },
  },
}
