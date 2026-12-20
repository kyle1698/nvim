-- Active theme: "ghostty" (colors/ghostty.lua), matching Ghostty's default theme.
-- To try Palenight instead, run `:colorscheme material`, or set THEME below to make it permanent.
local THEME = "ghostty"

return {
  -- Engine behind colors/ghostty.lua
  {
    "nvim-mini/mini.base16",
    lazy = false,
    priority = 1000, -- load before everything else
    config = function() vim.cmd.colorscheme(THEME) end,
  },

  -- Palenight (via material.nvim). Only loads if you switch to it.
  {
    "marko-cerovac/material.nvim",
    lazy = true,
    init = function()
      vim.g.material_style = "palenight"
      vim.api.nvim_create_autocmd("ColorScheme", {
        pattern = "material",
        callback = function()
          local hl = vim.api.nvim_set_hl
          hl(0, "CursorLine", { bg = "#3A3F58" })
          hl(0, "CursorLineNr", { fg = "#FFCB6B", bg = "#3A3F58", bold = true })
          hl(0, "CursorLineSign", { bg = "#3A3F58" })
          for _, g in ipairs({ "LineNr", "LineNrAbove", "LineNrBelow" }) do
            hl(0, g, { fg = "#676E95" })
          end
        end,
      })
    end,
    opts = { plugins = { "telescope", "which-key", "nvim-web-devicons" } },
  },
}
