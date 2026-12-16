-- Neovim 0.13 leaves virtual text off, so warnings only show as an underline.
-- Show the message at the end of the line, and open the full text after a jump.
-- The Nerd Font symbol sits in front of that message. Diagnostic signs stay
-- off, so the sign column is free for git markers.
local severity = vim.diagnostic.severity
local symbol = {
  [severity.ERROR] = "",
  [severity.WARN] = "",
  [severity.INFO] = "",
  [severity.HINT] = "",
}

vim.diagnostic.config({
  virtual_text = {
    spacing = 2,
    source = "if_many",
    prefix = function(diagnostic)
      return symbol[diagnostic.severity] or symbol[severity.ERROR]
    end,
  },
  signs = false,
  underline = true,
  severity_sort = true,
  float = {
    border = "rounded",
    source = true,
  },
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({
        bufnr = bufnr,
        scope = "cursor",
        focus = false,
      })
    end,
  },
})
