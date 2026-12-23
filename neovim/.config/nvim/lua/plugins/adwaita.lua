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

-- Folder glyphs are the text color. Give them Adwaita's blue. Arrows stay neutral.
local folder = "#3584e4"
vim.api.nvim_set_hl(0, "NvimTreeFolderIcon", { fg = folder })
vim.api.nvim_set_hl(0, "NvimTreeOpenedFolderIcon", { fg = folder })
vim.api.nvim_set_hl(0, "NvimTreeClosedFolderIcon", { fg = folder })
vim.api.nvim_set_hl(0, "NvimTreeFolderArrowOpen", { fg = normal.fg })
vim.api.nvim_set_hl(0, "NvimTreeFolderArrowClosed", { fg = normal.fg })
vim.api.nvim_set_hl(0, "NvimTreeSymlinkIcon", { fg = "#0ab9dc" })
