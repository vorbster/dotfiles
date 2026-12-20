local wk = require("which-key")

wk.setup({})

-- Group labels. which-key reads each keymap's `desc` for the keys inside.
wk.add({
  { "<leader>a", group = "AI" },
  { "<leader>f", group = "Find" },
  { "<leader>g", group = "Git" },
  { "<leader>d", group = "Debug" },
  { "<leader>l", group = "LSP" },
})
