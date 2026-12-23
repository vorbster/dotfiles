-- One global statusline, matching laststatus = 3. Adwaita supplies the theme.
require("lualine").setup({
  options = {
    theme = "adwaita",
    globalstatus = true,
  },
})
