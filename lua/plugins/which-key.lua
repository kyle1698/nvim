-- Press <Space> (leader) and wait a moment: a popup lists the available keymaps.
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    spec = {
      { "<leader>f", group = "find" },
      { "<leader>c", group = "code" },
    },
  },
}
