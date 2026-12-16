-- fd and rg both walk every nested directory. Telescope uses them for
-- Space f f and Space f g, and both skip ignored files.
require("telescope").setup({
  defaults = {
    borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
    layout_config = {
      prompt_position = "top",
    },
    path_display = { "smart" },
    sorting_strategy = "ascending",
  },
})
