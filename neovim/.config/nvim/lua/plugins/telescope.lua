-- Space f f and Space f g walk the whole tree, including hidden files such
-- as .config. Gitignored files stay out, and so does the .git directory.
require("telescope").setup({
  defaults = {
    borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
    layout_config = {
      prompt_position = "top",
    },
    path_display = { "smart" },
    sorting_strategy = "ascending",
  },
  pickers = {
    find_files = {
      find_command = { "rg", "--files", "--hidden", "--glob", "!**/.git/**", "--color", "never" },
    },
    live_grep = {
      additional_args = { "--hidden", "--glob", "!**/.git/**" },
    },
  },
})
