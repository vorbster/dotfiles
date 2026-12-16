-- Leader before plugins and keymaps so both see it.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- nvim-tree replaces netrw. Disable netrw before plugins load.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("config.options")
require("config.diagnostics")
require("config.filetypes")
require("plugins")
require("config.keymaps")
