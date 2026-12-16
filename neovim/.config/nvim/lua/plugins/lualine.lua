-- One global statusline, matching laststatus = 3. Tokyo Night supplies the theme.
require("lualine").setup({
  options = {
    theme = "tokyonight",
    globalstatus = true,
  },
})
