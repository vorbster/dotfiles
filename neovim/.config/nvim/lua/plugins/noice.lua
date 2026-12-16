-- : and / open in a rounded box. Hover and signature stay on the built-in floats.
-- Messages use the small corner view, so this does not need nvim-notify.
require("noice").setup({
  cmdline = {
    view = "cmdline_popup",
  },
  messages = {
    view = "mini",
    view_error = "mini",
    view_warn = "mini",
  },
  notify = {
    view = "mini",
  },
  lsp = {
    hover = { enabled = false },
    signature = { enabled = false },
  },
  presets = {
    command_palette = true,
    long_message_to_split = true,
  },
  routes = {
    {
      filter = { event = "msg_show", kind = "", find = "written" },
      opts = { skip = true },
    },
  },
})
