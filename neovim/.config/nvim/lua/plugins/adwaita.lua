-- Match Ghostty's Adwaita Dark. Leave adwaita_darker unset: that forces black.
vim.o.background = "dark"
vim.cmd.colorscheme("adwaita")

-- The theme paints the file tree a lighter gray than the editor, and colored
-- file highlights keep the editor background. On the lighter tree that reads
-- as a box behind each colored icon and name.
local normal = vim.api.nvim_get_hl(0, { name = "Normal" })
local bg = normal.bg
local panel = { fg = normal.fg, bg = bg }
vim.api.nvim_set_hl(0, "NvimTreeNormal", panel)
vim.api.nvim_set_hl(0, "NvimTreeNormalNC", panel)
vim.api.nvim_set_hl(0, "NvimTreeEndOfBuffer", { fg = bg, bg = bg })
vim.api.nvim_set_hl(0, "NvimTreeSignColumn", { bg = bg })
