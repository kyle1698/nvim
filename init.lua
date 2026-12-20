-- Leader must be set before plugins/keymaps load.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options") -- editor settings (numbers, cursorline, tabs, ...)
require("config.keymaps") -- general keymaps (clipboard, window movement, ...)
require("config.lazy")    -- plugin manager; loads everything in lua/plugins/
