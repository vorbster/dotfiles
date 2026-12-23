-- A file with no type uses this icon. The builtin color is a gray that
-- disappears on Adwaita. Known types keep their own colors.
require("nvim-web-devicons").setup({ color_icons = true })
require("nvim-web-devicons").set_default_icon("", "#62a0ea", "75")

require("nvim-tree").setup({
  on_attach = function(bufnr)
    local api = require("nvim-tree.api")
    api.config.mappings.default_on_attach(bufnr)
    -- The tree binds Ctrl-k to its info popup. Pane movement owns that key.
    vim.keymap.set("n", "<C-k>", "<cmd>TmuxNavigateUp<cr>", {
      buffer = bufnr,
      desc = "Go to the up pane",
      silent = true,
    })
  end,
  view = {
    width = 32,
  },
  renderer = {
    group_empty = true,
    icons = {
      show = {
        file = true,
        folder = true,
        git = true,
      },
    },
  },
  filters = {
    dotfiles = false,
  },
  git = {
    enable = true,
  },
  actions = {
    open_file = {
      -- Close the tree after choosing a file. The plugin files stay as they are.
      quit_on_open = true,
    },
  },
})
