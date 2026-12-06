return {
  "yetone/avante.nvim",
  dependencies = {
    {
      "ColinKennedy/mega.cmdparse",
      dependencies = { "ColinKennedy/mega.logging" },
    },
  },
  opts = {
    provider = "xai",
    providers = {
      xai = {
        -- ~/.xai holds the raw key. Avante reads the first line of this command.
        api_key_name = "cmd:cat " .. vim.fn.expand("~/.xai"),
      },
    },
  },
}
