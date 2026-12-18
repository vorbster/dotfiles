-- Icons and nvim-tree highlights need true color.
vim.opt.termguicolors = true

-- Current line shows its real number. Every other line shows the distance.
-- Only as many columns as the digits need. The default keeps four.
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.numberwidth = 1

-- Avante sidebars collapse cleanly only with one global statusline.
vim.opt.laststatus = 3

-- The command line is a popup, so the bottom row stays out of the way.
-- The statusline already shows the mode.
vim.opt.cmdheight = 0
vim.opt.showmode = false

-- Align changed words inside a line instead of highlighting the whole line.
vim.opt.diffopt:append({ "algorithm:histogram", "indent-heuristic", "linematch:60" })

-- Completion menu while typing. "o" is the LSP omnifunc, ahead of buffer words.
vim.opt.autocomplete = true
vim.opt.complete = "o,.^5,w^5,b^5"
vim.opt.completeopt:append({ "menuone", "noselect", "fuzzy" })
